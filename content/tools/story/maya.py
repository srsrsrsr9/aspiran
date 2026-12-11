"""maya: speak lines with Maya 2 (Aspiran Studio, on this Mac), keeping the model loaded between lines.

    from maya import Maya, VOICE
    with Maya() as m:
        m.say("Hello.", "en", "out.wav")             # voice by language: English Siddhant, Hindi Ahana
        m.say("नमस्ते।", "hi", "out.mp3", voice="Ahana")

Maya 2 is the only narration voice (owner, 11 Dec 2026): ElevenLabs and Fish Audio are retired, with no fallback.
It runs Aspiran Studio's ~/AspiranStudio/lib/aspiran_tts_server.py inside the kit's own Python and config (external
drive plugged in), so the model loads once (about a minute) and each line then takes seconds. It needs the Mac's GPU
(Metal): run tools that use it outside any sandbox. One Maya at a time: a lock keeps calls from several threads in turn.
Long text is cut at sentence ends into pieces of at most PIECE characters (Maya works best on short requests) and the
pieces are joined with a short pause, as the kit's `narrate` command does. Text is spoken as written: digits stay digits.
"""
import json, os, re, shutil, subprocess, tempfile, threading
from pathlib import Path

STUDIO = Path(os.environ.get("ASPIRAN_STUDIO", Path.home() / "AspiranStudio"))
VOICE = {"en": "Siddhant", "hi": "Ahana"}       # approved by the owner (7 and 11 Dec 2026)
PIECE = 280
PAUSE = 0.3
SENT_END = re.compile(r"(?<=[.?!।॥])\s+|\n{2,}")


def pieces(text, limit=PIECE):
    out, cur = [], ""
    for s in SENT_END.split(text.strip()):
        s = s.strip()
        while len(s) > limit:
            cut = max(s.rfind(",", 0, limit), s.rfind(" ", 0, limit))
            cut = cut if cut > limit // 3 else limit
            if cur: out.append(cur); cur = ""
            out.append(s[:cut + 1].strip()); s = s[cut + 1:].strip()
        if not s: continue
        if cur and len(cur) + 1 + len(s) > limit: out.append(cur); cur = s
        else: cur = f"{cur} {s}".strip()
    if cur: out.append(cur)
    return out


class Maya:
    def __init__(self, model=None):
        env = dict(os.environ)
        if model: env["TTS_MODEL"] = model
        self.p = subprocess.Popen(
            ["bash", "-c", f'. "{STUDIO}/lib/common.sh" || exit 1; exec "$VENV_PY" "$STUDIO/lib/aspiran_tts_server.py"'],
            stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True, env=env, bufsize=1)
        ready = self.p.stdout.readline()
        if not ready.strip().startswith("{") or not json.loads(ready).get("ok"):
            self.close()
            raise RuntimeError(f"Maya did not start ({ready.strip()[:200] or 'no answer'}). Is the drive plugged in, and is this run outside the sandbox?")
        self.lock = threading.Lock()

    def _one(self, text, lang, voice, out):
        # the kit's server moves its temp file into place with os.replace, which fails across disks (the external
        # drive): it writes into a local temp folder and the file is moved from there
        out = Path(out); local = Path(tempfile.mkdtemp(prefix="maya-one-")) / ("x" + out.suffix)
        self.p.stdin.write(json.dumps({"text": text, "voice": voice, "lang": lang, "out": str(local)}, ensure_ascii=False) + "\n")
        self.p.stdin.flush()
        r = json.loads(self.p.stdout.readline() or '{"ok": false, "error": "Maya stopped"}')
        if not r.get("ok"): raise RuntimeError(f"Maya: {r.get('error')}")
        shutil.move(str(local), str(out)); local.parent.rmdir()

    def say(self, text, lang, out, voice=None):
        """Speak text into out (.wav or .mp3). Returns out."""
        voice = voice or VOICE.get(lang, "Ahana")
        out = Path(out); parts = pieces(text)
        with self.lock:
            if len(parts) == 1: self._one(parts[0], lang, voice, out); return out
            tmp = Path(tempfile.mkdtemp(prefix="maya-"))
            wavs = []
            for k, t in enumerate(parts):
                w = tmp / f"{k:03d}.wav"; self._one(t, lang, voice, w); wavs.append(w)
        gap = tmp / "gap.wav"
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "lavfi", "-i", f"anullsrc=r=24000:cl=mono", "-t", str(PAUSE), str(gap)], check=True)
        lst = tmp / "l.txt"
        lst.write_text("".join(f"file '{w}'\n" + (f"file '{gap}'\n" if k < len(wavs) - 1 else "") for k, w in enumerate(wavs)))
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "concat", "-safe", "0", "-i", str(lst), "-ar", "24000", "-ac", "1",
                        *(["-codec:a", "libmp3lame", "-q:a", "2"] if out.suffix == ".mp3" else []), str(out)], check=True)
        for f in tmp.iterdir(): f.unlink()
        tmp.rmdir()
        return out

    def close(self):
        if self.p.poll() is None:
            try: self.p.stdin.close(); self.p.wait(timeout=20)
            except Exception: self.p.kill()

    def __enter__(self): return self
    def __exit__(self, *a): self.close()
