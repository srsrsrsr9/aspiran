#!/usr/bin/env python3
"""mapchat: a comic current-affairs Short where countries talk to each other on a map (no actors, no paid video).

    .venv-video/bin/python content/tools/story/mapchat.py <folder with mapchat.json> [--lang hi] [--fake-voice] [--frames]

What it makes (1080x1920, 40-60 s): a map of the region with the cast countries tinted, each with a cartoon face
(eyes that look at whoever is talking, a mouth that moves with the voice, blinks), a "news" headline strip on top,
news-clip cards and map pins/routes per line, word-by-word captions, a closing "UPSC fact" card and an Aspiran tag.
Everything is drawn here from Natural Earth's India point-of-view borders (content/tools/story/mapdata, public domain),
so India's map is the official one. Sound: the voices plus code-made sound effects (ring, pops, whoosh).

Voices, per cast member in mapchat.json ("voice"): {"provider": "studio", "voice": "Siddhant" | "Ahana"}, Aspiran Studio's
Maya 2 on this Mac, free, for Hindi AND English (lang follows the cut). No ElevenLabs (owner, 11 Dec 2026).
Hindi takes are checked by IndicConformer like explainer.py, up to 3 takes per line. English gets one take, checked by ear
(no local English checker yet). Maya needs the Mac's GPU: run it in your own Terminal, not in a sandbox.
--fake-voice makes silent-ish placeholder takes so the picture can be checked without any voice.
--frames writes contact.jpg only (12 stills) and stops.

mapchat.json (one per language; mapchat.hi.json next to it for Hindi, read when --lang hi):
  "id", "title" (YouTube title), "headline" (top strip), "kicker" (tag on the strip, e.g. "ताज़ा ख़बर"),
  "date" (shown under the headline), "region": [lon_min, lat_min, lon_max, lat_max] (optional; else from the views),
  "cast": {"NPL": {"name": "नेपाल", "color": [r, g, b], "voice": {...}, "face": [lon, lat], "tag": "लाइन पर"}, ...}
          (keys are Natural Earth ADM0_A3 codes: IND, NPL, USA, CHN, JPN ...),
  "lines": [{"who": "NPL", "say": "...", "view": [lon, lat, width in degrees], "mood": happy | smug | surprised |
             worried | angry | neutral, "look": "<cast key>" | "camera",
             "card": {"big": "669 MW", "sub": "..."},
             "pins": [{"at": [lon, lat], "label": "...", "side": "l" | "r"}],
             "routes": [{"from": [lon, lat], "to": [lon, lat], "kind": "rail" | "pipe" | "sea" | "road"}],
             "faces": {"IND": [lon, lat]}  (optional: where a face sits for this line)}],
  "fact": {"who": "<cast key>", "say": "...", "kicker": "UPSC फ़ैक्ट", "lines": ["...", "..."]},
  "cta": "पूरे नोट्स और क्विज़: Aspiran ऐप", "source": "स्रोत: PIB, 23 नवंबर 2026",
  "youtube": {"description": "...", "tags": [...], "pinned": "quiz for the pinned comment"}
Numbers in "say" are written as words (the voice reads words); cards and pins carry the digits.

Writes in <folder>/out[/hi]/: <id>.social.mp4 (1080x1920, captions burned in), <id>.jpg (poster), contact.jpg,
youtube.txt (title, description with the UTM link, tags, pinned comment). Audio takes in audio[/hi]/.
"""
import argparse, json, math, shutil, subprocess, sys, tempfile, wave
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import explainer as E  # noqa: E402

W, H, FPS, SR = 1080, 1920, 30, 44100
MAP = HERE / "mapdata" / "world-ind.json"
GAP, LEAD, FACT_PAD, OUTRO = 0.15, 1.1, 0.5, 1.6
SAFE = (170, 520, W - 170, 1120)          # where faces may sit (clear of the strip, cards and captions)
INK = (12, 14, 22)
MOODS = ("happy", "smug", "surprised", "worried", "angry", "neutral")


# ---------------------------------------------------------------- base map

def _noise(w, h, seed, octaves=5):
    rng = np.random.default_rng(seed); out = np.zeros((h, w), np.float32); amp, tot = 1.0, 0.0
    for o in range(octaves):
        s = 2 ** (o + 2)
        small = rng.random((s, max(2, int(s * w / h)))).astype(np.float32)
        im = Image.fromarray((small * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)
        out += np.asarray(im, np.float32) / 255 * amp; tot += amp; amp *= 0.55
    return out / tot


class Map:
    """The region drawn once as a big picture; the camera crops it per frame."""

    def __init__(self, region, min_width, cast):
        self.lon0, self.lat0, self.lon1, self.lat1 = region
        self.k = math.cos(math.radians((self.lat0 + self.lat1) / 2))
        span_px = 9000 / max((self.lon1 - self.lon0) * self.k, (self.lat1 - self.lat0))
        self.ppd = max(60, min(260, 1300 / (min_width * self.k), span_px))
        self.w = int((self.lon1 - self.lon0) * self.k * self.ppd); self.h = int((self.lat1 - self.lat0) * self.ppd)
        self.data = json.loads(MAP.read_text(encoding="utf-8"))
        self.img = self._draw(cast)

    def xy(self, lon, lat):
        return ((lon - self.lon0) * self.k * self.ppd, (self.lat1 - lat) * self.ppd)

    def _rings(self, c):
        for poly in c["polys"]:
            yield [self.xy(*p) for p in poly[0]], [[self.xy(*p) for p in r] for r in poly[1:]]

    def _visible(self, c):
        for poly in c["polys"]:
            for x, y in poly[0][::7]:
                if self.lon0 - 2 < x < self.lon1 + 2 and self.lat0 - 2 < y < self.lat1 + 2: return True
        return False

    def _draw(self, cast):
        w, h = self.w, self.h
        yy = np.linspace(0, 1, h, dtype=np.float32)[:, None]
        n1 = _noise(w, h, 3); n2 = _noise(w, h, 11, 6)
        sea = np.stack([12 + 10 * yy + 8 * n1, 34 + 16 * yy + 10 * n1, 66 + 22 * yy + 14 * n1], -1) + np.zeros((h, w, 1), np.float32)
        lat = self.lat1 - yy * (self.lat1 - self.lat0)
        lon = self.lon0 + np.linspace(0, 1, w, dtype=np.float32)[None, :] * (self.lon1 - self.lon0)
        dry = np.clip((lat - 21) / 6, 0, 1) * np.clip((76 - lon) / 5, 0, 1)                      # Thar side
        cold = np.clip((lat - 30.5) / 2.5, 0, 1)                                                  # Tibet / high north
        green, tan, grey = np.array([86, 118, 66], np.float32), np.array([168, 146, 104], np.float32), np.array([150, 140, 128], np.float32)
        mix = np.clip(n2 * 0.9 - 0.15 + dry * 0.8, 0, 1)[..., None]
        land = green * (1 - mix) + tan * mix
        land = land * (1 - cold[..., None] * 0.8) + grey * cold[..., None] * 0.8
        land = land * (0.82 + 0.3 * n1[..., None])
        mask = Image.new("L", (w, h), 0); md = ImageDraw.Draw(mask)
        vis = [c for c in self.data["countries"] if self._visible(c)]
        for c in vis:
            for outer, holes in self._rings(c):
                if len(outer) > 2: md.polygon(outer, fill=255)
                for r in holes:
                    if len(r) > 2: md.polygon(r, fill=0)
        m = np.asarray(mask, np.float32)[..., None] / 255
        base = Image.fromarray(np.clip(sea * (1 - m) + land * m, 0, 255).astype(np.uint8))
        # coast glow
        edge = mask.filter(ImageFilter.MaxFilter(9)); glow = Image.new("RGB", (w, h), (120, 180, 220))
        ring = Image.fromarray(np.clip(np.asarray(edge, np.int16) - np.asarray(mask, np.int16), 0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(6))
        base = Image.composite(glow, base, ring.point(lambda v: int(v * 0.35)))
        ov = Image.new("RGBA", (w, h), (0, 0, 0, 0)); od = ImageDraw.Draw(ov)
        lw = max(2, int(self.ppd / 70))
        for r in self.data["rivers"]:
            if r["rank"] > 6: continue
            pts = [self.xy(*p) for p in r["pts"]]
            od.line(pts, fill=(120, 175, 225, 150), width=max(1, lw - (r["rank"] > 4)))
        for c in vis:
            col = cast.get(c["a3"], {}).get("color")
            for outer, holes in self._rings(c):
                if len(outer) < 3: continue
                od.polygon(outer, fill=tuple(col) + (70,) if col else (10, 14, 26, 70))
        base = Image.alpha_composite(base.convert("RGBA"), ov)
        ov = Image.new("RGBA", (w, h), (0, 0, 0, 0)); od = ImageDraw.Draw(ov)
        for c in vis:
            col = cast.get(c["a3"], {}).get("color")
            for outer, _ in self._rings(c):
                if len(outer) < 3: continue
                od.line(outer + [outer[0]], fill=(tuple(col) + (255,)) if col else (245, 245, 235, 150), width=lw * (3 if col else 1), joint="curve")
        return Image.alpha_composite(base, ov).convert("RGB")


# ---------------------------------------------------------------- camera

def ease(x):
    x = min(1, max(0, x)); return x * x * (3 - 2 * x)


class Camera:
    def __init__(self, m, keys):
        """keys: [(t, (lon, lat, width))]; eases over 0.9 s into each new view, with a slow push-in."""
        self.m, self.keys = m, keys

    def view(self, t):
        cur = self.keys[0][1]; prev = cur; t0 = 0.0
        for kt, v in self.keys:
            if kt <= t: prev, cur, t0 = cur, v, kt
        a = ease((t - t0) / 0.9)
        lon, lat, wd = [p + (c - p) * a for p, c in zip(prev, cur)]
        wd *= 1 - 0.035 * min(1, (t - t0) / 6)              # slow push-in while a view holds
        return lon, lat, wd

    def rect(self, t):
        lon, lat, wd = self.view(t)
        cx, cy = self.m.xy(lon, lat); cw = wd * self.m.k * self.m.ppd; ch = cw * H / W
        return cx - cw / 2, cy - ch / 2, cw, ch

    def frame(self, t):
        x, y, cw, ch = self.rect(t)
        return self.m.img.transform((W, H), Image.EXTENT, (x, y, x + cw, y + ch), Image.BILINEAR, fillcolor=(14, 36, 70))

    def to_screen(self, t, lon, lat):
        x, y, cw, ch = self.rect(t); px, py = self.m.xy(lon, lat)
        return (px - x) * W / cw, (py - y) * H / ch


# ---------------------------------------------------------------- drawing helpers

def F(size, w="Heavy"): return E.font(size, w)


def pill(text, size, fg, bg, pad=(26, 12), w="Heavy"):
    f = F(size, w); d = ImageDraw.Draw(Image.new("RGBA", (1, 1)))
    tw = int(d.textlength(text, font=f)); im = Image.new("RGBA", (tw + pad[0] * 2, size + pad[1] * 2 + 8), (0, 0, 0, 0))
    dd = ImageDraw.Draw(im); dd.rounded_rectangle([0, 0, im.width - 1, im.height - 1], radius=im.height // 2, fill=bg)
    dd.text((im.width / 2, im.height / 2), text, font=f, anchor="mm", fill=fg)
    return im


def paste(frame, im, x, y, alpha=1.0, scale=1.0):
    if alpha <= 0: return
    if scale != 1.0:
        im = im.resize((max(1, int(im.width * scale)), max(1, int(im.height * scale))), Image.BICUBIC)
    if alpha < 1:
        im = im.copy(); im.putalpha(im.split()[3].point(lambda v: int(v * alpha)))
    frame.alpha_composite(im, (int(x - im.width / 2), int(y - im.height / 2)))


def headline_img(spec):
    f = F(60, "Heavy"); d = ImageDraw.Draw(Image.new("RGBA", (1, 1)))
    lines = E.wrap(d, spec["headline"], f, W - 160)
    hh = 70 * len(lines) + (56 if spec.get("date") else 0) + 70
    im = Image.new("RGBA", (W - 60, hh + 40), (0, 0, 0, 0)); dd = ImageDraw.Draw(im)
    dd.rounded_rectangle([0, 34, im.width - 1, im.height - 1], radius=28, fill=(10, 12, 20, 215))
    tag = pill(spec.get("kicker", "NEWS"), 38, (255, 255, 255, 255), (214, 40, 48, 255), (22, 6))
    im.alpha_composite(tag, (36, 0))
    for k, l in enumerate(lines):
        dd.text((im.width / 2, 34 + 66 + k * 70), l, font=f, anchor="mm", fill=(255, 255, 255, 255))
    if spec.get("date"):
        dd.text((im.width / 2, 34 + 66 + len(lines) * 70 + 6), spec["date"], font=F(36, "Demi Bold"), anchor="mm", fill=(255, 214, 120, 255))
    return im


def card_img(card, accent):
    big, sub = card.get("big", ""), card.get("sub", "")
    fb = F(78, "Heavy"); fs = F(40, "Demi Bold"); d = ImageDraw.Draw(Image.new("RGBA", (1, 1)))
    while d.textlength(big, font=fb) > W - 240 and fb.size > 44: fb = F(fb.size - 6, "Heavy")
    bw = int(max(d.textlength(big, font=fb), d.textlength(sub, font=fs) if sub else 0)) + 90
    bh = 120 + (56 if sub else 0)
    im = Image.new("RGBA", (bw + 20, bh + 20), (0, 0, 0, 0)); dd = ImageDraw.Draw(im)
    dd.rounded_rectangle([10, 14, bw + 10, bh + 14], radius=22, fill=(0, 0, 0, 90))
    dd.rounded_rectangle([0, 0, bw, bh], radius=22, fill=(255, 252, 244, 255))
    dd.rounded_rectangle([0, 0, 18, bh], radius=9, fill=tuple(accent) + (255,))
    dd.text((bw / 2 + 6, 62), big, font=fb, anchor="mm", fill=INK + (255,))
    if sub: dd.text((bw / 2 + 6, 136), sub, font=fs, anchor="mm", fill=(70, 74, 88, 255))
    return im


def pin_img(label, side):
    f = F(40, "Bold"); d = ImageDraw.Draw(Image.new("RGBA", (1, 1))); tw = int(d.textlength(label, font=f))
    pw = tw + 36; w = 60 + pw + 10; im = Image.new("RGBA", (w * 2, 110), (0, 0, 0, 0)); dd = ImageDraw.Draw(im)
    cx, cy = w, 55
    dd.ellipse([cx - 17, cy - 17, cx + 17, cy + 17], fill=(230, 46, 52, 255), outline=(255, 255, 255, 255), width=5)
    dd.ellipse([cx - 5, cy - 5, cx + 5, cy + 5], fill=(255, 255, 255, 255))
    x0 = cx + 30 if side != "l" else cx - 30 - pw
    dd.rounded_rectangle([x0, cy - 30, x0 + pw, cy + 30], radius=14, fill=(255, 255, 255, 235))
    dd.text((x0 + pw / 2, cy), label, font=f, anchor="mm", fill=INK + (255,))
    return im


ROUTE = {"rail": ((255, 214, 90), (40, 18)), "pipe": ((255, 140, 40), (1, 0)), "sea": ((140, 220, 255), (22, 16)), "road": ((255, 255, 255), (30, 14))}


def draw_route(d, a, b, kind, frac):
    col, (on, off) = ROUTE.get(kind, ROUTE["road"])
    L = math.dist(a, b); n = max(2, int(L / 6)); upto = int(n * frac)
    if upto < 1: return
    mx, my = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2; bend = 0.18 * L
    nx, ny = -(b[1] - a[1]) / (L or 1), (b[0] - a[0]) / (L or 1)
    cx, cy = mx + nx * bend, my + ny * bend
    pts = [((1 - s) ** 2 * a[0] + 2 * (1 - s) * s * cx + s * s * b[0], (1 - s) ** 2 * a[1] + 2 * (1 - s) * s * cy + s * s * b[1])
           for s in (i / n for i in range(upto + 1))]
    if off == 0:
        d.line(pts, fill=(30, 20, 10, 200), width=18, joint="curve"); d.line(pts, fill=col + (255,), width=10, joint="curve")
    else:
        acc = 0.0
        for p, q in zip(pts, pts[1:]):
            seg = math.dist(p, q)
            if (acc % (on + off)) < on: d.line([p, q], fill=col + (255,), width=10)
            acc += seg
    d.ellipse([pts[-1][0] - 11, pts[-1][1] - 11, pts[-1][0] + 11, pts[-1][1] + 11], fill=col + (255,))


def face(d, cx, cy, s, mood, talk, look, blink, col):
    """A face drawn on the land: eyebrows, two eyes, mouth. talk 0-1 opens the mouth; look is a unit vector."""
    ex = s * 0.42; ey = cy - s * 0.18; rx, ry = s * 0.30, s * 0.38
    for sx in (-1, 1):
        x = cx + sx * ex
        if blink:
            d.line([x - rx, ey, x + rx, ey], fill=INK + (255,), width=int(s * 0.08)); continue
        d.ellipse([x - rx, ey - ry, x + rx, ey + ry], fill=(255, 255, 255, 255), outline=INK + (255,), width=max(4, int(s * 0.06)))
        pr = s * 0.13 * (0.8 if mood == "surprised" else 1); px, py = x + look[0] * rx * 0.45, ey + look[1] * ry * 0.45
        d.ellipse([px - pr, py - pr, px + pr, py + pr], fill=INK + (255,))
        d.ellipse([px - pr * 0.35 + pr * 0.3, py - pr * 0.75, px + pr * 0.25 + pr * 0.3, py - pr * 0.15], fill=(255, 255, 255, 255))
        by = ey - ry - s * (0.22 if mood == "surprised" else 0.12); tilt = {"angry": 0.16, "worried": -0.16, "smug": 0.1 * sx}.get(mood, 0) * s
        inner, outer = (x - sx * rx * 0.9, by + tilt), (x + sx * rx * 0.9, by - tilt * (0.2 if mood == "smug" else 1))
        d.line([inner, outer], fill=INK + (255,), width=max(6, int(s * 0.1)))
    my = cy + s * 0.48; mw = s * (0.42 if mood != "surprised" else 0.24)
    if talk > 0.08:
        mh = s * (0.08 + 0.34 * talk)
        d.ellipse([cx - mw, my - mh / 2, cx + mw, my + mh / 2], fill=(70, 14, 20, 255), outline=INK + (255,), width=max(4, int(s * 0.05)))
        d.ellipse([cx - mw * 0.5, my + mh * 0.05, cx + mw * 0.5, my + mh / 2 - 2], fill=(220, 90, 96, 255))
    elif mood == "surprised":
        d.ellipse([cx - mw, my - s * 0.12, cx + mw, my + s * 0.12], fill=(70, 14, 20, 255), outline=INK + (255,), width=max(4, int(s * 0.05)))
    else:
        bend = {"happy": 0.22, "smug": 0.12, "worried": -0.16, "angry": -0.12}.get(mood, 0.04) * s
        if mood == "smug": d.arc([cx - mw * 0.2, my - bend - s * 0.1, cx + mw * 1.1, my + bend], 10, 160, fill=INK + (255,), width=max(6, int(s * 0.08)))
        elif bend >= 0: d.arc([cx - mw, my - bend - s * 0.05, cx + mw, my + bend], 15, 165, fill=INK + (255,), width=max(6, int(s * 0.08)))
        else: d.arc([cx - mw, my + bend, cx + mw, my - bend + s * 0.1], 195, 345, fill=INK + (255,), width=max(6, int(s * 0.08)))


# ---------------------------------------------------------------- voices

def fake_take(text, dest):
    """A placeholder take: soft babble as long as the line would take to say (about 14 characters a second)."""
    d = max(1.2, len(text) / 14.0); t = np.arange(int(d * SR)) / SR
    env = (0.5 + 0.5 * np.sin(2 * np.pi * 4.2 * t) ** 2) * np.minimum(1, np.minimum(t, d - t) / 0.05)
    y = (np.sin(2 * np.pi * 180 * t) * 0.15 + np.random.default_rng(len(text)).standard_normal(len(t)) * 0.02) * env
    wav = dest.with_suffix(".wav"); _write_wav(wav, y)
    E.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(wav), "-q:a", "2", str(dest)]); wav.unlink()


def _write_wav(p, y, ch=1):
    pcm = (np.clip(y, -1, 1) * 32767).astype("<i2")
    if ch == 2: pcm = np.repeat(pcm[:, None], 2, axis=1)
    with wave.open(str(p), "wb") as w:
        w.setnchannels(ch); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes())


def record(spec, adir, lang, fake=False):
    """audio/NN.mp3 per line (and fact.mp3); check.json keeps text, voice, score and ElevenLabs timings."""
    adir.mkdir(parents=True, exist_ok=True); cp = adir / "check.json"
    check = json.loads(cp.read_text()) if cp.exists() else {}
    items = [(f"{i:02d}", l["who"], l["say"]) for i, l in enumerate(spec["lines"], 1)]
    if spec.get("fact", {}).get("say"): items.append(("fact", spec["fact"].get("who", items[-1][1]), spec["fact"]["say"]))
    todo = []
    for key, who, text in items:
        v = spec["cast"][who]["voice"] if not fake else {"provider": "fake"}
        c = check.get(key, {})
        if (adir / f"{key}.mp3").exists() and c.get("text") == text and c.get("voice") == v: continue
        todo.append((key, who, text, v))
    if fake:
        for key, who, text, v in todo:
            fake_take(text, adir / f"{key}.mp3"); check[key] = {"text": text, "voice": v, "score": None, "align": None}
        cp.write_text(json.dumps(check, ensure_ascii=False, indent=1)); return check
    best = {}
    for n in range(3):
        if not todo: break
        by_voice = {}
        for key, who, text, v in todo:
            if v["provider"] != "studio": sys.exit(f"{who}: only Aspiran Studio (Maya 2) voices are used now, not {v['provider']}.")
            by_voice.setdefault(v["voice"], []).append((text, adir / f"{key}.t{n}.wav"))
        for vname, jobs in by_voice.items():   # Maya 2 speaks Hindi and English: lang follows the cut
            jf = Path(tempfile.mkdtemp()) / "jobs.json"
            jf.write_text(json.dumps({"voice": vname, "lang": lang, "jobs": [[t, str(p)] for t, p in jobs]}, ensure_ascii=False))
            E.studio('exec "$VENV_PY" "$0" "$1"', HERE / "studio_say.py", jf)
            for _, wav in jobs:
                E.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(wav), "-ar", "44100", "-q:a", "2", str(wav.with_suffix(".mp3"))]); wav.unlink()
        for key, who, text, v in todo:
            tmp = adir / f"{key}.t{n}.mp3"; align = None
            if lang != "hi":   # English: no local checker yet (Fish is retired); one take, listen by ear
                best[key] = {"tmp": tmp, "score": 1.0, "heard": "(not checked)", "align": align, "text": text, "voice": v}; continue
            try: heard = E.studio_heard(tmp) if lang == "hi" else E.prov.fish_asr(str(tmp), "en")
            except SystemExit as e: heard = f"(checker failed: {str(e)[-200:]})"
            except Exception as e: heard = f"(checker failed: {e})"
            sc = round(E.build.score(text, heard, lang), 3)
            if key not in best or sc > best[key]["score"]: best[key] = {"tmp": tmp, "score": sc, "heard": heard, "align": align, "text": text, "voice": v}
            print(f"  voice {key} ({who}) take {n + 1}: {sc}", flush=True)
        todo = [x for x in todo if best[x[0]]["score"] < E.NEED[lang]]
    for key, b in best.items():
        shutil.copy(b["tmp"], adir / f"{key}.mp3")
        check[key] = {"text": b["text"], "voice": b["voice"], "score": b["score"], "heard": b["heard"], "align": b["align"]}
    for f in adir.glob("*.t*.mp3"): f.unlink()
    cp.write_text(json.dumps(check, ensure_ascii=False, indent=1))
    low = [k for k, c in check.items() if (c.get("score") or 1) < E.NEED[lang]]
    if low: print(f"  below the bar ({E.NEED[lang]}), listen to these: {', '.join(low)}", flush=True)
    return check


def loudness(mp3):
    """Mouth opening per video frame (0-1) from the take's loudness."""
    r = subprocess.run(["ffmpeg", "-v", "error", "-i", str(mp3), "-ac", "1", "-ar", str(SR), "-f", "s16le", "-"], capture_output=True)
    y = np.frombuffer(r.stdout, "<i2").astype(np.float32) / 32768; hop = SR // FPS
    n = max(1, len(y) // hop); rms = np.sqrt(np.mean(y[:n * hop].reshape(n, hop) ** 2, axis=1))
    ref = np.percentile(rms, 92) or 1e-6; a = np.clip(rms / ref, 0, 1)
    return np.convolve(a, [0.25, 0.5, 0.25], mode="same")


# ---------------------------------------------------------------- the build

def plan(spec, adir, check):
    """Start times. Returns [(key, line, t0, dur)], fact (t0, dur) or None, total length."""
    t = LEAD; out = []
    for i, l in enumerate(spec["lines"], 1):
        key = f"{i:02d}"; d = E.seconds(adir / f"{key}.mp3"); out.append((key, l, t, d)); t += d + GAP
    fact = None
    if spec.get("fact"):
        t += FACT_PAD; d = E.seconds(adir / "fact.mp3") if (adir / "fact.mp3").exists() else 3.5
        fact = (t, max(d, 3.5)); t += fact[1] + 0.4
    return out, fact, t + OUTRO


def caption_words(text, take, align):
    words = text.split(); times = E.word_times(text, take, align)
    return [(w, a, b) for w, (a, b) in zip(words, times)]


def caption_layer(words, t, col):
    """2-4 word chunk around the current word, current word in the speaker's colour."""
    idx = [k for k, (_, a, b) in enumerate(words) if a <= t]
    if not idx: return None
    cur = idx[-1]; groups = E.chunks([w for w, _, _ in words], 4)
    g = next(gr for gr in groups if cur in gr)
    if t > words[g[-1]][2] + 0.6: return None
    f = F(84, "Heavy"); d = ImageDraw.Draw(Image.new("RGBA", (1, 1))); sp = d.textlength(" ", font=f)
    ws = [words[k][0] for k in g]; lens = [d.textlength(w, font=f) for w in ws]
    rows, row, rw = [], [], 0
    for k, L in zip(g, lens):
        if row and rw + sp + L > W - 120: rows.append(row); row, rw = [], 0
        row.append((k, L)); rw += (sp if len(row) > 1 else 0) + L
    rows.append(row)
    im = Image.new("RGBA", (W, 110 * len(rows) + 40), (0, 0, 0, 0)); dd = ImageDraw.Draw(im)
    for r, row in enumerate(rows):
        tot = sum(L for _, L in row) + sp * (len(row) - 1); x = (W - tot) / 2
        for k, L in row:
            fill = tuple(col) + (255,) if k == cur else (255, 255, 255, 255)
            dd.text((x, 20 + r * 110 + 55), words[k][0], font=f, anchor="lm", fill=fill, stroke_width=8, stroke_fill=INK + (255,))
            x += L + sp
    return E._shadowed(im, 8)


def build(folder, lang="en", fake=False, frames_only=False):
    folder = Path(folder); E.LANG = lang
    if lang == "hi": E.need_shaping()
    sp = folder / ("mapchat.hi.json" if lang == "hi" else "mapchat.json")
    spec = json.loads(sp.read_text(encoding="utf-8"))
    adir = folder / "audio" / ("hi" if lang == "hi" else "en"); odir = folder / "out" / ("hi" if lang == "hi" else "en")
    odir.mkdir(parents=True, exist_ok=True)
    print(f"{spec['id']} ({lang}): voices", flush=True)
    check = record(spec, adir, lang, fake)
    lines, fact, T = plan(spec, adir, check)
    cast = spec["cast"]
    views = [l["view"] for _, l, _, _ in lines if l.get("view")]
    if not views: sys.exit("Give the first line a \"view\": [lon, lat, width in degrees].")
    region = spec.get("region") or [max(-180, min(v[0] - v[2] * 0.9 for v in views)), max(-62, min(v[1] - v[2] * 1.2 for v in views)),
                                    min(180, max(v[0] + v[2] * 0.9 for v in views)), min(80, max(v[1] + v[2] * 1.2 for v in views))]
    print(f"  map {region}", flush=True)
    m = Map(region, min(v[2] for v in views), cast)
    keys, cur = [], views[0]
    for key, l, t0, d in lines:
        if l.get("view"): cur = l["view"]
        keys.append((max(0, t0 - 0.45), tuple(cur)))
    keys[0] = (0.0, keys[0][1]); cam = Camera(m, keys)

    amp = {key: loudness(adir / f"{key}.mp3") for key, *_ in lines}
    if fact and (adir / "fact.mp3").exists(): amp["fact"] = loudness(adir / "fact.mp3")
    caps = {key: caption_words(l["say"], adir / f"{key}.mp3", check.get(key, {}).get("align")) for key, l, _, _ in lines}
    head = headline_img(spec)
    cards = {key: card_img(l["card"], cast[l["who"]]["color"]) for key, l, _, _ in lines if l.get("card")}
    pins = {(key, k): pin_img(p["label"], p.get("side", "r")) for key, l, _, _ in lines for k, p in enumerate(l.get("pins", []))}
    tags = {c: pill(f"{v['name']}" + (f" · {v['tag']}" if v.get("tag") else ""), 40, (255, 255, 255, 255), tuple(v["color"]) + (240,), (24, 8))
            for c, v in cast.items()}
    sfx = [(0.05, "ring"), (0.65, "ring")]
    for key, l, t0, d in lines:
        if l.get("card"): sfx.append((t0 + 0.25, "pop"))
        for _ in l.get("pins", []): sfx.append((t0 + 0.1, "tick"))
        if l.get("view") and key != "01": sfx.append((t0 - 0.5, "swish"))
    if fact: sfx += [(fact[0] - 0.5, "whoosh"), (T - OUTRO, "chime")]

    def faces_at(t, key, l):
        """Screen positions of every cast face this frame (kept inside the safe box and apart)."""
        out = {}
        for c, v in cast.items():
            ll = (l.get("faces") or {}).get(c) or v.get("face")
            if not ll:
                cc = next(x for x in m.data["countries"] if x["a3"] == c); ll = cc["label"]
            x, y = cam.to_screen(t, *ll)
            out[c] = [min(SAFE[2], max(SAFE[0], x)), min(SAFE[3], max(SAFE[1], y))]
        ks = list(out)
        for i in range(len(ks)):
            for j in range(i + 1, len(ks)):
                a, b = out[ks[i]], out[ks[j]]
                dd = math.dist(a, b)
                if dd < 420:
                    ux, uy = ((b[0] - a[0]) / dd, (b[1] - a[1]) / dd) if dd > 1 else (0, 1)
                    push = (420 - dd) / 2
                    a[0] -= ux * push; a[1] -= uy * push; b[0] += ux * push; b[1] += uy * push
        return out

    def at(t):
        cur = None
        for item in lines:
            if item[2] - GAP <= t: cur = item
        return cur or lines[0]

    def frame(t):
        fr = cam.frame(t).convert("RGBA")
        key, l, t0, d = at(t); infact = fact and t >= fact[0] - 0.3
        ov = Image.new("RGBA", (W, H), (0, 0, 0, 0)); od = ImageDraw.Draw(ov)
        # routes + pins of this line (fading out over 0.4 s after it ends)
        live = [(key, l, t0, d)]
        for kk, ll, tt, dd in lines:
            if kk != key and tt + dd < t < tt + dd + GAP + 0.4: live.append((kk, ll, tt, dd))
        for kk, ll, tt, dd in live:
            for r in ll.get("routes", []):
                a = cam.to_screen(t, *r["from"]); b = cam.to_screen(t, *r["to"])
                draw_route(od, a, b, r.get("kind", "road"), ease((t - tt - 0.15) / max(0.8, dd * 0.7)))
        fr.alpha_composite(ov)
        for kk, ll, tt, dd in live:
            for k, p in enumerate(ll.get("pins", [])):
                x, y = cam.to_screen(t, *p["at"]); s = min(1, (t - tt) / 0.25); s = 1 + 0.25 * math.sin(math.pi * s) if s < 1 else 1
                fade = 1 - max(0, (t - tt - dd - GAP) / 0.4)
                if t >= tt: paste(fr, pins[(kk, k)], x, y, fade, s)
        # faces
        pos = faces_at(t, key, l); talk_who = None if infact else l["who"]
        fd = ImageDraw.Draw(fr)
        for c, (x, y) in pos.items():
            talking = c == talk_who and t0 <= t <= t0 + d
            a = 0.0
            if talking:
                k = int((t - t0) * FPS); arr = amp[key]; a = float(arr[min(k, len(arr) - 1)])
            elif infact and fact and c == spec["fact"].get("who") and "fact" in amp:
                k = int((t - fact[0]) * FPS); arr = amp["fact"]; a = float(arr[min(max(k, 0), len(arr) - 1)]) if k >= 0 else 0
            other = [p for cc, p in pos.items() if cc != c]
            tgt = l.get("look") if c == l["who"] else l["who"]
            if tgt == "camera" or not other: look = (0, 0.15)
            else:
                ox, oy = pos.get(tgt, other[0]) if tgt in pos and tgt != c else other[0]
                dx, dy = ox - x, oy - y; n = math.hypot(dx, dy) or 1; look = (dx / n, dy / n)
            mood = l.get("mood", "neutral") if c == l["who"] else (l.get("reply_mood") or "neutral")
            blink = ((t + hash(c) % 7) % 3.7) < 0.12
            s = 138 * (1 + 0.05 * a if talking else 1)
            bob = math.sin(t * 9) * 6 * a
            face(fd, x, y + bob, s, mood, a, look, blink, cast[c]["color"])
            paste(fr, tags[c], x, y + s * 1.05 + 28, 1.0 if (talking or infact) else 0.8, 1.06 if talking else 0.94)
        # headline strip
        paste(fr, head, W / 2, 110 + head.height / 2)
        # card
        if key in cards and not infact:
            s = (t - t0 - 0.2) / 0.3
            if s > 0:
                x = W / 2 + (1 - ease(s)) * W; fade = 1 - max(0, (t - t0 - d - GAP) / 0.3)
                paste(fr, cards[key], x, 140 + head.height + cards[key].height / 2 + 6, fade)
        # captions
        if not infact:
            cap = caption_layer(caps[key], t - t0, cast[l["who"]]["color"])
            if cap: fr.alpha_composite(cap, (0, 1380))
        # fact card
        if fact and t >= fact[0] - 0.5:
            a = ease((t - fact[0] + 0.5) / 0.5)
            fr.alpha_composite(fact_layer(spec, a, t >= T - OUTRO))
        return fr.convert("RGB")

    if True:   # contact sheet first, always
        sheet = Image.new("RGB", (W // 3 * 4, H // 3 * 3), (0, 0, 0))
        for k in range(12):
            t = 0.3 + (T - 0.6) * k / 11
            sheet.paste(frame(t).resize((W // 3, H // 3)), ((k % 4) * W // 3, (k // 4) * H // 3))
        sheet.save(odir / "contact.jpg", quality=88)
        if frames_only: print(f"  wrote {odir / 'contact.jpg'}"); return
    tmp = Path(tempfile.mkdtemp())
    E.sfx_track([(a, k) for a, k in sfx if k != "ring"], T, tmp / "fx.wav")
    ring = ring_track(T); fx = np.frombuffer(open(tmp / "fx.wav", "rb").read()[44:], "<i2").astype(np.float32).reshape(-1, 2)[:, 0] / 32767
    n = min(len(fx), len(ring)); _write_wav(tmp / "fx2.wav", fx[:n] + ring[:n], 2)
    ins, fl = ["-i", str(tmp / "fx2.wav")], []
    items = [(key, t0) for key, _, t0, _ in lines] + ([("fact", fact[0])] if fact and (adir / "fact.mp3").exists() else [])
    for k, (key, t0) in enumerate(items, 1):
        ins += ["-i", str(adir / f"{key}.mp3")]; fl.append(f"[{k}:a]aresample={SR},adelay={int(t0 * 1000)}|{int(t0 * 1000)},volume=1.0[v{k}]")
    mix = "".join(f"[v{k}]" for k in range(1, len(items) + 1))
    fl.append(f"[0:a]volume=0.55[fx];{mix}[fx]amix=inputs={len(items) + 1}:normalize=0:duration=longest,alimiter=limit=0.95[a]")
    E.run(["ffmpeg", "-y", "-loglevel", "error", *ins, "-filter_complex", ";".join(fl), "-map", "[a]", "-t", f"{T:.2f}", "-ar", str(SR), str(tmp / "mix.wav")])
    dest = odir / f"{spec['id']}.social.mp4"
    p = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
                          "-i", str(tmp / "mix.wav"), "-c:v", "libx264", "-preset", "medium", "-crf", "20", "-pix_fmt", "yuv420p",
                          "-c:a", "aac", "-b:a", "160k", "-shortest", "-movflags", "+faststart", str(dest)], stdin=subprocess.PIPE)
    N = int(T * FPS)
    for i in range(N):
        im = frame(i / FPS); p.stdin.write(im.tobytes())
        if i % (FPS * 5) == 0: print(f"  frame {i}/{N}", flush=True)
        if i == int(lines[min(3, len(lines) - 1)][2] * FPS) + 10: im.save(odir / f"{spec['id']}.jpg", quality=90)
    p.stdin.close(); p.wait()
    if p.returncode: sys.exit("ffmpeg failed while writing the video")
    shutil.rmtree(tmp, ignore_errors=True)
    youtube_txt(spec, odir, lang)
    print(f"  wrote {dest} ({T:.1f} s)")


def ring_track(T):
    """Two short phone rings (two-tone trill) at the start."""
    y = np.zeros(int(T * SR) + SR, np.float32)
    for st in (0.05, 0.65):
        t = np.arange(int(0.42 * SR)) / SR
        tone = (np.sin(2 * np.pi * 1300 * t) + np.sin(2 * np.pi * 1640 * t)) * (np.sin(2 * np.pi * 22 * t) > 0) * 0.07
        tone *= np.minimum(1, np.minimum(t, 0.42 - t) / 0.01)
        i = int(st * SR); y[i:i + len(tone)] += tone
    return y[:int(T * SR)]


def fact_layer(spec, a, end):
    f = spec["fact"]; im = Image.new("RGBA", (W, H), (8, 10, 18, int(238 * a))); d = ImageDraw.Draw(im)
    if a < 0.3: return im
    al = int(255 * min(1, (a - 0.3) / 0.7))
    k = pill(f.get("kicker", "UPSC FACT"), 50, (20, 16, 8, al), (255, 196, 70, al), (30, 10))
    fb = F(64, "Heavy"); rows = []
    for line in f.get("lines", []):
        rows += [(r, 0) for r in E.wrap(d, line, fb, W - 150)]; rows[-1] = (rows[-1][0], 34)
    c = pill(spec["cta"], 44, (255, 255, 255, al), (46, 110, 230, al), (30, 12), "Bold") if spec.get("cta") else None
    total = k.height + 60 + sum(84 + g for _, g in rows) + 40 + (c.height + 30 if c else 0) + 60 + 60
    y = max(380, (H - 300 - total) // 2)
    im.alpha_composite(k, ((W - k.width) // 2, y)); y += k.height + 60
    for r, g in rows:
        d.text((W / 2, y), r, font=fb, anchor="mm", fill=(255, 255, 255, al)); y += 84 + g
    y += 40
    if c: im.alpha_composite(c, ((W - c.width) // 2, y)); y += c.height + 30
    d.text((W / 2, y + 20), "aspiran.in", font=F(46, "Heavy"), anchor="mm", fill=(255, 214, 120, al)); y += 80
    if spec.get("source"):
        for r in E.wrap(d, spec["source"], F(32, "Medium"), W - 160):
            d.text((W / 2, y), r, font=F(32, "Medium"), anchor="mm", fill=(190, 190, 200, al)); y += 44
    return im


def youtube_txt(spec, odir, lang):
    y = spec.get("youtube", {}); slug = spec["id"] + ("-hi" if lang == "hi" else "")
    link = f"https://aspiran.in/?utm_source=youtube&utm_medium=video&utm_campaign=ca-comic&utm_content={slug}"
    txt = [spec.get("title", spec["headline"]), "", y.get("description", ""), "", link, "", " ".join("#" + t for t in y.get("tags", [])),
           "", "PINNED COMMENT:", y.get("pinned", "")]
    (odir / "youtube.txt").write_text("\n".join(txt).strip() + "\n", encoding="utf-8")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(); ap.add_argument("folder"); ap.add_argument("--lang", default="en")
    ap.add_argument("--fake-voice", action="store_true"); ap.add_argument("--frames", action="store_true")
    a = ap.parse_args()
    build(a.folder, a.lang, a.fake_voice, a.frames)
