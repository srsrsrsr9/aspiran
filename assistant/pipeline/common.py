"""Shared settings for the Aspiran assistant content pipeline.

The phone and this pipeline MUST use the same embedding model, prompt format and
vector size, or search on the phone will silently get worse.
"""
import json, glob, os, re, hashlib
import numpy as np

EMBED_MODEL = os.environ.get("ASPIRAN_EMBED_MODEL", os.path.expanduser("~/models/embeddinggemma-2-text-270m.litertlm"))
DIM = 512                      # Matryoshka cut of EmbeddingGemma 2 (768 -> 512)
SCHEMA_VERSION = 1
DOC_PROMPT = "title: {title} | text: {text}"
QUERY_PROMPT = "task: question answering | query: {q}"

_engine = None
def embedder():
    global _engine
    if _engine is None:
        import litert_lm
        _engine = litert_lm.EmbeddingEngine(EMBED_MODEL, max_input_length=2048)
    return _engine

def embed(text):
    import litert_lm
    r = embedder().compute_embedding(text, litert_lm.EmbeddingOptions(normalize=True, output_size=DIM))
    v = np.asarray(r.embedding if hasattr(r, "embedding") else r, dtype=np.float32)
    n = np.linalg.norm(v)
    return v / n if n else v

def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""):
            h.update(b)
    return h.hexdigest()

def chunks_from_notes_file(path):
    """Yield chunks from one syllabus-notes JSON file (schema upsc-pods/syllabus-notes@1).
    One chunk per section and one per key-facts list, in English and in Hindi where present."""
    d = json.load(open(path, encoding="utf-8"))
    review_date = ""
    for n in d.get("notes", []):
        review_date = (n.get("review") or {}).get("asOf", "")
        for lang, src in (("en", n), ("hi", n.get("hi"))):
            if not src:
                continue
            title = src.get("title", n["title"])
            for i, s in enumerate(src.get("sections", [])):
                yield dict(key=f"{n['id']}:{lang}:s{i}", note=n["id"], lang=lang, title=title,
                           head=s.get("head", ""), text=s["body"], source="aspiran-notes",
                           url="", date=review_date)
            if src.get("keyFacts"):
                yield dict(key=f"{n['id']}:{lang}:kf", note=n["id"], lang=lang, title=title,
                           head="Key facts" if lang == "en" else "मुख्य तथ्य",
                           text="\n".join("- " + k for k in src["keyFacts"]), source="aspiran-notes",
                           url="", date=review_date)

def content_hash(c):
    return hashlib.sha1((c["title"] + "\x1f" + c["head"] + "\x1f" + c["text"]).encode("utf-8")).hexdigest()

SCHEMA_SQL = """
CREATE TABLE IF NOT EXISTS meta(k TEXT PRIMARY KEY, v TEXT);
CREATE TABLE IF NOT EXISTS chunks(
  id INTEGER PRIMARY KEY, key TEXT UNIQUE, note TEXT, lang TEXT, title TEXT, head TEXT, text TEXT,
  source TEXT, url TEXT, date TEXT, hash TEXT, vec BLOB);
CREATE VIRTUAL TABLE IF NOT EXISTS fts USING fts5(title, head, text, content='chunks', content_rowid='id', tokenize='unicode61');
"""
