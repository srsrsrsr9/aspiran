"""maya: speak lines with Maya 2 (Aspiran Studio, on this Mac), keeping the model loaded between lines.

    from maya import Maya, VOICE
    with Maya() as m:
        m.say("Hello.", "en", "out.wav")             # voice by language: English Siddhant, Hindi Ahana
        m.say("नमस्ते।", "hi", "out.mp3", voice="Ahana")

Maya 2 is the only narration voice (owner, 11 Dec 2026): ElevenLabs and Fish Audio are retired, with no fallback.
It runs maya_server.py (next to this file) inside Aspiran Studio's own Python and config (external drive plugged in), so
the model loads once (about two minutes) and each line then takes seconds. Any library voice works, with its gain_db
applied before the WAV is written; inline tags such as [excited] pass through. It needs the Mac's GPU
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
            ["bash", "-c", f'. "{STUDIO}/lib/common.sh" || exit 1; exec "$VENV_PY" "$0"', str(Path(__file__).resolve().parent / "maya_server.py")],
            stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True, env=env, bufsize=1)
        ready = self.p.stdout.readline()
        if not ready.strip().startswith("{") or not json.loads(ready).get("ok"):
            self.close()
            raise RuntimeError(f"Maya did not start ({ready.strip()[:200] or 'no answer'}). Is the drive plugged in, and is this run outside the sandbox?")
        self.lock = threading.Lock()

    def _one(self, text, lang, voice, out, temperature=None):
        # written into a local temp folder first and moved (a rename can't cross to the external drive)
        out = Path(out); local = Path(tempfile.mkdtemp(prefix="maya-one-")) / "x.wav"
        try:
            req = {"text": text, "voice": voice, "lang": lang, "out": str(local)}
            if temperature is not None: req["temperature"] = temperature
            self.p.stdin.write(json.dumps(req, ensure_ascii=False) + "\n")
            self.p.stdin.flush()
            r = json.loads(self.p.stdout.readline() or '{"ok": false, "error": "Maya stopped"}')
            if not r.get("ok"): raise RuntimeError(f"Maya: {r.get('error')}")
            self.peak = max(getattr(self, "peak", 0.0), r.get("peak", 0.0))
            if out.suffix == ".wav": shutil.move(str(local), str(out))
            else:
                subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(local), "-codec:a", "libmp3lame", "-q:a", "2", str(out)], check=True)
                local.unlink()
        finally:
            shutil.rmtree(local.parent, ignore_errors=True)

    def say(self, text, lang, out, voice=None, temperature=None):
        """Speak text into out (.wav or .mp3). Returns out."""
        voice = voice or VOICE.get(lang, "Ahana")
        out = Path(out); parts = pieces(text)
        with self.lock:
            self.peak = 0.0                 # loudest sample of this line, after gain (1.0 means it clipped)
            if len(parts) == 1: self._one(parts[0], lang, voice, out, temperature); return out
            tmp = Path(tempfile.mkdtemp(prefix="maya-"))
            wavs = []
            for k, t in enumerate(parts):
                w = tmp / f"{k:03d}.wav"; self._one(t, lang, voice, w, temperature); wavs.append(w)
        gap = tmp / "gap.wav"
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "lavfi", "-i", f"anullsrc=r=24000:cl=mono", "-t", str(PAUSE), str(gap)], check=True)
        lst = tmp / "l.txt"
        lst.write_text("".join(f"file '{w}'\n" + (f"file '{gap}'\n" if k < len(wavs) - 1 else "") for k, w in enumerate(wavs)))
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "concat", "-safe", "0", "-i", str(lst), "-ar", "24000", "-ac", "1",
                        *(["-codec:a", "libmp3lame", "-q:a", "2"] if out.suffix == ".mp3" else []), str(out)], check=True)
        shutil.rmtree(tmp, ignore_errors=True)   # not file by file: on the exFAT drive macOS adds and removes ._ files itself
        return out

    def close(self):
        if self.p.poll() is None:
            try: self.p.stdin.close(); self.p.wait(timeout=20)
            except Exception: self.p.kill()

    def __enter__(self): return self
    def __exit__(self, *a): self.close()
