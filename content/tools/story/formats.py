#!/usr/bin/env python3
"""formats: more short-video formats made from an explainer's existing script (nothing new to write).

    .venv-video/bin/python content/tools/story/formats.py quiz    <explainer folder> [--lang hi] [--only 1]
    .venv-video/bin/python content/tools/story/formats.py versus  <explainer folder> [--lang hi]
    .venv-video/bin/python content/tools/story/formats.py timeline <explainer folder> [--lang hi]
    .venv-video/bin/python content/tools/story/formats.py number  <explainer folder> [--lang hi]
    .venv-video/bin/python content/tools/story/formats.py all     <explainer folder> [--lang hi]
    .venv-video/bin/python content/tools/story/formats.py lesson  <name> <explainer folder> <explainer folder> ... [--lang hi]

quiz (20-30 s): one of the explainer's quiz questions. The question and its options pop in, a quiet "think" beat follows
  (no countdown: the owner's no-timers rule), then the right option lights up and one line says why.
versus (30-40 s): every "compare" diagram in the explainer becomes a split screen, A above and B below, with a VS badge.
  It reuses that segment's narration take when the explainer was already built, so it usually costs no new voice.
timeline (20-40 s): every "timeline" diagram becomes a tall painted scroll the camera travels down, date by date.
number (10-20 s): every on-screen number ("numbers") becomes a short: the figure counts up or slams in over the painting.
lesson (16:9, YouTube): joins built explainers into one long video with chapter cards; the vertical video sits on the
  left, the chapter title and the narration line large on the right. Written to content/motion/explainers/lessons/<lang>/.

Same voice, check, font, paintings (art/NN.png) and code-made sound effects as explainer.py. Writes
out[/hi]/formats/<kind>-<n>.social.mp4 (1080x1920), <kind>-<n>.mp4 (720x1280), .vtt and .jpg.
TRAGIC explainers are skipped (not shareable); SERIOUS ones get no sound effects or bounce.
"""
import json, math, re, shutil, subprocess, sys, tempfile
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, str(Path(__file__).resolve().parent))
import explainer as E  # noqa: E402

W, H, FPS = E.W, E.H, E.FPS
GOLD, BLUE, INK, PANEL, WHITE = E.GOLD, E.BLUE, E.INK, E.PANEL, (255, 255, 255)
WARM, COOL = (236, 150, 70), (80, 150, 235)
T = {"en": {"kicker": "QUICK QUIZ", "think": "Think it over…", "answer": "Answer", "letters": "ABCD", "vs": "VS",
            "or": "or", "is_it": "Is it", "ans_say": "The answer is", "foot": "aspiran.in"},
     "hi": {"kicker": "झटपट क्विज़", "think": "सोचिए…", "answer": "उत्तर", "letters": "कखगघ", "vs": "बनाम",
            "or": "या", "is_it": "", "ans_say": "सही उत्तर है", "foot": "aspiran.in"}}

# ---------------------------------------------------------------- Hindi numbers in words (the voice reads words, never digits)

HI = ("शून्य एक दो तीन चार पाँच छह सात आठ नौ दस ग्यारह बारह तेरह चौदह पंद्रह सोलह सत्रह अठारह उन्नीस बीस इक्कीस बाईस तेईस "
      "चौबीस पच्चीस छब्बीस सत्ताईस अट्ठाईस उनतीस तीस इकतीस बत्तीस तैंतीस चौंतीस पैंतीस छत्तीस सैंतीस अड़तीस उनतालीस चालीस "
      "इकतालीस बयालीस तैंतालीस चवालीस पैंतालीस छियालीस सैंतालीस अड़तालीस उनचास पचास इक्यावन बावन तिरपन चौवन पचपन छप्पन "
      "सत्तावन अट्ठावन उनसठ साठ इकसठ बासठ तिरसठ चौंसठ पैंसठ छियासठ सड़सठ अड़सठ उनहत्तर सत्तर इकहत्तर बहत्तर तिहत्तर "
      "चौहत्तर पचहत्तर छिहत्तर सतहत्तर अठहत्तर उन्यासी अस्सी इक्यासी बयासी तिरासी चौरासी पचासी छियासी सत्तासी अट्ठासी "
      "नवासी नब्बे इक्यानवे बानवे तिरानवे चौरानवे पंचानवे छियानवे सत्तानवे अट्ठानवे निन्यानवे").split()
assert len(HI) == 100


def hi_int(n):
    if n < 100: return HI[n]
    for size, word in ((10 ** 7, "करोड़"), (10 ** 5, "लाख"), (1000, "हज़ार"), (100, "सौ")):
        if n >= size:
            q, r = divmod(n, size)
            return f"{hi_int(q)} {word}" + (f" {hi_int(r)}" if r else "")


def hi_year(n):
    """1973 -> उन्नीस सौ तिहत्तर; 2024 -> दो हज़ार चौबीस."""
    if 1100 <= n <= 1999 and n % 100: return f"{HI[n // 100]} सौ {HI[n % 100]}"
    return hi_int(n)


def hi_spoken(text):
    """Digits to Hindi words for the voice; the screen keeps the digits."""
    text = re.sub(r"(\d+)\.(\d+)", lambda m: f"{hi_int(int(m[1]))} दशमलव {' '.join(HI[int(c)] for c in m[2])}", text)
    text = re.sub(r"(\d[\d,]*)\s*%", lambda m: f"{hi_int(int(m[1].replace(',', '')))} प्रतिशत", text)
    text = re.sub(r"\d[\d,]*", lambda m: (hi_year if len(m[0]) == 4 and "," not in m[0] else hi_int)(int(m[0].replace(",", ""))), text)
    return text.replace("–", " से ").replace("…", "")


def speakable(s, lang):
    return len(s.split()) <= 7 and (lang == "en" or not re.search(r"[A-Za-z]", s))


# ---------------------------------------------------------------- shared drawing

_BG = {}


def background(art, t, L):
    """A painting from the explainer, softly blurred and darkened so text reads; else the drifting sky."""
    if art:
        if art not in _BG:
            im = E.cover(Image.open(art).convert("RGB"), int(W * 1.2), int(H * 1.2)).filter(ImageFilter.GaussianBlur(6))
            _BG[art] = Image.blend(im, Image.new("RGB", im.size, INK), 0.5)
        big = _BG[art]; z = 1 + 0.08 * min(1, t / max(L, 1))
        w, h = int(W * 1.2 / z), int(H * 1.2 / z)
        x = (big.width - w) // 2 + int(30 * math.sin(t * 0.35)); y = (big.height - h) // 2 + int(24 * math.cos(t * 0.29))
        return big.crop((x, y, x + w, y + h)).resize((W, H), Image.BILINEAR)
    im = Image.new("RGB", (W, H)); E._sky(ImageDraw.Draw(im), (16, 20, 36), (30, 40, 66))
    return E._backdrop(im, t)


def pick_art(folder, prefer=None):
    art = folder / "art"
    if prefer and (art / f"{prefer:02d}.png").exists(): return str(art / f"{prefer:02d}.png")
    found = sorted(art.glob("[0-9][0-9].png")) if art.exists() else []
    return str(found[0]) if found else None


def lines(d, text, f, width):
    return E.wrap(d, text, f, width)


def footer(d, lang):
    d.text((W / 2, H - 90), T[lang]["foot"], font=E.font(40, "Demi Bold"), anchor="mm", fill=(230, 230, 240))


def scaled(t, start, punch, dur=0.45):
    return (E._back(t, start, dur) if punch else E._ease(t, start, dur)) if t >= start else 0.0


# ---------------------------------------------------------------- voice

def voice_lines(folder, lang, key, says, spec, eleven=False, reuse=None):
    """Records says (list of str) into audio[/hi]/<key>/NN.mp3 with explainer.py's voice and check.
    reuse: {line number: (mp3, check entry)} from the explainer's own takes, copied in so they are not recorded again."""
    adir = folder / "audio" / ("hi" if lang == "hi" else "") / key; adir.mkdir(parents=True, exist_ok=True)
    main = folder / "audio" / ("hi" if lang == "hi" else "") / "voice.json"
    if main.exists() and not (adir / "voice.json").exists(): shutil.copy(main, adir / "voice.json")
    if reuse:
        cp = adir / "check.json"; check = json.loads(cp.read_text()) if cp.exists() else {}
        for i, (mp3, entry) in reuse.items():
            if not (adir / f"{i:02d}.mp3").exists(): shutil.copy(mp3, adir / f"{i:02d}.mp3"); check[str(i)] = entry
        cp.write_text(json.dumps(check, ensure_ascii=False, indent=1))
    mini = {"voice": spec.get("voice", "auto"), "segments": [{"say": s} for s in says]}
    if "--no-voice" in sys.argv:      # test renders: silent takes of a plausible length
        for i, s in enumerate(says, 1):
            if not (adir / f"{i:02d}.mp3").exists():
                E.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "lavfi", "-i", "sine=f=180:r=44100", "-af", "volume=0.05", "-t", f"{0.9 + len(s.split()) * 0.36:.2f}",
                       "-q:a", "4", str(adir / f"{i:02d}.mp3")])
        check = {}
    else:
        check = E.record(mini, adir, lang, eleven)
    return adir, check



def segment_take(folder, lang, spec, i, key, eleven=False):
    """The explainer's own narration take for segment i, copied in (no new voice) or recorded if the explainer was never built."""
    s = spec["segments"][i - 1]; base = folder / "audio" / ("hi" if lang == "hi" else "")
    bc = json.loads((base / "check.json").read_text()) if (base / "check.json").exists() else {}
    reuse = {1: (base / f"{i:02d}.mp3", bc[str(i)])} if (base / f"{i:02d}.mp3").exists() and bc.get(str(i), {}).get("text") == s["say"] else None
    return voice_lines(folder, lang, key, [s["say"]], spec, eleven, reuse)


def pop_captions(text, start, take, check_entry):
    """Big three-word captions (the explainer's pop style): [(t0, t1, image, x, y)]."""
    words = text.split(); wt = E.word_times(text, take, (check_entry or {}).get("align")); out = []
    groups = E.chunks(words, 3)
    for gi, g in enumerate(groups):
        a = start + wt[g[0]][0]; b = start + wt[g[-1]][1] + 0.12
        if gi + 1 < len(groups): b = min(b, start + wt[groups[gi + 1][0]][0])
        img, x, y = E.caption_img(" ".join(words[k] for k in g), "pop"); out.append((a, b, img, x, y))
    return out


def paste_caps(im, caps, t, y_shift=0):
    for a, b, img, x, y in caps:
        if a <= t < b: im.paste(img, (x, y + y_shift), img)
    return im

# ---------------------------------------------------------------- encoding

def render(frame_fn, Tlen, plan, adir, events, calm, out, name, cues):
    tmp = Path(tempfile.mkdtemp()); out.mkdir(parents=True, exist_ok=True)
    vid = tmp / "v.mp4"
    p = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
                          "-c:v", "libx264", "-preset", "medium", "-crf", "19", "-pix_fmt", "yuv420p", str(vid)], stdin=subprocess.PIPE)
    n = int(round(Tlen * FPS))
    for k in range(n):
        im = frame_fn(k / FPS)
        if k < 9: im = Image.blend(Image.new("RGB", (W, H)), im, k / 9)                  # fade in
        if k > n - 12: im = Image.blend(Image.new("RGB", (W, H)), im, max(0, (n - k) / 12))  # fade out
        p.stdin.write(im.tobytes())
    p.stdin.close(); p.wait()
    wav = tmp / "mix.wav"; fx = None
    if events:
        fx = tmp / "sfx.wav"; E.sfx_track(events, Tlen, fx, calmer=calm)
    E.sound({}, adir, plan, Tlen, [], wav, tmp, fx)
    social, app = out / f"{name}.social.mp4", out / f"{name}.mp4"
    E.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(vid), "-i", str(wav), "-map", "0:v", "-map", "1:a", "-c:v", "copy", "-c:a", "aac",
           "-b:a", "160k", "-shortest", "-movflags", "+faststart", str(social)])
    E.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(social), "-vf", "scale=720:1280:flags=lanczos", "-c:v", "libx264", "-crf", "25",
           "-preset", "medium", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "128k", "-movflags", "+faststart", str(app)])
    stamp = lambda x: f"{int(x // 3600):02d}:{int(x % 3600 // 60):02d}:{x % 60:06.3f}"
    (out / f"{name}.vtt").write_text("WEBVTT\n\n" + "".join(f"{k}\n{stamp(a)} --> {stamp(b)}\n{t}\n\n" for k, (a, b, t) in enumerate(cues, 1)))
    E.run(["ffmpeg", "-y", "-loglevel", "error", "-ss", f"{min(Tlen - 0.5, Tlen * 0.55):.2f}", "-i", str(app), "-frames:v", "1", "-q:v", "3", str(out / f"{name}.jpg")])
    shutil.rmtree(tmp, ignore_errors=True)
    print(f"  {name}: {Tlen:.1f}s -> {social}", flush=True)
    return social


def cue_lines(text, start, take, check_entry):
    """Subtitle cues of up to 7 words for one take placed at `start`."""
    words = text.split(); wt = E.word_times(text, take, (check_entry or {}).get("align")); out = []
    groups = E.chunks(words, 7)
    for gi, g in enumerate(groups):
        a = start + wt[g[0]][0]; b = start + (wt[groups[gi + 1][0]][0] if gi + 1 < len(groups) else wt[g[-1]][1] + 0.3)
        out.append((a, b, " ".join(words[k] for k in g)))
    return out


# ---------------------------------------------------------------- QUICK QUIZ

def quiz(folder, lang, spec, k, eleven=False):
    q = spec["quiz"][k]; opts, ans = q["options"], q["answerIndex"]; tx = T[lang]
    punch = str(spec.get("tone", "NEUTRAL")).upper() != "SERIOUS" and "--calm" not in sys.argv
    sp = (lambda s: hi_spoken(s)) if lang == "hi" else (lambda s: s)
    read_opts = all(speakable(o, lang) for o in opts)
    end = "?" if lang == "en" else "?"
    line1 = sp(q["q"]).rstrip(" ?…") + "?"
    if read_opts:
        joined = ", ".join(sp(o) for o in opts[:-1]) + f", {tx['or']} {sp(opts[-1])}?"
        line1 += f" {tx['is_it']} {joined}".replace("  ", " ") if lang == "en" else f" {joined}"
    letter = tx["letters"][ans]
    named = sp(opts[ans]) if speakable(opts[ans], lang) else letter
    why = q.get("why", "")
    line2 = f"{tx['ans_say']}: {named}." if lang == "hi" else f"{tx['ans_say']} {named}."
    if lang == "hi": line2 = line2.rstrip(".") + "।"
    if why and (lang == "en" or not re.search(r"[A-Za-z]", why)): line2 += " " + sp(why)
    adir, check = voice_lines(folder, lang, f"quiz{k + 1}", [line1, line2], spec, eleven)
    d1, d2 = E.seconds(adir / "01.mp3"), E.seconds(adir / "02.mp3")
    v1 = 0.9; think = 2.4; R = v1 + d1 + think; v2 = R + 0.45; Tlen = v2 + d2 + 1.4
    # when each option appears: with its words in the voice if read out, else one after another
    words = line1.split(); wt = E.word_times(line1, adir / "01.mp3", check.get("1", {}).get("align"))
    starts = []
    for j, o in enumerate(opts):
        st = v1 + d1 * (0.45 + 0.13 * j)
        if read_opts:
            first = sp(o).split()[0].strip(",?").lower(); idx = [m for m, w in enumerate(words) if w.strip(",?").lower() == first]
            later = [m for m in idx if not starts or v1 + wt[m][0] > starts[-1]]
            if later: st = v1 + wt[later[0]][0] - 0.1
        starts.append(max(1.2, st))
    art = pick_art(folder); fl = {s: E.font(*s) for s in ((54, "Heavy"), (72, "Heavy"), (56, "Demi Bold"), (48, "Medium"), (40, "Demi Bold"), (110, "Heavy"))}
    probe = ImageDraw.Draw(Image.new("RGB", (8, 8)))
    qlines = lines(probe, q["q"], fl[(72, "Heavy")], W - 200)[:5]
    olines = [lines(probe, o, fl[(56, "Demi Bold")], W - 340)[:2] for o in opts]
    wlines = lines(probe, why, fl[(48, "Medium")], W - 220)[:4]
    qh = 88 * len(qlines) + 70; oh = [max(140, 64 * len(l) + 64) for l in olines]
    total = qh + 70 + sum(oh) + 30 * len(opts) + (64 * len(wlines) + 90 if wlines else 0)
    qtop = max(300, int((H - 120 - total) / 2) + 60); otop = qtop + qh + 70

    def frame(t):
        im = background(art, t, Tlen); d = ImageDraw.Draw(im)
        a = scaled(t, 0.15, punch)          # kicker chip
        if a > 0:
            kw = probe.textlength(tx["kicker"], font=fl[(54, "Heavy")]) + 80
            cy = 190; s = max(0.01, a)
            d.rounded_rectangle([W / 2 - kw / 2 * s, cy - 48 * s, W / 2 + kw / 2 * s, cy + 48 * s], radius=int(48 * s), fill=GOLD)
            if s > 0.6: d.text((W / 2, cy), tx["kicker"], font=fl[(54, "Heavy")], anchor="mm", fill=INK)
        b = scaled(t, 0.45, punch, 0.55)    # question card
        if b > 0:
            y0 = qtop + (1 - b) * 120
            d.rounded_rectangle([70, y0, W - 70, y0 + qh], radius=34, fill=E._mix(PANEL, min(1, b)), outline=E._mix(GOLD, min(1, b)), width=4)
            for j, l in enumerate(qlines):
                d.text((W / 2, y0 + 35 + 88 * j + 44), l, font=fl[(72, "Heavy")], anchor="mm", fill=E._mix(WHITE, min(1, b), PANEL))
        y = otop
        for j, o in enumerate(opts):
            c = scaled(t, starts[j], punch, 0.4)
            if c > 0:
                right, shown = j == ans, t >= R
                dim = 0.35 if shown and not right else 1.0
                pop = 1 + (0.08 * math.sin(min(1, (t - R) / 0.35) * math.pi) if shown and right and punch else 0)
                dx = (1 - c) * (220 if j % 2 else -220)
                fill = E._mix(GOLD, dim) if shown and right else E._mix(PANEL, min(1, c) * dim)
                x0, x1 = 100 + dx - (pop - 1) * 400, W - 100 + dx + (pop - 1) * 400
                d.rounded_rectangle([x0, y, x1, y + oh[j]], radius=28, fill=fill, outline=E._mix((150, 170, 210), dim), width=3)
                if t < R:   # a gentle breathing rim while you think (no countdown)
                    br = 0.5 + 0.5 * math.sin((t - starts[j]) * 2.6)
                    if t > v1 + d1: d.rounded_rectangle([x0 - 4, y - 4, x1 + 4, y + oh[j] + 4], radius=32, outline=E._mix(BLUE, 0.35 + 0.4 * br), width=3)
                ink = INK if shown and right else E._mix(WHITE, dim, PANEL)
                d.ellipse([x0 + 26, y + oh[j] / 2 - 34, x0 + 94, y + oh[j] / 2 + 34], fill=INK if shown and right else E._mix(GOLD, dim))
                d.text((x0 + 60, y + oh[j] / 2), tx["letters"][j], font=fl[(56, "Demi Bold")], anchor="mm", fill=GOLD if shown and right else INK)
                for m, l in enumerate(olines[j]):
                    d.text((x0 + 125, y + oh[j] / 2 + (m - (len(olines[j]) - 1) / 2) * 64), l, font=fl[(56, "Demi Bold")], anchor="lm", fill=ink)
                if shown and right:
                    k = E._ease(t, R + 0.1, 0.3); cx, cy = x1 - 70, y + oh[j] / 2
                    if k > 0: d.line([(cx - 26, cy), (cx - 8, cy + 20 * k), (cx - 8 + 40 * k, cy - 26 * k)], fill=INK, width=10, joint="curve")
            y += oh[j] + 30
        if v1 + d1 + 0.2 < t < R:     # think beat
            g = 0.5 + 0.5 * math.sin((t - v1 - d1) * 3.0)
            d.text((W / 2, y + 70), tx["think"], font=fl[(56, "Demi Bold")], anchor="mm", fill=E._mix((220, 230, 255), 0.55 + 0.45 * g))
        if t >= v2 - 0.1 and wlines:   # why
            e = E._ease(t, v2 - 0.1, 0.5); yy = y + 30 + (1 - e) * 40
            hh = 64 * len(wlines) + 50
            d.rounded_rectangle([90, yy, W - 90, yy + hh], radius=26, fill=E._mix((16, 14, 28), e))
            for m, l in enumerate(wlines):
                d.text((W / 2, yy + 25 + 64 * m + 32), l, font=fl[(48, "Medium")], anchor="mm", fill=E._mix((245, 240, 225), e, (16, 14, 28)))
        footer(d, lang)
        return im

    events = []
    if punch:
        events += [(0.1, "swish"), (0.45, "pop")] + [(s, "pop") for s in starts] + [(v1 + d1 + 0.3, "swell"), (R, "chime"), (R, "hit"), (Tlen - 1.6, "riser")]
        events = [e for e in events if e[1] != "riser"]
    cues = cue_lines(line1, v1, adir / "01.mp3", check.get("1")) + cue_lines(line2, v2, adir / "02.mp3", check.get("2"))
    out = folder / "out" / ("hi" if lang == "hi" else "") / "formats"
    return render(frame, Tlen, [(1, v1), (2, v2)], adir, events, not punch, out, f"quiz-{k + 1}", cues)


# ---------------------------------------------------------------- VERSUS

def versus(folder, lang, spec, i, eleven=False):
    s = spec["segments"][i - 1]; g = s["anim"]; tx = T[lang]
    punch = str(spec.get("tone", "NEUTRAL")).upper() != "SERIOUS" and "--calm" not in sys.argv
    adir, check = segment_take(folder, lang, spec, i, f"versus{i:02d}", eleven)
    d1 = E.seconds(adir / "01.mp3"); v1 = 1.5; Tlen = v1 + d1 + 1.6
    A, B = g["left"], g["right"]; m = max(len(A.get("items", [])), len(B.get("items", [])), 1)
    span = max(1.0, d1 * 0.85)
    at = lambda k, c: v1 + 0.2 + (k * 2 + c) * span / (2 * m)
    art = pick_art(folder, i)
    fT, fI, fK = E.font(88, "Heavy"), E.font(56, "Demi Bold"), E.font(44, "Demi Bold")
    probe = ImageDraw.Draw(Image.new("RGB", (8, 8)))
    mid = H // 2

    def half(im, top, col, t, k0):
        ov = Image.new("RGBA", (W, H), (0, 0, 0, 0)); od = ImageDraw.Draw(ov)
        slide = (1 - scaled(t, k0, punch, 0.6)) * (W if top else -W)
        y0, y1 = (110, mid - 18) if top else (mid + 18, H - 150)
        tilt = 60
        poly = ([(slide, y0), (W + slide, y0), (W + slide, y1 - tilt), (slide, y1 + tilt)] if top
                else [(slide, y0 + tilt), (W + slide, y0 - tilt), (W + slide, y1), (slide, y1)])
        od.polygon(poly, fill=col + (85,))
        return Image.alpha_composite(im.convert("RGBA"), ov).convert("RGB"), slide

    def frame(t):
        im = background(art, t, Tlen)
        im, sa = half(im, True, WARM, t, 0.1); im, sb = half(im, False, COOL, t, 0.35); d = ImageDraw.Draw(im)
        if g.get("title"):
            d.text((W / 2, 70), g["title"], font=fK, anchor="mm", fill=(240, 240, 250))
        for c, (spec_, lo, hi_, slide) in enumerate(((A, 150, mid - 125, sa), (B, mid + 125, H - 170, sb))):
            tl = lines(probe, spec_["title"], fT, W - 160)[:2]
            its = [lines(probe, it, fI, W - 280)[:2] for it in spec_.get("items", [])]
            block = 96 * len(tl) + 30 + sum(66 * len(il) + 40 + 22 for il in its)
            yy = lo + max(0, (hi_ - lo - block) / 2)
            for j, l in enumerate(tl):
                d.text((W / 2 + slide, yy + 48 + j * 96), l, font=fT, anchor="mm", fill=WHITE, stroke_width=6, stroke_fill=INK)
            yy += 96 * len(tl) + 30
            for k, il in enumerate(its):
                hh = 66 * len(il) + 40
                e = scaled(t, at(k, c), punch, 0.45)
                if e > 0:
                    dx = (1 - e) * (180 if c else -180)
                    d.rounded_rectangle([100 + dx, yy, W - 100 + dx, yy + hh], radius=26, fill=E._mix((20, 16, 30), min(1, e)))
                    d.rounded_rectangle([100 + dx, yy, 114 + dx, yy + hh], radius=6, fill=GOLD if c == 0 else BLUE)
                    for j, l in enumerate(il):
                        d.text((145 + dx, yy + 20 + 66 * j + 33), l, font=fI, anchor="lm", fill=WHITE)
                yy += hh + 22
        v = scaled(t, 0.75, punch, 0.5)        # VS badge
        if v > 0:
            r = 95 * v * (1 + (0.04 * math.sin(t * 4) if punch else 0))
            d.ellipse([W / 2 - r - 8, mid - r - 8, W / 2 + r + 8, mid + r + 8], fill=INK)
            d.ellipse([W / 2 - r, mid - r, W / 2 + r, mid + r], fill=GOLD)
            if v > 0.5: d.text((W / 2, mid), tx["vs"], font=E.font(int(84 if lang == "hi" else 96), "Heavy"), anchor="mm", fill=INK)
        footer(d, lang)
        return im

    events = []
    if punch:
        events = [(0.0, "whoosh"), (0.3, "whoosh"), (0.75, "hit")] + [(at(k, c), "pop") for c, sd in enumerate((A, B)) for k in range(len(sd.get("items", [])))]
    cues = cue_lines(s["say"], v1, adir / "01.mp3", check.get("1"))
    out = folder / "out" / ("hi" if lang == "hi" else "") / "formats"
    return render(frame, Tlen, [(1, v1)], adir, events, not punch, out, f"versus-{i:02d}", cues)



# ---------------------------------------------------------------- TIMELINE SCROLL

def timeline(folder, lang, spec, i, eleven=False):
    """A tall painted scroll the camera travels down, stopping at each date as the narration reaches it."""
    s = spec["segments"][i - 1]; g = s["anim"]; items = g.get("items", [])
    punch = str(spec.get("tone", "NEUTRAL")).upper() != "SERIOUS" and "--calm" not in sys.argv
    adir, check = segment_take(folder, lang, spec, i, f"timeline{i:02d}", eleven)
    d1 = E.seconds(adir / "01.mp3"); v1 = 1.2; Tlen = v1 + d1 + 1.6
    n = max(1, len(items)); STEP = 620; top0 = 820
    scrollH = top0 + STEP * n + 900
    art = pick_art(folder, i)
    base = (E.cover(Image.open(art).convert("RGB"), W, int(W * 16 / 9)) if art else None)
    canvas = Image.new("RGB", (W, scrollH), INK)
    if base:   # the painting, repeated down the scroll and darkened, so the camera always moves over paint
        bl = Image.blend(base.filter(ImageFilter.GaussianBlur(18)), Image.new("RGB", base.size, INK), 0.5)
        for y in range(0, scrollH, bl.height): canvas.paste(bl if (y // bl.height) % 2 == 0 else bl.transpose(Image.FLIP_TOP_BOTTOM), (0, y))
    else:
        E._sky(ImageDraw.Draw(canvas), (16, 20, 36), (30, 40, 66))
    fY, fT, fH = E.font(112, "Heavy"), E.font(62, "Demi Bold"), E.font(70, "Heavy")
    probe = ImageDraw.Draw(Image.new("RGB", (8, 8)))
    at = [v1 + 0.3 + k * (d1 * 0.9) / n for k in range(n)]
    X = 170

    def cam(t):   # where the camera's top edge is on the scroll: eases from item to item
        y = 0.0
        for k in range(n):
            target = top0 + STEP * k - 760
            y = y + (target - y) * E._ease(t, at[k] - 0.5, 0.8) if k else target * E._ease(t, max(0.0, at[0] - 0.9), 0.9)
        return max(0, min(scrollH - H, y))

    def frame(t):
        cy = cam(t); im = canvas.crop((0, int(cy), W, int(cy) + H)); d = ImageDraw.Draw(im)
        bottom = top0 + STEP * (n - 1)
        reach = top0 + (bottom - top0) * min(1, max(0, (t - at[0]) / max(0.1, at[-1] - at[0]))) if n > 1 else top0
        d.line([(X, top0 - cy - 300), (X, reach - cy)], fill=GOLD, width=8)
        for k, it in enumerate(items):
            y = top0 + STEP * k - cy; e = scaled(t, at[k], punch, 0.5)
            if y < -300 or y > H + 300: continue
            rr = 26 * max(0.2, e)
            if 0 < t - at[k] < 0.7 and punch:
                q = (t - at[k]) / 0.7; R = 26 + 70 * q
                d.ellipse([X - R, y - R, X + R, y + R], outline=E._mix(GOLD, 1 - q), width=5)
            d.ellipse([X - rr, y - rr, X + rr, y + rr], fill=GOLD if e > 0 else (90, 100, 130))
            if e <= 0: continue
            dx = (1 - e) * 160
            d.text((X + 70 + dx, y), str(it.get("year", "")), font=fY, anchor="lm", fill=GOLD, stroke_width=5, stroke_fill=INK)
            for j, l in enumerate(lines(probe, it.get("text", ""), fT, W - X - 140)[:3]):
                d.text((X + 70 + dx, y + 96 + j * 76), l, font=fT, anchor="lt", fill=WHITE, stroke_width=4, stroke_fill=INK)
        if g.get("title"):
            d.rounded_rectangle([60, 80, W - 60, 210], radius=30, fill=(16, 14, 28))
            d.text((W / 2, 145), lines(probe, g["title"], fH, W - 180)[0], font=fH, anchor="mm", fill=GOLD)
        footer(d, lang)
        return im

    events = [(a, "tick") for a in at] + [(0.2, "swish")] if punch else []
    cues = cue_lines(s["say"], v1, adir / "01.mp3", check.get("1"))
    out = folder / "out" / ("hi" if lang == "hi" else "") / "formats"
    return render(frame, Tlen, [(1, v1)], adir, events, not punch, out, f"timeline-{i:02d}", cues)


# ---------------------------------------------------------------- ONE NUMBER

def fit(text, size, room=W - 220):
    probe = ImageDraw.Draw(Image.new("RGB", (8, 8)))
    while size > 60 and probe.textlength(text, font=E.font(size, "Heavy")) > room: size -= 8
    return E.font(size, "Heavy")


def number(folder, lang, spec, i, k, eleven=False):
    """One striking figure from the script: it counts up (or slams in), with what it means, over the segment's painting."""
    s = spec["segments"][i - 1]; nm = s["numbers"][k]
    punch = str(spec.get("tone", "NEUTRAL")).upper() != "SERIOUS" and "--calm" not in sys.argv
    adir, check = segment_take(folder, lang, spec, i, f"number{i:02d}{k + 1}", eleven)
    d1 = E.seconds(adir / "01.mp3"); v1 = 0.8; Tlen = v1 + d1 + 1.6
    words = s["say"].split(); wt = E.word_times(s["say"], adir / "01.mp3", check.get("1", {}).get("align"))
    hit = v1 + d1 * 0.35
    if nm.get("word"):
        cue = nm["word"].lower().split()
        js = [j for j in range(len(words) - len(cue) + 1) if all(words[j + m].strip(",.?!।").lower().startswith(c) for m, c in enumerate(cue))]
        if js: hit = v1 + wt[js[0]][0]
    art = pick_art(folder, i) if isinstance(s.get("anim"), dict) else None
    src = folder / s["src"] if "src" in s and not str(s["src"]).endswith(E.VIDEO) else None
    if src and src.exists(): art = str(src)
    digits = re.fullmatch(r"\d+", nm["text"]); target = int(nm["text"]) if digits else 0
    caps = pop_captions(s["say"], v1, adir / "01.mp3", check.get("1"))
    probe = ImageDraw.Draw(Image.new("RGB", (8, 8)))

    def frame(t):
        im = background(art, t, Tlen); d = ImageDraw.Draw(im)
        e = scaled(t, hit, punch, 0.5)
        if e > 0:
            txt = str(round(target * min(1, (t - hit) / 0.9) ** 0.5)) if digits and t - hit < 0.9 else nm["text"]
            f = fit(nm["text"], 300 if len(nm["text"]) <= 4 else 220)
            big = int(f.size * max(0.3, e))
            fb = E.font(big, "Heavy") if big != f.size else f
            g = E._glow(420, GOLD); im.paste(g, (W // 2 - 420, 700 - 420), g)
            d.text((W / 2, 700), txt, font=fb, anchor="mm", fill=GOLD, stroke_width=8, stroke_fill=INK)
            if nm.get("sub") and t > hit + 0.4:
                a = E._ease(t, hit + 0.4, 0.4)
                for j, l in enumerate(lines(probe, nm["sub"], E.font(76, "Demi Bold"), W - 160)[:2]):
                    d.text((W / 2, 930 + j * 90), l, font=E.font(76, "Demi Bold"), anchor="mm", fill=E._mix(WHITE, a), stroke_width=5, stroke_fill=INK)
        d.text((W / 2, 190), spec.get("title", ""), font=E.font(52, "Demi Bold"), anchor="mm", fill=(235, 235, 245), stroke_width=4, stroke_fill=INK)
        paste_caps(im, caps, t, 260)
        footer(ImageDraw.Draw(im), lang)
        return im

    events = ([(hit - 0.4, "riser"), (hit, "hit"), (hit + (0.9 if digits else 0), "chime")] if punch else [])
    cues = cue_lines(s["say"], v1, adir / "01.mp3", check.get("1"))
    out = folder / "out" / ("hi" if lang == "hi" else "") / "formats"
    return render(frame, Tlen, [(1, v1)], adir, events, not punch, out, f"number-{i:02d}-{k + 1}", cues)


# ---------------------------------------------------------------- LONG LESSON (16:9, for YouTube)

LW, LH = 1920, 1080


def lesson(name, folders, lang):
    """Joins built explainers into one 16:9 video: the vertical video on the left over its own blurred frame, the chapter
    title and the current line of narration large on the right, and a chapter card between explainers."""
    tmp = Path(tempfile.mkdtemp()); parts = []
    fC, fL, fS = E.font(84, "Heavy"), E.font(58, "Demi Bold"), E.font(40, "Demi Bold")
    probe = ImageDraw.Draw(Image.new("RGB", (8, 8)))
    for ci, folder in enumerate(folders, 1):
        spec = json.loads((folder / E.SPEC[lang]).read_text(encoding="utf-8-sig"))
        if str(spec.get("tone", "")).upper() == "TRAGIC": print(f"  {folder.name}: TRAGIC, left out (not shareable)"); continue
        out = folder / "out" / ("hi" if lang == "hi" else ""); vid = out / f"{spec['id']}.social.mp4"; vid = vid if vid.exists() else out / f"{spec['id']}.mp4"; vtt = out / f"{spec['id']}.vtt"
        if not vid.exists(): print(f"  {folder.name}: not built yet, left out"); continue
        cues = []
        for blk in vtt.read_text().split("\n\n")[1:]:
            ls = blk.strip().split("\n")
            if len(ls) >= 3:
                a, b = [sum(float(x) * m for x, m in zip(p.split(":"), (3600, 60, 1))) for p in ls[1].split(" --> ")]
                cues.append((a, b, " ".join(ls[2:])))
        title = spec.get("title", folder.name); kicker = (f"अध्याय {ci}" if lang == "hi" else f"Chapter {ci}")
        # chapter card, 2.5 s
        card = Image.new("RGB", (LW, LH), INK); d = ImageDraw.Draw(card)
        d.text((LW / 2, LH / 2 - 90), kicker, font=fS, anchor="mm", fill=GOLD)
        for j, l in enumerate(lines(probe, title, fC, LW - 300)[:2]): d.text((LW / 2, LH / 2 + j * 100), l, font=fC, anchor="mm", fill=WHITE)
        cp = tmp / f"c{ci:02d}.png"; card.save(cp); cm = tmp / f"c{ci:02d}.mp4"
        E.run(["ffmpeg", "-y", "-loglevel", "error", "-loop", "1", "-framerate", str(FPS), "-i", str(cp), "-f", "lavfi", "-i", "anullsrc=r=44100:cl=stereo",
               "-t", "2.5", "-vf", "fade=in:d=0.4,fade=out:st=2.1:d=0.4", "-c:v", "libx264", "-pix_fmt", "yuv420p", "-c:a", "aac", "-shortest", str(cm)])
        parts.append(cm)
        # the explainer, framed
        dec = subprocess.Popen(["ffmpeg", "-loglevel", "error", "-i", str(vid), "-f", "rawvideo", "-pix_fmt", "rgb24", "-vf", "scale=608:1080", "-"], stdout=subprocess.PIPE)
        em = tmp / f"e{ci:02d}.mp4"
        enc = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{LW}x{LH}", "-r", str(FPS), "-i", "-",
                                "-i", str(vid), "-map", "0:v", "-map", "1:a", "-c:v", "libx264", "-preset", "medium", "-crf", "20", "-pix_fmt", "yuv420p",
                                "-c:a", "aac", "-ar", "44100", "-ac", "2", "-shortest", str(em)], stdin=subprocess.PIPE)
        k, bg = 0, None
        while True:
            b = dec.stdout.read(608 * 1080 * 3)
            if len(b) < 608 * 1080 * 3: break
            fr = Image.frombytes("RGB", (608, 1080), b); t = k / FPS
            if k % 15 == 0: bg = Image.blend(fr.resize((LW, LH)).filter(ImageFilter.GaussianBlur(30)), Image.new("RGB", (LW, LH), INK), 0.55)
            im = bg.copy(); im.paste(fr, (140, 0)); d = ImageDraw.Draw(im)
            d.text((880, 150), kicker, font=fS, anchor="lm", fill=GOLD)
            for j, l in enumerate(lines(probe, title, fL, LW - 960)[:2]): d.text((880, 230 + j * 70), l, font=fL, anchor="lm", fill=WHITE)
            now = [c for c in cues if c[0] <= t < c[1]]
            if now:
                for j, l in enumerate(lines(probe, now[0][2], fC, LW - 980)[:4]):
                    d.text((880, 520 + j * 104), l, font=fC, anchor="lm", fill=WHITE, stroke_width=4, stroke_fill=INK)
            d.text((LW - 60, LH - 50), T[lang]["foot"], font=fS, anchor="rm", fill=(220, 220, 235))
            enc.stdin.write(im.tobytes()); k += 1
        enc.stdin.close(); enc.wait(); dec.wait(); parts.append(em)
        print(f"  chapter {ci}: {folder.name}", flush=True)
    if not parts: sys.exit("Nothing built yet to join.")
    lst = tmp / "list.txt"; lst.write_text("".join(f"file '{p}'\n" for p in parts))
    dest = folders[0].parent / "lessons" / ("hi" if lang == "hi" else "en"); dest.mkdir(parents=True, exist_ok=True)
    final = dest / f"{name}.mp4"
    E.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "concat", "-safe", "0", "-i", str(lst), "-c:v", "libx264", "-preset", "medium", "-crf", "20",
           "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "160k", "-movflags", "+faststart", str(final)])
    shutil.rmtree(tmp, ignore_errors=True); print(f"lesson: {final}")
    return final

# ---------------------------------------------------------------- main

def main():
    argv, args, k = sys.argv[1:], [], 0
    while k < len(argv):
        if argv[k] in ("--lang", "--only"): k += 2; continue
        if not argv[k].startswith("--"): args.append(argv[k])
        k += 1
    if len(args) < 2 or args[0] not in ("quiz", "versus", "timeline", "number", "lesson", "all"): sys.exit(__doc__)
    lang = "hi" if "--lang" in sys.argv and sys.argv[sys.argv.index("--lang") + 1] == "hi" else "en"
    eleven = "--eleven" in sys.argv
    only = [int(x) for x in sys.argv[sys.argv.index("--only") + 1].split(",")] if "--only" in sys.argv else None
    E.LANG = lang
    if lang == "hi": E.need_shaping()
    if args[0] == "lesson":
        return lesson(args[1], [Path(f).resolve() for f in args[2:]], lang)
    for f in args[1:]:
        folder = Path(f).resolve()
        spec = json.loads((folder / E.SPEC[lang]).read_text(encoding="utf-8-sig"))
        if str(spec.get("tone", "")).upper() == "TRAGIC": print(f"{folder.name}: TRAGIC, skipped (not shareable)"); continue
        spec["segments"], spec["quiz"] = E._glyphsafe(spec["segments"]), E._glyphsafe(spec.get("quiz", []))
        print(folder.name, flush=True)
        if args[0] in ("quiz", "all"):
            for k in range(len(spec.get("quiz", []))):
                if only is None or k + 1 in only: quiz(folder, lang, spec, k, eleven)
        if args[0] in ("versus", "all"):
            for i, s in enumerate(spec["segments"], 1):
                if isinstance(s.get("anim"), dict) and s["anim"].get("type") == "compare" and "say" in s: versus(folder, lang, spec, i, eleven)
        if args[0] in ("timeline", "all"):
            for i, s in enumerate(spec["segments"], 1):
                if isinstance(s.get("anim"), dict) and s["anim"].get("type") == "timeline" and "say" in s: timeline(folder, lang, spec, i, eleven)
        if args[0] in ("number", "all"):
            for i, s in enumerate(spec["segments"], 1):
                for k, _ in enumerate(s.get("numbers", []) or []):
                    if "say" in s: number(folder, lang, spec, i, k, eleven)


if __name__ == "__main__":
    main()
