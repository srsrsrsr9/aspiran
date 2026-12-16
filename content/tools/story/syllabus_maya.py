#!/usr/bin/env python3
"""syllabus_maya: re-make the "Syllabus in a minute" videos with Maya voices, rendered fresh so the pictures fit the
voices exactly (no stretching) and the opener no longer says "AI voices".

    python3 content/tools/story/syllabus_maya.py setup                       # render root on the drive (once)
    python3 content/tools/story/syllabus_maya.py run [--weeks 2000-01,..|all] [--only id,id] [--limit N] [--redo]

Run with the .venv-video python (faster-whisper for the word check), outside the sandbox (Maya needs the GPU).
For each video: its script (content/motion/syllabus/<week>/stories/<nn-id>/story.json, lines marked A/B) is copied
into the render root; each line is spoken by Maya in its host's voice (a woman host keeps a woman's voice: each take's
pitch is checked, up to two re-takes); vo/NN.mp3 and timing.json are written as kokoro-vo.py did, so render-motion.cjs
renders the app cut (720x1280, .vtt, .jpg) unchanged. The Hindi captions are moved onto the new English timings.
QA: wrong-gender take or captions that don't match fail; words heard back (< 0.85), loudness off -16, long silences flag.
Output: OUT/<week>/<nn-id>.{mp4,vtt,hi.vtt,jpg} and OUT/<week>/stories/<nn-id>/{story,timing}.json, OUT/done.jsonl.
"""
import argparse, json, os, re, shutil, subprocess, sys, time, traceback
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[2]
sys.path.insert(0, str(HERE.parent / "cartesia")); sys.path.insert(0, str(HERE))
import revoice as R, voiceqa as Q, cast as C  # noqa: E402

SYL = REPO / "content" / "motion" / "syllabus"
DRIVE = Path("/Volumes/Srinivas/AspiranStudio")
ROOT = Path(os.environ.get("SYLLABUS_ROOT", DRIVE / "syllabus-root"))
OUT = Path(os.environ.get("SYLLABUS_OUT", DRIVE / "syllabus-maya"))
NODE = Path.home() / "AspiranStudio" / "render-node" / "node_modules"
BROWSERS = Path.home() / "AspiranStudio" / "ms-playwright"
SR = 24000
GAP_SENT, GAP_TURN = 0.16, 0.34          # as kokoro-vo.py: a breath between a host's lines, a longer one at a turn
KICKER_AI = re.compile(r"\s*·\s*AI voices\s*$")


def setup():
    """The render root, as syllabus-setup.sh makes it (without Kokoro). Copies, not links: the drive is exFAT."""
    (ROOT / "motion").mkdir(parents=True, exist_ok=True)
    shutil.copytree(REPO / "project-files/content/motion/engine", ROOT / "motion/engine", dirs_exist_ok=True)
    for f in ("motion.js", "shots-ca.js", "player.html"): shutil.copy(REPO / "content/tools" / f, ROOT / "motion/engine" / f)
    shutil.copy(REPO / "project-files/content/tokens.json", ROOT / "tokens.json")
    shutil.copytree(REPO / "server/content/preview-2026-10-10/audio", ROOT / "audio", dirs_exist_ok=True)
    shutil.copytree(REPO / "project-files/content/illustrations", ROOT / "illustrations", dirs_exist_ok=True)
    shutil.copytree(REPO / "content/illustrations/syllabus", ROOT / "illustrations/syllabus", dirs_exist_ok=True)
    print("render root ready:", ROOT)


def pcm(path):
    r = subprocess.run(["ffmpeg", "-v", "error", "-i", str(path), "-ac", "1", "-ar", str(SR), "-f", "f32le", "-"],
                       capture_output=True, check=True)
    return np.frombuffer(r.stdout, dtype=np.float32).copy()


def trim(a, thr=0.004):
    idx = np.where(np.abs(a) > thr)[0]
    if not len(idx): return a
    return a[max(0, idx[0] - int(0.02 * SR)): min(len(a), idx[-1] + int(0.06 * SR))]


def to_mp3(a, out):
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(SR), "-ac", "1", "-i", "-",
                    "-ar", "44100", "-b:a", "128k", str(out)], input=a.astype(np.float32).tobytes(), check=True)


def hosts(story):
    """{spk: (voice, gender)}: the host who speaks more takes the narrator voice of their gender, the other the aside."""
    g = {k: ("f" if v.startswith("hf") else "m") for k, v in story["voice"]["speakers"].items()}
    chars = {k: 0 for k in g}
    for b in story["beats"]:
        for l in b.get("lines") or []: chars[l["spk"]] += len(l["say"])
    main = max(chars, key=chars.get)
    return {k: (C.VOICES["narrator" if k == main else "aside"][g[k]], g[k]) for k in g}


SHORT = 24          # a line this short ("How many essays?") gets more tries: 5 of 228 failed QA on one such line each


def host_take(maya, cache, text, voice, gender):
    """R.right_take (one take, two re-takes if it doesn't sound the host's gender), then, for a short line only, up to six
    more. A short line gives the pitch check little voice to go on and Maya drifts more on it (15 Dec 2026 run)."""
    t = R.right_take(maya, cache, text, "en", voice, gender)
    if len(text) > SHORT or Q.take_gender(t) in (None, gender): return t
    for k in range(3, 9):
        t = R.take(maya, cache, text, "en", voice, k)
        if Q.take_gender(t) in (None, gender): break
    return t


def voice_story(d, story, maya, cache, log):
    """vo/NN.mp3 and timing.json for the story in d (the shape render-motion.cjs reads). Returns the takes' checks."""
    H = hosts(story); (d / "vo").mkdir(exist_ok=True); beats, checks = [], []
    for i, b in enumerate(story["beats"]):
        lines = b.get("lines") or [{"spk": "A", "say": b["say"]}]
        b["say"] = " ".join(l["say"] for l in lines)
        pieces, words, t, prev = [], [], 0.0, None
        for l in lines:
            voice, gender = H[l["spk"]]
            f = host_take(maya, cache, l["say"], voice, gender)
            got = Q.take_gender(f); checks.append({"beat": i + 1, "spk": l["spk"], "voice": voice, "want": gender, "got": got,
                                                    "floor_hz": Q.take_floor(f), "text": l["say"][:80]})
            a = trim(pcm(f))
            if pieces:
                gap = GAP_TURN if l["spk"] != prev else GAP_SENT
                pieces.append(np.zeros(int(gap * SR), dtype=np.float32)); t += gap
            dur = len(a) / SR; ws = l["say"].split()
            wt = [len(re.sub(r"[^\w]", "", w)) + 1.5 + (2.5 if re.search(r"[,;:]$", w) else 0) +
                  (4 if re.search(r"[.?!]['\"”’)]?$", w) and k < len(ws) - 1 else 0) for k, w in enumerate(ws)]
            tot, u = sum(wt), t
            for w, x in zip(ws, wt):
                span = dur * x / tot
                words.append({"w": w, "t0": round(u, 3), "t1": round(u + span * 0.92, 3), "spk": l["spk"]}); u += span
            pieces.append(a); t += dur; prev = l["spk"]
        audio = np.concatenate(pieces); f = f"vo/{i + 1:02d}.mp3"
        to_mp3(audio, d / f)
        beats.append({"hash": "maya", "file": f, "seconds": round(len(audio) / SR, 3), "words": words})
    story["voice"] = {"provider": "aspiran-studio", "engine": "maya2",
                      "speakers": {k: v[0] for k, v in H.items()}, "kokoro": story["voice"].get("speakers")}
    (d / "story.json").write_text(json.dumps(story, indent=1, ensure_ascii=False), encoding="utf8")
    (d / "timing.json").write_text(json.dumps({"voice": "maya:" + "+".join(v[0] for v in H.values()), "beats": beats},
                                              indent=1, ensure_ascii=False), encoding="utf8")
    return checks


def render(week, stem, out_mp4):
    env = {**os.environ, "NODE_PATH": str(NODE), "PLAYWRIGHT_BROWSERS_PATH": str(BROWSERS)}
    r = subprocess.run(["node", str(REPO / "content/tools/render-motion.cjs"), str(ROOT), f"motion/ca/{week}/{stem}/story.json",
                        str(out_mp4), "--cut", "app"], capture_output=True, text=True, env=env)
    if r.returncode: raise RuntimeError(f"render failed: {(r.stderr or r.stdout)[-1200:]}")


def cues(vtt):
    return R.parse_vtt(Path(vtt))


def write_vtt(path, rows):
    ts = lambda s: f"{int(s // 3600):02d}:{int(s % 3600 // 60):02d}:{s % 60:06.3f}"
    Path(path).write_text("WEBVTT\n\n" + "\n".join(f"{k}\n{ts(a)} --> {ts(b)}\n{t}\n" for k, (a, b, t) in enumerate(rows, 1)),
                          encoding="utf8")


def one(week, ep, maya, cache, log, redo=False):
    stem = Path(ep["mp4"]).stem; key = f"syllabus/{week}/{stem}"
    o = OUT / week; o.mkdir(parents=True, exist_ok=True); t0 = time.time()
    src = SYL / week / "stories" / stem / "story.json"
    story = json.loads(src.read_text(encoding="utf8"))
    for b in story["beats"]:                                    # the opener's kicker said "AI voices": not any more
        if isinstance(b.get("data"), dict) and isinstance(b["data"].get("kicker"), str):
            b["data"]["kicker"] = KICKER_AI.sub("", b["data"]["kicker"])
    d = ROOT / "motion" / "ca" / week / stem
    if d.exists(): shutil.rmtree(d, ignore_errors=True)
    d.mkdir(parents=True, exist_ok=True)
    checks = voice_story(d, story, maya, cache, log)
    t1 = time.time()
    mp4 = o / f"{stem}.mp4"; render(week, stem, mp4); t2 = time.time()
    # QA
    fails, flags = [], []
    wrong = [c for c in checks if c["got"] not in (None, c["want"])]
    if wrong: fails.append(f"{len(wrong)} line(s) in the other gender's voice: " + "; ".join(f"{c['voice']}: {c['text'][:40]}" for c in wrong[:3]))
    new, old = cues(o / f"{stem}.vtt"), cues(SYL / week / ep["vtt"])
    if [c["text"] for c in new] != [c["text"] for c in old]:
        flags.append(f"captions differ from the old ones ({len(new)} vs {len(old)} cues)")
    hi_old = SYL / week / (ep.get("vttHi") or f"{stem}.hi.vtt")
    if hi_old.exists():
        hi = cues(hi_old)
        if len(hi) == len(new): write_vtt(o / hi_old.name, [(n["start"], n["end"], h["text"]) for n, h in zip(new, hi)])
        else: fails.append(f"Hindi captions: {len(hi)} cues, the new English has {len(new)}; can't move them across")
    script = " ".join(l["say"] for b in story["beats"] for l in (b.get("lines") or [{"say": b["say"]}]))
    try:
        import build as B
        heard = Q.en_heard(mp4); sc = round(B.score(script, heard, "en"), 3)
        asr = {"engine": "faster-whisper-small.en", "score": sc, "heard": heard[:4000]}
        if sc < R.ASR_NEED: flags.append(f"words: the recogniser matched only {sc:.0%} of the script")
    except (Exception, SystemExit) as e:
        asr = {"error": str(e)[-300:]}; flags.append("words: the English check could not run")
    lufs, tp = Q.loudness(mp4)
    if lufs is None or abs(lufs + 16) > 1.5: flags.append(f"loudness {lufs} LUFS (target -16)")
    if tp is not None and tp > -1.0: flags.append(f"true peak {tp} dBTP (limit -1)")
    secs = R.duration(mp4)
    for a, b in Q.silences(mp4):
        if b < secs - 4: flags.append(f"silence {a:.1f}-{b:.1f} s")
    shutil.copytree(d, o / "stories" / stem, dirs_exist_ok=True, ignore=shutil.ignore_patterns("vo", "._*"))
    rec = {"key": key, "kind": "syllabus", "week": week, "id": ep["id"], "file": str(mp4), "at": time.strftime("%Y-%m-%dT%H:%M:%S"),
           "seconds": round(secs, 2), "old": ep.get("durationSec"), "voices": story["voice"]["speakers"],
           "time": {"voice": round(t1 - t0, 1), "render": round(t2 - t1, 1)},
           "qa": {"ok": not fails, "fails": fails, "flags": flags, "lufs": lufs, "true_peak": tp, "asr": asr, "takes": checks}}
    (o / f"{stem}.qa.json").write_text(json.dumps(rec, ensure_ascii=False, indent=1), encoding="utf8")
    with open(OUT / ("done.jsonl" if not fails else "failed.jsonl"), "a") as fh: fh.write(json.dumps(rec, ensure_ascii=False) + "\n")
    log(f"{key}: {ep.get('durationSec')} s -> {secs:.1f} s, voices {'+'.join(story['voice']['speakers'].values())}, "
        f"QA {'ok' if not fails else 'FAIL ' + '; '.join(fails)}, {len(flags)} flag(s), voice {t1 - t0:.0f} s + render {t2 - t1:.0f} s")
    return not fails


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("what", choices=["setup", "run"]); ap.add_argument("--weeks", default="all")
    ap.add_argument("--only", default=""); ap.add_argument("--limit", type=int); ap.add_argument("--redo", action="store_true")
    a = ap.parse_args()
    if a.what == "setup": return setup()
    OUT.mkdir(parents=True, exist_ok=True); cache = OUT / "takes"; cache.mkdir(exist_ok=True)
    logf = open(OUT / f"run-{time.strftime('%Y-%m-%d')}.log", "a")
    def log(s): s = time.strftime("%H:%M:%S ") + s; print(s, flush=True); logf.write(s + "\n"); logf.flush()
    done = set()                                    # a video counts as done only if its record is whole and its files play
    if (OUT / "done.jsonl").exists():
        for l in (OUT / "done.jsonl").read_text(errors="replace").splitlines():
            try: r = json.loads(l)
            except ValueError: continue             # a line cut off when the drive went away
            f = Path(r.get("file", ""))
            if f.exists() and f.stat().st_size > 0 and f.with_suffix(".vtt").exists():
                try:
                    if R.duration(f) > 5: done.add(r["key"])
                except Exception: pass
    weeks = sorted(p.name for p in SYL.glob("2000-*") if (p / "manifest.json").exists()) if a.weeks == "all" else a.weeks.split(",")
    only = {x.strip() for x in a.only.split(",") if x.strip()}
    holder = {}
    def maya():
        if "m" not in holder: holder["m"] = R.Maya()
        return holder["m"]
    n = ok = 0; t0 = time.time()
    try:
        for w in weeks:
            man = json.loads((SYL / w / "manifest.json").read_text(encoding="utf8"))
            for ep in man["episodes"]:
                stem = Path(ep["mp4"]).stem
                if only and ep["id"] not in only and stem not in only: continue
                if f"syllabus/{w}/{stem}" in done and not a.redo: continue
                if a.limit and n >= a.limit: break
                if not OUT.exists() or not ROOT.exists():   # the drive went away: stop cleanly, the watcher restarts us
                    print("drive gone: stopping", flush=True); sys.exit(3)
                n += 1
                try: ok += one(w, ep, maya, cache, log, a.redo)
                except Exception as e:
                    if not OUT.exists(): print("drive gone: stopping", flush=True); sys.exit(3)
                    log(f"FAIL syllabus/{w}/{stem}: {str(e)[-400:]}")
                    with open(OUT / "failed.jsonl", "a") as fh:
                        fh.write(json.dumps({"key": f"syllabus/{w}/{stem}", "at": time.strftime("%Y-%m-%dT%H:%M:%S"),
                                             "error": traceback.format_exc()[-1500:]}) + "\n")
    finally:
        if "m" in holder: holder["m"].close()
    log(f"run finished: {ok} of {n} passed in {(time.time() - t0) / 60:.0f} min")


if __name__ == "__main__":
    main()
