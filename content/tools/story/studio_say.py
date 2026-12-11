"""studio_say: speak a list of Hindi lines with Aspiran Studio's Maya 2, loading the model once.

Run by explainer.py inside Aspiran Studio's own Python (~/AspiranStudio/.venv), never by hand:
    "$VENV_PY" content/tools/story/studio_say.py jobs.json
jobs.json: {"voice": "Ahana", "lang": "hi", "model": optional, "jobs": [[text, out.wav], ...]}
Uses the same sentence splitting and joins as the `narrate` command (~/AspiranStudio/lib/aspiran_narrate.py).
Voices that clipped in testing get their library gain_db (~/AspiranStudio/voices/maya-library.json) before the 16-bit WAV
is written, so the clipping never gets baked in (Akshat and Kayal -2 dB, Shaunak and Tanushree -1 dB; Siddhant, Ahana 0).
"""
import json, os, sys

import numpy as np
import soundfile as sf

_STUDIO = os.environ.get("STUDIO", os.path.expanduser("~/AspiranStudio"))
sys.path.insert(0, os.path.join(_STUDIO, "lib")); sys.path.insert(0, os.path.join(_STUDIO, "voices"))
import aspiran_narrate as N  # noqa: E402
from mlx_audio.tts.utils import load  # noqa: E402

spec = json.load(open(sys.argv[1], encoding="utf-8"))
try:
    import pick_voice as PV
    GAIN = 10 ** (PV.gain_db(spec["voice"]) / 20)
except Exception:  # no library, or a voice it doesn't list: as rendered
    GAIN = 1.0
model = load(spec.get("model") or os.environ.get("TTS_MODEL") or "maya-research/maya2-native")
for k, (text, out) in enumerate(spec["jobs"], 1):
    audio, sr = [], 24000
    for piece in N.chunks(text, 280):
        for seg in model.generate(piece, lang_code=spec.get("lang", "hi"), voice=spec["voice"]):
            audio.append(np.array(seg.audio)); sr = seg.sample_rate
    sf.write(out, N.join(audio, sr, 0.35) * GAIN, sr)
    print(f"[{k}/{len(spec['jobs'])}] {out}", file=sys.stderr, flush=True)
