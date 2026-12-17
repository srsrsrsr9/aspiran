#!/usr/bin/env python3
"""revoice: give finished videos new Maya 2 voices, on this Mac, for free. Shorts keep their cast: each character
(narrator, the two sides of a debate, the exam-tip voice, an aside) gets its own Maya voice of the right gender.

Illustrated shorts (and any pack folder with a manifest, mp4 and vtt), from the finished video and its captions.
First read each short's cast from its original video (CPU only, no Maya), then re-voice:
    python3 content/tools/story/revoice.py cast 2001-06|all [--only 061] [--redo]   -> content/tools/story/casts/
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
  2. A short is re-voiced only from its cast file (casts/<pack>/<nn-id>.json, made by `cast`, see cast.py); without
     one it is refused. The .vtt cues are joined into sentence groups (cues that run on without a pause, one speaker);
     each group is one Maya line in that speaker's voice. Character lines get two takes and the livelier is kept, with a
     light [excited]/[laughs] tag where the text calls for it (never in TRAGIC pieces). Digits stay digits.
  3. The video between one group's start and the next is slowed or sped up to fit the new voice, keeping the pauses.
     Never sped up past 0.85: Maya speaks faster than the old voices, so a quick line gets a longer pause instead.
     The stretch per group is logged; above 1.15 is flagged for a look.
  4. Maya gives no word times, so new captions share each group's speech time by length.
  5. The old video's quiet background drone, cut from the gaps between its lines, is looped under the new voice.
  6. QA gate (DIR/<pack>/<nn-id>.qa.json, summary DIR/qa-<date>.md): a line whose voice sounds the other gender from
     its cast, or captions out of order, fails it (not counted done; listed in DIR/failed.jsonl). Flags for a listen:
     Hindi words the recogniser didn't hear back (IndicConformer), loudness off -16 LUFS, true peak above -1 dBTP,
     silences over 1.6 s, stretch outside 0.85-1.15. English words: faster-whisper small.en.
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
sys.path.insert(0, str(HERE.parent / "cartesia")); sys.path.insert(0, str(HERE))
from maya import Maya, VOICE  # noqa: E402
import cast as C, voiceqa as Q  # noqa: E402

FPS = 30
JOIN_GAP = 0.12                      # cues closer than this are one sentence group
FLAG = (0.85, 1.15)                  # stretch outside this gets flagged
PREVOICE = 10                        # explainers voiced per Maya load: one load, and finished videos every ~10
TRIES = 2                            # takes per character line; the liveliest is kept (narrator lines: one take)
ASR_NEED = 0.85                      # Hindi: share of the script the recogniser must hear back, else flagged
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
    """Sentence groups: cues that run on without a pause, and (when the cues carry a cast) by one speaker."""
    gs = []
    for c in cues:
        if gs and c["start"] - gs[-1]["end"] < JOIN_GAP and c.get("speaker") == gs[-1]["cues"][-1].get("speaker"):
            gs[-1]["cues"].append(c); gs[-1]["end"] = c["end"]
        else:
            gs.append({"start": c["start"], "end": c["end"], "cues": [c]})
    for g in gs:
        g["text"] = " ".join(c["text"] for c in g["cues"])
        g["speaker"] = g["cues"][0].get("speaker")
    return gs


def take(maya, cache, text, lang, voice=None, variant=0):
    """The Maya take for one group (cached by voice, language and text, tags included; variant: a second try)."""
    voice = voice or VOICE[lang]
    h = hashlib.sha1(json.dumps(["maya2", voice, lang, text] + ([variant] if variant else []), ensure_ascii=False).encode()).hexdigest()[:20]
    f = cache / f"{h}.wav"
    if not f.exists():
        part = f.with_suffix(".part.wav")
        t0 = time.time(); m = maya(); t1 = time.time()
        m.say(text, lang, part, voice=voice); part.rename(f)
        STATS["load"] += t1 - t0; STATS["speak"] += time.time() - t1; STATS["audio"] += duration(f)
    return f


def best_take(maya, cache, text, lang, voice, gender):
    """A character line: TRIES takes, keep the liveliest (pitch movement) that sounds the right gender."""
    tries = [take(maya, cache, text, lang, voice, k) for k in range(TRIES)]
    ok = [t for t in tries if Q.take_gender(t) in (None, gender)]
    for k in range(TRIES, TRIES + 2):          # neither sounds right: two more tries before QA fails it
        if ok: break
        t = take(maya, cache, text, lang, voice, k)
        if Q.take_gender(t) in (None, gender): ok = [t]
    ok = ok or tries
    return max(ok, key=Q.liveliness)


def right_take(maya, cache, text, lang, voice, gender):
    """A narrator, tip or aside line: one take, and up to two more if it doesn't sound the cast's gender
    (Maya now and then drifts on a line; Siddhant read as female on 13 lines in the first full run)."""
    t = take(maya, cache, text, lang, voice)
    for k in (1, 2):
        if Q.take_gender(t) in (None, gender): break
        t = take(maya, cache, text, lang, voice, k)
    return t


def cue_times(g, a, b):
    """Each cue's (start, end) inside a take whose speech runs a..b: shared by length, a pause after a sentence end."""
    w = [len(c["text"]) + (6 if c["text"].rstrip()[-1:] in ".?!।," else 1) for c in g["cues"]]
    tot, t, out = sum(w), a, []
    for c, k in zip(g["cues"], w):
        d = (b - a) * k / tot; out.append((t, t + d)); t += d
    return out


def with_cast(cues, cast):
    """Put the cast's speaker on each cue. The cast must be for this very caption file (same cues, same words)."""
    cc = cast["cues"]
    if len(cc) != len(cues) or any(a["text"] != b["text"] for a, b in zip(cc, cues)):
        raise RuntimeError("the cast file is out of date for this video (its cues differ): run `revoice.py cast` again")
    for c, k in zip(cues, cc): c["speaker"] = k["speaker"]
    return cues


def revoice_one(mp4, vtt, lang, maya, cache, dest_mp4, cast, tone="NEUTRAL", bed=True):
    """Re-voice one video (see _revoice_one); its temp folder is removed whether it works or fails."""
    tmp = Path(tempfile.mkdtemp(prefix="revoice-"))
    try:
        return _revoice_one(mp4, vtt, lang, maya, cache, dest_mp4, cast, tone, bed, tmp)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def _revoice_one(mp4, vtt, lang, maya, cache, dest_mp4, cast, tone, bed, tmp):
    """Re-voice one video into dest_mp4 (+ .vtt), each line in its cast voice. Returns info with stretch and QA."""
    old_gs = groups_of(parse_vtt(vtt))                       # the old timing, for the drone
    gs = groups_of(with_cast(parse_vtt(vtt), cast))
    sp = cast["speakers"]
    takes = [best_take(maya, cache, C.tagged(g["text"], g["speaker"], tone), lang, sp[g["speaker"]]["voice"], sp[g["speaker"]]["gender"])
             if g["speaker"] in C.CHARACTERS else
             right_take(maya, cache, C.tagged(g["text"], g["speaker"], tone), lang, sp[g["speaker"]]["voice"], sp[g["speaker"]]["gender"])
             for g in gs]
    total_old = duration(mp4)
    bounds = [0.0] + [g["start"] for g in gs[1:]] + [total_old]
    vf, segs, new_cues, stretch = [], [], [], []
    frame0 = 0; t_new = 0.0
    for i, (g, tk) in enumerate(zip(gs, takes)):
        a, b = bounds[i], bounds[i + 1]
        lead = g["start"] - a
        tail = max(0.25, b - g["end"])
        s0, s1 = speech_span(tk)
        speech = s1 - s0 + 0.05
        need = lead + speech + tail
        new_len = max(need, FLOOR * (b - a))   # Maya is quicker than the old voices: pad, don't rush
        lead += (new_len - need) / 2           # the padding goes half before the line, half after: no long dead gap
        frame1 = round((t_new + new_len) * FPS); nframes = frame1 - frame0
        seg_len = nframes / FPS
        r = seg_len / max(0.04, b - a)
        stretch.append({"group": i + 1, "ratio": round(r, 3), "old": round(b - a, 2), "new": round(seg_len, 2),
                        "voice": round(need / max(0.04, b - a), 3), "speaker": g["speaker"],
                        "flag": not (FLAG[0] - 0.005 <= r <= FLAG[1]), "text": g["text"][:60],
                        "at": round(t_new + lead, 2), "speech": round(speech, 2)})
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
    voice_wav = tmp / "voice.wav"
    run(["ffmpeg", "-y", "-v", "error", "-f", "concat", "-safe", "0", "-i", lst, "-af", "loudnorm=I=-16:TP=-1.5:LRA=11", "-ar", "44100", voice_wav])
    # the old video's quiet drone, looped from its own gaps, under the new voice at its old level
    bd = Q.bed_material(mp4, old_gs) if bed else None
    afile = tmp / "a.wav"
    if bd:
        Q.bed_wav(bd, duration(voice_wav), tmp / "bed.wav")
        run(["ffmpeg", "-y", "-v", "error", "-i", voice_wav, "-i", tmp / "bed.wav", "-filter_complex",
             "[0:a][1:a]amix=inputs=2:normalize=0:duration=first,alimiter=limit=0.84:level=disabled", "-ar", "44100", afile])
    else:
        shutil.copy(voice_wav, afile)
    dest_mp4.parent.mkdir(parents=True, exist_ok=True)
    part = dest_mp4.with_suffix(".part.mp4")
    run(["ffmpeg", "-y", "-v", "error", "-i", vfile, "-i", afile, "-map", "0:v", "-map", "1:a", "-c:v", "copy",
         "-c:a", "aac", "-b:a", "128k", "-shortest", "-movflags", "+faststart", part])
    new_vtt = dest_mp4.with_suffix(".vtt")
    new_vtt.write_text(
        "WEBVTT\n\n" + "\n".join(f"{n}\n{ts(a)} --> {ts(b)}\n{t}\n" for n, (a, b, t) in enumerate(new_cues, 1)), encoding="utf8")
    part.rename(dest_mp4)
    rs = [s["ratio"] for s in stretch]
    info = {"seconds": round(duration(dest_mp4), 1), "old": round(total_old, 1), "stretch": [min(rs), max(rs)],
            "flagged": [s for s in stretch if s["flag"]], "groups": stretch, "speechChars": sum(len(g["text"]) for g in gs),
            "voices": {k: v["voice"] for k, v in sp.items()}, "bed": bd and {"seconds": bd["seconds"], "rms_db": bd["rms_db"]}}
    info["qa"] = qa(gs, takes, stretch, cast, lang, voice_wav, dest_mp4, new_cues, len(parse_vtt(vtt)))
    return info


# ---------------------------------------------------------------- QA gate

def qa(gs, takes, stretch, cast, lang, voice_wav, mp4, new_cues, n_old_cues):
    """Checks a re-voiced short before it counts as done. fails: it isn't done (re-cast or fix, then run again);
    flags: done, but a person should listen. Saved next to the video as <name>.qa.json."""
    fails, flags = [], []
    sp = cast["speakers"]
    # 1. every line in the cast's gender (the voice that says it, measured, not assumed)
    for i, (g, tk, s) in enumerate(zip(gs, takes, stretch), 1):
        want = sp[g["speaker"]]["gender"]; got = Q.take_gender(tk); hz = Q.take_floor(tk)
        s["floor_hz"] = hz
        if got and got != want:
            fails.append(f"group {i} ({g['speaker']}, {sp[g['speaker']]['voice']}): sounds {'male' if got == 'm' else 'female'} "
                         f"(pitch floor {hz} Hz), cast as {'male' if want == 'm' else 'female'}: \"{g['text'][:50]}\"")
        pk = Q.peak(tk)
        if pk >= 0.995: flags.append(f"group {i}: the take reached full scale ({pk:.3f}), listen for clipping")
    # 2. words: Hindi through IndicConformer (local); English has no local recogniser yet
    asr = {"engine": None}
    if lang == "hi":
        try:
            import explainer as E          # its IndicConformer call and word score; loaded only for Hindi
            heard = E.studio_heard(voice_wav)
            sc = round(E.build.score(" ".join(g["text"] for g in gs), heard, "hi"), 3)
            asr = {"engine": "indicconformer-hi", "score": sc, "heard": heard[:4000]}
            if sc < ASR_NEED: flags.append(f"words: the recogniser matched only {sc:.0%} of the script, listen for missing or wrong words")
        except (Exception, SystemExit) as e:
            asr = {"engine": "indicconformer-hi", "error": str(e)[-300:]}; flags.append("words: the Hindi check could not run")
    else:
        try:
            import build as B              # the word score shared with the audio-notes checker (content/tools/cartesia)
            heard = Q.en_heard(voice_wav)
            sc = round(B.score(" ".join(g["text"] for g in gs), heard, "en"), 3)
            asr = {"engine": "faster-whisper-small.en", "score": sc, "heard": heard[:4000]}
            if sc < ASR_NEED: flags.append(f"words: the recogniser matched only {sc:.0%} of the script, listen for missing or wrong words")
        except (Exception, SystemExit) as e:
            asr = {"engine": "faster-whisper-small.en", "error": str(e)[-300:]}; flags.append("words: the English check could not run")
    # 3. level, peaks and silences of the finished track
    lufs, tp = Q.loudness(mp4)
    if lufs is None or abs(lufs - (-16)) > 1.5: flags.append(f"loudness {lufs} LUFS (target -16)")
    if tp is not None and tp > -1.0: flags.append(f"true peak {tp} dBTP (limit -1)")
    last = max(s["at"] + s["speech"] for s in stretch)
    for a, b in Q.silences(voice_wav):
        if a >= last - 0.1: continue        # the end card after the last line
        flags.append(f"silence {a:.1f}-{b:.1f} s ({b - a:.1f} s) in the voice")
    # 4. captions: one per old cue, in order, inside the video, each inside its line's speech
    d = duration(mp4)
    if len(new_cues) != n_old_cues: fails.append(f"captions: {len(new_cues)} cues, the old video had {n_old_cues}")
    for (a, b, t), (a2, _, _) in zip(new_cues, new_cues[1:] + [(d, d, "")]):
        if not (0 <= a < b <= d + 0.05) or b > a2 + 0.01: fails.append(f"captions out of order or outside the video at {a:.2f} s: {t[:40]}"); break
    # 5. stretch
    for s in stretch:
        if s["flag"]: flags.append(f"group {s['group']}: pictures at {s['ratio']}x (outside 0.85-1.15)")
    return {"ok": not fails, "fails": fails, "flags": flags, "lufs": lufs, "true_peak": tp, "asr": asr,
            "cast_checked": bool(cast.get("checked"))}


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


def episodes(pack, only=()):
    """(manifest, lang, [(ep, source folder)]) for the shorts of a pack (explainers are rebuilt, see `explainers`)."""
    man = json.loads((pack / "manifest.json").read_text(encoding="utf8")); lang = man.get("lang", "en")
    fish = MOTION / "shorts-fish" / pack.name; eps = []
    for ep in man["episodes"]:
        if str(ep.get("format", "")).startswith("explainer"): continue
        if only and ep["mp4"][:3] not in only and ep["id"] not in only: continue
        src = fish if (fish / ep["mp4"]).exists() and (fish / ep["vtt"]).exists() else pack   # the Fish original if kept
        eps.append((ep, src))
    return man, lang, eps


def do_cast(pack, only=(), redo=False, log=print):
    """Read each short's cast back from its original video into casts/<pack>/<nn-id>.json."""
    man, lang, eps = episodes(pack, only); n = 0
    for ep, src in eps:
        if C.load(pack.name, ep["mp4"]) and not redo: continue
        story = pack / "stories" / Path(ep["mp4"]).stem / "story.json"     # a scripted two-host video: speakers from its script
        try: c = (C.from_script(pack.name, src / ep["mp4"], src / ep["vtt"], lang, story, parse_vtt) if story.exists() else
                  C.build(pack.name, src / ep["mp4"], src / ep["vtt"], lang, ep.get("format"), groups_of, parse_vtt))
        except Exception as e:      # that short is refused later (no cast); the others go on
            log(f"FAIL cast {pack.name}/{ep['mp4'][:3]}: {str(e)[-300:]}"); continue
        c["source"] = str((src / ep["mp4"]).relative_to(MOTION))
        C.save(c); n += 1
        log(f"cast {pack.name}/{ep['mp4'][:3]} {ep.get('format')}: " +
            ", ".join(f"{k} {v['voice']} ({v['gender']}, {v['cues']} cues)" for k, v in c["speakers"].items()))
    return n


def do_pack(pack, out, maya, only=(), redo=False, limit=None, log=print, bed=True):
    man, lang, eps = episodes(pack, only)
    if lang not in VOICE: log(f"{pack.name}: language {lang} has no Maya voice, skipped"); return 0
    dest = out / pack.name; dest.mkdir(parents=True, exist_ok=True)
    cache = out / ".cache"; cache.mkdir(exist_ok=True)
    done = done_list(out); n = 0
    mout = dest / "manifest.json"
    m2 = json.loads(mout.read_text(encoding="utf8")) if mout.exists() else json.loads(json.dumps(man))
    by_id = {e["id"]: e for e in m2["episodes"]}
    for ep, src in eps:
        key = f"{pack.name}/{ep['id']}/{lang}/cast"
        if key in done and not redo: continue
        if limit is not None and n >= limit: break
        cast = C.load(pack.name, ep["mp4"])
        if not cast:   # never guess a voice: a short is re-voiced only from its cast file
            log(f"REFUSED {key}: no cast file ({C.cast_path(pack.name, ep['mp4']).relative_to(REPO)}); run `revoice.py cast {pack.name}` first")
            continue
        t0 = time.time()
        try:
            info = revoice_one(src / ep["mp4"], src / ep["vtt"], lang, maya, cache, dest / ep["mp4"], cast,
                               ep.get("tone", "NEUTRAL"), bed)
        except Exception as e:
            log(f"FAIL {key}: {str(e)[-300:]}"); continue
        q = info["qa"]
        (dest / ep["mp4"]).with_suffix(".qa.json").write_text(json.dumps({"key": key, **q, "groups": info["groups"]}, ensure_ascii=False, indent=1))
        rec = {"maya": {k: round(v, 1) for k, v in STATS.items()}, "key": key, "kind": "short", "pack": pack.name, "id": ep["id"],
               "file": str(dest / ep["mp4"]), "source": str(src / ep["mp4"]), "at": time.strftime("%Y-%m-%dT%H:%M:%S"),
               "wall": round(time.time() - t0, 1),
               **{k: info[k] for k in ("seconds", "old", "stretch", "flagged", "groups", "speechChars", "voices", "bed")},
               "qa": {k: q[k] for k in ("ok", "fails", "flags", "lufs", "true_peak")} | {"asr": {k: v for k, v in q["asr"].items() if k != "heard"}}}
        if not q["ok"]:
            with (out / "failed.jsonl").open("a") as fh: fh.write(json.dumps(rec, ensure_ascii=False) + "\n")
            log(f"QA FAILED {key} (not counted as done): " + "; ".join(q["fails"])[:600]); continue
        e2 = by_id[ep["id"]]; e2["durationSec"] = info["seconds"]
        e2["voice"] = {"provider": "aspiran-studio", "engine": "maya2", "voices": info["voices"]}
        m2["voice"] = {"provider": "aspiran-studio", "engine": "maya2", "note": "per episode: each line in its cast voice"}
        mout.write_text(json.dumps(m2, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
        mark_done(out, rec); n += 1
        log(f"{key}: {info['old']} s -> {info['seconds']} s, stretch {info['stretch'][0]}-{info['stretch'][1]}, "
            f"voices {', '.join(f'{k} {v}' for k, v in info['voices'].items())}, QA ok, {len(q['flags'])} flag(s), {rec['wall']} s")
    return n


def qa_summary(out, log=print):
    """List every finished short with QA flags, and every one that failed, for a person to listen to."""
    done = done_list(out)
    failed = {}
    if (out / "failed.jsonl").exists():
        for l in (out / "failed.jsonl").read_text().splitlines():
            if l.strip(): j = json.loads(l); failed[j["key"]] = j
    failed = {k: v for k, v in failed.items() if k not in done or done[k]["at"] < v["at"]}
    lines = [f"# Re-voice QA, {time.strftime('%Y-%m-%d %H:%M')}", "",
             f"Done: {sum(1 for d in done.values() if d.get('kind') == 'short' and 'qa' in d)} shorts. "
             f"Failed QA (not done): {len(failed)}.", ""]
    if failed:
        lines += ["## Failed (fix the cast or the line, then run again)", ""]
        for k, v in sorted(failed.items()): lines.append(f"- {k}: " + "; ".join(v["qa"]["fails"]))
        lines.append("")
    fl = [(k, d) for k, d in sorted(done.items()) if d.get("qa", {}).get("flags")]
    if fl:
        lines += ["## Done, but listen to these", ""]
        for k, d in fl: lines.append(f"- {k} ({d['file']}): " + "; ".join(d["qa"]["flags"]))
    p = out / f"qa-{time.strftime('%Y-%m-%d')}.md"; p.write_text("\n".join(lines) + "\n", encoding="utf8")
    log(f"QA summary: {p} ({len(failed)} failed, {len(fl)} with flags)")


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


def old_len(p):
    """The old video's length, None when it is missing or unreadable (215 and 278 in the repo are cut off)."""
    try: return round(duration(p), 1) if p.exists() else None
    except Exception: return None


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
           "old": old_len(old),
           "speechChars": sum(len(s.get("say", "")) for s in json.loads((work / spec_name).read_text())["segments"])}
    mark_done(out, rec)
    log(f"{key}: {rec['old']} s -> {rec['seconds']} s, {rec['wall']} s")
    return 1


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("what", help="a pack folder, 'batch', 'cast' or 'explainers'")
    ap.add_argument("pack", nargs="?", default="", help="cast: a pack, or 'all'")
    ap.add_argument("--no-bed", action="store_true", help="shorts: leave out the old video's quiet background drone")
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
            for f, w in part:
                try: n += do_explainer(f, a.lang, out, w, log)
                except Exception as e: log(f"FAIL explainers/{f.name}/{a.lang}: {str(e)[-300:]}")   # one bad video never stops the rest
        log(f"explainers: {n} made"); return
    def shorts_packs(sel):
        if sel == "all":
            return sorted(p.parent for p in (MOTION / "shorts").glob("*/manifest.json")
                          if json.loads(p.read_text()).get("series") == "illustrated-shorts")
        return [pack_dir(x.strip()) for x in sel.split(",") if x.strip()]
    only = {x.strip() for x in a.only.split(",") if x.strip()}
    if a.what == "cast":       # CPU only: no Maya
        n = sum(do_cast(p, only, a.redo, log) for p in shorts_packs(a.pack or a.packs))
        log(f"cast: {n} cast file(s) written to {C.CASTS.relative_to(REPO)}"); return
    maya = LazyMaya()
    try:
        if a.what == "batch":
            left = a.limit; total = 0
            for p in shorts_packs(a.packs):
                k = do_pack(p, out, maya, redo=a.redo, limit=left, log=log, bed=not a.no_bed); total += k
                if left is not None:
                    left -= k
                    if left <= 0: break
            log(f"batch: {total} made")
        else:
            do_pack(pack_dir(a.what), out, maya, only, a.redo, a.limit, log, bed=not a.no_bed)
    finally:
        maya.close()
        qa_summary(out, log)


if __name__ == "__main__":
    main()
