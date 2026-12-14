#!/usr/bin/env python3
"""upload-maya: put the Maya re-voiced shorts and explainers live in R2 (upsc-pods-media, ca/<pack>/), with a backup first.

    cd server && python3 ../content/tools/story/upload-maya.py [--packs 2001-01,2001-20 | all] [--dry] [--no-repo]

Needs wrangler signed in (npx wrangler whoami). Reads the finished videos from OUT (default the external drive,
/Volumes/Srinivas/AspiranStudio/revoice-maya: <pack>/<nn-id>.mp4 + .vtt for shorts, explainers/<folder>/out/<id>.* for
explainers) and only those its done.jsonl lists. For each pack:
  1. downloads the live manifest and every live object it will replace (mp4, vtt, and the social cut of explainers) into
     BACKUP/<pack>/ (default /Volumes/Srinivas/AspiranStudio/r2-backup-2026-12-14), so the whole step can be undone with
     `upload-maya.py --restore <pack>`;
  2. starts from the LIVE manifest (approvals and every live field kept) and changes only, per re-voiced episode,
     durationSec and voice;
  3. uploads the new files, then the manifest last, reads it back and checks the durations;
  4. (unless --no-repo) writes the same captions and manifest changes into this checkout's content/motion/shorts/<pack>/,
     and the explainer's audio/voice.json, for a commit.
"""
import argparse, json, os, re, shutil, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[2]
SHORTS = REPO / "content" / "motion" / "shorts"
CA = REPO / "content" / "motion" / "ca"
SYL = REPO / "content" / "motion" / "syllabus"
EXPL = REPO / "content" / "motion" / "explainers"
BUCKET = "upsc-pods-media"
ACCOUNT = "aec6050bcd4fc95113accdbaae8d14d3"   # the account of server/wrangler.jsonc's production env
CT = {".mp4": "video/mp4", ".vtt": "text/vtt; charset=utf-8", ".json": "application/json; charset=utf-8", ".jpg": "image/jpeg"}


def wr(*args, dry=False):
    cmd = ["npx", "wrangler", "r2", "object", *args, "--remote"]
    if dry and args[0] == "put": return None
    for attempt in range(3):
        r = subprocess.run(cmd, capture_output=True, text=True, cwd=REPO / "server",
                           env={**os.environ, "CLOUDFLARE_ACCOUNT_ID": ACCOUNT, "WRANGLER_HIDE_BANNER": "true"})
        if r.returncode == 0: return r
    raise RuntimeError(f"Failed: {' '.join(cmd)}\n{r.stderr[-800:]}")


def fetch(key, dest):
    """Download an R2 object to dest once; a backup counts only when it arrived whole (and a manifest parses)."""
    if dest.exists() and dest.stat().st_size > 0: return True
    part = dest.with_name(dest.name + ".part")
    try: wr("get", f"{BUCKET}/{key}", "--file", str(part))
    except RuntimeError as e:
        if "key does not exist" in str(e): return False      # not live, so nothing to replace or back up
        raise
    if part.stat().st_size == 0: raise RuntimeError(f"empty download for {key}")
    if dest.suffix == ".json": json.loads(part.read_text(encoding="utf8"))
    part.rename(dest); return True


def dur(p):
    r = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(p)],
                       capture_output=True, text=True)
    return float(r.stdout.strip())


def src(pack):
    for base in (CA, SYL):
        if (base / pack / "manifest.json").exists(): return base / pack
    return SHORTS / pack


def plan(pack, out, done):
    """[(episode id, {r2 name: new local file}, durationSec, voices, explainer folder)] for the re-voiced episodes of a pack."""
    man = json.loads((src(pack) / "manifest.json").read_text(encoding="utf8")); lang = man.get("lang", "en")
    rows = []
    for e in man["episodes"]:
        stem = Path(e["mp4"]).stem
        if (rec := done.get(f"syllabus/{pack}/{stem}")):     # syllabus_maya.py: re-rendered, so poster and Hindi captions too
            d = out / pack
            files = {e[k]: d / e[k] for k in ("mp4", "vtt", "vttHi", "poster") if e.get(k)}
            rows.append((e["id"], files, rec["seconds"], rec["voices"], None)); continue
        if str(e.get("format", "")).startswith("explainer"):
            folder = Path(e["mp4"]).stem                      # 201-monsoon-why
            rec = done.get(f"explainers/{folder}/{lang}/Siddhant")
            if not rec: continue
            o = Path(rec["file"]).parent; sid = e["id"]
            files = {e["mp4"]: o / f"{sid}.mp4", e["vtt"]: o / f"{sid}.vtt"}
            if e.get("mp4Social"): files[e["mp4Social"]] = o / f"{sid}.social.mp4"
            rows.append((e["id"], files, rec["seconds"], {"narrator": "Siddhant"}, folder))
        else:
            rec = done.get(f"{pack}/{e['id']}/{lang}/cast")
            if not rec: continue
            d = out / pack
            rows.append((e["id"], {e["mp4"]: d / e["mp4"], e["vtt"]: d / e["vtt"]}, rec["seconds"], rec["voices"], None))
    return man, rows


def voice_of(voices):
    return {"provider": "aspiran-studio", "engine": "maya2", "voices": voices}


def do_pack(pack, out, backup, done, dry, repo, log):
    man, rows = plan(pack, out, done)
    if not rows: log(f"{pack}: nothing re-voiced"); return 0
    for _, files, secs, _, _ in rows:                     # every new file there and playable before anything moves
        for name, f in files.items():
            if not f.exists(): raise SystemExit(f"{pack}: missing {f}")
            if f.suffix == ".mp4" and dur(f) < 5: raise SystemExit(f"{pack}: {f} looks broken")
    bk = backup / pack; bk.mkdir(parents=True, exist_ok=True)
    livef = bk / "manifest.json"
    fetch(f"ca/{pack}/manifest.json", livef)              # the first whole backup wins; a re-run never overwrites it
    live = json.loads(livef.read_text(encoding="utf8"))
    ids = {e["id"] for e in live["episodes"]}
    if {r[0] for r in rows} - ids: raise SystemExit(f"{pack}: episodes not in the live manifest: {sorted({r[0] for r in rows} - ids)}")
    names = [n for _, files, *_ in rows for n in files]
    def get(n): return n, fetch(f"ca/{pack}/{n}", bk / n)
    with ThreadPoolExecutor(4) as ex: live_names = {n for n, ok in ex.map(get, names) if ok}
    if not_live := [n for n in names if n not in live_names]: log(f"{pack}: not on R2, so left out: {not_live}")
    log(f"{pack}: backed up the live manifest and {len(live_names)} files to {bk}")
    by = {r[0]: r for r in rows}
    merged = json.loads(json.dumps(live))
    for e in merged["episodes"]:
        if e["id"] in by: e["durationSec"] = by[e["id"]][2]; e["voice"] = voice_of(by[e["id"]][3])
    merged["voice"] = {"provider": "aspiran-studio", "engine": "maya2", "note": "per episode: each line in its cast voice"}
    puts = [(n, f) for _, files, *_ in rows for n, f in files.items() if n in live_names]
    def put(nf):
        n, f = nf; wr("put", f"{BUCKET}/ca/{pack}/{n}", "--file", str(f), "--content-type", CT[Path(n).suffix], dry=dry)
    with ThreadPoolExecutor(4) as ex: list(ex.map(put, puts))
    mf = Path(tempfile.mkdtemp()) / "manifest.json"
    mf.write_text(json.dumps(merged, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    wr("put", f"{BUCKET}/ca/{pack}/manifest.json", "--file", str(mf), "--content-type", CT[".json"], dry=dry)
    if not dry:
        back = mf.with_name("back.json"); wr("get", f"{BUCKET}/ca/{pack}/manifest.json", "--file", str(back))
        bd = {e["id"]: e.get("durationSec") for e in json.loads(back.read_text(encoding="utf8"))["episodes"]}
        bad = [i for i in by if bd.get(i) != by[i][2]]
        if bad: raise SystemExit(f"{pack}: manifest read back without the new durations for {bad}")
    if repo:                                              # the same change in this checkout, for the PR
        for e in man["episodes"]:
            if e["id"] in by: e["durationSec"] = by[e["id"]][2]; e["voice"] = voice_of(by[e["id"]][3])
        man["voice"] = merged["voice"]
        d = src(pack); old = (d / "manifest.json").read_text(encoding="utf8")
        ind = len(re.match(r"\{\n( *)", old).group(1)) if re.match(r"\{\n( *)", old) else 2   # keep the file's own indent
        (d / "manifest.json").write_text(json.dumps(man, ensure_ascii=False, indent=ind) + "\n", encoding="utf8")
        for i, files, _, _, folder in rows:
            for n, f in files.items():
                if n.endswith(".vtt") or (d / n).exists() and subprocess.run(["git", "ls-files", "--error-unmatch", str(d / n)],
                        cwd=REPO, capture_output=True).returncode == 0:
                    shutil.copy(f, d / n)                     # captions always; videos only where git already keeps them
            st = out / pack / "stories"
            for e in man["episodes"]:
                if e["id"] == i and (st / Path(e["mp4"]).stem).is_dir():     # a re-rendered syllabus video's script and timing
                    for j in ("story.json", "timing.json"):
                        shutil.copy(st / Path(e["mp4"]).stem / j, d / "stories" / Path(e["mp4"]).stem / j)
            if folder:
                a = out / "explainers" / folder / "audio"
                for j in ("voice.json", "check.json"):
                    if (a / j).exists(): shutil.copy(a / j, EXPL / folder / "audio" / j)
    log(f"{pack}: {len(rows)} episodes {'would be ' if dry else ''}live ({len(puts)} files + manifest)")
    return len(rows)


def restore(pack, backup, log):
    bk = backup / pack
    for f in sorted(bk.iterdir()):
        if f.name.startswith("._") or f.name.endswith(".part") or f.suffix not in CT: continue
        wr("put", f"{BUCKET}/ca/{pack}/{f.name}", "--file", str(f), "--content-type", CT[f.suffix])
    log(f"{pack}: restored {len(list(bk.iterdir()))} files from {bk}")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--packs", default="all"); ap.add_argument("--dry", action="store_true")
    ap.add_argument("--no-repo", action="store_true"); ap.add_argument("--restore", default="")
    ap.add_argument("--out", default="/Volumes/Srinivas/AspiranStudio/revoice-maya")
    ap.add_argument("--backup", default="/Volumes/Srinivas/AspiranStudio/r2-backup-2026-12-14")
    a = ap.parse_args(); out, backup = Path(a.out), Path(a.backup)
    logf = (backup.mkdir(parents=True, exist_ok=True) or backup / "upload.log").open("a")
    def log(s): print(s, flush=True); logf.write(s + "\n"); logf.flush()
    if a.restore:
        for p in a.restore.split(","): restore(p.strip(), backup, log)
        return
    done = {}
    for l in (out / "done.jsonl").read_text().splitlines():
        if l.strip(): j = json.loads(l); done[j["key"]] = j        # the latest record of each wins
    packs = (sorted(p.parent.name for p in SHORTS.glob("*/manifest.json")
                    if json.loads(p.read_text()).get("series") == "illustrated-shorts")
             + sorted(p.parent.name for p in CA.glob("*/manifest.json"))) if a.packs == "all" else \
            sorted(p.parent.name for p in SYL.glob("*/manifest.json")) if a.packs == "syllabus" else a.packs.split(",")
    n = 0
    for p in packs: n += do_pack(p, out, backup, done, a.dry, not a.no_repo and not a.dry, log)
    log(f"{'Dry run: ' if a.dry else ''}{n} episodes {'would go' if a.dry else 'went'} live")


if __name__ == "__main__":
    main()
