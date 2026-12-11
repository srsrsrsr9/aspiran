#!/usr/bin/env python3
"""voice_inventory: list every voiced video under content/motion with the voice it has now, so the old voices
(ElevenLabs, Fish Audio, Kokoro, Sarvam, placeholders) can be re-voiced with Maya 2.

    python3 content/tools/story/voice_inventory.py [--root ~/Documents/app] [--out <csv>] [--offline]

Reads the pack manifests (shorts/, syllabus/, ca/), explainer folders (audio[/hi]/voice.json, out/), the Fish
originals kept in shorts-fish/, the wisdom stories and test renders. "on R2" comes from the live manifest at
app.aspiran.in/media/ca/<week>/manifest.json (an episode id listed there is on R2); --offline skips that.
Explainers published in a pack (shorts/2001-2x) are listed once, from their explainer folder, with the pack in notes.
Social cuts (.social.mp4) carry the same narration and are not listed separately.
Not covered (other threads own them): the website demo tour voice and the memory-tricks tour lines.
Prints a summary by provider x kind x language.
"""
import argparse, csv, json, subprocess, sys, time, urllib.request
from collections import Counter, defaultdict
from pathlib import Path

LIVE = "https://app.aspiran.in/media/ca/{}/manifest.json"


def probe(p):
    try:
        r = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(p)],
                           capture_output=True, text=True, timeout=30)
        return round(float(r.stdout.strip()), 1)
    except Exception:
        return ""


def norm_voice(v):
    """(provider, detail) from a manifest/voice.json voice value."""
    if not v: return "", ""
    if isinstance(v, str):
        if v.startswith("kokoro"): return "kokoro", v
        if v.startswith("sarvam"): return "sarvam", "Sarvam Bulbul " + v
        return v, v
    p = v.get("provider", "")
    if p in ("eleven", "elevenlabs"):
        name = v.get("name") or ("Sumeet" if v.get("voiceId", v.get("id")) == "5x75eykrmdby4c1wlkAP" else v.get("voiceId", v.get("id", "")))
        return "elevenlabs", f"{name} {v.get('model', '')}".strip()
    if p == "studio": return "maya", v.get("name") or v.get("voice", "")
    if p == "fish-audio" or p == "fish": return "fish-audio", v.get("model", "s2.1-pro")
    return p, json.dumps(v, ensure_ascii=False)[:80]


def live(week, offline, cache={}):
    if offline: return None
    if week not in cache:
        cache[week] = None
        for t in range(4):
            try:
                cache[week] = json.loads(urllib.request.urlopen(urllib.request.Request(LIVE.format(week), headers={"User-Agent": "curl/8"}), timeout=30).read())
                break
            except Exception: time.sleep(2 * (t + 1))
    return cache[week]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default=str(Path(__file__).resolve().parents[3]))
    ap.add_argument("--out", default="")
    ap.add_argument("--offline", action="store_true")
    a = ap.parse_args()
    root = Path(a.root).expanduser(); M = root / "content" / "motion"
    out = Path(a.out) if a.out else root / "content" / "tools" / "story" / "voice-inventory.csv"
    rows = []

    def add(path, kind, lang, title, dur, provider, detail, src, r2, notes=""):
        rows.append({"path": str(Path(path).relative_to(root)), "kind": kind, "language": lang, "title": title,
                     "durationSec": dur, "provider": provider or "unknown", "voice": detail, "voiceSource": src,
                     "onR2": r2, "notes": notes})

    # explainer folders first, so packs can point at them
    ex_dir = M / "explainers"; ex_in_pack = {}
    for pack in sorted((M / "shorts").glob("*/manifest.json")):
        m = json.loads(pack.read_text())
        for e in m["episodes"]:
            if str(e.get("format", "")).startswith("explainer"):
                ex_in_pack[(Path(e["mp4"]).stem, m.get("lang", "en"))] = (pack.parent.name, e)

    # shorts packs
    for pack in sorted((M / "shorts").glob("*/manifest.json")):
        m = json.loads(pack.read_text()); week = pack.parent.name; lang = m.get("lang", "en")
        lv = live(week, a.offline); live_ids = {e["id"]: e for e in (lv or {}).get("episodes", [])}
        for e in m["episodes"]:
            if str(e.get("format", "")).startswith("explainer") and (ex_dir / Path(e["mp4"]).stem).is_dir():
                continue  # listed from its explainer folder
            v = e.get("voice") or m.get("voice")
            if isinstance(v, dict) and v.get("provider") == "mixed": v = e.get("voice") or {"provider": "fish-audio", "model": "s2.1-pro"}
            p, d = norm_voice(v)
            kind = "explainer" if str(e.get("format", "")).startswith("explainer") else "short"
            r2 = "unknown" if lv is None else ("yes" if e["id"] in live_ids else "no")
            note = ""
            if lv and e["id"] in live_ids and abs(float(live_ids[e["id"]].get("durationSec") or 0) - float(e.get("durationSec") or 0)) > 0.5:
                note = f"live cut differs ({live_ids[e['id']].get('durationSec')} s live)"
            fish = M / "shorts-fish" / week / e["mp4"]
            if fish.exists(): note = (note + "; " if note else "") + "Fish original kept in shorts-fish/"
            add(pack.parent / e["mp4"], kind, lang, e.get("title", ""), e.get("durationSec") or probe(pack.parent / e["mp4"]),
                p, d, "manifest", r2, note)

    # Fish originals (the source for a re-voice; not live)
    for f in sorted((M / "shorts-fish").glob("*/*.mp4")):
        add(f, "other", "hi" if f.parent.name.startswith("2002") else "en", f.stem, probe(f), "fish-audio", "s2.1-pro",
            "inferred (archive of the pre-ElevenLabs cut)", "no", "archive copy, source for re-voice")

    # explainers
    for f in sorted(p for p in ex_dir.iterdir() if p.is_dir() and p.name[:3].isdigit()):
        for lang, spec_name, sub in (("en", "explainer.json", ""), ("hi", "explainer.hi.json", "hi")):
            outd = f / "out" / sub if sub else f / "out"
            spec = json.loads((f / spec_name).read_text()) if (f / spec_name).exists() else {}
            sid = spec.get("id") or f.name[4:]
            vf = f / "audio" / sub / "voice.json" if sub else f / "audio" / "voice.json"
            v = json.loads(vf.read_text()) if vf.exists() else None
            p, d = norm_voice(v)
            mp4 = outd / f"{sid}.mp4"
            if mp4.exists():
                lj = outd / "length.json"
                dur = json.loads(lj.read_text()).get("durationSec") if lj.exists() else probe(mp4)
                pk = ex_in_pack.get((f.name, lang))
                r2, note = "no", ""
                if pk:
                    lv = live(pk[0], a.offline)
                    r2 = "unknown" if lv is None else ("yes" if any(x["id"] == pk[1]["id"] for x in lv.get("episodes", [])) else "no")
                    note = f"published in shorts/{pk[0]}"
                if (outd / f"{sid}.social.mp4").exists(): note = (note + "; " if note else "") + "has social cut"
                add(mp4, "explainer", lang, spec.get("title", ""), dur, p, d, "voice.json" if v else "none", r2, note)
            fd = outd / "formats"
            for fm in sorted(fd.glob("*.mp4")) if fd.exists() else []:
                if fm.name.endswith(".social.mp4"): continue
                key = fm.stem.split(".")[0].split("-")[-1]
                kv = f / "audio" / sub / key / "voice.json" if sub else f / "audio" / key / "voice.json"
                v2 = json.loads(kv.read_text()) if kv.exists() else v
                p2, d2 = norm_voice(v2)
                add(fm, "format", lang, f"{spec.get('title', '')} ({fm.stem})", probe(fm), p2, d2,
                    "voice.json" if kv.exists() else "explainer voice.json (inferred)", "no")

    # syllabus and current affairs packs
    for kind, sub in (("syllabus", "syllabus"), ("other", "ca")):
        for pack in sorted((M / sub).glob("*/manifest.json")):
            m = json.loads(pack.read_text()); week = pack.parent.name; lang = m.get("lang", "en")
            lv = live(week, a.offline); live_ids = {e["id"] for e in (lv or {}).get("episodes", [])}
            for e in m["episodes"]:
                v = e.get("voice"); src = "manifest (episode)"
                if not v:
                    mv = m.get("voice") or {}
                    if mv.get("provider") == "mixed": v, src = {"provider": "placeholder"}, "manifest says placeholder voice (inferred)"
                    else: v, src = mv, "manifest"
                p, d = norm_voice(v)
                note = "Hindi captions only (vttHi), narration English" if e.get("vttHi") else ""
                if sub == "ca": note = ("current-affairs scene; " + note).strip("; ")
                if p == "kokoro": note = (note + "; two voices (dialogue)").strip("; ")
                add(pack.parent / e["mp4"], kind, lang, e.get("title", ""), e.get("durationSec") or "", p, d, src,
                    "unknown" if lv is None else ("yes" if e["id"] in live_ids else "no"), note)
            if m.get("weekMp4"):
                add(pack.parent / m["weekMp4"], "other", lang, f"CA week {week} (whole-week cut)", probe(pack.parent / m["weekMp4"]),
                    *norm_voice(m.get("voice")), "manifest", "unknown" if lv is None else "yes", "joined from the scenes")

    # wisdom stories (Fish via voice.py) and test renders
    for f in sorted((M / "story").glob("*/*/story.json")):
        s = json.loads(f.read_text())
        for lang in ("en", "hi"):
            mp4 = f.parent / "out" / lang / f"{f.parent.name}.mp4"
            if mp4.exists():
                add(mp4, "other", lang, (s.get("title") or {}).get(lang, ""), probe(mp4), "fish-audio", "s2.1-pro",
                    "inferred (voice.py records with Fish)", "unknown", "wisdom story")
            elif (f.parent / "audio" / lang).exists():
                add(f.parent / "audio" / lang, "other", lang, (s.get("title") or {}).get(lang, ""), "", "fish-audio", "s2.1-pro",
                    "inferred (voice.py records with Fish)", "no", "wisdom story: takes only, no video built")
    for mp4 in sorted((M / "footage-test").glob("*/out/*.mp4")):
        if mp4.name.endswith(".social.mp4"): continue
        vf = mp4.parent.parent / "audio" / "voice.json"
        p, d = norm_voice(json.loads(vf.read_text())) if vf.exists() else ("unknown", "")
        add(mp4, "other", "en", mp4.stem, probe(mp4), p, d, "voice.json" if vf.exists() else "none", "no", "footage test render")

    # anything else with a picture we haven't listed
    seen = {r["path"] for r in rows}
    for mp4 in sorted(M.rglob("*.mp4")):
        rel = str(mp4.relative_to(root))
        if rel in seen or mp4.name.endswith(".social.mp4") or "/raw/" in rel or "/formats/" in rel: continue
        if "/explainers/" in rel and "/out/" in rel: continue
        if rel.startswith("content/motion/shorts/") or rel.startswith("content/motion/shorts-fish/"): continue
        add(mp4, "other", "", mp4.stem, probe(mp4), "unknown", "", "none", "unknown", "not in any manifest")

    # line items that aren't videos
    rec = root / "content" / "audio" / "recordings"
    if rec.exists():
        n = sum(1 for _ in rec.glob("*/*.mp3"))
        rows.append({"path": str(rec.relative_to(root)), "kind": "other", "language": "en+hi", "title": f"recorded readings ({n} mp3 parts)",
                     "durationSec": "", "provider": "mixed", "voice": "Fish / Cartesia / Inworld / Smallest / Chariot (cartesia/build.py chain)",
                     "voiceSource": "inferred", "onR2": "partly (audio-ai/)", "notes": "audio only, not video; re-voice via cartesia/build.py"})
    chotu = root / "server" / "public" / "app" / "demo-voice" / "chotu"
    if chotu.exists():
        n = sum(1 for _ in chotu.glob("*.mp3"))
        rows.append({"path": str(chotu.relative_to(root)), "kind": "other", "language": "en+hi", "title": f"Chotu tour clips ({n} mp3)",
                     "durationSec": "", "provider": "fish-audio", "voice": "Fish", "voiceSource": "coordinator note (11 Dec)",
                     "onR2": "no (served from server/public)", "notes": "audio only; first in the bulk order"})
    rows.append({"path": "(game audio)", "kind": "other", "language": "", "title": "game audio",
                 "durationSec": "", "provider": "none", "voice": "sound effects only, no narration found",
                 "voiceSource": "project-files/content/audio/sfx, server/content/preview-*/audio/sfx", "onR2": "", "notes": "line item only"})

    out.parent.mkdir(parents=True, exist_ok=True)
    with out.open("w", newline="", encoding="utf-8") as fh:
        w = csv.DictWriter(fh, fieldnames=list(rows[0].keys())); w.writeheader(); w.writerows(rows)

    vids = [r for r in rows if r["path"].endswith(".mp4")]
    c = Counter((r["provider"], r["kind"], r["language"]) for r in vids)
    mins = defaultdict(float)
    for r in vids:
        try: mins[(r["provider"], r["kind"], r["language"])] += float(r["durationSec"] or 0) / 60
        except ValueError: pass
    print(f"{len(vids)} videos -> {out}")
    print(f"{'provider':12} {'kind':10} {'lang':4} {'count':>5} {'minutes':>8}")
    for k in sorted(c): print(f"{k[0]:12} {k[1]:10} {k[2]:4} {c[k]:5} {mins[k]:8.1f}")
    print("no voice / unknown:", sum(1 for r in vids if r["provider"] in ("unknown", "")))


if __name__ == "__main__":
    main()
