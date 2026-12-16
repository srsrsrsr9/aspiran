#!/usr/bin/env python3
"""revoice: give a finished short a new ElevenLabs voice, using only its MP4 and captions.

    ELEVENLABS_API_KEY=... python3 content/tools/story/revoice.py content/motion/shorts/2001-01 [--only 001,002]
        [--model eleven_flash_v2_5] [--voice <id>] [--keep-credits 4000] [--dry]

Why it works from the finished video: the pictures and scripts these shorts were made from are gone; the MP4, its .vtt
and the poster are all that's left. The captions hold every spoken word with its time, so:
  1. The .vtt cues are joined into sentence groups (cues that run on without a pause).
  2. Each group is voiced once with ElevenLabs (with-timestamps). Answers are cached in <pack>/.revoice-cache/, keyed
     by model, voice and text, so nothing is ever paid for twice.
  3. The video between one group's start and the next is slowed or sped up to fit the new voice, keeping the
     pauses. Shots are slow pushes, so a change of 10 to 30% doesn't show.
  4. New captions are timed from ElevenLabs' character times; the manifest's durationSec and voice are updated.
The first run of a pack copies the old MP4 and VTT to content/motion/shorts-fish/<pack>/ before anything is replaced.

Credits: before each video it asks ElevenLabs how many are left and stops when the video would leave fewer than
--keep-credits. The key comes from ELEVENLABS_API_KEY (or the macOS Keychain, service elevenlabs-api-key, account
aspiran); it is never written anywhere.
"""
import argparse, base64, hashlib, json, os, re, shutil, subprocess, sys, tempfile, time, urllib.error, urllib.request
from pathlib import Path

FPS = 30
JOIN_GAP = 0.12                      # cues closer than this are one sentence group
SUMEET = "5x75eykrmdby4c1wlkAP"      # the explainers' voice, Indian English and Hindi
RATES = {}                           # model -> credits per character, read from /v1/models


def key():
    k = os.environ.get("ELEVENLABS_API_KEY")
    if k: return k.strip()
    r = subprocess.run(["security", "find-generic-password", "-a", "aspiran", "-s", "elevenlabs-api-key", "-w"],
                       capture_output=True, text=True)
    if r.returncode == 0 and r.stdout.strip(): return r.stdout.strip()
    sys.exit("No ElevenLabs key: set ELEVENLABS_API_KEY.")


def api(path, body=None, tries=5):
    url = "https://api.elevenlabs.io" + path
    for a in range(tries):
        req = urllib.request.Request(url, data=None if body is None else json.dumps(body).encode(),
                                     method="GET" if body is None else "POST",
                                     headers={"xi-api-key": key(), "Content-Type": "application/json"})
        try:
            return json.loads(urllib.request.urlopen(req, timeout=180).read())
        except urllib.error.HTTPError as e:
            msg = e.read()[:400].decode("utf8", "replace")
            if e.code in (401, 402, 403) or "quota" in msg.lower(): sys.exit(f"ElevenLabs refused ({e.code}): {msg}")
            if a == tries - 1: raise RuntimeError(f"ElevenLabs {e.code}: {msg}")
        except Exception as e:  # network
            if a == tries - 1: raise
        time.sleep(3 * (a + 1))


def credits_left():
    s = api("/v1/user/subscription")
    return s["character_limit"] - s["character_count"]


def rate(model):
    if not RATES:
        for m in api("/v1/models"):
            r = (m.get("model_rates") or {}).get("character_cost_multiplier")
            RATES[m["model_id"]] = float(r) if r is not None else 1.0
    return RATES.get(model, 1.0)


def run(cmd):
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode: sys.exit(f"Failed: {' '.join(map(str, cmd[:8]))} …\n{r.stderr[-1500:]}")
    return r.stdout


def duration(p):
    return float(run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(p)]).strip())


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


def tts(cache, text, lang, model, voice, dry):
    h = hashlib.sha1(json.dumps([model, voice, lang, text], ensure_ascii=False).encode()).hexdigest()[:20]
    f = cache / f"{h}.json"
    if f.exists(): return json.loads(f.read_text()), 0
    if dry: return None, len(text)
    body = {"text": text, "model_id": model, "voice_settings": {"stability": 0.5, "similarity_boost": 0.75, "speed": 1.0}}
    if "flash" in model or "turbo" in model: body["language_code"] = lang
    j = api(f"/v1/text-to-speech/{voice}/with-timestamps?output_format=mp3_44100_128", body)
    if not j.get("audio_base64"): sys.exit("ElevenLabs sent no audio")
    f.write_text(json.dumps(j))
    return j, len(text)


def char_times(j, text):
    """(start, end) per character of text, from ElevenLabs' alignment; spread by length if it doesn't line up."""
    al = j.get("alignment") or {}
    chars = al.get("characters") or []
    if "".join(chars) == text:
        return list(zip(al["character_start_times_seconds"], al["character_end_times_seconds"]))
    end = (al.get("character_end_times_seconds") or [0])[-1] or 1.0
    n = max(1, len(text))
    return [(end * i / n, end * (i + 1) / n) for i in range(n)]


def revoice(pack, ep, lang, model, voice, dry, work):
    stem = Path(ep["mp4"]).stem
    mp4, vtt = pack / ep["mp4"], pack / ep["vtt"]
    cues = parse_vtt(vtt); gs = groups_of(cues)
    cache = pack / ".revoice-cache"; cache.mkdir(exist_ok=True)
    spent = 0; clips = []
    for g in gs:
        j, n = tts(cache, g["text"], lang, model, voice, dry); spent += n; clips.append(j)
    if dry: return spent, None
    total_old = duration(mp4)
    bounds = [0.0] + [g["start"] for g in gs[1:]] + [total_old]
    tmp = Path(tempfile.mkdtemp(dir=work))
    vf, segs, new_cues = [], [], []
    frame0 = 0; t_new = 0.0; ratios = []
    for i, (g, j) in enumerate(zip(gs, clips)):
        a, b = bounds[i], bounds[i + 1]
        lead = g["start"] - a
        tail = max(0.25, b - g["end"])
        times = char_times(j, g["text"])
        speech = (times[-1][1] if times else 0.0) + 0.05
        audio = tmp / f"g{i:02d}.mp3"; audio.write_bytes(base64.b64decode(j["audio_base64"]))
        speech = min(speech, duration(audio))
        new_len = lead + speech + tail
        frame1 = round((t_new + new_len) * FPS); nframes = frame1 - frame0
        seg_len = nframes / FPS
        r = seg_len / (b - a); ratios.append(round(r, 2))
        vf.append(f"[0:v]trim=start={a:.3f}:end={b:.3f},setpts=(PTS-STARTPTS)*{r:.5f},fps={FPS},"
                  f"tpad=stop_mode=clone:stop_duration=2,trim=end_frame={nframes},setpts=PTS-STARTPTS[v{i}]")
        seg = tmp / f"s{i:02d}.wav"
        run(["ffmpeg", "-y", "-v", "error", "-i", str(audio), "-af",
             f"atrim=0:{speech:.3f},adelay={int(lead * 1000)}:all=1,apad,atrim=0:{seg_len:.5f}",
             "-ar", "44100", "-ac", "1", str(seg)])
        segs.append(seg)
        # captions: each cue's characters inside the group text
        pos = 0
        for c in g["cues"]:
            k = g["text"].find(c["text"], pos); k = pos if k < 0 else k
            span = times[k:k + len(c["text"])] or times[-1:]
            pos = k + len(c["text"])
            new_cues.append((t_new + lead + span[0][0], t_new + lead + span[-1][1], c["text"]))
        t_new += seg_len; frame0 = frame1
    # video
    vfile = tmp / "v.mp4"
    fc = ";".join(vf) + ";" + "".join(f"[v{i}]" for i in range(len(gs))) + f"concat=n={len(gs)}:v=1:a=0[v]"
    (tmp / "fc.txt").write_text(fc)
    run(["ffmpeg", "-y", "-v", "error", "-i", str(mp4), "-filter_complex_script", str(tmp / "fc.txt"), "-map", "[v]",
         "-c:v", "libx264", "-preset", "medium", "-crf", "20", "-pix_fmt", "yuv420p", "-r", str(FPS), str(vfile)])
    lst = tmp / "a.txt"; lst.write_text("".join(f"file '{s}'\n" for s in segs))
    afile = tmp / "a.wav"
    run(["ffmpeg", "-y", "-v", "error", "-f", "concat", "-safe", "0", "-i", str(lst), "-af", "loudnorm=I=-16:TP=-1.5:LRA=11",
         "-ar", "44100", str(afile)])
    out = tmp / "out.mp4"
    run(["ffmpeg", "-y", "-v", "error", "-i", str(vfile), "-i", str(afile), "-map", "0:v", "-map", "1:a", "-c:v", "copy",
         "-c:a", "aac", "-b:a", "128k", "-shortest", "-movflags", "+faststart", str(out)])
    # keep the Fish originals once
    keep = pack.parent.parent / "shorts-fish" / pack.name; keep.mkdir(parents=True, exist_ok=True)
    for f in (mp4, vtt):
        if not (keep / f.name).exists(): shutil.copy2(f, keep / f.name)
    shutil.move(str(out), mp4)
    vtt.write_text("WEBVTT\n\n" + "\n".join(f"{n}\n{ts(a)} --> {ts(b)}\n{t}\n" for n, (a, b, t) in enumerate(new_cues, 1)),
                   encoding="utf8")
    shutil.rmtree(tmp, ignore_errors=True)
    return spent, {"seconds": round(duration(mp4), 1), "old": round(total_old, 1), "stretch": [min(ratios), max(ratios)]}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("pack"); ap.add_argument("--only", default="")
    ap.add_argument("--model", default="eleven_flash_v2_5"); ap.add_argument("--voice", default=SUMEET)
    ap.add_argument("--keep-credits", type=int, default=4000); ap.add_argument("--dry", action="store_true")
    a = ap.parse_args()
    pack = Path(a.pack); man = pack / "manifest.json"; m = json.loads(man.read_text(encoding="utf8"))
    lang = m.get("lang", "en"); only = {x.strip() for x in a.only.split(",") if x.strip()}
    per = rate(a.model)
    work = Path(tempfile.mkdtemp(prefix="revoice-"))
    log = pack / "revoice-log.json"
    done = json.loads(log.read_text()) if log.exists() else {}
    total = 0
    for ep in m["episodes"]:
        nn = ep["mp4"][:3]
        if only and nn not in only and ep["id"] not in only: continue
        if done.get(ep["id"], {}).get("voice") == a.voice and done[ep["id"]].get("model") == a.model:
            print(f"{ep['mp4']}: already done"); continue
        need = int(sum(len(g["text"]) for g in groups_of(parse_vtt(pack / ep["vtt"]))) * per) + 1
        if not a.dry:
            left = credits_left()
            if left - need < a.keep_credits:
                print(f"Stopping before {ep['mp4']}: {left} credits left, it needs about {need}, keeping {a.keep_credits}.")
                break
        spent, info = revoice(pack, ep, lang, a.model, a.voice, a.dry, work)
        total += int(spent * per)
        if a.dry: print(f"{ep['mp4']}: would use about {int(spent * per)} credits"); continue
        ep["durationSec"] = info["seconds"]
        ep["voice"] = {"provider": "elevenlabs", "model": a.model, "voiceId": a.voice}
        done[ep["id"]] = {"voice": a.voice, "model": a.model, "credits": int(spent * per), **info,
                          "at": time.strftime("%Y-%m-%dT%H:%M:%S")}
        if all(e.get("voice", {}).get("provider") == "elevenlabs" for e in m["episodes"]):
            m["voice"] = {"provider": "elevenlabs", "model": a.model, "voiceId": a.voice}
            for e in m["episodes"]: e.pop("voice", None)
        else:
            m["voice"] = {"provider": "mixed", "note": "Episodes with their own voice field were re-voiced with ElevenLabs; the rest still use Fish Audio."}
        man.write_text(json.dumps(m, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
        log.write_text(json.dumps(done, indent=1) + "\n")
        print(f"{ep['mp4']}: done, {int(spent * per)} credits, {info['old']} s -> {info['seconds']} s, stretch {info['stretch']}")
    print(f"Total this run: about {total} credits" + ("" if a.dry else f"; left now: {credits_left()}"))
    shutil.rmtree(work, ignore_errors=True)


if __name__ == "__main__":
    main()
