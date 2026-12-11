"""maya_server: keep Maya 2 loaded and speak one line per request. Started by maya.py inside Aspiran Studio's own
Python (~/AspiranStudio/.venv, via lib/common.sh), never by hand.

Reads one JSON request per line on stdin:  {"text": "...", "voice": "Malini", "lang": "hi", "out": "/local/x.wav"}
(optional "temperature": Maya's sampling temperature, 0.9 by default; higher gives a livelier, less even delivery)
and answers one JSON line on stdout:       {"ok": true, "out": ..., "peak": 0.42} or {"ok": false, "error": ...}

Like the kit's lib/aspiran_tts_server.py, plus one thing: the voice library's gain_db (Akshat and Kayal -2 dB, Shaunak and
Tanushree -1 dB, ~/AspiranStudio/voices/maya-library.json) is applied before the 16-bit WAV is written, so a voice that
clips never has the clipping baked in. Inline tags such as [excited] or [laughs] pass straight to the model.
"""
import json, os, sys

import numpy as np
import soundfile as sf

STUDIO = os.environ.get("STUDIO", os.path.expanduser("~/AspiranStudio"))
sys.path.insert(0, os.path.join(STUDIO, "voices"))


def gain(voice):
    try:
        import pick_voice as PV
        return 10 ** (PV.gain_db(voice) / 20)
    except Exception:          # no library, or a voice it doesn't list: as rendered
        return 1.0


def main():
    real_stdout = sys.stdout
    sys.stdout = sys.stderr    # keep library chatter off the answer channel
    from mlx_audio.tts.utils import load
    model_id = os.environ.get("TTS_MODEL", "maya-research/maya2-native")
    model = load(model_id)
    print(json.dumps({"ok": True, "ready": model_id}), file=real_stdout, flush=True)
    for line in sys.stdin:
        if not line.strip(): continue
        try:
            r = json.loads(line)
            audio, sr = [], 24000
            opts = {k: r[k] for k in ("temperature",) if k in r}
            for seg in model.generate(r["text"], voice=r["voice"], lang_code=r.get("lang", "hi"), **opts):
                audio.append(np.asarray(seg.audio, dtype=np.float32).reshape(-1)); sr = seg.sample_rate
            a = np.concatenate(audio) * gain(r["voice"])
            sf.write(r["out"], a, sr)
            print(json.dumps({"ok": True, "out": r["out"], "peak": round(float(np.max(np.abs(a))), 4)}), file=real_stdout, flush=True)
        except Exception as e:  # report and keep serving
            print(json.dumps({"ok": False, "error": str(e)[:300]}), file=real_stdout, flush=True)


if __name__ == "__main__":
    main()
