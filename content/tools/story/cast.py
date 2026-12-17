"""cast: who speaks each caption cue of an illustrated short, and which Maya 2 voice says it.

    python3 content/tools/story/revoice.py cast <pack> [--only 061] [--redo]      (writes the cast files)

The old shorts were voiced per line, and the voices carry the casting: a narrator whose gender suits the piece (a
woman's diary is female, the lion capital speaks as a man), the "For GS..." exam tip in a second voice, and in the
two-sides debates two named characters whose speech cards are teal ("For") and terracotta ("Against"). The scripts are
gone, so the cast is read back from the original video:
  1. gender per cue, from the pitch of the original voice (voiceqa.f0; a cue too short or unclear takes its group's);
  2. role per cue: the GS tip by its words; in two-sides, the speaker whose card is on screen; otherwise the narrator.
     A narrator cue in the other gender (a short aside, e.g. "The scene was carved in stone at Bharhut") is an "aside";
  3. a voice per role and gender (VOICES), the same in every pack, so a recurring role always sounds the same.
The cast file is content/tools/story/casts/<pack>/<nn-id>.json. revoice.py refuses to re-voice a short without one, and
the QA gate checks each new line's pitch against the cast. A person can correct a cast file by hand (set "checked").
"""
import json, re, subprocess, time
from pathlib import Path

import numpy as np

import voiceqa as Q

HERE = Path(__file__).resolve().parent
CASTS = HERE / "casts"
FMT = 1

# role -> gender -> voice. Narrator: the house voices (owner, 11 Dec 2026). Characters: the library's most expressive
# voices (high "expr"), so they sound lively next to a calm narrator. Tip and aside: a clear second voice.
VOICES = {
    "narrator": {"m": "Siddhant", "f": "Ahana"},
    "tip":      {"m": "Nakul", "f": "Charvi"},
    "aside":    {"m": "Nakul", "f": "Charvi"},
    "for":      {"m": "Anirban", "f": "Jahnavi"},     # not Malini: her low register reads as male on some lines
    "against":  {"m": "Vasant", "f": "Vaidehi"},
}
CHARACTERS = {"for", "against"}
TIP_RE = re.compile(r"^\s*(for (gs|prelims|mains|the essay|your answer|an answer)|in your answer|in an answer|"
                    r"जीएस|प्रीलिम्स|मेन्स|निबंध|उत्तर में|यूपीएससी)", re.I)
# pitch: a cue is clearly male below M, clearly female above F; in between (a falling line end, a short word) it
# follows its sentence group, whose longer stretch of voice is a surer guide
M_HZ, F_HZ = 138.0, 185.0


def cast_path(pack, mp4):
    return CASTS / pack / (Path(mp4).stem + ".json")


def _frame(mp4, t, w=180):
    """One small RGB frame at t seconds, as an array (h, w, 3)."""
    out = subprocess.run(["ffmpeg", "-v", "error", "-ss", f"{t:.2f}", "-i", str(mp4), "-frames:v", "1",
                          "-vf", f"scale={w}:-2", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], capture_output=True).stdout
    h = len(out) // (w * 3)
    return np.frombuffer(out[:h * w * 3], dtype=np.uint8).reshape(h, w, 3) if h else None


def card_side(mp4, t):
    """two-sides: 'for' when a teal speech card is on screen, 'against' for terracotta, None for neither.
    Looks only at the card band (the balance scale below has both colours all the time)."""
    f = _frame(mp4, t)
    if f is None: return None
    h = f.shape[0]; band = f[int(h * 0.37):int(h * 0.545)].astype(int)
    r, g, b = band[..., 0], band[..., 1], band[..., 2]
    teal = ((r < 95) & (g > 90) & (g < 170) & (b > 100) & (b < 180) & (b >= g - 15)).sum()
    terra = ((r > 160) & (g > 55) & (g < 125) & (b < 95)).sum()
    need = band.shape[0] * band.shape[1] * 0.004
    if teal > need and teal > 3 * terra: return "for"
    if terra > need and terra > 3 * teal: return "against"
    return None


def definite(hz):
    if hz is None: return None
    return "m" if hz <= M_HZ else "f" if hz >= F_HZ else None


def build(pack, src_mp4, vtt, lang, fmt, groups_of, parse_vtt, log=print):
    """Read the cast back from the original video. Returns the cast dict (not yet written)."""
    cues = parse_vtt(vtt); gs = groups_of(cues)
    rows = []
    for gi, g in enumerate(gs):
        tip = bool(TIP_RE.match(g["text"]))
        ghz = Q.f0(src_mp4, g["start"], g["end"])
        for c in g["cues"]:
            hz = Q.f0(src_mp4, c["start"], c["end"])
            side = card_side(src_mp4, (c["start"] + c["end"]) / 2) if fmt == "two-sides" and not tip else None
            rows.append({"t": round(c["start"], 2), "text": c["text"], "group": gi, "f0": hz and round(hz),
                         "g": definite(hz), "ghz": ghz, "tip": tip, "side": side})
    # a cue with no clear pitch takes the clear majority of its group, else the group's own pitch (split at 165 Hz)
    for r in rows:
        if r["g"]: continue
        mates = [x["g"] for x in rows if x["group"] == r["group"] and x["g"]]
        r["g"] = max(set(mates), key=mates.count) if mates else (Q.gender(r["ghz"]) or "f")
    # a character keeps one gender: the majority of the cues under its card
    side_g = {}
    for s in CHARACTERS:
        gl = [r["g"] for r in rows if r["side"] == s]
        if gl: side_g[s] = max(set(gl), key=gl.count)
    for r in rows:
        if r["side"] and r["g"] != side_g[r["side"]]: r["side"] = None    # a different voice over the card: narration
    # a character's line usually runs on past its card; a cue in that character's gender, in the same group as a card
    # cue and right after it, is theirs too
    for k, r in enumerate(rows):
        if not r["side"] and not r["tip"] and k and rows[k - 1]["side"] and rows[k - 1]["group"] == r["group"] \
                and r["g"] == side_g[rows[k - 1]["side"]]:
            r["side"] = rows[k - 1]["side"]
    narr = [r for r in rows if not r["side"] and not r["tip"]]
    dur = {"m": 0, "f": 0}
    for r in narr: dur[r["g"]] += len(r["text"])
    main_g = "m" if dur["m"] > dur["f"] else "f"
    speakers = {}
    for r in rows:
        role = r["side"] or ("tip" if r["tip"] else ("narrator" if r["g"] == main_g else "aside"))
        r["speaker"] = role
        sp = speakers.setdefault(role, {"gender": side_g.get(role, r["g"]) if role in CHARACTERS else r["g"], "cues": 0})
        sp["cues"] += 1
    for role, sp in speakers.items():
        sp["voice"] = VOICES[role][sp["gender"]]
        sp["character"] = role in CHARACTERS
    return {"fmt": FMT, "pack": pack, "mp4": Path(src_mp4).name, "source": str(src_mp4), "lang": lang, "format": fmt,
            "made": time.strftime("%Y-%m-%d"), "checked": False, "speakers": speakers,
            "cues": [{"t": r["t"], "speaker": r["speaker"], "f0": r["f0"], "text": r["text"]} for r in rows]}


def from_script(pack, src_mp4, vtt, lang, story_path, parse_vtt):
    """The cast of a scripted two-host video ("Syllabus in a minute"): each caption's speaker comes from the script
    (story.json lines carry spk A/B, and its voice names each host's Kokoro voice, hf_* a woman, hm_* a man), walking
    the script's words in order alongside the captions. Pitch can't tell these hosts apart reliably."""
    story = json.loads(Path(story_path).read_text(encoding="utf8"))
    g_of = {k: ("f" if v.startswith("hf") else "m") for k, v in story["voice"]["speakers"].items()}
    norm = lambda w: re.sub(r"[^a-z0-9]", "", w.lower())
    words = [(norm(w), l["spk"]) for b in story["beats"] for l in (b.get("lines") or [{"spk": "A", "say": b["say"]}])
             for w in l["say"].split() if norm(w)]
    cues = parse_vtt(vtt); rows = []; i = 0
    for c in cues:
        got = []
        for w in (norm(x) for x in c["text"].split()):
            if not w: continue
            j = next((k for k in range(i, min(i + 12, len(words))) if words[k][0] == w), None)
            if j is None: continue
            got.append(words[j][1]); i = j + 1
        if not got: raise ValueError(f"caption not found in the script: {c['text']!r}")
        spk = max(set(got), key=got.count)
        rows.append({"t": round(c["start"], 2), "text": c["text"], "g": g_of[spk], "spk": spk})
    dur = {"m": 0, "f": 0}
    for r in rows: dur[r["g"]] += len(r["text"])
    main_g = "m" if dur["m"] > dur["f"] else "f"
    speakers = {}
    for r in rows:
        r["speaker"] = "narrator" if r["g"] == main_g else "aside"
        sp = speakers.setdefault(r["speaker"], {"gender": r["g"], "cues": 0, "host": r["spk"]}); sp["cues"] += 1
    for role, sp in speakers.items(): sp["voice"] = VOICES[role][sp["gender"]]; sp["character"] = False
    return {"fmt": FMT, "pack": pack, "mp4": Path(src_mp4).name, "source": str(src_mp4), "lang": lang, "format": "two-host",
            "made": time.strftime("%Y-%m-%d"), "checked": False, "from": "script", "speakers": speakers,
            "cues": [{"t": r["t"], "speaker": r["speaker"], "f0": None, "text": r["text"]} for r in rows]}


def load(pack, mp4):
    p = cast_path(pack, mp4)
    return json.loads(p.read_text(encoding="utf8")) if p.exists() else None


def save(cast):
    p = cast_path(cast["pack"], cast["mp4"]); p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(json.dumps(cast, ensure_ascii=False, indent=1), encoding="utf8")
    return p


# ---------------------------------------------------------------- expression

def tagged(text, role, tone="NEUTRAL"):
    """The line as Maya should say it. Characters get an inline tag where the words call for one (best effort, so
    sparingly); the narrator, tip and aside stay plain; a TRAGIC piece gets no tags at all (content rules)."""
    if role not in CHARACTERS or tone == "TRAGIC": return text
    t = text.strip()
    if re.search(r"\b(ha ?ha|haha)\b|हा ?हा", t, re.I): return "[laughs] " + t
    if t.endswith("!") or t.endswith("!\"") or re.match(r"^(wow|oh|arre|अरे|वाह)\b", t, re.I): return "[excited] " + t
    return t
