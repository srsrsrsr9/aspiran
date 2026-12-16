#!/usr/bin/env python3
"""upload-revoiced: put the ElevenLabs re-voiced shorts live in R2 (upsc-pods-media, ca/<week>/), keeping approvals.

    cd ~/Documents/app/server && python3 ../content/tools/story/upload-revoiced.py [--dry]

Needs wrangler signed in (npx wrangler login). For each week it:
  1. checks the local manifest (parses, week matches the folder, every mp4 and vtt exists);
  2. downloads the live manifest and merges it in: the live review block of each episode wins, and any field the live
     manifest has that the local one lacks is kept, so no approval is ever dropped. Episode ids must match;
  3. uploads each re-voiced episode's .mp4 and .vtt (only those listed in revoice-log.json);
  4. uploads the merged manifest last, then reads it back and checks the new durations are there.
"""
import json, subprocess, sys, tempfile
from pathlib import Path

WEEKS = ["2001-01", "2001-02", "2001-03", "2001-04", "2001-05", "2002-01", "2002-02", "2002-03", "2002-04"]
SHORTS = Path(__file__).resolve().parents[2] / "motion" / "shorts"
BUCKET = "upsc-pods-media"
DRY = "--dry" in sys.argv
TMP = Path(tempfile.mkdtemp(prefix="upload-revoiced-"))


def wr(*args, check=True):
    cmd = ["npx", "wrangler", "r2", "object", *args, "--remote"]
    if DRY and args[0] == "put":
        print("   (dry) would run:", " ".join(cmd)); return
    r = subprocess.run(cmd, capture_output=True, text=True)
    if check and r.returncode: sys.exit(f"Failed: {' '.join(cmd)}\n{r.stderr[-1500:]}")
    return r


def merge(local, live):
    out = dict(local)
    for k, v in live.items():
        if k not in out: out[k] = v
    le = {e["id"]: e for e in live.get("episodes", [])}
    if [e["id"] for e in local["episodes"]] != [e["id"] for e in live.get("episodes", [])]:
        sys.exit(f"{local['week']}: episode ids differ between local and live manifest; stopping, nothing uploaded for it.")
    eps = []
    for e in local["episodes"]:
        e = dict(e); l = le[e["id"]]
        for k, v in l.items():
            if k not in e: e[k] = v
        if "review" in l: e["review"] = l["review"]   # the desk is where approvals live
        eps.append(e)
    out["episodes"] = eps
    return out


for w in WEEKS:
    d = SHORTS / w
    print(f"== {w}")
    m = json.loads((d / "manifest.json").read_text(encoding="utf8"))
    if m.get("week") != w: sys.exit(f"{w}: manifest says week {m.get('week')}")
    missing = [f for e in m["episodes"] for f in (e["mp4"], e["vtt"]) if not (d / f).exists()]
    if missing: sys.exit(f"{w}: missing {missing}")
    done = json.loads((d / "revoice-log.json").read_text())
    livef = TMP / f"live-{w}.json"
    wr("get", f"{BUCKET}/ca/{w}/manifest.json", "--file", str(livef))
    live = json.loads(livef.read_text(encoding="utf8"))
    merged = merge(m, live)
    changed = [e for e in merged["episodes"] if e["id"] in done]
    print(f"   {len(changed)} re-voiced episodes to upload; live approvals kept")
    for e in changed:
        wr("put", f"{BUCKET}/ca/{w}/{e['mp4']}", "--file", str(d / e["mp4"]), "--content-type", "video/mp4")
        wr("put", f"{BUCKET}/ca/{w}/{e['vtt']}", "--file", str(d / e["vtt"]), "--content-type", "text/vtt; charset=utf-8")
        print(f"   {e['mp4'][:3]} uploaded")
    mf = TMP / f"merged-{w}.json"
    mf.write_text(json.dumps(merged, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    wr("put", f"{BUCKET}/ca/{w}/manifest.json", "--file", str(mf), "--content-type", "application/json; charset=utf-8")
    if not DRY:
        back = TMP / f"back-{w}.json"; wr("get", f"{BUCKET}/ca/{w}/manifest.json", "--file", str(back))
        bd = {e["id"]: e["durationSec"] for e in json.loads(back.read_text(encoding="utf8"))["episodes"]}
        bad = [e["id"] for e in changed if bd.get(e["id"]) != e["durationSec"]]
        print("   manifest uploaded and checked" if not bad else f"   WARNING: durations not updated for {bad}")
print("All done." if not DRY else "Dry run finished; nothing was uploaded.")
