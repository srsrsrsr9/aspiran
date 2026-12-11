#!/usr/bin/env python3
"""revoice: give finished videos a new Maya 2 narration (English Siddhant, Hindi Ahana), on this Mac, for free.

Illustrated shorts (and any pack folder with a manifest, mp4 and vtt), from the finished video and its captions:
    python3 content/tools/story/revoice.py content/motion/shorts/2001-06 [--only 006,007] [--out DIR]
    python3 content/tools/story/revoice.py batch [--packs 2001-06,2002-06 | all] [--limit N] [--out DIR]
Explainers (201-300), rebuilt by explainer.py with the new voice from their own script, footage and diagrams:
    python3 content/tools/story/revoice.py explainers [--range 201-278] [--lang en] [--limit N] [--out DIR]

Nothing in the repo is changed. Everything goes to DIR (default $REVOICE_OUT or /Volumes/Srinivas/AspiranStudio/
revoice-maya, the external drive): DIR/<pack>/<nn-id>.mp4 + .vtt and an updated copy of the pack's manifest.json
(durationSec and voice of the re-voiced episodes), DIR/explainers/<folder>/out/..., and DIR/done.jsonl, one line per
finished video. A rerun skips everything in done.jsonl, so an interrupted night just carries on (--redo makes them again,
reusing the Maya audio already spoken; --fresh, explainers only, speaks every take again).
Maya takes are cached in DIR/.cache, so a rerun after a crash doesn't speak a line twice. Putting the new cuts into the
repo and on R2 is a separate, later step.

Shorts, how it works (the pictures and scripts are gone; the MP4 and its .vtt are all that's left):
  1. The source is the Fish original in content/motion/shorts-fish/<pack>/ when there is one (the ElevenLabs cuts were
     already re-timed once), else the pack's own file.
  2. The .vtt cues are joined into sentence groups (cues that run on without a pause); each group is one Maya line.
     Text is spoken as written (digits stay digits).
  3. The video between one group's start and the next is slowed or sped up to fit the new voice, keeping the pauses.
     Never sped up past 0.85: Maya speaks faster than the old voices, so a quick line gets a longer pause instead.
     The stretch per group is logged; above 1.15 is flagged for a look.
  4. Maya gives no word times, so new captions share each group's speech time by length.
Explainers: the folder's explainer.json is copied to DIR/explainers/<folder>/ with its footage paths made absolute and
built there by explainer.py (--no-paint, so the look stays the same and no painter runs), voice Maya. The takes of ten
explainers at a time are spoken in one Maya load first (about 2 min saved per video), then the ten are built.
Maya needs the GPU: run this outside any sandbox, with the drive plugged in. night.py can drive it (night.py revoice ...).
"""
import argparse, hashlib, json, os, re, shutil, subprocess, sys, tempfile, time
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[2]
MOTION = Path(os.environ.get("ASPIRAN_REPO", REPO)) / "content" / "motion"   # --repo: the checkout that holds the videos
sys.path.insert(0, str(HERE))
from maya import Maya, VOICE  # noqa: E402

FPS = 30
JOIN_GAP = 0.12                      # cues closer than this are one sentence group
FLAG = (0.85, 1.15)                  # stretch outside this gets flagged
PREVOICE = 10                        # explainers voiced per Maya load: one load, and finished videos every ~10
FLOOR = 0.85                         # never speed a group's pictures up past this: the group gets a longer pause instead
STATS = {"load": 0.0, "speak": 0.0, "audio": 0.0}   # Maya seconds this run: model load, speaking, audio made
OUT = Path(os.environ.get("REVOICE_OUT", "/Volumes/Srinivas/AspiranStudio/revoice-maya"))


def run(cmd):
    r = subprocess.run([str(c) for c in cmd], capture_output=True, text=True)
    if r.returncode: raise RuntimeError(f"Failed: {' '.join(map(str, cmd[:8]))} …\n{r.stderr[-1500:]}")
    return r.stdout + r.stderr


def duration(p):
    return float(run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", p]).strip())


def speech_span(p):
    """Where speech starts and ends in a take (ignores leading/trailing silence)."""
    r = subprocess.run(["ffmpeg", "-i", str(p), "-af", "silencedetect=n=-45dB:d=0.15", "-f", "null", "-"], capture_output=True, text=True)
    d = duration(p); st = [float(x) for x in re.findall(r"silence_start: ([\d.]+)", r.stderr)]
    en = [float(x) for x in re.findall(r"silence_end: ([\d.]+)", r.stderr)]
    a = en[0] if st and st[0] < 0.05 and en else 0.0
    b = st[-1] if st and (len(st) > len(en) or en[-1] >= d - 0.05) else d
    return a, max(a + 0.3, b)


def ts(t):
    t = max(0.0, t); h = int(t // 3600); m = int(t % 3600 // 60); s = t % 60
    return f"{h:02d}:{m:02d}:{s:06.3f}"


def parse_vtt(p):
    cues, lines = [], Path(p).read_text(encoding="utf8").splitlines()
    for i, l in enumerate(lines):
        m = re.match(r"\s*(\d+):(\d+):([\d.]+)\s*-->\s*(\d+):(\d+):([\d.]+)", l)
        if not m: continue
        a = int(m[1]) * 3600 + int(m[2]) * 60 + float(m[3]); b = int(m[4]) * 3600 + int(m[5]) * 60 + float(m[6])
        text = []
        for l2 in lines[i + 1:]:
            if not l2.strip(): break
            text.append(l2.strip())
        cues.append({"start": a, "end": b, "text": " ".join(text)})
    return cues


def groups_of(cues):
    gs = []
    for c in cues:
        if gs and c["start"] - gs[-1]["end"] < JOIN_GAP:
            gs[-1]["cues"].append(c); gs[-1]["end"] = c["end"]
        else:
            gs.append({"start": c["start"], "end": c["end"], "cues": [c]})
    for g in gs:
        g["text"] = " ".join(c["text"] for c in g["cues"])
    return gs


def take(maya, cache, text, lang):
    """The Maya take for one group (cached by voice, language and text)."""
    voice = VOICE[lang]
    h = hashlib.sha1(json.dumps(["maya2", voice, lang, text], ensure_ascii=False).encode()).hexdigest()[:20]
    f = cache / f"{h}.wav"
    if not f.exists():
        part = f.with_suffix(".part.wav")
        t0 = time.time(); m = maya(); t1 = time.time()
        m.say(text, lang, part, voice=voice); part.rename(f)
        STATS["load"] += t1 - t0; STATS["speak"] += time.time() - t1; STATS["audio"] += duration(f)
    return f


def cue_times(g, a, b):
    """Each cue's (start, end) inside a take whose speech runs a..b: shared by length, a pause after a sentence end."""
    w = [len(c["text"]) + (6 if c["text"].rstrip()[-1:] in ".?!।," else 1) for c in g["cues"]]
    tot, t, out = sum(w), a, []
    for c, k in zip(g["cues"], w):
        d = (b - a) * k / tot; out.append((t, t + d)); t += d
    return out


def revoice_one(mp4, vtt, lang, maya, cache, dest_mp4):
    """Re-voice one video into dest_mp4 (+ .vtt). Returns info with per-group stretch."""
    gs = groups_of(parse_vtt(vtt))
    takes = [take(maya, cache, g["text"], lang) for g in gs]
    total_old = duration(mp4)
    bounds = [0.0] + [g["start"] for g in gs[1:]] + [total_old]
    tmp = Path(tempfile.mkdtemp(prefix="revoice-"))
    vf, segs, new_cues, stretch = [], [], [], []
    frame0 = 0; t_new = 0.0
    for i, (g, tk) in enumerate(zip(gs, takes)):
        a, b = bounds[i], bounds[i + 1]
        lead = g["start"] - a
        tail = max(0.25, b - g["end"])
        s0, s1 = speech_span(tk)
        speech = s1 - s0 + 0.05
        new_len = max(lead + speech + tail, FLOOR * (b - a))   # Maya is quicker than the old voices: pad, don't rush
        frame1 = round((t_new + new_len) * FPS); nframes = frame1 - frame0
        seg_len = nframes / FPS
        r = seg_len / max(0.04, b - a)
        stretch.append({"group": i + 1, "ratio": round(r, 3), "old": round(b - a, 2), "new": round(seg_len, 2),
                        "voice": round((lead + speech + tail) / max(0.04, b - a), 3),
                        "flag": not (FLAG[0] - 0.005 <= r <= FLAG[1]), "text": g["text"][:60]})
        vf.append(f"[0:v]trim=start={a:.3f}:end={b:.3f},setpts=(PTS-STARTPTS)*{r:.5f},fps={FPS},"
                  f"tpad=stop_mode=clone:stop_duration=2,trim=end_frame={nframes},setpts=PTS-STARTPTS[v{i}]")
        seg = tmp / f"s{i:02d}.wav"
        run(["ffmpeg", "-y", "-v", "error", "-i", tk, "-af",
             f"atrim={s0:.3f}:{s1 + 0.05:.3f},asetpts=PTS-STARTPTS,adelay={int(lead * 1000)}:all=1,apad,atrim=0:{seg_len:.5f}",
             "-ar", "44100", "-ac", "1", seg])
        segs.append(seg)
        for c, (ca, cb) in zip(g["cues"], cue_times(g, 0.0, speech - 0.05)):
            new_cues.append((t_new + lead + ca, t_new + lead + cb, c["text"]))
        t_new += seg_len; frame0 = frame1
    vfile = tmp / "v.mp4"
    (tmp / "fc.txt").write_text(";".join(vf) + ";" + "".join(f"[v{i}]" for i in range(len(gs))) + f"concat=n={len(gs)}:v=1:a=0[v]")
    run(["ffmpeg", "-y", "-v", "error", "-i", mp4, "-/filter_complex", tmp / "fc.txt", "-map", "[v]",
         "-c:v", "libx264", "-preset", "medium", "-crf", "20", "-pix_fmt", "yuv420p", "-r", FPS, vfile])
    lst = tmp / "a.txt"; lst.write_text("".join(f"file '{s}'\n" for s in segs))
    afile = tmp / "a.wav"
    run(["ffmpeg", "-y", "-v", "error", "-f", "concat", "-safe", "0", "-i", lst, "-af", "loudnorm=I=-16:TP=-1.5:LRA=11", "-ar", "44100", afile])
    dest_mp4.parent.mkdir(parents=True, exist_ok=True)
    part = dest_mp4.with_suffix(".part.mp4")
    run(["ffmpeg", "-y", "-v", "error", "-i", vfile, "-i", afile, "-map", "0:v", "-map", "1:a", "-c:v", "copy",
         "-c:a", "aac", "-b:a", "128k", "-shortest", "-movflags", "+faststart", part])
    dest_mp4.with_suffix(".vtt").write_text(
        "WEBVTT\n\n" + "\n".join(f"{n}\n{ts(a)} --> {ts(b)}\n{t}\n" for n, (a, b, t) in enumerate(new_cues, 1)), encoding="utf8")
    part.rename(dest_mp4)
    shutil.rmtree(tmp, ignore_errors=True)
    rs = [s["ratio"] for s in stretch]
    return {"seconds": round(duration(dest_mp4), 1), "old": round(total_old, 1), "stretch": [min(rs), max(rs)],
            "flagged": [s for s in stretch if s["flag"]], "groups": stretch, "speechChars": sum(len(g["text"]) for g in gs)}


# ---------------------------------------------------------------- bookkeeping

def done_list(out):
    f = out / "done.jsonl"; d = {}
    if f.exists():
        for l in f.read_text().splitlines():
            if l.strip():
                j = json.loads(l); d[j["key"]] = j
    return d


def mark_done(out, rec):
    with (out / "done.jsonl").open("a") as fh: fh.write(json.dumps(rec, ensure_ascii=False) + "\n")


class LazyMaya:
    """Loads Maya only when a line actually has to be spoken (a rerun of finished work never loads it)."""
    def __init__(self): self.m = None
    def __call__(self):
        if self.m is None: self.m = Maya()
        return self.m
    def close(self):
        if self.m: self.m.close()


def pack_dir(name):
    p = Path(name)
    if p.is_dir(): return p.resolve()
    for base in ("shorts", "ca", "syllabus"):
        if (MOTION / base / name).is_dir(): return MOTION / base / name
    sys.exit(f"No pack folder {name}")


def do_pack(pack, out, maya, only=(), redo=False, limit=None, log=print):
    man = json.loads((pack / "manifest.json").read_text(encoding="utf8")); lang = man.get("lang", "en")
    if lang not in VOICE: log(f"{pack.name}: language {lang} has no Maya voice, skipped"); return 0
    dest = out / pack.name; dest.mkdir(parents=True, exist_ok=True)
    cache = out / ".cache"; cache.mkdir(exist_ok=True)
    done = done_list(out); n = 0
    voice = {"provider": "aspiran-studio", "engine": "maya2", "voice": VOICE[lang]}
    mout = dest / "manifest.json"
    m2 = json.loads(mout.read_text(encoding="utf8")) if mout.exists() else json.loads(json.dumps(man))
    for ep, ep2 in zip(man["episodes"], m2["episodes"]):
        if str(ep.get("format", "")).startswith("explainer"): continue      # explainers are rebuilt, see `explainers`
        nn = ep["mp4"][:3]
        if only and nn not in only and ep["id"] not in only: continue
        key = f"{pack.name}/{ep['id']}/{lang}/{VOICE[lang]}"
        if key in done and not redo: continue
        if limit is not None and n >= limit: break
        fish = MOTION / "shorts-fish" / pack.name
        src = fish if (fish / ep["mp4"]).exists() and (fish / ep["vtt"]).exists() else pack
        t0 = time.time()
        try:
            info = revoice_one(src / ep["mp4"], src / ep["vtt"], lang, maya, cache, dest / ep["mp4"])
        except Exception as e:
            log(f"FAIL {key}: {str(e)[-300:]}"); continue
        ep2["durationSec"] = info["seconds"]; ep2["voice"] = voice
        if all(e.get("voice") == voice for e in m2["episodes"] if not str(e.get("format", "")).startswith("explainer")):
            m2["voice"] = voice
            for e in m2["episodes"]: e.pop("voice", None)
        else:
            m2["voice"] = {"provider": "mixed", "note": "Episodes with their own voice field were re-voiced with Maya 2; the rest keep their old voice."}
        mout.write_text(json.dumps(m2, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
        rec = {"maya": {k: round(v, 1) for k, v in STATS.items()}, "key": key, "kind": "short", "pack": pack.name, "id": ep["id"], "file": str(dest / ep["mp4"]),
               "source": str(src / ep["mp4"]), "at": time.strftime("%Y-%m-%dT%H:%M:%S"), "wall": round(time.time() - t0, 1),
               **{k: info[k] for k in ("seconds", "old", "stretch", "flagged", "groups", "speechChars")}}
        mark_done(out, rec); n += 1
        log(f"{key}: {info['old']} s -> {info['seconds']} s, stretch {info['stretch'][0]}-{info['stretch'][1]}, "
            f"{len(info['flagged'])} group(s) flagged, {rec['wall']} s")
    return n


def prep_explainer(folder, lang, out, redo=False, fresh=False):
    """Copy the spec to the drive with absolute footage paths. Returns the work folder, or None if it's already done.
    redo: build again, keeping the Maya takes whose text hasn't changed; fresh: speak every take again too."""
    spec_name = "explainer.hi.json" if lang == "hi" else "explainer.json"
    key = f"explainers/{folder.name}/{lang}/{VOICE[lang]}"
    if key in done_list(out) and not (redo or fresh): return None
    work = out / "explainers" / folder.name
    if fresh and (work / "audio").exists(): shutil.rmtree(work / "audio" / ("hi" if lang == "hi" else ""), ignore_errors=True)
    work.mkdir(parents=True, exist_ok=True)
    for name in ("explainer.json", spec_name):
        s = json.loads((folder / name).read_text())
        for seg in s.get("segments", []):
            if seg.get("src") and not os.path.isabs(seg["src"]): seg["src"] = str((folder / seg["src"]).resolve())
        s.pop("voice", None)
        (work / name).write_text(json.dumps(s, ensure_ascii=False, indent=1))
    if (folder / "art").exists() and not (work / "art").exists(): shutil.copytree(folder / "art", work / "art")
    return work


def prevoice(works, lang, log=print):
    """Speak the takes of several explainers in one Maya load (explainer.py would load it once per video, ~2 min each).
    Writes audio[/hi]/NN.t0.wav, which explainer.py then uses instead of speaking; a take it already has is skipped."""
    import explainer as E
    spec_name = "explainer.hi.json" if lang == "hi" else "explainer.json"
    jobs = []
    for w in works:
        adir = w / "audio" / ("hi" if lang == "hi" else "")
        spec = json.loads((w / spec_name).read_text())
        v = E.pick_voice(spec, adir, lang)
        if v["voice"] != VOICE[lang]: log(f"  {w.name}: keeps its own voice {v['voice']}, spoken by explainer.py"); continue
        cp = adir / "check.json"; check = json.loads(cp.read_text()) if cp.exists() else {}
        for i, s in enumerate(spec["segments"], 1):
            if "say" not in s: continue
            if (adir / f"{i:02d}.mp3").exists() and check.get(str(i), {}).get("text") == s["say"]: continue
            if not (adir / f"{i:02d}.t0.wav").exists(): jobs.append((s["say"], adir / f"{i:02d}.t0.wav"))
    if not jobs: return
    t0 = time.time()
    E.studio_say(jobs, {"voice": VOICE[lang]}, lang)
    log(f"  voiced {len(jobs)} takes for {len(works)} explainer(s) in one load, {time.time() - t0:.0f} s")


def do_explainer(folder, lang, out, work, log=print):
    """Build one prepared explainer with explainer.py (Maya voice) and note it in done.jsonl."""
    spec_name = "explainer.hi.json" if lang == "hi" else "explainer.json"
    key = f"explainers/{folder.name}/{lang}/{VOICE[lang]}"
    t0 = time.time()
    r = subprocess.run([sys.executable, str(HERE / "explainer.py"), str(work), "--lang", lang, "--no-paint", "--no-review"])
    if r.returncode: log(f"FAIL {key}: explainer.py stopped ({r.returncode})"); return 0
    o = work / "out" / ("hi" if lang == "hi" else "")
    sid = json.loads((work / spec_name).read_text())["id"]
    old = folder / "out" / ("hi" if lang == "hi" else "") / f"{sid}.mp4"
    rec = {"key": key, "kind": "explainer", "id": sid, "file": str(o / f"{sid}.mp4"), "at": time.strftime("%Y-%m-%dT%H:%M:%S"),
           "wall": round(time.time() - t0, 1), "seconds": round(duration(o / f"{sid}.mp4"), 1),
           "old": round(duration(old), 1) if old.exists() else None,
           "speechChars": sum(len(s.get("say", "")) for s in json.loads((work / spec_name).read_text())["segments"])}
    mark_done(out, rec)
    log(f"{key}: {rec['old']} s -> {rec['seconds']} s, {rec['wall']} s")
    return 1


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("what", help="a pack folder, 'batch' or 'explainers'")
    ap.add_argument("--only", default=""); ap.add_argument("--packs", default="all")
    ap.add_argument("--range", default="201-300"); ap.add_argument("--lang", default="en")
    ap.add_argument("--limit", type=int); ap.add_argument("--out", default=str(OUT)); ap.add_argument("--redo", action="store_true")
    ap.add_argument("--fresh", action="store_true", help="explainers: speak every take again (--redo keeps unchanged takes)")
    ap.add_argument("--repo", default="", help="checkout whose content/motion holds the videos (default: this one)")
    a = ap.parse_args()
    global MOTION
    if a.repo: MOTION = Path(a.repo).expanduser().resolve() / "content" / "motion"
    out = Path(a.out); out.mkdir(parents=True, exist_ok=True)
    logf = (out / f"night-{time.strftime('%Y-%m-%d')}.log").open("a")
    def log(s):
        print(s, flush=True); logf.write(time.strftime("%H:%M:%S ") + s + "\n"); logf.flush()
    if a.what == "explainers":
        lo, hi = (int(x) for x in a.range.split("-"))
        spec_name = "explainer.hi.json" if a.lang == "hi" else "explainer.json"
        todo = []
        for f in sorted((MOTION / "explainers").iterdir()):
            if not (f.is_dir() and f.name[:3].isdigit() and lo <= int(f.name[:3]) <= hi and (f / spec_name).exists()): continue
            vf = f / "audio" / ("hi" if a.lang == "hi" else "") / "voice.json"
            if not vf.exists() or json.loads(vf.read_text()).get("provider") == "studio": continue   # never built, or already Maya
            if a.limit is not None and len(todo) >= a.limit: break
            w = prep_explainer(f, a.lang, out, a.redo, a.fresh)
            if w: todo.append((f, w))
        n = 0
        for k in range(0, len(todo), PREVOICE):        # one Maya load per PREVOICE explainers, then build them
            part = todo[k:k + PREVOICE]
            prevoice([w for _, w in part], a.lang, log)
            for f, w in part: n += do_explainer(f, a.lang, out, w, log)
        log(f"explainers: {n} made"); return
    maya = LazyMaya()
    try:
        if a.what == "batch":
            packs = sorted(p.parent for p in (MOTION / "shorts").glob("*/manifest.json")
                           if json.loads(p.read_text()).get("series") == "illustrated-shorts") if a.packs == "all" \
                else [pack_dir(x.strip()) for x in a.packs.split(",") if x.strip()]
            left = a.limit; total = 0
            for p in packs:
                k = do_pack(p, out, maya, redo=a.redo, limit=left, log=log); total += k
                if left is not None:
                    left -= k
                    if left <= 0: break
            log(f"batch: {total} made")
        else:
            only = {x.strip() for x in a.only.split(",") if x.strip()}
            do_pack(pack_dir(a.what), out, maya, only, a.redo, a.limit, log)
    finally:
        maya.close()


if __name__ == "__main__":
    main()
