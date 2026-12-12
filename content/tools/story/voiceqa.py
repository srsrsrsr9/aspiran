"""voiceqa: small audio checks for re-voiced videos, numpy only.

f0(path, a, b): median pitch (Hz) of the voiced parts between a and b seconds, or None if too little voice.
  Below about 165 Hz reads as a male voice, above it as female (adult speech; children and very high or low voices
  are the exception). Used to cast characters from the old audio and to check every new line against its cast.
"""
import os, re, subprocess
import numpy as np

SR = 16000
SPLIT = 165.0           # Hz: male below, female above


def pcm(path, a=None, b=None):
    if a is not None and b is not None and b - a < 0.02:      # an empty or backwards caption cue (one old .vtt has one)
        return np.zeros(0, dtype=np.float32)
    cmd = ["ffmpeg", "-v", "error"] + (["-ss", f"{a:.3f}"] if a is not None else []) + ["-i", str(path)] + \
          (["-t", f"{b - a:.3f}"] if b is not None else []) + ["-ac", "1", "-ar", str(SR), "-f", "f32le", "-"]
    return np.frombuffer(subprocess.run(cmd, capture_output=True, check=True).stdout, dtype=np.float32)


def f0_track(x, lo=70.0, hi=400.0, win=0.04, hop=0.01):
    """Pitch per 10 ms frame by plain autocorrelation. Used to read the speakers of the old videos (cast.py), whose
    thresholds were set on it; it can jump an octave on lively speech, so new takes are checked with yin_track."""
    n, h = int(win * SR), int(hop * SR); out = []
    rms_all = np.sqrt(np.mean(x ** 2)) + 1e-9
    for s in range(0, len(x) - n, h):
        f = x[s:s + n] - np.mean(x[s:s + n])
        if np.sqrt(np.mean(f ** 2)) < 0.3 * rms_all: continue
        ac = np.correlate(f, f, "full")[n - 1:]
        if ac[0] <= 0: continue
        ac = ac / ac[0]
        l0, l1 = int(SR / hi), int(SR / lo)
        k = l0 + int(np.argmax(ac[l0:l1]))
        if ac[k] > 0.45: out.append(SR / k)
    return np.array(out)


def yin_track(x, lo=70.0, hi=400.0, win=0.04, hop=0.01, thresh=0.15):
    """Pitch per 10 ms frame by YIN (de Cheveigne & Kawahara 2002): the first dip of the cumulative-mean-normalised
    difference below `thresh`, so a strong second harmonic doesn't read as an octave up. Quiet frames skipped."""
    n, h = int(win * SR), int(hop * SR); out = []
    l0, l1 = int(SR / hi), int(SR / lo)
    rms_all = np.sqrt(np.mean(x ** 2)) + 1e-9
    for s in range(0, len(x) - n - l1, h):
        f = x[s:s + n + l1]
        if np.sqrt(np.mean(f[:n] ** 2)) < 0.3 * rms_all: continue
        w = f[:n]
        d = np.array([np.sum((w - f[t:t + n]) ** 2) for t in range(1, l1 + 1)])
        cm = d * np.arange(1, l1 + 1) / (np.cumsum(d) + 1e-12)
        below = np.where(cm[l0 - 1:] < thresh)[0]
        if not len(below): continue
        t = below[0] + l0 - 1
        while t + 1 < len(cm) and cm[t + 1] < cm[t]: t += 1      # down to the bottom of that dip
        if 0 < t < len(cm) - 1:                                  # parabolic refinement
            a_, b_, c_ = cm[t - 1], cm[t], cm[t + 1]; den = a_ - 2 * b_ + c_
            t = t + (0.5 * (a_ - c_) / den if den else 0)
        out.append(SR / (t + 1))
    return np.array(out)


def f0(path, a=None, b=None):
    t = f0_track(pcm(path, a, b))
    if len(t) < 15: return None
    # octave errors: keep the dense middle of the distribution
    med = np.median(t); t = t[(t > med / 1.6) & (t < med * 1.6)]
    return float(np.median(t))


def gender(hz):
    return None if hz is None else ("f" if hz >= SPLIT else "m")


def peak(path):
    x = pcm(path); return float(np.max(np.abs(x))) if len(x) else 0.0


def loudness(path):
    """(integrated LUFS, true peak dBTP) by ffmpeg's ebur128."""
    r = subprocess.run(["ffmpeg", "-nostats", "-i", str(path), "-vn", "-af", "ebur128=peak=true", "-f", "null", "-"],
                       capture_output=True, text=True).stderr
    i = re.findall(r"I:\s+(-?[\d.]+) LUFS", r); p = re.findall(r"Peak:\s+(-?[\d.]+|-inf) dBFS", r)
    return (float(i[-1]) if i else None, float(p[-1]) if p and p[-1] != "-inf" else None)


def silences(path, floor_db=-45, longest=1.6):
    """Silent stretches longer than `longest` seconds, as (start, end), ignoring the head and tail."""
    r = subprocess.run(["ffmpeg", "-i", str(path), "-vn", "-af", f"silencedetect=n={floor_db}dB:d={longest}", "-f", "null", "-"],
                       capture_output=True, text=True).stderr
    st = [float(x) for x in re.findall(r"silence_start: ([\d.]+)", r)]
    en = [float(x) for x in re.findall(r"silence_end: ([\d.]+)", r)]
    return [(a, b) for a, b in zip(st, en) if a > 0.5]


# ---------------------------------------------------------------- the old videos' soft background drone

def bed_material(path, groups, sr=44100):
    """The old short's quiet background drone, cut from the gaps between its lines (where only the bed plays), joined
    with crossfades. None when the video has no bed or too little of it (under 1.4 s). groups: the old caption groups."""
    x = pcm(path); xs = None
    fr = int(0.05 * SR); lv = 20 * np.log10(np.sqrt(np.mean(x[:len(x) // fr * fr].reshape(-1, fr) ** 2, axis=1)) + 1e-9)
    if np.percentile(lv[20:-20], 3) < -60: return None      # true silence between lines: this video has no bed
    ends = [(g["end"] + 0.04, n["start"] - 0.04) for g, n in zip(groups, groups[1:])]
    pieces = []
    for a, b in ends:
        if b - a < 0.18: continue
        seg = x[int(a * SR):int(b * SR)]
        if not len(seg): continue
        db = 20 * np.log10(np.sqrt(np.mean(seg ** 2)) + 1e-9)
        if -60 < db < -28: pieces.append((a, b, db))
    if sum(b - a for a, b, _ in pieces) < 1.4: return None
    xs = pcm_sr(path, sr)
    cuts = [xs[int(a * sr):int(b * sr)] for a, b, _ in pieces]
    return {"audio": _join(cuts, sr), "rms_db": round(float(np.median([d for *_, d in pieces])), 1), "sr": sr,
            "seconds": round(sum(b - a for a, b, _ in pieces), 1)}


def pcm_sr(path, sr):
    cmd = ["ffmpeg", "-v", "error", "-i", str(path), "-vn", "-ac", "1", "-ar", str(sr), "-f", "f32le", "-"]
    return np.frombuffer(subprocess.run(cmd, capture_output=True, check=True).stdout, dtype=np.float32)


def _join(cuts, sr, xf=0.06):
    n = int(xf * sr); out = cuts[0].copy()
    for c in cuts[1:]:
        if len(c) <= 2 * n or len(out) <= n: out = np.concatenate([out, c]); continue
        ramp = np.linspace(0, 1, n, dtype=np.float32)
        # equal-power crossfade, so the joins don't dip
        out[-n:] = out[-n:] * np.cos(ramp * np.pi / 2) + c[:n] * np.sin(ramp * np.pi / 2)
        out = np.concatenate([out, c[n:]])
    return out


def bed_wav(bed, seconds, out):
    """Loop the drone material to `seconds`, crossfaded, faded in (0.8 s) and out (1.6 s), at its old level."""
    sr = bed["sr"]; m = bed["audio"]; need = int(seconds * sr)
    y = m.copy()
    while len(y) < need: y = _join([y, m], sr, 0.25)
    y = y[:need].copy()
    fi, fo = int(0.8 * sr), int(1.6 * sr)
    y[:fi] *= np.linspace(0, 1, fi); y[-fo:] *= np.linspace(1, 0, fo)
    subprocess.run(["ffmpeg", "-y", "-v", "error", "-f", "f32le", "-ar", str(sr), "-ac", "1", "-i", "-", str(out)],
                   input=y.astype(np.float32).tobytes(), check=True)
    return out


def take_gender(path):
    """'m' or 'f' for a new take, None when unsure. Lively voices rise a long way (a male voice can sit at 220 Hz
    through an excited sentence), so this goes by the floor of the voice, the 5th percentile of its pitch: Maya's male
    voices sit at 85-115 Hz there, its female ones at 128-190 Hz (measured on 27 takes, 11 Dec 2026)."""
    t = yin_track(pcm(path))
    if len(t) < 20: return None
    p5 = float(np.percentile(t, 5))
    return "m" if p5 < 112 else "f" if p5 > 130 else None


def take_floor(path):
    t = yin_track(pcm(path))
    return round(float(np.percentile(t, 5))) if len(t) >= 20 else None


def liveliness(path):
    """How much the voice moves: the spread of its pitch in semitones (a flat read is about 3, a lively one 5+)."""
    t = yin_track(pcm(path))
    if len(t) < 15: return 0.0
    return float(np.std(12 * np.log2(t / np.median(t))))


# ---------------------------------------------------------------- English words heard back

ASR_MODELS = os.environ.get("REVOICE_ASR_MODELS", "/Volumes/Srinivas/AspiranStudio/hf-models")   # weights only, on the drive
_whisper = None


def en_heard(path):
    """What an English listener hears: faster-whisper small.en (installed in .venv-video; weights in ASR_MODELS)."""
    global _whisper
    if _whisper is None:
        from faster_whisper import WhisperModel
        _whisper = WhisperModel("small.en", device="cpu", compute_type="int8", download_root=ASR_MODELS)
    # audio decoded here (16 kHz mono via ffmpeg): its own loader needs a newer PyAV than .venv-video has
    segs, _ = _whisper.transcribe(pcm(path), language="en", beam_size=5, vad_filter=False)
    return " ".join(s.text.strip() for s in segs)
