#!/usr/bin/env python3
"""aaj-ki-chai: the daily news video "आज की चाय", from the mega prompt's JSON to a finished 9:16 video.

    python3 content/tools/news/aaj-ki-chai.py content/news-video/2026-12-05                # Hindi video
    python3 content/tools/news/aaj-ki-chai.py content/news-video/2026-12-05 --lang both    # Hindi and English
    python3 content/tools/news/aaj-ki-chai.py content/news-video/2026-12-05 --check-only   # checks only, no voice

The day's folder holds two files the owner saves:
  cards.txt   the 3 Chai cards exactly as pasted into the free chat tool (the facts are checked against this)
  today.json  what the free chat tool returned (the ```json block; anything around it is ignored)

Steps: checks (facts against the cards, numbers, banned words, serious stories plain) -> voice per part (every number
written out as words first, each take heard back and every number compared; up to 3 takes) -> cards drawn by macOS (so
Hindi letters join properly) -> out/<lang>/aaj-ki-chai-<date>.<lang>.mp4 (1080x1920, captions burned in), .srt, poster,
posts.md and report.md. Stops before any voice is recorded if a check fails.

Voice: content/news-video/voice.json, or --voice. Owner, 7 Dec 2026: Maya 2 on this Mac (free, no credits), Ahana (female)
by default and Siddhant (male) when wanted; Sumeet (ElevenLabs) and the Fish voices stay available with --voice.
Maya needs the Aspiran Studio kit (~/AspiranStudio) and its external drive plugged in. Keys for the cloud voices come
from the macOS Keychain (account aspiran) inside the provider helpers and are never printed.
"""
import argparse, difflib, json, re, shutil, subprocess, sys, urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "cartesia"))
import prov, build, speak  # noqa: E402

NEWS = HERE.parent.parent / "news-video"
W, H = 1080, 1920
LEAD, GAP, TAIL = 0.3, 0.35, 1.4

VOICES = {
    "shilpa": {"provider": "fish", "id": "d96e903b57be4742b105dfb0d3e26d51", "speed": 1.1, "name": "Shilpa (Fish, news pace)"},
    "narrator": {"provider": "fish", "id": "24e7cbf4121745e7bb3b54d1a0d2be80", "speed": 0.95, "name": "Story narrator (Fish)"},
    "sumeet": {"provider": "eleven", "id": "5x75eykrmdby4c1wlkAP", "name": "Sumeet (ElevenLabs)"},
    "fish-en": {"provider": "fish", "id": "e0ea460db14b4430afb6311708937b6d", "speed": 0.95, "name": "English narrator (Fish)"},
    "ahana": {"provider": "maya", "id": "Ahana", "name": "Ahana (Maya 2, local, female)"},
    "siddhant": {"provider": "maya", "id": "Siddhant", "name": "Siddhant (Maya 2, local, male)"},
    "nivedita": {"provider": "maya", "id": "Nivedita", "name": "Nivedita (Maya 2, local, female)"},
}
ACRONYMS_HI = {"UPSC": "यूपीएससी", "GS": "जीएस", "RBI": "आरबीआई", "ISRO": "इसरो", "GDP": "जीडीपी", "PIB": "पीआईबी",
               "PRS": "पीआरएस", "GST": "जीएसटी", "UPI": "यूपीआई", "NITI": "नीति", "SEBI": "सेबी", "IMF": "आईएमएफ", "UN": "यूएन",
               "WHO": "डब्ल्यूएचओ", "NASA": "नासा", "DRDO": "डीआरडीओ", "CPI": "सीपीआई", "MPC": "एमपीसी", "PSLV": "पीएसएलवी",
               "GSLV": "जीएसएलवी", "COP": "कॉप", "G": "जी"}
LETTERS_HI = "ए बी सी डी ई एफ जी एच आई जे के एल एम एन ओ पी क्यू आर एस टी यू वी डब्ल्यू एक्स वाई ज़ेड".split()
BANNED = [r"\bAI\b", r"\bA\.I\.", r"artificial intelligence", r"\bbots?\b", r"बॉट", r"\bgenerated\b", r"\btoppers?\b",
          r"टॉपर", r"\branks?\b", r"रैंक", r"दिन बा[कक़]ी", r"last chance", r"आख़िरी मौक़?ा", r"आखिरी मौक़?ा", r"एआई",
          r"\bhistoric\b", r"\bshocking\b", r"\bcontroversial\b", r"ऐतिहासिक", r"चौंकाने वाल", r"विवादित"]
LBL = {
    "hi": {"brand": "आज की चाय", "story": "ख़बर", "remember": "याद रखने वाली बात", "upsc": "UPSC कनेक्शन", "yesterday": "कल का जवाब",
           "quiz": "आज का सवाल", "answer": "जवाब कल सुबह", "free": "आज के 3 सवाल ऐप में हैं, मुफ़्त", "see": "कल सुबह फिर चाय पर",
           "opts": "ए बी सी डी".split()},
    "en": {"brand": "Aaj ki Chai", "story": "Story", "remember": "Remember", "upsc": "UPSC connection", "yesterday": "Yesterday's answer",
           "quiz": "Today's question", "answer": "Answer tomorrow morning", "free": "Today's 3 questions are in the app, free",
           "see": "See you tomorrow over chai", "opts": "A B C D".split()},
}
MONTHS_HI = "जनवरी फ़रवरी मार्च अप्रैल मई जून जुलाई अगस्त सितंबर अक्टूबर नवंबर दिसंबर".split()
MONTHS_EN = "January February March April May June July August September October November December".split()
NORMAL = dict(bg=(42, 27, 18), panel=(66, 44, 30), accent=(224, 138, 85), pill=(200, 105, 58), text=(255, 246, 236), dim=(214, 190, 170))
SERIOUS = dict(bg=(30, 30, 34), panel=(50, 50, 56), accent=(240, 240, 244), pill=(84, 84, 94), text=(245, 245, 248), dim=(178, 178, 186))


def die(msg):
    print("\nSTOPPED: " + msg); sys.exit(1)


def load_today(p):
    t = p.read_text()
    m = re.search(r"```(?:json)?\s*(\{.*\})\s*```", t, re.S)
    t = m.group(1) if m else t[t.find("{"): t.rfind("}") + 1]
    try: return json.loads(t)
    except json.JSONDecodeError as e: die(f"today.json is not valid JSON ({e}). Ask the chat tool to 'return only the JSON block again'.")


DEV_DIGITS = str.maketrans("०१२३४५६७८९", "0123456789")


def squash(t):
    return re.sub(r"[\s\"'“”‘’()\[\],.;:!?।—–\-*•]+", "", t.translate(DEV_DIGITS)).lower().replace("़", "")


def found_in(line, cards):
    a, b = squash(line), squash(cards)
    if not a: return False
    if a in b: return True
    sm = difflib.SequenceMatcher(None, a, b, autojunk=False)
    longest = sm.find_longest_match(0, len(a), 0, len(b)).size
    return longest >= 0.6 * len(a) and sum(x.size for x in sm.get_matching_blocks()) >= 0.92 * len(a)


def digits(t):
    t = re.sub(r"\bGS\s?-?\d\b|जीएस\s?\d", " ", t.translate(DEV_DIGITS))
    return [n.replace(",", "") for n in re.findall(r"\d+(?:,\d{2,3})*(?:\.\d+)?", t)]


def roman(s):
    v = {"I": 1, "V": 5, "X": 10, "L": 50}; n = 0
    for a, b in zip(s, s[1:] + " "): n += -v[a] if b != " " and v[b] > v[a] else v[a]
    return n


def walk(o,skip=("fact_table", "pronunciation", "self_check")):
    if isinstance(o, str): yield o
    elif isinstance(o, list):
        for x in o: yield from walk(x, skip)
    elif isinstance(o, dict):
        for k, v in o.items():
            if k not in skip: yield from walk(v, skip)


def spoken_parts(d, L):
    """The parts the narrator reads, in order: (kind, display text, extra)."""
    parts = [("open", d["cold_open"][L], None)]
    ya = ((d.get("yesterday_answer") or {}).get(L) or "").strip()
    if ya: parts.append(("yesterday", ya, None))
    for i, s in enumerate(d["stories"], 1): parts.append(("story", s[f"script_{L}"], i))
    q = d["quiz"]
    say = q[f"question_{L}"] + " " + " ".join(f"{LBL[L]['opts'][k]}: {o}." for k, o in enumerate(q[f"options_{L}"])) + " " + LBL[L]["answer"] + "।" if L == "hi" else \
        q[f"question_{L}"] + " " + " ".join(f"{LBL[L]['opts'][k]}: {o}." for k, o in enumerate(q[f"options_{L}"])) + " " + LBL[L]["answer"] + "."
    parts.append(("quiz", say, None))
    parts.append(("signoff", d[f"sign_off_{L}"], None))
    return parts


def checks(d, cards, langs, allow):
    stop, warn = [], []
    for k in ("cold_open", "stories", "quiz", "fact_table"):
        if k not in d: stop.append(f"'{k}' is missing from today.json.")
    if stop: return stop, warn
    if not 1 <= len(d["stories"]) <= 3: stop.append(f"Expected 3 stories, got {len(d['stories'])}.")
    # 1. every fact must come from a card
    for f in d["fact_table"]:
        if not found_in(f.get("card_line", ""), cards):
            stop.append(f"Fact not found in the cards: \"{f.get('fact')}\" (card line given: \"{f.get('card_line')}\")")
    # 2. every number said or shown must be in the cards
    card_nums = set(digits(cards)) | {str(roman(m)) for m in re.findall(r"\b(?:Part|Schedule|Chapter|Article)\s+([IVXL]+)(?=[A-Z]?\b)", cards)}
    for L in langs:
        q = d["quiz"]   # the wrong options are wrong on purpose; only the right one must come from a card
        shown = [d["cold_open"][L], d["cold_open"].get(f"big_text_{L}", d["cold_open"].get("big_text", "")), q[f"question_{L}"], q[f"options_{L}"][q["answer_index"]]]
        for s in d["stories"]:
            shown += [s[f"script_{L}"], s[f"headline_{L}"], s["remember"][L]] + [sc.get(f"on_screen_{L}", "") for sc in s.get("scenes", [])]
        for n in sorted(set(digits(" ".join(shown))) - card_nums - {"1", "2", "3"}, key=len):
            stop.append(f"Number {n} ({L}) is not in the cards. Check it, or remove it from the script.")
    # 3. words we never use
    text = "\n".join(walk(d))
    for b in BANNED:
        for m in re.finditer(b, text, re.I if b.isascii() else 0):
            if m.group(0).lower() not in allow: stop.append(f"Word not allowed: \"{m.group(0)}\" (in: …{text[max(0, m.start() - 40): m.end() + 40]}…)")
    # 4. serious stories stay plain
    for i, s in enumerate(d["stories"], 1):
        if s.get("tone") == "serious":
            if any("!" in x for x in walk(s)): stop.append(f"Story {i} is serious but has an exclamation mark.")
            emoji = re.findall(r"[\U0001F000-\U0001FAFF☀-➿]", " ".join(walk(d.get("posts") or {})))
            if emoji: stop.append(f"Story {i} is serious, so the posts carry no emoji (found {' '.join(set(emoji))}).")
    # 5. length
    if "hi" in langs:
        n = sum(len(t.split()) for _, t, _ in spoken_parts(d, "hi"))
        if n > 250: warn.append(f"The Hindi script is {n} words (aim for 230 or fewer); the video will run long.")
    for k in ("x_hi", "x_en"):
        x = (d.get("posts") or {}).get(k, "")
        if len(x) + 24 > 280: warn.append(f"posts.{k} is {len(x)} characters; with the link it is over X's 280.")
    return stop, warn


# ---------------------------------------------------------------- speech text and number check

def spoken(text, L, prons):
    t = text
    for p in prons:
        if p.get("word") and p.get("say_as") and L == "hi": t = t.replace(p["word"], p["say_as"])
    if L == "hi":
        t = speak.hindi(t)
        for k, v in sorted(ACRONYMS_HI.items(), key=lambda kv: -len(kv[0])): t = re.sub(rf"(?<![A-Za-z]){k}(?![A-Za-z])", v, t)
        t = re.sub(r"(?<![A-Za-z])[A-Z](?![A-Za-z])", lambda m: LETTERS_HI[ord(m.group(0)) - 65], t)   # 51A -> इक्यावन ए
        return t
    return speak.english(t)


def _nh(t): return t.replace("़", "").replace("ँ", "ं").replace("ः", "ह")


HINUM = {_nh(w) for w in speak.HI} | {"सौ", "हजार", "लाख", "करोड", "दशमलव", "डेढ", "ढाई", "छः"}


def num_phrases(text, L):
    """Runs of number words, in order. Digits are written out first, so '2023' and 'दो हज़ार तेईस' compare equal."""
    t = text.translate(DEV_DIGITS)
    if L == "hi":
        t = _nh(re.sub(r"\d+(?:,\d{2,3})*(?:\.\d+)?", lambda m: " " + speak.hi_num(m.group(0)) + " ", t))
        out, cur = [], []
        for w in re.findall(r"[ऀ-ॣ०-ॿ]+|[A-Za-z]+", t):
            w2 = w if w in HINUM else re.sub(r"(वें|वां|वीं|वी|वे|वा)$", "", w)
            if w2 in HINUM: cur.append(w2)
            elif cur: out.append(" ".join(cur)); cur = []
        if cur: out.append(" ".join(cur))
        small = {_nh(x) for x in speak.HI[:10]} | {"छः"}     # one to nine alone are everyday words ("एक नंबर"); not checked
        return [p for p in out if " " in p or p not in small]
    small = "zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen seventeen eighteen nineteen twenty".split()
    t = re.sub(r"\b(" + "|".join(small) + r")\b", lambda m: str(small.index(m.group(1).lower())), t, flags=re.I)   # the checker writes "ten"
    return [n for n in digits(t) if len(n) > 1 or n not in "0123456789"]


def fold(w):
    """Spelling the Hindi checkers differ on (बयालिसवें / बयालीसवें): nukta, chandrabindu, long and short vowels."""
    return w.replace("़", "").replace("ँ", "ं").replace("ी", "ि").replace("ू", "ु")


def numbers_ok(expected_spoken, heard, L):
    if L == "hi":   # write each heard word the way the script spells it, when only the spelling differs
        canon = {fold(w): w for w in re.findall(r"\S+", expected_spoken)}
        heard = " ".join(canon.get(fold(w), w) for w in heard.split())
    exp = num_phrases(expected_spoken, L)
    got = num_phrases(heard, L)
    missing = []
    for p in exp:
        if p in got: got.remove(p)
        else: missing.append(p)
    return missing


# ---------------------------------------------------------------- voice

def fish_curl(text, v, dest):
    body = json.dumps({"text": text, "reference_id": v["id"], "format": "mp3", "mp3_bitrate": 128,
                       "prosody": {"speed": v.get("speed", 0.95)}, "normalize": True, "latency": "normal"})
    hdr = f"Authorization: Bearer {prov.key('fish-audio')}\nContent-Type: application/json\nmodel: {prov.FISH_MODEL}\n"
    for _ in range(4):
        r = subprocess.run(["curl", "-4", "-s", "-m", "180", "-H", "@-", "--data-binary", body, "-o", str(dest),
                            "https://api.fish.audio/v1/tts"], input=hdr, capture_output=True, text=True)
        if r.returncode == 0 and dest.exists() and dest.stat().st_size > 2000: return
    raise RuntimeError("Fish (curl) failed")


def eleven_left():
    r = json.loads(urllib.request.urlopen(urllib.request.Request("https://api.elevenlabs.io/v1/user/subscription",
                   headers={"xi-api-key": prov.key("elevenlabs")}), timeout=30).read())
    return r["character_limit"] - r["character_count"]


STUDIO = Path.home() / "AspiranStudio"
_maya = None


def maya_tts(text, v, L, dest):
    """Local Maya 2 through the Aspiran Studio kit. The model loads once per run and stays loaded for every part."""
    global _maya
    if _maya is None:
        py, srv = STUDIO / ".venv/bin/python", STUDIO / "lib/aspiran_tts_server.py"
        if not py.exists() or not srv.exists():
            raise RuntimeError("Maya needs the Aspiran Studio kit (~/AspiranStudio). Install it, or use --voice sumeet.")
        env = dict(__import__("os").environ)
        cfg = STUDIO / "config.env"
        drive = re.search(r'^ASPIRAN_DRIVE="([^"]+)"', cfg.read_text(), re.M) if cfg.exists() else None
        if drive:
            if not Path(drive.group(1)).is_dir():
                raise RuntimeError(f"Plug in the external drive {drive.group(1)} (Maya lives there), then run again.")
            env["HF_HOME"] = f"{drive.group(1)}/AspiranStudio/hf"
        print("  loading Maya (about a minute)...", flush=True)
        _maya = subprocess.Popen([str(py), str(srv)], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True, env=env)
        if not json.loads(_maya.stdout.readline() or '{"ok": false}').get("ok"):
            raise RuntimeError("Maya did not start; run  narrate \"test\" --lang hi  to see why.")
    _maya.stdin.write(json.dumps({"text": text, "voice": v["id"], "lang": L, "out": str(dest)}, ensure_ascii=False) + "\n")
    _maya.stdin.flush()
    r = json.loads(_maya.stdout.readline() or '{"ok": false, "error": "Maya stopped"}')
    if not r.get("ok"): raise RuntimeError(f"Maya failed: {r.get('error')}")


def hear(path, L):
    """Hear a take back. Hindi: IndicConformer on this Mac (free, from the Aspiran Studio kit). English, or if the kit
    is missing: Fish speech-to-text (paid, a fraction of a rupee per part)."""
    py, m = STUDIO / ".venv/bin/python", STUDIO / "models/indicconformer-hi"
    if L == "hi" and py.exists() and (m / "model.int8-matmul.onnx").exists():
        import tempfile
        with tempfile.TemporaryDirectory() as d:
            subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", str(path), "-ac", "1", "-ar", "16000", f"{d}/in.wav"], check=True)
            r = subprocess.run([str(py), str(STUDIO / "lib/aspiran_transcribe_hi.py"), "--audio", f"{d}/in.wav", "--out", f"{d}/o",
                                "--model-dir", str(m), "--vad", str(STUDIO / "models/silero_vad.onnx")], capture_output=True, text=True)
            if r.returncode == 0: return " ".join(Path(f"{d}/o.txt").read_text().split())
    return prov.fish_asr(str(path), L)


def tts(v, text, L, dest):
    if v["provider"] == "maya":
        maya_tts(text, v, L, dest)
    elif v["provider"] == "fish":
        try: prov.fish_tts(text, L, v["id"], str(dest), speed=v.get("speed", 0.95))
        except RuntimeError: fish_curl(text, v, dest)
    else:
        b = prov.post(f"https://api.elevenlabs.io/v1/text-to-speech/{v['id']}?output_format=mp3_44100_128",
                      {"xi-api-key": prov.key("elevenlabs"), "Content-Type": "application/json"},
                      {"text": text, "model_id": "eleven_multilingual_v2", "language_code": L,
                       "voice_settings": {"stability": 0.5, "similarity_boost": 0.8, "style": 0.2}}, raw=True)
        dest.write_bytes(b)
    for f in dest.parent.glob(dest.name + ".stt.*"): f.unlink()


def seconds(p):
    return float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(p)],
                                capture_output=True, text=True).stdout.strip())


def record(parts, L, v, out, prons):
    out.mkdir(parents=True, exist_ok=True)
    cp = out / "check.json"; check = json.loads(cp.read_text()) if cp.exists() else {}
    need = 0.78 if L == "hi" else 0.86
    for i, (kind, text, _) in enumerate(parts, 1):
        dest = out / f"{i:02d}.mp3"; say = spoken(text, L, prons)
        c = check.get(str(i), {})
        if dest.exists() and c.get("say") == say and c.get("voice") == v["name"]:      # kept take: check it again with today's rules
            c["numbers_not_heard"] = numbers_ok(say, c["heard"], L); c["ok"] = c["score"] >= need and not c["numbers_not_heard"]
            continue
        best = None
        for n in range(3):
            tmp = out / f"{i:02d}.t{n}.mp3"
            tts(v, say, L, tmp)
            try: heard = hear(tmp, L)
            except Exception as e: heard = f"(checker failed: {e})"
            for f in out.glob(tmp.name + ".stt.*"): f.unlink()
            sc = round(build.score(text, heard, L), 3); miss = numbers_ok(say, heard, L)
            rank = (not miss, sc)
            if not best or rank > best["rank"]: best = {"tmp": tmp, "score": sc, "heard": heard, "missing": miss, "rank": rank, "takes": n + 1}
            if sc >= need and not miss: break
        shutil.copy(best["tmp"], dest)
        for f in out.glob(f"{i:02d}.t*.mp3"): f.unlink()
        check[str(i)] = {"kind": kind, "text": text, "say": say, "voice": v["name"], "score": best["score"], "heard": best["heard"],
                         "numbers_not_heard": best["missing"], "takes": best["takes"],
                         "ok": best["score"] >= need and not best["missing"]}
        cp.write_text(json.dumps(check, ensure_ascii=False, indent=1))
        flag = "" if check[str(i)]["ok"] else "   <- listen to this part"
        print(f"  {L} part {i:02d} ({kind}): words {best['score']}, numbers {'ok' if not best['missing'] else 'NOT HEARD: ' + ', '.join(best['missing'])}{flag}", flush=True)
    cp.write_text(json.dumps(check, ensure_ascii=False, indent=1))
    return check


# ---------------------------------------------------------------- drawing (macOS draws the text, so Devanagari joins properly)

import AppKit, Foundation  # noqa: E402

FONT = {"r": "KohinoorDevanagari-Regular", "m": "KohinoorDevanagari-Medium", "s": "KohinoorDevanagari-Semibold", "b": "KohinoorDevanagari-Bold"}


def nsc(c):
    return AppKit.NSColor.colorWithCalibratedRed_green_blue_alpha_(c[0] / 255, c[1] / 255, c[2] / 255, c[3] if len(c) > 3 else 1)


class Card:
    def __init__(self, bg):
        self.rep = AppKit.NSBitmapImageRep.alloc().initWithBitmapDataPlanes_pixelsWide_pixelsHigh_bitsPerSample_samplesPerPixel_hasAlpha_isPlanar_colorSpaceName_bytesPerRow_bitsPerPixel_(
            None, W, H, 8, 4, True, False, AppKit.NSDeviceRGBColorSpace, 0, 0)
        AppKit.NSGraphicsContext.saveGraphicsState()
        AppKit.NSGraphicsContext.setCurrentContext_(AppKit.NSGraphicsContext.graphicsContextWithBitmapImageRep_(self.rep))
        self.rect(0, 0, W, H, bg)

    def rect(self, x, y, w, h, fill=None, r=0, stroke=None, lw=4):
        p = AppKit.NSBezierPath.bezierPathWithRoundedRect_xRadius_yRadius_(Foundation.NSMakeRect(x, H - y - h, w, h), r, r)
        if fill: nsc(fill).setFill(); p.fill()
        if stroke: nsc(stroke).setStroke(); p.setLineWidth_(lw); p.stroke()

    def oval(self, cx, cy, r, fill=None, stroke=None, lw=4):
        p = AppKit.NSBezierPath.bezierPathWithOvalInRect_(Foundation.NSMakeRect(cx - r, H - cy - r, 2 * r, 2 * r))
        if fill: nsc(fill).setFill(); p.fill()
        if stroke: nsc(stroke).setStroke(); p.setLineWidth_(lw); p.stroke()

    def line(self, x1, y1, x2, y2, color, lw=6):
        p = AppKit.NSBezierPath.bezierPath(); p.moveToPoint_((x1, H - y1)); p.lineToPoint_((x2, H - y2))
        nsc(color).setStroke(); p.setLineWidth_(lw); p.stroke()

    @staticmethod
    def _attr(s, size, weight, color, align):
        para = AppKit.NSMutableParagraphStyle.alloc().init()
        para.setAlignment_({"c": AppKit.NSTextAlignmentCenter, "l": AppKit.NSTextAlignmentLeft, "r": AppKit.NSTextAlignmentRight}[align])
        para.setLineHeightMultiple_(1.02)
        return AppKit.NSAttributedString.alloc().initWithString_attributes_(s, {
            AppKit.NSFontAttributeName: AppKit.NSFont.fontWithName_size_(FONT[weight], size),
            AppKit.NSForegroundColorAttributeName: nsc(color), AppKit.NSParagraphStyleAttributeName: para})

    def measure(self, s, size, weight, w):
        b = self._attr(s, size, weight, (0, 0, 0), "c").boundingRectWithSize_options_(
            Foundation.NSMakeSize(w, 6000), AppKit.NSStringDrawingUsesLineFragmentOrigin)
        widest = max((self._attr(word, size, weight, (0, 0, 0), "c").size().width for word in s.split()), default=0)
        return b.size.height, max(b.size.width, widest)

    def fit(self, s, size, weight, w, maxh, minsize=28):
        while size > minsize:
            h, ww = self.measure(s, size, weight, w)
            if h <= maxh and ww <= w: break
            size -= 4
        return size

    def text(self, s, x, y, w, size, weight="s", color=(255, 255, 255), align="c", maxh=None, valign="top"):
        if maxh: size = self.fit(s, size, weight, w, maxh)
        h = self.measure(s, size, weight, w)[0]
        if valign == "mid": y = y - h / 2
        self._attr(s, size, weight, color, align).drawWithRect_options_(Foundation.NSMakeRect(x, H - y - h, w, h),
                                                                         AppKit.NSStringDrawingUsesLineFragmentOrigin)
        return h

    def pill(self, s, x, y, size, fill, color, align="l"):
        w = self._attr(s, size, "s", color, "c").size().width + 56; h = size * 1.75
        if align == "r": x = x - w
        elif align == "c": x = x - w / 2
        self.rect(x, y, w, h, fill, r=h / 2)
        self.text(s, x, y + h / 2, w, size, "s", color, "c", valign="mid")
        return w

    def save(self, path):
        AppKit.NSGraphicsContext.restoreGraphicsState()
        self.rep.representationUsingType_properties_(AppKit.NSBitmapImageFileTypePNG, None).writeToFile_atomically_(str(path), False)


def date_label(date, L):
    y, m, dd = (int(x) for x in date.split("-"))
    return f"{dd} {MONTHS_HI[m - 1]} {y}" if L == "hi" else f"{dd} {MONTHS_EN[m - 1]} {y}"


TOP, BOT = 300, 1290          # content area; the top 260px and the bottom 330px are kept clear of the platforms' buttons


def frame(vis, caption, L, date, pal, dest):
    c = Card(pal["bg"])
    c.pill(LBL[L]["brand"], 60, 150, 36, pal["pill"], pal["text"])
    right = f"{LBL[L]['story']} {vis['n']}/{vis['of']}" if vis.get("n") else date_label(date, L)
    c.text(right, 540, 160, 480, 34, "m", pal["dim"], "r")
    draw_visual(c, vis, L, pal)
    if caption:
        size = c.fit(caption, 54, "s", 900, 200)
        h = c.measure(caption, size, "s", 900)[0]
        c.rect(60, 1440 - h / 2 - 26, 960, h + 52, pal["panel"] + (0.94,), r=28)
        c.text(caption, 90, 1440, 900, size, "s", pal["text"], "c", valign="mid")
    c.text("aspiran.in", 0, 1612, W, 32, "r", pal["dim"], "c")
    c.save(dest)


def draw_visual(c, v, L, pal):
    t, A, T, D = v["type"], pal["accent"], pal["text"], pal["dim"]
    mid = (TOP + BOT) / 2
    if t == "open":
        c.text(v["big"], 60, mid - 60, 960, 190, "b", A, "c", maxh=420, valign="mid")
        c.text(v["sub"], 90, mid + 220, 900, 50, "m", T, "c", maxh=220)
        return
    if t == "label":
        c.text(v["label"], 60, TOP + 40, 960, 44, "s", A, "c")
        c.text(v["body"], 90, mid + 30, 900, 70, "b", T, "c", maxh=700, valign="mid")
        return
    if t == "quiz":
        c.text(LBL[L]["quiz"], 60, TOP, 960, 44, "s", A, "c")
        hq = c.text(v["q"], 80, TOP + 80, 920, 58, "b", T, "c", maxh=330)
        y = TOP + 120 + hq
        for k, o in enumerate(v["opts"]):
            c.rect(100, y, 880, 108, pal["panel"], r=24)
            c.text("ABCD"[k], 130, y + 54, 70, 46, "b", A, "c", valign="mid")
            c.text(o, 220, y + 54, 730, 44, "s", T, "l", maxh=96, valign="mid")
            y += 128
        c.text(LBL[L]["answer"], 60, min(y + 20, BOT - 40), 960, 40, "m", D, "c")
        return
    if t == "signoff":
        c.text(LBL[L]["free"], 80, mid - 170, 920, 74, "b", T, "c", maxh=320, valign="mid")
        c.text("aspiran.in", 60, mid + 60, 960, 96, "b", A, "c", valign="mid")
        c.text(LBL[L]["see"], 60, mid + 200, 960, 46, "m", D, "c", valign="mid")
        return
    if t == "remember":
        c.text(LBL[L]["remember"], 60, TOP + 60, 960, 44, "s", D, "c")
        c.text(v["big"], 60, mid - 20, 960, 170, "b", A, "c", maxh=420, valign="mid")
        c.pill(f"{LBL[L]['upsc']}: {v['upsc']}", 540, BOT - 150, 36, pal["panel"], T, "c")
        return
    # story scenes: the headline sits on top; the scene's words in the middle
    c.text(v["headline"], 70, TOP, 940, 50, "s", D, "c", maxh=150)
    words = v.get("on") or v["headline"]
    if t == "number":
        c.text(words, 60, mid + 40, 960, 230, "b", A, "c", maxh=520, valign="mid")
    elif t == "compare":
        bits = [b.strip() for b in re.split(r"\s+(?:vs\.?|बनाम)\s+|\s*\|\s*|\s*↔\s*", words) if b.strip()]
        if len(bits) >= 2:
            for k, b in enumerate(bits[:2]):
                c.rect(70 + k * 480, mid - 200, 460, 420, pal["panel"], r=30)
                c.text(b, 95 + k * 480, mid + 10, 410, 70, "b", A if k == 0 else T, "c", maxh=380, valign="mid")
        else:
            c.text(words, 60, mid + 40, 960, 96, "b", T, "c", maxh=600, valign="mid")
    elif t == "timeline":
        bits = [b.strip() for b in re.split(r"\s*(?:→|->|\||;|,)\s*", words) if b.strip()][:4]
        n = len(bits); y0 = mid - (n - 1) * 95 + 40
        c.line(200, y0, 200, y0 + (n - 1) * 190, D, 6)
        for k, b in enumerate(bits):
            c.oval(200, y0 + k * 190, 22, A)
            c.text(b, 260, y0 + k * 190, 760, 60, "b", T, "l", maxh=170, valign="mid")
    elif t == "map":      # schematic only: a place marker, no outlines and no borders
        for r in (300, 210, 120): c.oval(540, mid + 20, r, None, pal["panel"], 5)
        c.oval(540, mid + 20, 34, A)
        c.text(words, 60, mid + 380, 960, 64, "b", T, "c", maxh=200, valign="mid")
    elif t == "quote":
        c.text("“", 60, mid - 230, 960, 220, "b", A, "c", valign="mid")
        c.text(words, 90, mid + 60, 900, 70, "s", T, "c", maxh=560, valign="mid")
    else:                 # title, icon and anything else
        c.oval(540, mid - 190, 70, None, A, 8)
        c.text(words, 60, mid + 80, 960, 92, "b", T, "c", maxh=560, valign="mid")


# ---------------------------------------------------------------- timeline and video

def chunks(text, most=34):
    out, cur = [], ""
    for w in text.split():
        t = (cur + " " + w).strip()
        if cur and (len(t) > most or re.search(r"[।.?!:]$", cur)): out.append(cur); cur = w
        else: cur = t
    if cur: out.append(cur)
    return out


def timeline(d, L, parts, durs):
    """[(t0, t1, visual)], [(t0, t1, caption)] for the whole video."""
    vis, caps = [], []
    serious_day = sum(s.get("tone") == "serious" for s in d["stories"]) >= 2
    t = LEAD
    big = d["cold_open"].get(f"big_text_{L}") or d["cold_open"].get("big_text") or ""
    if L == "en" and re.search(r"[\u0900-\u097F]", big): big = ""          # an old-style single big_text in Hindi
    first = {"type": "open", "big": big or LBL[L]["brand"], "sub": d["cold_open"][L], "tone": "normal"}
    vis.append((0, LEAD, first))
    for (kind, text, n), dur in zip(parts, durs):
        slot = dur + GAP
        if kind == "open": vis.append((t, t + slot, first))
        elif kind == "yesterday": vis.append((t, t + slot, {"type": "label", "label": LBL[L]["yesterday"], "body": text}))
        elif kind == "quiz": vis.append((t, t + slot, {"type": "quiz", "q": d["quiz"][f"question_{L}"], "opts": d["quiz"][f"options_{L}"]}))
        elif kind == "signoff": vis.append((t, t + slot + TAIL, {"type": "signoff"}))
        else:
            s = d["stories"][n - 1]; tone = s.get("tone", "normal")
            scenes = s.get("scenes") or [{"seconds": 1, "type": "title"}]
            w = sum(max(0.5, float(sc.get("seconds", 3))) for sc in scenes); x = t
            for sc in scenes:
                dt = slot * 0.72 * max(0.5, float(sc.get("seconds", 3))) / w
                vis.append((x, x + dt, {"type": sc.get("type", "title").split("|")[0].strip(), "on": sc.get(f"on_screen_{L}", ""),
                                        "headline": s[f"headline_{L}"], "n": n, "of": len(d["stories"]), "tone": tone}))
                x += dt
            vis.append((x, t + slot, {"type": "remember", "big": s["remember"][L], "upsc": s["upsc_connection"][L], "n": n,
                                      "of": len(d["stories"]), "tone": tone}))
        cs = chunks(text); total = sum(len(c) + 3 for c in cs); x = t + 0.05; span = max(0.5, dur - 0.15)
        for c in cs:
            dt = span * (len(c) + 3) / total; caps.append((x, x + dt, c)); x += dt
        t += slot
    for v in vis:
        v[2].setdefault("tone", "normal"); v[2]["serious_day"] = serious_day
    return vis, caps, t + TAIL


def srt_time(t):
    return f"{int(t // 3600):02d}:{int(t % 3600 // 60):02d}:{int(t % 60):02d},{int(round(t % 1 * 1000)) % 1000:03d}"


def render(d, L, parts, audio_dir, out, date):
    durs = [seconds(audio_dir / f"{i:02d}.mp3") for i in range(1, len(parts) + 1)]
    vis, caps, total = timeline(d, L, parts, durs)
    fr = out / "frames"; shutil.rmtree(fr, ignore_errors=True); fr.mkdir(parents=True)
    cuts = sorted({round(x, 3) for a, b, _ in vis for x in (a, b)} | {round(x, 3) for a, b, _ in caps for x in (a, b)} | {0, round(total, 3)})
    lines, made, prev = [], {}, None
    for a, b in zip(cuts, cuts[1:]):
        if b - a < 0.01: continue
        m = (a + b) / 2
        vi = next((k for k, (x, y, _) in enumerate(vis) if x <= m < y), len(vis) - 1)
        ci = next((k for k, (x, y, _) in enumerate(caps) if x <= m < y), None)
        key = (vi, ci)
        if key not in made:
            v = vis[vi][2]
            pal = SERIOUS if v.get("tone") == "serious" or v.get("serious_day") else NORMAL
            made[key] = fr / f"f{len(made):03d}.png"
            frame(v, caps[ci][2] if ci is not None else None, L, date, pal, made[key])
        if prev == key: lines[-1][1] += b - a
        else: lines.append([made[key], b - a]); prev = key
    lst = out / "frames.txt"
    lst.write_text("".join(f"file '{p}'\nduration {dt:.3f}\n" for p, dt in lines) + f"file '{lines[-1][0]}'\n")
    # audio: lead, each part followed by a short pause, then the tail
    wavs = []
    sil = out / "sil.wav"
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "lavfi", "-i", "anullsrc=r=44100:cl=mono", "-t", str(LEAD), sil], check=True)
    wavs.append(sil)
    for i, dur in enumerate(durs, 1):
        w = out / f"a{i:02d}.wav"; pad = GAP + (TAIL if i == len(durs) else 0)
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", audio_dir / f"{i:02d}.mp3", "-ar", "44100", "-ac", "1",
                        "-af", f"apad=pad_dur={pad}", w], check=True)
        wavs.append(w)
    alist = out / "audio.txt"; alist.write_text("".join(f"file '{w}'\n" for w in wavs))
    name = f"aaj-ki-chai-{date}.{L}"
    mp4 = out / f"{name}.mp4"
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "concat", "-safe", "0", "-i", lst, "-f", "concat", "-safe", "0", "-i", alist,
                    "-vf", "fps=30,format=yuv420p", "-c:v", "libx264", "-preset", "medium", "-crf", "20", "-c:a", "aac", "-b:a", "160k",
                    "-af", "loudnorm=I=-16:TP=-1.5:LRA=11", "-shortest", "-movflags", "+faststart", mp4], check=True)
    (out / f"{name}.srt").write_text("".join(f"{k}\n{srt_time(a)} --> {srt_time(b)}\n{c}\n\n" for k, (a, b, c) in enumerate(caps, 1)))
    shutil.copy(made[(0, None)], out / f"{name}.poster.png")
    for f in [*wavs, lst, alist]: f.unlink()
    shutil.rmtree(fr)
    return mp4, seconds(mp4)


def posts_md(d, date):
    p = d.get("posts") or {}
    link = f"https://aspiran.in/?utm_source=x&utm_medium=social&utm_campaign=aaj-ki-chai-{date}"
    out = [f"# आज की चाय, {date_label(date, 'hi')}: posts\n", "## Title options (YouTube Shorts)\n"]
    out += [f"- {t}" for t in d.get("title_options_hi", [])]
    out += ["", "## X (Hindi), post with the video\n", p.get("x_hi", ""), "", link, "",
            "## X (English thread)\n", p.get("x_en", ""), "", link.replace("utm_source=x", "utm_source=x-en"), "",
            "## YouTube description\n", p.get("youtube_description_hi", ""), "", link.replace("utm_source=x", "utm_source=youtube"), "",
            "## Instagram caption\n", p.get("instagram_caption_hi", ""), "", "(link in bio: aspiran.in)", "",
            "## Telegram\n", p.get("telegram_hi", ""), "", link.replace("utm_source=x", "utm_source=telegram"), "",
            "## Quiz answer (post tomorrow morning)\n",
            f"{d['quiz']['question_hi']}\nजवाब: {d['quiz']['options_hi'][d['quiz']['answer_index']]}. {d['quiz'].get('explain_hi', '')}", ""]
    return "\n".join(out)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("folder"); ap.add_argument("--lang", default="hi", choices=["hi", "en", "both"])
    ap.add_argument("--voice", help="ahana | siddhant (Maya, local) or shilpa | narrator | sumeet (Hindi); "
                                    "nivedita | siddhant (Maya) or fish-en | sumeet (English)")
    ap.add_argument("--check-only", action="store_true")
    ap.add_argument("--accept", action="store_true", help="make the video even if a part's numbers were not heard back clearly")
    ap.add_argument("--allow-word", action="append", default=[], help="a banned word that is today's actual news (e.g. AI policy)")
    a = ap.parse_args()
    folder = Path(a.folder).resolve(); date = folder.name
    if not re.fullmatch(r"\d{4}-\d\d-\d\d", date): die("The folder name must be the date, like content/news-video/2026-12-05.")
    if not (folder / "cards.txt").exists() or not (folder / "today.json").exists():
        folder.mkdir(parents=True, exist_ok=True)
        (folder / "cards.txt").exists() or (folder / "cards.txt").write_text("")
        die(f"Put the 3 cards in {folder / 'cards.txt'} and the chat tool's answer in {folder / 'today.json'}, then run again.")
    cards = (folder / "cards.txt").read_text()
    if len(cards.strip()) < 100: die("cards.txt is empty. Paste the 3 Chai cards (with their source lines) into it.")
    d = load_today(folder / "today.json")
    langs = ["hi", "en"] if a.lang == "both" else [a.lang]
    stop, warn = checks(d, cards, langs, {w.lower() for w in a.allow_word})
    print(f"Checks for {date}: {len(d['fact_table'])} facts, {len(d['stories'])} stories")
    for w in warn: print("  note: " + w)
    for s in stop: print("  STOP: " + s)
    if stop: die("fix the lines above (in today.json, or ask the chat tool to fix them), then run again. Nothing was recorded.")
    print("  all checks passed")
    (folder / "posts.md").write_text(posts_md(d, date))
    if a.check_only: return
    pick = json.loads((NEWS / "voice.json").read_text()) if (NEWS / "voice.json").exists() else {"hi": "sumeet", "hi_fallback": "narrator", "en": "fish-en"}
    report = [f"# आज की चाय, {date}: report\n"]
    for L in langs:
        v = VOICES[a.voice or pick.get(L, "sumeet" if L == "hi" else "fish-en")]
        parts = spoken_parts(d, L); prons = d.get("pronunciation") or []
        if v["provider"] == "eleven":
            need = sum(len(spoken(t, L, prons)) for _, t, _ in parts) * 1.6
            try: left = eleven_left()
            except Exception: left = 0
            if left < need:
                v = VOICES[pick.get(f"{L}_fallback", "narrator" if L == "hi" else "fish-en")]
                print(f"  ElevenLabs has {left} characters left this month (need about {int(need)}); using {v['name']} instead.")
        print(f"Recording {L} with {v['name']}")
        out = folder / "out" / L
        check = record(parts, L, v, out / "audio", prons)
        bad = [k for k, c in check.items() if not c["ok"]]
        report += [f"## {L}: {v['name']}\n"] + [
            f"- part {k} ({c['kind']}): words {c['score']}, numbers {'ok' if not c['numbers_not_heard'] else 'not heard: ' + ', '.join(c['numbers_not_heard'])}, takes {c['takes']}"
            for k, c in check.items()]
        if bad and not a.accept:
            (folder / "report.md").write_text("\n".join(report) + "\n")
            die(f"parts {', '.join(bad)} ({L}) didn't come back clearly (see report.md). Listen to them in {out / 'audio'}; "
                "if they sound right, run again with --accept. To retake one, delete its .mp3 and run again.")
        mp4, secs = render(d, L, parts, out / "audio", out, date)
        report.append(f"\nVideo: {mp4.relative_to(folder)} ({secs:.1f} s)\n")
        print(f"  video: {mp4} ({secs:.1f} s)")
    (folder / "report.md").write_text("\n".join(report) + "\n")
    print(f"Posts: {folder / 'posts.md'}\nWatch the video once before posting.")


if __name__ == "__main__":
    main()
