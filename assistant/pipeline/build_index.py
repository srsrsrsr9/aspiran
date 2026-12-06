"""Build the full notes index shipped with the assistant.

Usage: python -I pipeline/build_index.py OUT_DIR VERSION NOTES_JSON...
Writes OUT_DIR/index-VERSION.db and OUT_DIR/manifest.json.
"""
import sys, os, sqlite3, json, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import *

def build(out_dir, version, files):
    os.makedirs(out_dir, exist_ok=True)
    db_path = os.path.join(out_dir, f"index-{version}.db")
    if os.path.exists(db_path):
        os.remove(db_path)
    db = sqlite3.connect(db_path)
    db.executescript(SCHEMA_SQL)
    n = 0; t0 = time.time()
    for f in files:
        for c in chunks_from_notes_file(f):
            v = embed(DOC_PROMPT.format(title=c["title"], text=f"{c['head']}. {c['text']}"))
            cur = db.execute("INSERT INTO chunks(key,note,lang,title,head,text,source,url,date,hash,vec) VALUES(?,?,?,?,?,?,?,?,?,?,?)",
                             (c["key"], c["note"], c["lang"], c["title"], c["head"], c["text"], c["source"], c["url"], c["date"], content_hash(c), v.astype("<f4").tobytes()))
            db.execute("INSERT INTO fts(rowid,title,head,text) VALUES(?,?,?,?)", (cur.lastrowid, c["title"], c["head"], c["text"]))
            n += 1
    meta = {"schema": SCHEMA_VERSION, "version": version, "dim": DIM, "embed_model": os.path.basename(EMBED_MODEL),
            "doc_prompt": DOC_PROMPT, "query_prompt": QUERY_PROMPT, "chunks": n, "built": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())}
    db.executemany("INSERT OR REPLACE INTO meta VALUES(?,?)", [(k, str(v)) for k, v in meta.items()])
    db.commit(); db.execute("VACUUM"); db.close()
    mpath = os.path.join(out_dir, "manifest.json")
    # A full rebuild starts a new delta list. Phones see the newer index version and download it whole
    # (NotesSyncPlan on the phone), then any packs made after it.
    manifest = {"index": {"version": version, "file": os.path.basename(db_path), "sha256": sha256(db_path), "bytes": os.path.getsize(db_path)},
                "deltas": [], "meta": meta}
    json.dump(manifest, open(mpath, "w"), indent=1)
    print(f"{n} chunks in {time.time()-t0:.0f}s -> {db_path}", file=sys.stderr)

if __name__ == "__main__":
    build(sys.argv[1], sys.argv[2], sys.argv[3:])
