#!/usr/bin/env python3
"""explainer: a 9:16 explainer short from licensed footage, stills, drawn diagrams and a narrator.

    python3 content/tools/story/explainer.py <folder with explainer.json> [--no-voice]     build one (or several) videos
    python3 content/tools/story/explainer.py <folders...> --lang hi                       the Hindi cut, from explainer.hi.json
    python3 content/tools/story/explainer.py <folder> --revoice                           re-voice an old (ElevenLabs/Fish) video with Maya
    python3 content/tools/story/explainer.py pack <pack folder> <explainer folders...> [--lang hi]   copy into a shorts pack + manifest

Voice: Maya 2 on this Mac with Aspiran Studio (~/AspiranStudio, external drive plugged in, run outside the sandbox),
Siddhant in English and Ahana in Hindi (owner, 11 Dec 2026: ElevenLabs and Fish Audio are retired, no fallback).
Hindi takes are checked with IndicConformer (up to 3 takes); English takes have no local checker yet, so each line
gets one take and a person listens. A video whose audio/voice.json still names ElevenLabs or Fish stops with a note;
--revoice moves its old takes to audio[/hi]/_old-<provider>/ (nothing is deleted) and records them again with Maya.
Hindi (--lang hi): reads explainer.hi.json next to explainer.json, draws text in Mukta (content/tools/story/fonts,
SIL OFL) and writes audio/hi/ and out/hi/.

explainer.json:
  "n", "id" (kebab), "title", "format" (calm | fast | photo: sets captions, transitions and sound), "syllabusNodes",
  "gsPaper", "tone" (NEUTRAL etc.), "sources" (list of strings), "quiz" (3 x {"q", "options" (4), "answerIndex", "why"}),
  "reviewNote", "endcard" ({"from": segment no. for the background, "line": picture credits}).
  "voice": "auto" (default: Maya 2 Siddhant in English, Ahana in Hindi), "hi" (Maya 2 Ahana) or {"provider": "studio", "voice": <Maya voice>}.
  Optional overrides: "captions" (lower | box | pop), "transition" (fade | cut), "bed" (none | pulse | drone), "whoosh".
  "segments": each has "say" (narration, one or two sentences) and one picture:
    "src": a video (with "t" start, optional "crop" [cx, cy, height share], "fit": cover | blur) or a still
           (with "kb": in | out | pan, optional "focus" [x, y], "fit": cover | blur);
    "anim": a drawn diagram, schematic, no maps, no borders. Either a built-in name (heat | winds | ghats | share) or
           {"type": "cards" | "flow" | "compare" | "timeline" | "bars" | "ring", "title", ...}:
             cards/flow: "items": ["text", ...]; compare: "left"/"right": {"title", "items": [...]};
             timeline: "items": [{"year", "text"}]; bars: "items": [{"label", "value", "show"?, "hi"?}];
             ring: "value" (0-1), "big", "below". Items appear one by one; an item may carry "at" (seconds).
    "end": true for the Aspiran end card (last segment, no "say").
    "numbers": [{"text", "sub", "word": spoken word that brings it in, "count": true to count up}].
Writes audio/NN.mp3 + audio/check.json (each take checked by speech-to-text), audio/voice.json, and in out/:
<id>.mp4 (720x1280 app cut, no captions), <id>.vtt (its subtitles), <id>.social.mp4 (1080x1920, captions burned in),
<id>.jpg (poster), contact.jpg (12 frames to check by eye), length.json.
All sound effects are made here from tones and noise: nothing to license.
Paintings (default, 8 Dec 2026): every drawn-diagram segment gets a full-frame painted scene behind it, made on this Mac
by Aspiran Studio (Iris-3B, else FLUX.2 klein; ART_ENGINE=zimage or flux3 for another; all free) and kept in art/NN.png (shared by English and Hindi). The prompt is the segment's
"art" if given, else the scene the local writing model wrote in art/scenes.json (director.py), else the English narration. --no-paint skips painting (diagrams then sit on the plain sky).
Punch (default, 8 Dec 2026): springy diagram items, a drifting glow behind diagrams, stronger photo zooms, number pops,
a flash on hard cuts, and sound effects (pop per item, tick per timeline step, chime per number, whoosh per cut, riser
and hit into the end card). Off for tone SERIOUS or TRAGIC, with "punch": false in the spec, or with --calm.
Keys come from the macOS Keychain inside the process and are never printed.
"""
import base64, hashlib, json, math, os, re, shutil, subprocess, sys, tempfile
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "cartesia")); sys.path.insert(0, str(HERE))
import prov, build, endcard  # noqa: E402

W, H, FPS = 1080, 1920, 30
VIDEO = (".webm", ".mp4", ".mov", ".ogv", ".ogg")
LEAD, PAD, END_LEN = 0.25, 0.45, 3.6
AV = "/System/Library/Fonts/Avenir Next.ttc"
WEIGHT = {"Bold": 0, "Demi Bold": 2, "Medium": 5, "Regular": 7, "Heavy": 8}


MUKTA = HERE / "fonts"
MUKTA_W = {"Bold": "Bold", "Demi Bold": "SemiBold", "Medium": "Medium", "Regular": "Regular", "Heavy": "ExtraBold"}
LANG = "en"          # set by build_one: "hi" draws every on-screen word in Mukta
_FONTS = {}


def font(size, w="Demi Bold"):
    k = (LANG, size, w)
    if k not in _FONTS:
        _FONTS[k] = (ImageFont.truetype(str(MUKTA / f"Mukta-{MUKTA_W[w]}.ttf"), size, layout_engine=ImageFont.Layout.RAQM)
                     if LANG == "hi" else ImageFont.truetype(AV, size, index=WEIGHT[w]))
    return _FONTS[k]


def need_shaping():
    """Devanagari needs Pillow's Raqm layout (with FriBiDi) or its vowel signs and conjuncts come out broken."""
    import ctypes, os
    from PIL import features
    for lib in ("/opt/homebrew/lib/libfribidi.0.dylib", "/usr/local/lib/libfribidi.0.dylib"):
        try: ctypes.CDLL(lib)
        except OSError: pass
    if features.check("raqm"): return
    if not os.environ.get("ASPIRAN_FRIBIDI_RETRY"):
        env = {**os.environ, "ASPIRAN_FRIBIDI_RETRY": "1", "DYLD_FALLBACK_LIBRARY_PATH": "/opt/homebrew/lib:/usr/local/lib:/usr/lib"}
        os.execve(sys.executable, [sys.executable] + sys.argv, env)
    if features.version("raqm") is None and not features.check_feature("raqm"):
        sys.exit("This Python's Pillow has no Hindi text shaping (Anaconda's Pillow is built without it). Use the video Python:\n"
                 "  cd ~/Documents/app && .venv-video/bin/python content/tools/story/explainer.py <folder> --lang hi\n"
                 "Set it up once with:  /opt/homebrew/bin/python3 -m venv ~/Documents/app/.venv-video && "
                 "~/Documents/app/.venv-video/bin/pip install pillow numpy pyobjc-framework-Cocoa")
    sys.exit("Hindi text needs FriBiDi for Pillow. Run:  brew install fribidi   then run this command again.")


def run(cmd, **kw):
    r = subprocess.run(cmd, capture_output=True, text=True, **kw)
    if r.returncode: sys.exit(f"failed: {' '.join(map(str, cmd))[:300]}\n{r.stderr[-1500:]}")
    return r


def seconds(p):
    return float(run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(p)]).stdout)


def speech_span(p):
    """Where speech starts and ends in a take (ignores leading/trailing silence)."""
    r = subprocess.run(["ffmpeg", "-i", str(p), "-af", "silencedetect=n=-45dB:d=0.15", "-f", "null", "-"], capture_output=True, text=True)
    d = seconds(p); st = re.findall(r"silence_start: ([\d.]+)", r.stderr); en = re.findall(r"silence_end: ([\d.]+)", r.stderr)
    a = float(en[0]) if st and float(st[0]) < 0.05 and en else 0.0
    b = float(st[-1]) if st and (len(st) > len(en) or float(en[-1]) >= d - 0.05) else d
    return a, max(a + 0.5, b)


# ---------------------------------------------------------------- voice

SIDDHANT = {"provider": "studio", "engine": "maya", "voice": "Siddhant", "name": "Siddhant (Maya 2, Aspiran Studio)"}
AHANA = {"provider": "studio", "engine": "maya", "voice": "Ahana", "name": "Ahana (Maya 2, Aspiran Studio)"}
RETIRED = {"eleven": "ElevenLabs", "fish": "Fish Audio"}
NEED = {"en": 0.9, "hi": 0.8}
STUDIO_ENV = '. "$HOME/AspiranStudio/lib/common.sh" || exit 1; '


def pick_voice(spec, adir, lang="en"):
    """Maya 2 on this Mac: Siddhant for English, Ahana for Hindi (or the spec's own Maya voice).
    The choice is kept in audio[/hi]/voice.json so one video never mixes two voices; an old ElevenLabs or Fish
    voice.json stops the build unless --revoice moved it aside (see revoice_aside)."""
    vf = adir / "voice.json"
    if vf.exists():
        v = json.loads(vf.read_text())
        if v.get("provider") in RETIRED:
            sys.exit(f"{adir}: this video was voiced with {RETIRED[v['provider']]}, now retired. Run again with --revoice to re-voice it with Maya 2.")
        return v
    v = spec.get("voice", "auto")
    if v == "hi" or (v == "auto" and lang == "hi"): v = AHANA
    elif v == "auto": v = SIDDHANT
    elif not (isinstance(v, dict) and v.get("provider") == "studio"):
        sys.exit(f"voice {v!r}: only Maya 2 voices are used now (\"auto\", \"hi\" or {{\"provider\": \"studio\", \"voice\": ...}}).")
    vf.parent.mkdir(parents=True, exist_ok=True); vf.write_text(json.dumps(v)); return v


def revoice_aside(adir):
    """--revoice: move an ElevenLabs/Fish video's takes, check.json and voice.json into audio[/hi]/_old-<provider>/."""
    vf = adir / "voice.json"
    if not vf.exists(): return
    prov_name = json.loads(vf.read_text()).get("provider")
    if prov_name not in RETIRED: return
    keep = adir / f"_old-{prov_name}"; keep.mkdir(exist_ok=True)
    for f in [f for f in adir.glob("*.mp3") if not f.name.startswith("._")] + [adir / "check.json", vf]:
        if f.exists(): shutil.move(str(f), str(keep / f.name))
    print(f"  old {RETIRED[prov_name]} takes moved to {keep}", flush=True)


def studio(script, *args, check=True):
    """Run a shell line inside Aspiran Studio's setup (its config, venv and drive check). $0, $1... are args.
    check=False prints the last error line and returns None on failure instead of stopping the build."""
    r = subprocess.run(["bash", "-c", STUDIO_ENV + script] + [str(a) for a in args], capture_output=True, text=True)
    if r.returncode and not check:
        last = [l for l in (r.stderr or r.stdout).splitlines() if l.strip()][-1:] or ["(no output)"]
        print(f"    studio: {last[0][:200]}", flush=True); return None
    if r.returncode: sys.exit(f"Aspiran Studio failed:\n{(r.stderr or r.stdout)[-1500:]}")
    return r.stdout


def studio_say(jobs, voice, lang="hi"):
    """jobs: [(text, wav path)]. One model load for the whole list."""
    jf = Path(tempfile.mkdtemp()) / "jobs.json"
    jf.write_text(json.dumps({"voice": voice["voice"], "lang": lang, "jobs": [[t, str(p)] for t, p in jobs]}, ensure_ascii=False))
    studio('exec "$VENV_PY" "$0" "$1"', HERE / "studio_say.py", jf)


def studio_heard(mp3):
    t = Path(tempfile.mkdtemp()); wav = t / "in.wav"
    run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(mp3), "-ac", "1", "-ar", "16000", str(wav)])
    studio('exec "$VENV_PY" "$STUDIO/lib/aspiran_transcribe_hi.py" --audio "$0" --out "$1" --model-dir "$STUDIO/models/indicconformer-hi" '
           '--vad "$STUDIO/models/silero_vad.onnx"', wav, t / "heard")
    txt = " ".join((t / "heard.txt").read_text(encoding="utf-8").split()); shutil.rmtree(t, ignore_errors=True)
    return txt


def record(spec, adir, lang="en", eleven=False):
    if eleven: sys.exit("--eleven is gone: ElevenLabs is retired (owner, 11 Dec 2026). Maya 2 voices every video.")
    if "--revoice" in sys.argv: revoice_aside(adir)
    v = pick_voice(spec, adir, lang); out = adir; out.mkdir(parents=True, exist_ok=True)
    cp = out / "check.json"; check = json.loads(cp.read_text()) if cp.exists() else {}
    todo = [(i, s) for i, s in enumerate(spec["segments"], 1)
            if "say" in s and not ((out / f"{i:02d}.mp3").exists() and check.get(str(i), {}).get("text") == s["say"])]
    best = {}
    for n in range(3):
        if not todo: break
        if v["provider"] == "studio":
            # a take already on disk (revoice.py voices many videos in one model load beforehand) isn't spoken again
            need = [(s["say"], out / f"{i:02d}.t{n}.wav") for i, s in todo if not (out / f"{i:02d}.t{n}.wav").exists()]
            if need: studio_say(need, v, lang)
            for i, s in todo:
                run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(out / f"{i:02d}.t{n}.wav"), "-ar", "44100", "-q:a", "2", str(out / f"{i:02d}.t{n}.mp3")])
                (out / f"{i:02d}.t{n}.wav").unlink()
        for i, s in todo:
            tmp = out / f"{i:02d}.t{n}.mp3"; align = None
            if lang != "hi":     # no local English checker yet: one take, a person listens
                best[i] = {"tmp": tmp, "score": 1.0, "heard": "(not checked: no English checker yet)", "align": None}
                continue
            try: heard = studio_heard(tmp)
            except SystemExit as e: heard = f"(checker failed: {str(e)[-200:]})"
            except Exception as e: heard = f"(checker failed: {e})"
            sc = round(build.score(s["say"], heard, lang), 3)
            if i not in best or sc > best[i]["score"]: best[i] = {"tmp": tmp, "score": sc, "heard": heard, "align": align}
            print(f"  voice {i:02d} take {n + 1}: {sc}", flush=True)
        todo = [(i, s) for i, s in todo if best[i]["score"] < NEED[lang]]
    for i, b in best.items():
        shutil.copy(b["tmp"], out / f"{i:02d}.mp3")
        check[str(i)] = {"text": spec["segments"][i - 1]["say"], "score": b["score"], "heard": b["heard"], "align": b["align"], "ok": b["score"] >= NEED[lang]}
    for f in out.glob("*.t*.mp3"): f.unlink(missing_ok=True)  # missing_ok: exFAT drives list ._ sidecars that vanish with their file
    cp.write_text(json.dumps(check, ensure_ascii=False, indent=1))
    low = [k for k, c in check.items() if c.get("score", 1) < NEED[lang]]
    if low: print(f"  below the bar ({NEED[lang]}), listen to these: {', '.join(low)}", flush=True)
    return check


def word_times(text, take, align):
    """(start, end) per word, from the take's start. ElevenLabs gives exact times; otherwise spread by length over the speech."""
    words = text.split()
    if align:
        chars, st, en = align["characters"], align["character_start_times_seconds"], align["character_end_times_seconds"]
        joined, pos, out = "".join(chars), 0, []
        for w in words:
            j = joined.find(w, pos)
            if j < 0: out = None; break
            out.append((st[j], en[j + len(w) - 1])); pos = j + len(w)
        if out: return out
    a, b = speech_span(take)
    weights = [len(w) + (3 if w[-1] in ",.?!:;।" else 1) for w in words]
    tot, t, out = sum(weights), a, []
    for w, k in zip(words, weights):
        d = (b - a) * k / tot; out.append((t, t + d)); t += d
    return out


def chunks(words, most):
    out, cur = [], []
    for k, w in enumerate(words):
        cur.append(k)
        if len(cur) >= most or (w[-1] in ",.?!:;।" and len(cur) >= max(2, most // 2)) or w[-1] in ".?!।":
            out.append(cur); cur = []
    if cur: out.append(cur)
    return out


# ---------------------------------------------------------------- overlays (RGBA PIL images placed on the frame)

def _shadowed(txt_layer, radius, strength=1.0):
    a = txt_layer.split()[3].filter(ImageFilter.GaussianBlur(radius)).point(lambda v: min(255, int(v * 1.8 * strength)))
    sh = Image.new("RGBA", txt_layer.size, (0, 0, 0, 0)); sh.putalpha(a)
    return Image.alpha_composite(sh, txt_layer)


def wrap(d, text, f, width):
    lines, cur = [], ""
    for w in text.split():
        t = (cur + " " + w).strip()
        if d.textlength(t, font=f) <= width or not cur: cur = t
        else: lines.append(cur); cur = w
    return lines + ([cur] if cur else [])


def caption_img(text, style):
    """Returns (image, x, y)."""
    if style == "pop":
        f = font(92, "Heavy"); text = text.upper().strip(",;:।")
        d = ImageDraw.Draw(Image.new("RGBA", (1, 1)))
        lines = wrap(d, text, f, W * 0.84)
        lh = 108; im = Image.new("RGBA", (W, lh * len(lines) + 60), (0, 0, 0, 0)); dd = ImageDraw.Draw(im)
        for k, l in enumerate(lines):
            dd.text((W / 2, 30 + k * lh + lh / 2), l, font=f, anchor="mm", fill=(255, 255, 255, 255), stroke_width=7, stroke_fill=(10, 10, 14, 255))
        # centred on y=1230; three lines or more grow downwards from just below the two-line top, so they stay clear of the
        # diagram above (which ends at y=1130). One and two lines are where they always were.
        return _shadowed(im, 10), 0, (1230 - im.height // 2) if len(lines) < 3 else 1230 - (lh * 2 + 60) // 2 + 30
    if style == "box":
        f = font(50, "Medium"); d = ImageDraw.Draw(Image.new("RGBA", (1, 1)))
        lines = wrap(d, text, f, W * 0.78); lh = 66
        bw = int(max(d.textlength(l, font=f) for l in lines)) + 68; bh = lh * len(lines) + 40
        im = Image.new("RGBA", (bw, bh), (0, 0, 0, 0)); dd = ImageDraw.Draw(im)
        dd.rounded_rectangle([0, 0, bw - 1, bh - 1], radius=24, fill=(16, 12, 26, 205))
        for k, l in enumerate(lines):
            dd.text((bw / 2, 20 + k * lh + lh / 2), l, font=f, anchor="mm", fill=(255, 250, 240, 255))
        return im, (W - bw) // 2, 1440 - bh
    f = font(56, "Demi Bold"); d = ImageDraw.Draw(Image.new("RGBA", (1, 1)))   # lower third, no box
    lines = wrap(d, text, f, W * 0.84); lh = 72
    im = Image.new("RGBA", (W, lh * len(lines) + 40), (0, 0, 0, 0)); dd = ImageDraw.Draw(im)
    for k, l in enumerate(lines):
        dd.text((W / 2, 20 + k * lh + lh / 2), l, font=f, anchor="mm", fill=(255, 255, 255, 255))
    return _shadowed(im, 7, 1.4), 0, 1470 - im.height


def fit_font(text, size):
    """The biggest Heavy font up to `size` that fits the text across the screen."""
    d = ImageDraw.Draw(Image.new("RGB", (8, 8)))
    while size > 60 and d.textlength(text, font=font(size, "Heavy")) > W - 100: size -= 8
    return font(size, "Heavy")


def number_img(text, sub, accent, compact=False):
    """compact: over a drawn diagram, the number sits below the diagram (which then ends at y=920)."""
    if compact:
        big = fit_font(text, 150 if len(text) <= 5 else 120); small = font(44, "Demi Bold")
        im = Image.new("RGBA", (W, 270), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
        d.text((W / 2, 95), text, font=big, anchor="mm", fill=accent + (255,))
        if sub: d.text((W / 2, 215), sub, font=small, anchor="mm", fill=(255, 255, 255, 255))
        return _shadowed(im, 12, 1.4), 0, 935
    big = fit_font(text, 250 if len(text) <= 3 else 170); small = font(52, "Demi Bold")
    im = Image.new("RGBA", (W, 420), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.text((W / 2, 170), text, font=big, anchor="mm", fill=accent + (255,))
    if sub: d.text((W / 2, 345), sub, font=small, anchor="mm", fill=(255, 255, 255, 255))
    return _shadowed(im, 16, 1.6), 0, 470


class Layer:
    def __init__(self, img, x, y, t0, t1, fin=0.15, fout=0.15, cap=False):
        self.cap = cap
        a = np.asarray(img.convert("RGBA"), dtype=np.float32) / 255.0
        a = a[max(0, -y):, max(0, -x):]          # a layer reaching past the top or left edge is trimmed
        self.rgb, self.a = a[..., :3] * 255.0, a[..., 3:4]
        self.x, self.y, self.t0, self.t1, self.fin, self.fout = max(0, x), max(0, y), t0, t1, fin, fout
        self.h, self.w = self.a.shape[:2]

    def alpha(self, t):
        if t < self.t0 or t >= self.t1: return 0.0
        k = 1.0
        if self.fin: k = min(k, (t - self.t0) / self.fin)
        if self.fout: k = min(k, (self.t1 - t) / self.fout)
        return max(0.0, min(1.0, k))

    def draw(self, frame, t):
        k = self.alpha(t)
        if k <= 0: return
        h, w = min(self.h, H - self.y), min(self.w, W - self.x)
        reg = frame[self.y:self.y + h, self.x:self.x + w]
        a = self.a[:h, :w] * k
        frame[self.y:self.y + h, self.x:self.x + w] = reg * (1 - a) + self.rgb[:h, :w] * a


# ---------------------------------------------------------------- drawn diagrams (schematic; no maps, no borders)

SEA, LAND, HOT, AIR, RAIN = (40, 92, 150), (176, 132, 82), (236, 120, 60), (210, 236, 255), (120, 190, 255)


def _arrow(d, p, q, col, w=10):
    d.line([p, q], fill=col, width=w)
    ang = math.atan2(q[1] - p[1], q[0] - p[0]); s = w * 2.6
    d.polygon([q, (q[0] - s * math.cos(ang - 0.45), q[1] - s * math.sin(ang - 0.45)),
               (q[0] - s * math.cos(ang + 0.45), q[1] - s * math.sin(ang + 0.45))], fill=col)


def _sky(d, top=(18, 24, 44), bot=(44, 60, 96)):
    for y in range(0, H, 8):
        k = y / H; d.rectangle([0, y, W, y + 8], fill=tuple(int(top[i] + (bot[i] - top[i]) * k) for i in range(3)))


def _thermo(d, x, y, level, col, label, f):
    d.rounded_rectangle([x - 22, y - 300, x + 22, y], radius=22, outline=(240, 240, 240), width=5)
    d.ellipse([x - 40, y - 20, x + 40, y + 60], fill=col, outline=(240, 240, 240), width=5)
    d.rounded_rectangle([x - 12, y - 20 - 260 * level, x + 12, y + 10], radius=12, fill=col)
    d.text((x, y - 345), label, font=f, anchor="mm", fill=(255, 255, 255))


GOLD, BLUE, INK, PANEL = (255, 205, 90), (120, 190, 255), (22, 28, 50), (44, 54, 86)


def _mix(c, a, bg=INK):
    return tuple(int(bg[i] + (c[i] - bg[i]) * a) for i in range(3))


def _ease(t, start, dur=0.45):
    x = max(0.0, min(1.0, (t - start) / dur)); return 1 - (1 - x) ** 3


PUNCH = True          # set per video by build_one


def _back(t, start, dur=0.5, c=1.9):
    """Overshoot then settle (0 -> ~1.1 -> 1): springy entrances."""
    x = max(0.0, min(1.0, (t - start) / dur)) - 1
    return 1 + (c + 1) * x ** 3 + c * x ** 2


_GLOW = {}


def _glow(r, col):
    k = (r, col)
    if k not in _GLOW:
        yy, xx = np.mgrid[-r:r, -r:r]; d = np.sqrt(xx ** 2 + yy ** 2) / r
        a = np.clip(1 - d, 0, 1) ** 2.2 * 70
        g = np.zeros((2 * r, 2 * r, 4), np.uint8); g[..., :3] = col; g[..., 3] = a.astype(np.uint8)
        _GLOW[k] = Image.fromarray(g, "RGBA")
    return _GLOW[k]


_PAINT = {}


def _painted(path, t, L):
    """The segment's painting, full frame, slowly pushing in and drifting, with a soft shade where the diagram sits."""
    if path not in _PAINT:
        big = cover(Image.open(path).convert("RGB"), int(W * 1.16), int(H * 1.16))
        sh = np.zeros((H, W, 1), np.float32); ys = np.arange(H)[:, None, None] / H
        sh[:] = 0.30 + 0.40 * np.exp(-((ys - 0.40) / 0.30) ** 2)           # darker band behind cards, lighter at the edges
        _PAINT[path] = (big, sh)
    big, sh = _PAINT[path]
    k = min(1.0, t / max(L, 0.1)); e = 1 - (1 - k) ** 2
    move = int(hashlib.md5(path.encode()).hexdigest(), 16) % 4        # a different camera move for each painting
    z = (1.0 + 0.30 * e) if move != 3 else (1.30 - 0.30 * e)          # strong push in (or pull out)
    w, h = int(W * 1.16 / z), int(H * 1.16 / z)
    px, py = [(-1, 0), (1, 0), (0, -1), (0, 1)][move]
    x = (big.width - w) // 2 + int(px * (big.width - w) * 0.45 * (e - 0.5)) + int(10 * math.sin(t * 1.7))
    y = (big.height - h) // 2 + int(py * (big.height - h) * 0.45 * (e - 0.5)) + int(8 * math.cos(t * 1.3))
    fr = np.asarray(big.crop((x, y, x + w, y + h)).resize((W, H), Image.BILINEAR), np.float32) * (1 - sh) + np.array(INK, np.float32) * sh
    return Image.fromarray(fr.clip(0, 255).astype(np.uint8))


def _backdrop(im, t):
    """Slow-drifting coloured glows and rising specks behind a diagram, so a still diagram never looks frozen."""
    base = im.convert("RGBA")
    for (r, col, x0, y0, ax, ay, sp) in ((520, (70, 110, 200), 220, 520, 160, 120, 0.21),
                                         (460, (200, 140, 60), 860, 1350, 140, 160, 0.17),
                                         (380, (120, 80, 190), 700, 300, 120, 90, 0.27)):
        x = int(x0 + ax * math.sin(t * sp * 2 * math.pi / 3) - r); y = int(y0 + ay * math.cos(t * sp * 2 * math.pi / 4) - r)
        g = _glow(r, col); base.paste(g, (x, y), g)
    d = ImageDraw.Draw(base)
    for k in range(26):
        sx = (k * 397) % W; sp = 18 + (k * 37) % 40; sy = (H - ((t * sp + k * 151) % (H + 40)))
        rr = 2 + (k % 3); a = 60 + (k * 23) % 80
        d.ellipse([sx - rr, sy - rr, sx + rr, sy + rr], fill=(220, 230, 255, a))
    return base.convert("RGB")


def _lines(d, text, f, width):
    return wrap(d, text, f, width)


def generic_frame(g, t, L):
    """Reusable diagrams, all schematic: cards, flow, compare, timeline, bars, ring. Items appear one by one over the
    first three-quarters of the segment (or at "at" seconds). Content stays between y=230 and y=B so captions fit below."""
    if g.get("_bg"): im = _painted(g["_bg"], t, L); d = ImageDraw.Draw(im)
    else:
        im = Image.new("RGB", (W, H)); d = ImageDraw.Draw(im); _sky(d, (16, 20, 36), (30, 40, 66))
        if PUNCH: im = _backdrop(im, t); d = ImageDraw.Draw(im)
    kind, items = g["type"], g.get("items", []); B = g.get("_bottom", 1130)
    n = max(1, len(items)); span = max(1.0, L * 0.72 - 0.6)
    at = lambda k: items[k].get("at", 0.5 + k * span / n) if isinstance(items[k], dict) else 0.5 + k * span / n
    ft, fi, fs, fb = font(62, "Heavy"), font(46, "Demi Bold"), font(40, "Medium"), font(76, "Heavy")
    top = 250
    if g.get("title"):
        a = _ease(t, 0.1)
        tl = _lines(d, g["title"], ft, W * 0.86)
        for k, l in enumerate(tl):
            d.text((W / 2, top + k * 74 + (24 * (1 - _back(t, 0.1)) if PUNCH else 0)), l, font=ft, anchor="mm", fill=_mix(GOLD, a) if not g.get("_bg") else GOLD + (255,),
                   **({"stroke_width": 5, "stroke_fill": INK} if g.get("_bg") else {}))
        if PUNCH:   # a gold rule sweeps out under the title
            u = _ease(t, 0.35, 0.6); hw = 160 * u; yb = top + 74 * (len(tl) - 1) + 50
            if u > 0: d.rounded_rectangle([W / 2 - hw, yb, W / 2 + hw, yb + 6], radius=3, fill=GOLD)
        top += 74 * len(tl) + 40
    txt = lambda it: it["text"] if isinstance(it, dict) else it
    if kind == "cards":
        h = min(190, (B - top) / n - 24)
        for k, it in enumerate(items):
            a = _ease(t, at(k)); y = top + k * (h + 24) + (0 if PUNCH else 30 * (1 - a))
            if a <= 0: continue
            dx = (1 - _back(t, at(k), 0.55)) * (260 if k % 2 else -260) if PUNCH else 0
            d.rounded_rectangle([90 + dx, y, W - 90 + dx, y + h], radius=26, fill=_mix(PANEL, a))
            d.rounded_rectangle([90 + dx, y, 104 + dx, y + h], radius=6, fill=_mix(GOLD, a))
            ls = _lines(d, txt(it), fi, W - 280)[:3]
            for j, l in enumerate(ls):
                d.text((140 + dx, y + h / 2 + (j - (len(ls) - 1) / 2) * 56), l, font=fi, anchor="lm", fill=_mix((255, 255, 255), a, PANEL))
    elif kind == "flow":
        h = min(150, ((B - top) - (n - 1) * 70) / n)
        for k, it in enumerate(items):
            a = _ease(t, at(k)); y = top + k * (h + 70) + ((1 - _back(t, at(k), 0.5)) * 90 if PUNCH else 0)
            if a <= 0: continue
            col = GOLD if k == n - 1 else BLUE
            d.rounded_rectangle([140, y, W - 140, y + h], radius=30, outline=_mix(col, a), width=6, fill=_mix(PANEL, a))
            ls = _lines(d, txt(it), fi, W - 360)[:2]
            for j, l in enumerate(ls):
                d.text((W / 2, y + h / 2 + (j - (len(ls) - 1) / 2) * 54), l, font=fi, anchor="mm", fill=_mix((255, 255, 255), a, PANEL))
            if k < n - 1:
                b = _ease(t, at(k) + 0.35)
                if b > 0: _arrow(d, (W / 2, y + h + 8), (W / 2, y + h + 8 + 50 * b), _mix((220, 230, 245), b), 8)
    elif kind == "compare":
        cols = [g["left"], g["right"]]
        for c, colspec in enumerate(cols):
            x0 = 70 + c * 480; col = GOLD if c == 0 else BLUE
            a = _ease(t, 0.3 + c * 0.4)
            d.rounded_rectangle([x0, top, x0 + 460, top + 110], radius=24, fill=_mix(col, a))
            for j, l in enumerate(_lines(d, colspec["title"], fi, 420)[:2]):
                d.text((x0 + 230, top + 55 + (j - (min(2, len(_lines(d, colspec["title"], fi, 420))) - 1) / 2) * 50), l, font=fi, anchor="mm", fill=_mix(INK, a, INK) if a < 1 else INK)
            rows = colspec.get("items", []); m = max(len(cols[0].get("items", [])), len(cols[1].get("items", [])), 1)
            for k, it in enumerate(rows):
                st = 1.0 + (k * 2 + c) * (span - 0.6) / (2 * m)
                b = _ease(t, st); y = top + 150 + k * ((B - top - 150) / m)
                if b <= 0: continue
                for j, l in enumerate(_lines(d, it, fs, 420)[:3]):
                    d.text((x0 + 230, y + j * 48), l, font=fs, anchor="mt", fill=_mix((240, 244, 255), b))
    elif kind == "timeline":
        x = 190; d.line([(x, top), (x, B)], fill=(80, 96, 130), width=6)
        step = (B - top) / n
        for k, it in enumerate(items):
            a = _ease(t, at(k)); y = top + k * step + 20
            if a <= 0: continue
            rr = 18 * (_back(t, at(k), 0.4, 3.0) if PUNCH else 1)
            if PUNCH and 0 < t - at(k) < 0.6:   # a ring ripples out from the dot
                q = (t - at(k)) / 0.6; R = 18 + 50 * q
                d.ellipse([x - R, y - R, x + R, y + R], outline=_mix(GOLD, 1 - q), width=4)
            d.ellipse([x - rr, y - rr, x + rr, y + rr], fill=_mix(GOLD, a))
            sx = (1 - _back(t, at(k), 0.5)) * 120 if PUNCH else 0
            d.text((x + 50 + sx, y), str(it["year"]), font=font(56, "Heavy"), anchor="lm", fill=_mix(GOLD, a))
            for j, l in enumerate(_lines(d, it["text"], fs, W - x - 120)[:2]):
                d.text((x + 50, y + 50 + j * 46), l, font=fs, anchor="lt", fill=_mix((240, 244, 255), a))
    elif kind == "bars":
        vmax = max(float(it["value"]) for it in items); h = min(150, (B - top) / n)
        for k, it in enumerate(items):
            a = (_back(t, at(k), 0.9, 1.2) if PUNCH else _ease(t, at(k), 0.9)); y = top + k * h
            if a <= 0: continue
            d.text((100, y + 20), it["label"], font=fs, anchor="lt", fill=_mix((240, 244, 255), min(1, a * 2)))
            wbar = (W - 360) * float(it["value"]) / vmax * max(0.0, a)
            d.rounded_rectangle([100, y + 72, 100 + max(16, wbar), y + 72 + 50], radius=14, fill=_mix(GOLD if it.get("hi") else BLUE, min(1, a * 2)))
            d.text((120 + max(16, wbar), y + 97), it.get("show", str(it["value"])), font=fi, anchor="lm", fill=_mix((255, 255, 255), min(1, a * 2)))
    elif kind == "ring":
        cx, cy, r = W / 2, top + 330, 300
        d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=(70, 86, 120), width=64)
        sweep = 360 * float(g["value"]) * _ease(t, 0.4, max(1.0, span * 0.6))
        if sweep > 1: d.arc([cx - r, cy - r, cx + r, cy + r], -90, -90 + sweep, fill=BLUE, width=64)
        big = int(150 * (0.6 + 0.4 * _back(t, 0.4 + span * 0.6, 0.5))) if PUNCH else 150
        d.text((cx, cy), g.get("big", ""), font=font(max(60, big), "Heavy"), anchor="mm", fill=(255, 255, 255))
        if g.get("below"):
            a = _ease(t, span * 0.6)
            for j, l in enumerate(_lines(d, g["below"], fi, W * 0.8)[:2]):
                d.text((cx, cy + r + 90 + j * 58), l, font=fi, anchor="mm", fill=_mix((240, 244, 255), a))
    return im


ART_STYLE = ("Painted illustration in soft gouache and watercolour, rich warm light, cinematic depth, gentle painted texture, "
             "an Indian setting where it fits. Vertical 9:16 composition with a calm, uncluttered middle. "
             "No text, letters, numbers, signs, logos, watermarks, borders, maps or flags. "
             "No people unless the scene below asks for them; then few, small, from behind or in silhouette, with no visible faces. "
             "No gods or religious symbols. Scene: ")


# Painters tried in order. Chosen by a bake-off on the owner's Mac (9 Dec 2026, same scenes and seed, 576x1024):
#   Iris-3B Turbo (Apache 2.0): 46 s a picture, 6.3 GB, bold storybook shapes that read best on a phone: the default.
#   FLUX.2 klein 4B (Apache 2.0): 72 s, 6.1 GB, bright watercolour: the first fallback.
#   Z-Image Turbo 8-bit (Apache 2.0): 242 s, 8.6 GB, the most faithful to the scene: ART_ENGINE=zimage for a special piece.
#   FLUX 3 Image Klein (free under US$5M revenue): 265 s, 5.0 GB, soft and hazy on a phone: ART_ENGINE=flux3.
#   Left out: ERNIE-Image (13 GB), MOSS-Image (32 min a picture), Qwen Image 2.1 / Ideogram 4 / Anima (licences), Krea 2 (24 GB Mac).
# A painter that isn't downloaded is fetched on first use (Iris about 14 GB, Z-Image 8-bit 11 GB). 768x1360 timed out the GPU (8 Dec).
PAINTER = {"iris": 'mflux-generate-iris --model iris-3b -q 8 --low-ram ',
           "flux2": 'mflux-generate-flux2 --model "${IMG_MODEL:-flux2-klein-4b}" -q "${IMG_QUANT:-8}" --steps "${IMG_STEPS:-4}" --low-ram ',
           "zimage": 'mflux-generate-z-image-turbo --model mflux-community/z-image-turbo-mflux-q8 --base-model z-image-turbo --steps 9 --low-ram ',
           "flux3": 'mflux-generate-flux3 --model flux3-image-klein -q "${FLUX3_QUANT:-4}" --steps "${FLUX3_STEPS:-16}" --low-ram '}
ART_SIZES = [("iris", 576, 1024), ("flux2", 576, 1024), ("flux2", 432, 768)]
if os.environ.get("ART_ENGINE") in PAINTER:   # e.g. ART_ENGINE=zimage: that painter first, the usual ones after
    ART_SIZES = [(os.environ["ART_ENGINE"], 576, 1024)] + [x for x in ART_SIZES if x[0] != os.environ["ART_ENGINE"]]


def paintable(s):
    """A segment that gets a painting: a drawn diagram (painted behind it) or a "needsPicture" segment (the painting is the picture)."""
    return "src" not in s and (isinstance(s.get("anim"), dict) or bool(s.get("needsPicture")))


def paint_art(folder, segs, en_segs, title):
    """Paint art/NN.png for every drawn-diagram segment that has none, with the local painter (ART_SIZES) in Aspiran Studio, one call per picture.
    If the Mac's GPU times out it retries smaller; if that fails too, the video is built without paintings for the rest."""
    art = folder / "art"; art.mkdir(exist_ok=True)
    sizes = list(ART_SIZES)
    need = [i for i, s in enumerate(segs, 1) if paintable(s) and not (art / f"{i:02d}.png").exists()
            and not s.get("art") and not s.get("needsPicture") and not (en_segs[i - 1] if i - 1 < len(en_segs) else {}).get("art")]
    scenes = json.loads((art / "scenes.json").read_text()) if (art / "scenes.json").exists() else {}
    written = [i for i, s in enumerate(segs, 1) if paintable(s)
               and (s.get("art") or s.get("needsPicture") or (en_segs[i - 1] if i - 1 < len(en_segs) else {}).get("art"))]
    if not (folder / "explainer.json").exists(): written = []   # Hindi-only script: the reviewer reads the English file
    rv = json.loads((art / "review.json").read_text()) if (art / "review.json").exists() else {}
    unreviewed = [i for i in written if f"{i:02d}" not in rv]
    if [i for i in need if f"{i:02d}" not in scenes] or (unreviewed and "--no-review" not in sys.argv):
        # the local model reviews the written scenes and writes any missing ones (director.py)
        print("  reviewing / writing scenes with the local model", flush=True)
        ok = studio('[ -d "$STUDIO/hf-local" ] && export HF_HOME="$STUDIO/hf-local"; [ ! -f "$HF_HOME/token" ] && [ -f "$HOME/.cache/huggingface/token" ] && export HF_TOKEN_PATH="$HOME/.cache/huggingface/token"; AGX_RELAX_CDM_CTXSTORE_TIMEOUT=1 "$VENV_PY" "$0" "$1"',
                    HERE / "director.py", folder, check=False)
        if ok is None: print("    (no local scenes: install mlx-lm once with  uv pip install --python ~/AspiranStudio/.venv/bin/python mlx-lm )", flush=True)
        scenes = json.loads((art / "scenes.json").read_text()) if (art / "scenes.json").exists() else {}
    for i, s in enumerate(segs, 1):
        if not paintable(s): continue
        dest = art / f"{i:02d}.png"
        if dest.exists(): continue
        if not sizes: continue
        en = en_segs[i - 1] if i - 1 < len(en_segs) else {}
        scene = s.get("art") or s.get("needsPicture") or en.get("art") or en.get("needsPicture") or scenes.get(f"{i:02d}") or f"{title}. {en.get('say') or (en.get('anim') or {}).get('title', '')}"
        print(f"  painting {i:02d}: {scene[:70]}", flush=True)
        while sizes:
            eng, w, h = sizes[0]
            # AGX_RELAX_CDM_CTXSTORE_TIMEOUT: Apple's GPU watchdog kills long MLX jobs while the screen is on (ml-explore/mlx#3267)
            # A model read from the external drive times out the GPU (ml-explore/mlx#3803): use the copy on the Mac's own disk when there is one
            ok = studio('[ -d "$STUDIO/hf-local" ] && export HF_HOME="$STUDIO/hf-local"; [ ! -f "$HF_HOME/token" ] && [ -f "$HOME/.cache/huggingface/token" ] && export HF_TOKEN_PATH="$HOME/.cache/huggingface/token"; AGX_RELAX_CDM_CTXSTORE_TIMEOUT=1 ' + PAINTER[eng] +
                        '--seed "$2" --width "$3" --height "$4" --prompt "$0" --output "$1"', ART_STYLE + scene, dest, 1000 + i, w, h, check=False)
            if ok is not None and dest.exists(): break
            sizes.pop(0)
            print(f"    painting with {eng} at {w}x{h} failed" + (f", trying {sizes[0][0]} at {sizes[0][1]}x{sizes[0][2]}" if sizes else "; building the rest without paintings"), flush=True)
        if not dest.exists(): continue
        (art / "prompts.json").write_text(json.dumps({**(json.loads((art / "prompts.json").read_text()) if (art / "prompts.json").exists() else {}),
                                                     f"{i:02d}": ART_STYLE + scene}, ensure_ascii=False, indent=1))


def item_times(g, L):
    """When each diagram item enters (seconds into the segment), for the sound effects: [(t, kind)]."""
    if not isinstance(g, dict): return []
    items = g.get("items", []); n = max(1, len(items)); span = max(1.0, L * 0.72 - 0.6)
    at = lambda k: items[k].get("at", 0.5 + k * span / n) if isinstance(items[k], dict) else 0.5 + k * span / n
    kind = g.get("type"); out = [(0.35, "swish")] if g.get("title") else []
    if kind in ("cards", "flow", "bars"): out += [(at(k), "pop") for k in range(len(items))]
    elif kind == "timeline": out += [(at(k), "tick") for k in range(len(items))]
    elif kind == "compare":
        m = max(len(g["left"].get("items", [])), len(g["right"].get("items", [])), 1)
        out += [(0.3, "pop"), (0.7, "pop")]
        out += [(1.0 + (k * 2 + c) * (span - 0.6) / (2 * m), "tick") for c, side in enumerate((g["left"], g["right"])) for k in range(len(side.get("items", [])))]
    elif kind == "ring": out += [(0.4, "swell"), (0.4 + span * 0.6, "chime")]
    return [(x, k) for x, k in out if x < L - 0.2]


def anim_frame(kind, t, L):
    if isinstance(kind, dict): return generic_frame(kind, t, L)
    im = Image.new("RGB", (W, H)); d = ImageDraw.Draw(im); p = min(1.0, t / max(1.0, L - 0.8))
    f, fb = font(46, "Demi Bold"), font(58, "Heavy")
    if kind in ("heat", "winds"):
        _sky(d)
        d.ellipse([W / 2 - 70, 170, W / 2 + 70, 310], fill=(255, 214, 120))   # sun
        land_top, sea_top = 760, 1120
        d.rectangle([0, land_top, W, sea_top], fill=LAND)                    # land band above, sea below (a diagram, not a map)
        for k in range(0, H - sea_top, 46):
            d.rectangle([0, sea_top + k, W, sea_top + k + 46], fill=tuple(max(0, c - k // 14) for c in SEA))
        d.text((60, land_top + 40), "LAND", font=fb, fill=(255, 245, 230), anchor="lm")
        d.text((60, sea_top + 50), "SEA", font=fb, fill=(220, 240, 255), anchor="lm")
        if kind == "heat":
            _thermo(d, 700, 660, 0.25 + 0.7 * p, HOT, "land", f)
            _thermo(d, 930, 660, 0.25 + 0.22 * p, RAIN, "sea", f)
            if p > 0.45:   # rising air over the land, and low pressure
                k = min(1, (p - 0.45) / 0.3)
                for x in (200, 380):
                    y0 = land_top - 30 - ((t * 120 + x) % 160)
                    _arrow(d, (x, y0 + 120), (x, y0 - 60 * k), (255, 200, 150), 9)
                d.text((290, 420), "LOW PRESSURE", font=fb, anchor="mm", fill=(255, 220, 160))
        else:
            d.text((W / 2, 440), "LOW PRESSURE", font=fb, anchor="mm", fill=(255, 220, 160))
            for col_x in (180, 420, 660, 900):     # moist air streaming from the sea onto the land
                for k in range(3):
                    y = sea_top + 520 - ((t * 260 + k * 230 + col_x) % 700)
                    _arrow(d, (col_x - 60, y + 120), (col_x + 20, y - 40), AIR, 11)
            d.text((W / 2, 1640), "wet sea air flows in", font=f, anchor="mm", fill=(230, 245, 255))
    elif kind == "ghats":
        _sky(d, (30, 40, 64), (70, 90, 120))
        base = 1400
        d.rectangle([0, base, 300, H], fill=SEA)                                   # sea on the left
        ridge = [(300, base), (520, 760), (640, 720), (760, 900), (W, 1080), (W, H), (300, H)]
        d.polygon(ridge, fill=(70, 110, 70))
        d.polygon([(760, 900), (W, 1080), (W, H), (700, H)], fill=(150, 125, 80))     # dry far side
        for k in range(4):                                                         # wind climbing the slope
            q = ((t * 0.5 + k / 4) % 1.0)
            x, y = 40 + q * 460, base - 60 - q * 560
            _arrow(d, (x - 70, y + 80), (x, y), AIR, 10)
        if p > 0.25:
            c = min(1, (p - 0.25) / 0.25)
            for cx, cy, r in ((360, 640, 90), (460, 600, 110), (560, 630, 90)):
                d.ellipse([cx - r * c, cy - r * 0.6 * c, cx + r * c, cy + r * 0.6 * c], fill=(225, 230, 240))
            for k in range(40):                                                     # rain on the sea-facing side
                rx = 330 + (k * 53) % 260; ry = 700 + ((t * 700 + k * 97) % 600)
                if ry < base - (rx - 300) * 1.4 + 40: d.line([(rx, ry), (rx - 6, ry + 30)], fill=RAIN, width=4)
        d.text((330, 470), "rain on this side", font=f, anchor="mm", fill=(220, 240, 255))
        if p > 0.6: d.text((870, 820), "dry side:", font=f, anchor="mm", fill=(255, 225, 170)); d.text((870, 876), "rain shadow", font=fb, anchor="mm", fill=(255, 225, 170))
        d.text((150, base + 90), "SEA", font=fb, anchor="mm", fill=(220, 240, 255))
        d.text((560, 1520), "HILLS", font=fb, anchor="mm", fill=(230, 245, 230))
    elif kind == "share":
        _sky(d, (16, 20, 36), (30, 40, 64))
        cx, cy, r = W / 2, 820, 330
        d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=(80, 96, 130), width=70)
        sweep = 270 * min(1, p * 1.6)
        if sweep > 1: d.arc([cx - r, cy - r, cx + r, cy + r], -90, -90 + sweep, fill=RAIN, width=70)
        d.text((cx, cy - 30), "about", font=f, anchor="mm", fill=(220, 230, 245))
        d.text((cx, cy + 50), "3/4", font=font(150, "Heavy"), anchor="mm", fill=(255, 255, 255))
        d.text((cx, 1270), "of the year's rain falls", font=f, anchor="mm", fill=(230, 240, 255))
        d.text((cx, 1340), "June to September", font=fb, anchor="mm", fill=RAIN)
    return im


# ---------------------------------------------------------------- base pictures per segment

def cover(im, w, h, focus=(0.5, 0.5)):
    s = max(w / im.width, h / im.height); im = im.resize((math.ceil(im.width * s), math.ceil(im.height * s)), Image.LANCZOS)
    x = int(min(max(0, im.width * focus[0] - w / 2), im.width - w)); y = int(min(max(0, im.height * focus[1] - h / 2), im.height - h))
    return im.crop((x, y, x + w, y + h))


def blur_fit(im, w, h):
    bg = cover(im, w, h).filter(ImageFilter.GaussianBlur(40)).point(lambda v: int(v * 0.5))
    fg = im.resize((w, int(im.height * w / im.width)), Image.LANCZOS)
    bg.paste(fg, (0, (h - fg.height) // 2)); return bg


def seg_clip(folder, s, L, dest, tmp, fades):
    fx = []
    if fades[0]: fx.append(f"fade=in:d={fades[0]}")
    if fades[1]: fx.append(f"fade=out:st={L - fades[1]:.3f}:d={fades[1]}")
    tail = ("," + ",".join(fx)) if fx else ""
    enc = ["-r", str(FPS), "-an", "-c:v", "libx264", "-preset", "medium", "-crf", "18", "-pix_fmt", "yuv420p", str(dest)]
    if "anim" in s:
        p = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS),
                              "-i", "-", "-vf", "null" + tail, *enc], stdin=subprocess.PIPE)
        for n in range(int(round(L * FPS))): p.stdin.write(anim_frame(s["anim"], n / FPS, L).tobytes())
        p.stdin.close(); p.wait(); return
    src = folder / s["src"]
    if src.suffix in VIDEO:
        if s.get("fit") == "blur":
            vf = (f"split[a][b];[a]scale={W}:{H}:force_original_aspect_ratio=increase,crop={W}:{H},gblur=sigma=40,eq=brightness=-0.18[bg];"
                  f"[b]scale={W}:-2[fg];[bg][fg]overlay=0:(H-h)/2" + tail)
        else:
            c = ""
            if "crop" in s:
                cx, cy, ch = s["crop"]
                c = f"crop=w='ih*{ch}*9/16':h='ih*{ch}':x='max(0,min(iw-ow,iw*{cx}-ow/2))':y='max(0,min(ih-oh,ih*{cy}-oh/2))',"
            vf = f"{c}scale={W}:{H}:force_original_aspect_ratio=increase,crop={W}:{H}" + tail
        run(["ffmpeg", "-y", "-loglevel", "error", "-ss", str(s.get("t", 0)), "-stream_loop", "-1", "-i", str(src), "-t", f"{L:.3f}",
             "-filter_complex", vf, *enc]); return
    im = Image.open(src).convert("RGB"); kb = s.get("kb", "in"); n = int(round(L * FPS))
    if kb == "pan":
        wide = im.width / im.height > W / H
        sc = (H * 1.04) / im.height if wide else (W * 1.04) / im.width
        big = im.resize((int(im.width * sc) // 2 * 2, int(im.height * sc) // 2 * 2), Image.LANCZOS)
        f = tmp / f"{dest.stem}.png"; big.save(f)
        mv = f"x='(iw-ow)*t/{L:.3f}':y='(ih-oh)/2'" if wide else f"x='(iw-ow)/2':y='(ih-oh)*t/{L:.3f}'"
        run(["ffmpeg", "-y", "-loglevel", "error", "-loop", "1", "-framerate", str(FPS), "-i", str(f), "-t", f"{L:.3f}",
             "-vf", f"crop={W}:{H}:{mv}" + tail, *enc]); return
    big = blur_fit(im, 2160, 3840) if s.get("fit") == "blur" else cover(im, 2160, 3840, tuple(s.get("focus", (0.5, 0.5))))
    f = tmp / f"{dest.stem}.png"; big.save(f)
    amp = 0.18 if PUNCH else 0.10
    z = f"1+{amp}*on/{n}" if kb == "in" else f"{1 + amp}-{amp}*on/{n}"
    if PUNCH and kb == "in": z = f"1+{amp}*(1-pow(1-on/{n},2))"          # eases out: a quick push that settles
    drift = f"+iw*0.025*sin(on/{n}*3.14159)" if PUNCH else ""
    run(["ffmpeg", "-y", "-loglevel", "error", "-loop", "1", "-framerate", str(FPS), "-i", str(f), "-t", f"{L:.3f}",
         "-vf", f"zoompan=z='{z}':x='iw/2-(iw/zoom/2){drift}':y='ih/2-(ih/zoom/2)':d=1:s={W}x{H}:fps={FPS}" + tail, *enc])


# ---------------------------------------------------------------- sound

SR = 44100


def _lp(x, k):   # crude low-pass: moving average over k samples
    return np.convolve(x, np.ones(k) / k, mode="same")


def _noise(d, seed):
    return np.random.default_rng(seed).standard_normal(int(d * SR))


def sfx(kind, seed=0):
    """Every effect is made here from sine waves and noise (nothing to license). Returns mono float32 at 44.1 kHz."""
    if kind == "pop":       # a short bubbly pop for a card or bar
        t = np.arange(int(0.13 * SR)) / SR; f = 420 + 980 * np.exp(-t * 42)
        y = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 30) * 0.42
    elif kind == "tick":    # a woody tick for timeline steps
        t = np.arange(int(0.09 * SR)) / SR
        y = (np.sin(2 * np.pi * 1850 * t) * 0.5 + _lp(_noise(0.09, seed), 6) * 0.6) * np.exp(-t * 70) * 0.45
    elif kind == "chime":   # a bright two-note chime when a number lands
        t = np.arange(int(0.9 * SR)) / SR; env = np.minimum(1, t / 0.004) * np.exp(-t * 5.5)
        y = (np.sin(2 * np.pi * 1318.5 * t) + 0.55 * np.sin(2 * np.pi * 1975.5 * t) + 0.2 * np.sin(2 * np.pi * 2637 * t)) * env * 0.16
        y[int(0.07 * SR):] += (np.sin(2 * np.pi * 1975.5 * t) * env * 0.12)[:len(y) - int(0.07 * SR)]
    elif kind == "swish":   # a light airy swish as a title comes in
        d = 0.35; t = np.arange(int(d * SR)) / SR; nz = _noise(d, seed + 7)
        y = (_lp(nz, 3) - _lp(nz, 30)) * np.sin(np.pi * t / d) ** 2 * 0.22
    elif kind == "whoosh":  # a cut: band-limited noise that swells and dies, peaking at 0.42 s
        d = 0.7; t = np.arange(int(d * SR)) / SR; nz = _noise(d, seed + 3)
        env = np.where(t < 0.42, (t / 0.42) ** 3, np.exp(-(t - 0.42) * 14))
        y = (_lp(nz, 4) - _lp(nz, 60)) * env * 0.5
    elif kind == "swell":   # a soft rising tone under a ring filling
        d = 1.2; t = np.arange(int(d * SR)) / SR; f = 220 + 220 * t / d
        y = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.sin(np.pi * t / d) * 0.12
    elif kind == "riser":   # 1.4 s of rising noise and tone into the end card
        d = 1.4; t = np.arange(int(d * SR)) / SR; nz = _noise(d, seed + 11); f = 180 + 700 * (t / d) ** 2
        y = ((_lp(nz, 5) - _lp(nz, 40)) * 0.35 + np.sin(2 * np.pi * np.cumsum(f) / SR) * 0.12) * (t / d) ** 2.5
    elif kind == "hit":     # the end-card landing: a low boom with a short noise crack
        d = 1.6; t = np.arange(int(d * SR)) / SR
        y = np.sin(2 * np.pi * (48 + 40 * np.exp(-t * 18)) * t) * np.exp(-t * 3.2) * 0.7 + _lp(_noise(d, seed + 5), 8) * np.exp(-t * 28) * 0.35
    else: raise ValueError(kind)
    return y.astype(np.float32)


def sfx_track(events, T, dest, calmer=False):
    """events: [(seconds, kind)]. Writes one stereo wav the length of the video."""
    import wave
    out = np.zeros(int(T * SR) + SR, np.float32)
    for k, (at, kind) in enumerate(sorted(events)):
        y = sfx(kind, k) * (0.6 if calmer else 1.0); i = max(0, int(at * SR))
        if i >= len(out): continue
        out[i:i + len(y)] += y[:len(out) - i]
    out = np.clip(out[:int(T * SR)], -1, 1)
    pcm = (np.repeat(out[:, None], 2, axis=1) * 32767).astype("<i2")
    with wave.open(str(dest), "wb") as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes())

def sound(spec, adir, plan, T, cuts, dest, tmp, sfx_wav=None):
    ins, fl, vparts = [], [], []
    for k, (i, start) in enumerate(plan):
        ins += ["-i", str(adir / f"{i:02d}.mp3")]
        fl.append(f"[{k}:a]aresample=44100,aformat=channel_layouts=mono,adelay={int(start * 1000)}:all=1[v{k}]"); vparts.append(f"[v{k}]")
    fl.append("".join(vparts) + f"amix=inputs={len(vparts)}:normalize=0,apad=whole_dur={T:.3f},atrim=0:{T:.3f},loudnorm=I=-15:TP=-1.5:LRA=11[voice]")
    extra = []
    n = len(plan)
    if spec.get("bed") == "pulse":
        for fr, vol in ((55, 0.32), (110, 0.07)):
            ins += ["-f", "lavfi", "-i", f"sine=f={fr}:d={T:.3f}"]
            fl.append(f"[{n}:a]volume={vol},tremolo=f=2:d=0.95[p{n}]"); extra.append(f"[p{n}]"); n += 1
    if spec.get("bed") == "drone":
        for fr in (110, 165, 220):
            ins += ["-f", "lavfi", "-i", f"sine=f={fr}:d={T:.3f}"]
            fl.append(f"[{n}:a]volume=0.035,tremolo=f=0.2:d=0.35[p{n}]"); extra.append(f"[p{n}]"); n += 1
    if spec.get("whoosh") and not sfx_wav:   # with punch, the cut whooshes are in the effects track
        for c in cuts:
            ins += ["-f", "lavfi", "-i", "anoisesrc=c=pink:d=0.7:a=0.6"]
            fl.append(f"[{n}:a]highpass=f=500,lowpass=f=5000,afade=t=in:d=0.42:curve=exp,afade=t=out:st=0.42:d=0.28,"
                      f"volume=0.35,adelay={max(0, int((c - 0.42) * 1000))}:all=1[p{n}]"); extra.append(f"[p{n}]"); n += 1
    mixin = ["[voice]"]
    if extra:
        fl.append("".join(extra) + f"amix=inputs={len(extra)}:normalize=0,apad=whole_dur={T:.3f},atrim=0:{T:.3f},"
                  f"afade=t=in:d=1.0,afade=t=out:st={T - 2.5:.3f}:d=2.5[fx]"); mixin.append("[fx]")
    if sfx_wav:
        ins += ["-i", str(sfx_wav)]; fl.append(f"[{n}:a]aformat=channel_layouts=mono,volume=1.0[sfx]"); mixin.append("[sfx]"); n += 1
    if len(mixin) > 1: fl.append("".join(mixin) + f"amix=inputs={len(mixin)}:normalize=0,alimiter=limit=0.89[out]")
    else: fl.append("[voice]alimiter=limit=0.89[out]")
    run(["ffmpeg", "-y", "-loglevel", "error", *ins, "-filter_complex", ";".join(fl), "-map", "[out]", "-ar", "44100", "-ac", "2", str(dest)])


# ---------------------------------------------------------------- build

FORMATS = {   # the three formats the owner kept (25 Nov 2026); a spec may still override any of these
    "calm":  {"captions": "lower", "transition": "fade", "bed": None, "whoosh": False},
    "fast":  {"captions": "pop", "transition": "cut", "bed": "pulse", "whoosh": True},
    "photo": {"captions": "box", "transition": "fade", "bed": "drone", "whoosh": False},
}


GLYPHS = {"₹": "Rs ", "→": "›", "₂": "2", "₃": "3", "⁻": "-"}     # Avenir Next has no glyph for these
GLYPHS_HI = {"→": "›", "⁻": "-"}                                  # Mukta has ₹ and subscript digits, not these


def _glyphsafe(o):
    """Swap characters the font can't draw in on-screen text (diagrams, numbers, endcard); narration is untouched."""
    if isinstance(o, str):
        for a, b in (GLYPHS_HI if LANG == "hi" else GLYPHS).items(): o = o.replace(a, b)
        return re.sub(r"Rs (?=[,.;:)\]])", "Rs", o.replace("Rs  ", "Rs "))
    if isinstance(o, list): return [_glyphsafe(v) for v in o]
    if isinstance(o, dict): return {k: (v if k in ("say", "src", "word") else _glyphsafe(v)) for k, v in o.items()}
    return o


def build_one(folder, no_voice=False, lang="en", eleven=False):
    global LANG
    LANG = lang
    if lang == "hi": need_shaping()
    spec = json.loads((folder / SPEC[lang]).read_text())
    spec = {**FORMATS.get(spec.get("format"), {}), **spec}
    spec["segments"], spec["endcard"] = _glyphsafe(spec["segments"]), _glyphsafe(spec.get("endcard", {}))
    global PUNCH
    PUNCH = (spec.get("punch", True) and str(spec.get("tone", "NEUTRAL")).upper() not in ("SERIOUS", "TRAGIC")
             and "--calm" not in sys.argv)
    events = []
    en_spec = json.loads((folder / "explainer.json").read_text()) if (folder / "explainer.json").exists() else spec
    if "--no-paint" not in sys.argv: paint_art(folder, spec["segments"], en_spec["segments"], en_spec.get("title", ""))
    for i, s in enumerate(spec["segments"], 1):
        if isinstance(s.get("anim"), dict) and (folder / "art" / f"{i:02d}.png").exists(): s["anim"]["_bg"] = str(folder / "art" / f"{i:02d}.png")
        if s.get("needsPicture") and "src" not in s and "anim" not in s:   # the painting is the picture; a plain one if painting failed
            pic = folder / "art" / f"{i:02d}.png"
            if not pic.exists():
                pic = folder / "art" / f"{i:02d}-plain.png"; pic.parent.mkdir(exist_ok=True)
                im = Image.new("RGB", (W, H)); _sky(ImageDraw.Draw(im), (16, 20, 36), (30, 40, 66)); im.save(pic)
            s["src"] = str(pic.relative_to(folder)); s.setdefault("kb", "in"); s.setdefault("fit", "cover")
    adir = folder / "audio" / ("hi" if lang == "hi" else "")
    check = {} if no_voice else record(spec, adir, lang, eleven)
    if no_voice: check = json.loads((adir / "check.json").read_text())
    tmp = Path(tempfile.mkdtemp()); out = folder / "out" / ("hi" if lang == "hi" else ""); out.mkdir(parents=True, exist_ok=True)
    segs, t, plan, layers, cuts = spec["segments"], 0.0, [], [], []
    fade = spec.get("transition") == "fade"
    clips, cues = [], []
    # 1. lengths, voice placement, captions and numbers
    lens = []
    for i, s in enumerate(segs, 1):
        if s.get("end"): lens.append(END_LEN); continue
        take = adir / f"{i:02d}.mp3"
        lens.append(LEAD + seconds(take) + PAD)
    for i, (s, L) in enumerate(zip(segs, lens), 1):
        if i > 1: cuts.append(t)
        if PUNCH:
            if i > 1: events.append((max(0, t - 0.42), "whoosh"))
            events += [(t + x, k) for x, k in item_times(s.get("anim"), L)]
            if s.get("end"): events += [(max(0, t - 1.4), "riser"), (t, "hit")]
            if i > 1 and not fade:     # a quick flash on a hard cut
                fl_img = Image.new("RGBA", (W, H), (255, 248, 235, 110))
                layers.append(Layer(fl_img, 0, 0, t, t + 0.16, 0, 0.14))
        if "say" in s:
            take = adir / f"{i:02d}.mp3"; plan.append((i, t + LEAD))
            words = s["say"].split(); wt = word_times(s["say"], take, check.get(str(i), {}).get("align"))
            style = spec.get("captions", "lower")
            groups = chunks(words, 3 if style == "pop" else 7)
            for gi, g in enumerate(chunks(words, 7)):     # subtitles for the app cut: always calm, 7 words at most
                nxt = chunks(words, 7)[gi + 1][0] if gi + 1 < len(chunks(words, 7)) else None
                a = t + LEAD + wt[g[0]][0]; b = t + LEAD + (wt[nxt][0] if nxt is not None else wt[g[-1]][1] + 0.3)
                cues.append((a, b, " ".join(words[k] for k in g)))
            for gi, g in enumerate(groups):
                a = t + LEAD + wt[g[0]][0]; b = t + LEAD + wt[g[-1]][1] + (0.12 if style == "pop" else 0.25)
                if gi + 1 < len(groups): b = min(b, t + LEAD + wt[groups[gi + 1][0]][0])   # never two captions at once
                img, x, y = caption_img(" ".join(words[k] for k in g), style)
                if style == "pop" and isinstance(s.get("anim"), dict) and s.get("numbers"): y += 120   # clear of the number below a diagram
                if style == "pop":    # a quick pop: slightly larger for the first frames
                    big = img.resize((int(img.width * 1.12), int(img.height * 1.12)), Image.LANCZOS)
                    layers.append(Layer(big, x - (big.width - img.width) // 2, y - (big.height - img.height) // 2, a, a + 0.08, 0.04, 0, cap=True))
                    layers.append(Layer(img, x, y, a + 0.08, b, 0, 0.06, cap=True))
                else:
                    layers.append(Layer(img, x, y, a, b, 0.12, 0.12, cap=True))
            nums = s.get("numbers", [])
            compact = isinstance(s.get("anim"), dict) and bool(nums)
            if compact: s["anim"]["_bottom"] = 900        # leave room under the diagram for the number
            starts = []
            for k, nm in enumerate(nums):
                st = t + 0.3
                if nm.get("word"):
                    cue = nm["word"].lower().split()     # may be several words: "दो दशमलव चार"
                    hit = [j for j in range(len(words) - len(cue) + 1)
                           if all(words[j + m].strip(",.?!।").lower().startswith(c) for m, c in enumerate(cue))]
                    if hit: st = t + LEAD + wt[hit[0]][0]
                starts.append(st)
            for k, nm in enumerate(nums):
                st, en = starts[k], (starts[k + 1] - 0.05 if k + 1 < len(nums) else t + L - 0.15)
                accent = (255, 205, 90)
                digits = re.fullmatch(r"\d+", nm["text"])
                if nm.get("count") and digits:
                    target, steps = int(nm["text"]), 14
                    for q in range(steps):
                        v = round(target * (1 - (1 - (q + 1) / steps) ** 3))
                        img, x, y = number_img(str(v), nm.get("sub"), accent, compact)
                        layers.append(Layer(img, x, y, st + q * 0.05, st + (q + 1) * 0.05, 0.05 if q == 0 else 0, 0))
                    img, x, y = number_img(nm["text"], nm.get("sub"), accent, compact)
                    layers.append(Layer(img, x, y, st + steps * 0.05, en, 0, 0.2))
                else:
                    img, x, y = number_img(nm["text"], nm.get("sub"), accent, compact)
                    if PUNCH:   # lands big, then settles
                        for sc, a0, a1 in ((1.28, 0, 0.05), (1.12, 0.05, 0.1)):
                            bi = img.resize((int(img.width * sc), int(img.height * sc)), Image.LANCZOS)
                            layers.append(Layer(bi, x - (bi.width - img.width) // 2, y - (bi.height - img.height) // 2, st + a0, st + a1, 0.04 if a0 == 0 else 0, 0))
                        layers.append(Layer(img, x, y, st + 0.1, en, 0, 0.2))
                    else:
                        layers.append(Layer(img, x, y, st, en, 0.25, 0.2))
                if PUNCH: events.append((st + (0.7 if nm.get("count") and digits else 0), "chime"))
        t += L
    T = t
    # 2. pictures
    for i, (s, L) in enumerate(zip(segs, lens), 1):
        dest = tmp / f"s{i:02d}.mp4"
        fades = (0.3 if fade or i == 1 else 0, 0.3 if fade or s.get("end") else 0)
        if s.get("end"):
            src = segs[spec["endcard"]["from"] - 1]
            grab = tmp / "endbase.png"
            if "src" in src and Path(src["src"]).suffix in VIDEO:
                run(["ffmpeg", "-y", "-loglevel", "error", "-ss", str(src.get("t", 0) + 1), "-i", str(folder / src["src"]), "-frames:v", "1", str(grab)])
                Image.open(grab).convert("RGB").save(grab)
                cover(Image.open(grab), W, H).save(grab)
            elif "src" in src: cover(Image.open(folder / src["src"]).convert("RGB"), W, H, tuple(src.get("focus", (0.5, 0.5)))).save(grab)
            else: anim_frame(src["anim"], 99, 100).save(grab)
            card = tmp / "endcard.png"; endcard.card(grab, spec["endcard"]["line"], lang, card, tmp)
            seg_clip(folder, {"src": str(card), "kb": "in"}, L, dest, tmp, fades)
        else:
            seg_clip(folder, s, L, dest, tmp, fades)
        clips.append(dest); print(f"  picture {i:02d}: {L:.1f}s", flush=True)
    lst = tmp / "list.txt"; lst.write_text("".join(f"file '{c}'\n" for c in clips))
    base = tmp / "base.mp4"; run(["ffmpeg", "-y", "-loglevel", "error", "-f", "concat", "-safe", "0", "-i", str(lst), "-c", "copy", str(base)])
    # 3. sound
    wav = tmp / "mix.wav"; fxw = None
    if PUNCH and events:
        fxw = tmp / "sfx.wav"; sfx_track(events, T, fxw, calmer=spec.get("format") == "calm")
    sound(spec, adir, plan, T, cuts, wav, tmp, fxw)
    # 4. two cuts: social (1080x1920, captions burned in) and app (720x1280, numbers only; the app shows the VTT)
    final, app = out / f"{spec['id']}.social.mp4", out / f"{spec['id']}.mp4"
    dec = subprocess.Popen(["ffmpeg", "-loglevel", "error", "-i", str(base), "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE)
    def encoder(dest, crf, scale=None):
        return subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
                                 "-i", str(wav), "-map", "0:v", "-map", "1:a"] + (["-vf", f"scale={scale}:flags=lanczos"] if scale else []) +
                                ["-c:v", "libx264", "-preset", "medium", "-crf", str(crf), "-pix_fmt", "yuv420p",
                                 "-c:a", "aac", "-b:a", "128k" if scale else "160k", "-shortest", "-movflags", "+faststart", str(dest)], stdin=subprocess.PIPE)
    enc, enc_app = encoder(final, 19), encoder(app, 25, "720:1280")
    n = 0
    while True:
        b = dec.stdout.read(W * H * 3)
        if len(b) < W * H * 3: break
        tt = n / FPS; act = [l for l in layers if l.t0 <= tt < l.t1]
        if PUNCH:     # story progress bar across the top, one dash per segment, like the CA videos
            fr0 = np.frombuffer(b, np.uint8).reshape(H, W, 3).copy(); x, gap = 60, 10; dw = (W - 120 - gap * (len(lens) - 1)) / len(lens); acc = 0.0
            for L_ in lens:
                f = min(1.0, max(0.0, (tt - acc) / L_)); x0 = int(x); x1 = int(x + dw)
                fr0[52:60, x0:x1] = (fr0[52:60, x0:x1] * 0.55 + 255 * 0.45).astype(np.uint8)
                if f > 0: fr0[52:60, x0:x0 + int((x1 - x0) * f)] = GOLD
                x += dw + gap; acc += L_
            b = fr0.tobytes()
        if act:
            fr = np.frombuffer(b, np.uint8).reshape(H, W, 3).astype(np.float32)
            for l in act:
                if not l.cap: l.draw(fr, tt)
            enc_app.stdin.write(np.clip(fr, 0, 255).astype(np.uint8).tobytes())
            for l in act:
                if l.cap: l.draw(fr, tt)
            b = np.clip(fr, 0, 255).astype(np.uint8).tobytes()
        else:
            enc_app.stdin.write(b)
        enc.stdin.write(b); n += 1
    for e in (enc, enc_app): e.stdin.close(); e.wait()
    dec.wait()
    stamp = lambda x: f"{int(x // 3600):02d}:{int(x % 3600 // 60):02d}:{x % 60:06.3f}"
    (out / f"{spec['id']}.vtt").write_text("WEBVTT\n\n" + "".join(f"{k}\n{stamp(a)} --> {stamp(b)}\n{txt}\n\n" for k, (a, b, txt) in enumerate(cues, 1)))
    (out / "length.json").write_text(json.dumps({"durationSec": round(T, 1)}))
    # 5. poster and contact sheet
    run(["ffmpeg", "-y", "-loglevel", "error", "-ss", f"{lens[0] * 0.6:.2f}", "-i", str(app), "-frames:v", "1", "-q:v", "3", str(out / f"{spec['id']}.jpg")])
    run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(final), "-vf", f"fps=12/{T:.2f},scale=270:-2,tile=6x2", "-frames:v", "1", str(out / "contact.jpg")])
    shutil.rmtree(tmp, ignore_errors=True)
    print(f"{folder.name}: {T:.1f}s -> {final}")
    return final


PAPER = {"gs1": "mains-gs1", "gs2": "mains-gs2", "gs3": "mains-gs3", "gs4": "mains-gs4", "prelims": "prelims-gs1", "essay": "mains-essay"}


SPEC = {"en": "explainer.json", "hi": "explainer.hi.json"}


def pack(dest, folders, today=None, lang="en"):
    """Copy built explainers into a shorts pack (content/motion/shorts/2001-NN) and write its manifest.json.
    Each explainer.json carries n, id, title, syllabusNodes, gsPaper, format, tone, sources, quiz and reviewNote."""
    import datetime
    dest.mkdir(parents=True, exist_ok=True)
    today = today or datetime.date.today().isoformat()
    eps, voices = [], set()
    for f in folders:
        spec = json.loads((f / SPEC[lang]).read_text()); out = f / "out" / ("hi" if lang == "hi" else ""); stem = f"{spec['n']:03d}-{spec['id']}"
        for k in ("n", "id", "title", "syllabusNodes", "gsPaper", "format", "tone", "sources", "quiz", "reviewNote"):
            if not spec.get(k): raise SystemExit(f"{f.name}: {SPEC[lang]} needs {k}")
        if spec.get("status") == "draft" and "--owner-ok" not in sys.argv:
            raise SystemExit(f"{f.name}: {SPEC[lang]} is still a draft. Read it, then set \"status\": \"approved\" (or pass --owner-ok).")
        if len(spec["quiz"]) != 3: raise SystemExit(f"{f.name}: quiz needs 3 questions")
        for ext in (".mp4", ".social.mp4", ".vtt", ".jpg"):
            shutil.copy(out / f"{spec['id']}{ext}", dest / f"{stem}{ext}")
        vf = f / "audio" / ("hi" if lang == "hi" else "") / "voice.json"
        v = json.loads(vf.read_text()) if vf.exists() else {}
        voices.add({"eleven": "elevenlabs", "studio": "aspiran-studio"}.get(v.get("provider"), "fish-audio"))
        quiz = [{"id": f"{spec['id']}-q{k}", **{x: q[x] for x in ("q", "options", "answerIndex", "why")}} for k, q in enumerate(spec["quiz"], 1)]
        eps.append({"n": spec["n"], "id": spec["id"], "title": spec["title"],
                    "durationSec": json.loads((out / "length.json").read_text())["durationSec"],
                    "mp4": f"{stem}.mp4", "vtt": f"{stem}.vtt", "poster": f"{stem}.jpg", "mp4Social": f"{stem}.social.mp4",
                    "syllabusNodes": spec["syllabusNodes"], "gsPaper": [PAPER.get(x, x) for x in spec["gsPaper"]], "format": "explainer-" + spec["format"],
                    "tone": spec["tone"], "sources": spec["sources"], "quiz": quiz, "free": True,
                    "review": {"status": "approved", "checkedBy": "Aspiran (owner publish)", "checkedOn": today, "note": spec["reviewNote"]}})
    eps.sort(key=lambda e: e["n"])
    first, last = eps[0]["n"], eps[-1]["n"]
    m = {"schema": "upsc-pods/ca-week@1", "week": dest.name, "lang": lang,
         "generatedAt": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
         "series": "illustrated-shorts", "title": f"Explainers, {first} to {last}" if first != last else f"Explainer {first}",
         "titleHi": f"समझिए, {first} से {last}" if first != last else f"समझिए, {first}",
         "voice": {"provider": "+".join(sorted(voices))}, "episodes": eps}
    (dest / "manifest.json").write_text(json.dumps(m, ensure_ascii=False, indent=1) + "\n")
    print(f"{dest.name}: {len(eps)} explainers, {first}-{last}")


if __name__ == "__main__":
    argv = sys.argv[1:]; lang = "en"
    if "--lang" in argv:
        k = argv.index("--lang"); lang = argv[k + 1]; argv = argv[:k] + argv[k + 2:]
        if lang not in SPEC: sys.exit("--lang is en or hi")
    if argv[:1] == ["pack"]:     # python3 explainer.py pack <pack folder> <explainer folders...> [--lang hi]
        paths = [a for a in argv[1:] if not a.startswith("--")]
        pack(Path(paths[0]).resolve(), [Path(a).resolve() for a in paths[1:]], lang=lang); sys.exit()
    for a in [a for a in argv if not a.startswith("--")]:
        if "--eleven" in argv: sys.exit("--eleven is gone: ElevenLabs is retired (owner, 11 Dec 2026). Maya 2 voices every video.")
        build_one(Path(a).resolve(), "--no-voice" in argv, lang)
