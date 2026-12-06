"""Make a daily delta pack: only the note chunks that are new or changed since the last
published state, plus "tombstones" for chunks that were removed.

Usage: python -I pipeline/make_delta.py OUT_DIR VERSION NOTES_JSON...
  OUT_DIR    the folder holding manifest.json, the full index and earlier deltas
  VERSION    must sort after the index version and every earlier delta, e.g. 2026.12.07.1
  NOTES_JSON the complete current set of notes files (not just the changed ones)

Writes OUT_DIR/delta-VERSION.db and adds it to manifest.json. Upload the pack to R2 under notes/, then
manifest.json last; phones pick the pack up on their next daily sync (the pod server's /notes/ route). When deltas pile up (say 30+),
run build_index.py again instead: it starts a fresh index and clears the delta list.
"""
import sys, os, sqlite3, json, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import *

DELTA_SCHEMA = """
CREATE TABLE meta(k TEXT PRIMARY KEY, v TEXT);
CREATE TABLE chunks(id INTEGER PRIMARY KEY, key TEXT UNIQUE, note TEXT, lang TEXT, title TEXT, head TEXT, text TEXT, source TEXT, url TEXT, date TEXT, hash TEXT, vec BLOB);
CREATE TABLE tombstones(key TEXT PRIMARY KEY);
"""

def published_state(out_dir, manifest):
    """key -> content hash, as phones holding the latest published files see it."""
    state = {}
    db = sqlite3.connect(os.path.join(out_dir, manifest["index"]["file"]))
    state.update(db.execute("SELECT key, hash FROM chunks WHERE source = 'aspiran-notes'").fetchall()); db.close()
    for d in sorted(manifest.get("deltas", []), key=lambda x: x["version"]):
        db = sqlite3.connect(os.path.join(out_dir, d["file"]))
        for (k,) in db.execute("SELECT key FROM tombstones"): state.pop(k, None)
        state.update(db.execute("SELECT key, hash FROM chunks").fetchall()); db.close()
    return state

def make(out_dir, version, files):
    mpath = os.path.join(out_dir, "manifest.json")
    manifest = json.load(open(mpath))
    last = max([manifest["index"]["version"]] + [d["version"] for d in manifest.get("deltas", [])])
    if version <= last:
        sys.exit(f"VERSION {version} must sort after {last}")
    if manifest.get("meta", {}).get("embed_model") not in (None, os.path.basename(EMBED_MODEL)):
        sys.exit("Embedding model differs from the one the full index was built with; rebuild the full index instead.")
    state = published_state(out_dir, manifest)
    current = {c["key"]: c for f in files for c in chunks_from_notes_file(f)}
    changed = [c for k, c in current.items() if state.get(k) != content_hash(c)]
    removed = [k for k in state if k not in current]
    if not changed and not removed:
        print("No changes since the last published version; nothing written.", file=sys.stderr); return
    path = os.path.join(out_dir, f"delta-{version}.db")
    if os.path.exists(path): os.remove(path)
    db = sqlite3.connect(path); db.executescript(DELTA_SCHEMA)
    for c in changed:
        v = embed(DOC_PROMPT.format(title=c["title"], text=f"{c['head']}. {c['text']}"))
        db.execute("INSERT INTO chunks(key,note,lang,title,head,text,source,url,date,hash,vec) VALUES(?,?,?,?,?,?,?,?,?,?,?)",
                   (c["key"], c["note"], c["lang"], c["title"], c["head"], c["text"], c["source"], c["url"], c["date"], content_hash(c), v.astype("<f4").tobytes()))
    db.executemany("INSERT INTO tombstones VALUES(?)", [(k,) for k in removed])
    db.executemany("INSERT INTO meta VALUES(?,?)", [("version", version), ("base", last), ("dim", str(DIM)),
                   ("built", time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()))])
    db.commit(); db.execute("VACUUM"); db.close()
    manifest.setdefault("deltas", []).append({"version": version, "file": os.path.basename(path), "sha256": sha256(path), "bytes": os.path.getsize(path),
                                              "added": len(changed), "removed": len(removed)})
    json.dump(manifest, open(mpath, "w"), indent=1)
    print(f"{len(changed)} new/changed chunks, {len(removed)} removed -> {path}", file=sys.stderr)

if __name__ == "__main__":
    make(sys.argv[1], sys.argv[2], sys.argv[3:])
