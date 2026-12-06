"""Reference implementation of the phone's search, used to test an index before shipping.
Mirrors android/app/src/main/java/com/upscpods/app/data/notes/NotesIndex.kt:
brute-force cosine over the stored vectors + FTS5 BM25, merged by reciprocal rank fusion (k=60),
then a language filter."""
import sqlite3, re, sys, os
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import embed, QUERY_PROMPT, DIM

SCRIPTS = [("Tamil", 0x0B80, 0x0BFF), ("Telugu", 0x0C00, 0x0C7F), ("Bengali", 0x0980, 0x09FF), ("Gujarati", 0x0A80, 0x0AFF),
           ("Kannada", 0x0C80, 0x0CFF), ("Malayalam", 0x0D00, 0x0D7F), ("Punjabi", 0x0A00, 0x0A7F), ("Odia", 0x0B00, 0x0B7F),
           ("Devanagari", 0x0900, 0x097F)]
def detect_script(q):
    best, cnt = "Latin", 0
    for name, a, b in SCRIPTS:
        c = sum(a <= ord(ch) <= b for ch in q)
        if c > cnt: best, cnt = name, c
    return "Marathi" if best == "Devanagari" and looks_marathi(q) else best

MARATHI_WORDS = {"आणि", "आहे", "आहेत", "कोणत्या", "कोणता", "कोणती", "कोणते", "कुठे", "केव्हा", "झाले", "झाली", "झाला",
                 "मध्ये", "काय", "कसे", "किती", "त्यांचे", "त्याचे", "आपल्या", "नाही", "म्हणजे", "साठी"}
def looks_marathi(q):
    """Same rule as ScriptDetector.looksMarathi on the phone."""
    if "ळ" in q: return True
    return any(w in MARATHI_WORDS or w.endswith("च्या") or w.endswith("ांनी") for w in re.split(r"[\s?।,.!]+", q) if w)

HINGLISH_WORDS = {"kya", "kab", "kahan", "kaun", "kitne", "kitna", "hai", "hain", "tha", "thi", "ki", "ka", "ke", "mein", "ne", "aur", "hui", "hota", "jata", "kis", "kyun", "kaise"}
def looks_hinglish(q):
    """Same rule as ScriptDetector.looksHinglish on the phone."""
    words = [w for w in re.split(r"[^a-z]+", q.lower()) if w]
    return bool(words) and sum(w in HINGLISH_WORDS for w in words) >= max(2, len(words) // 5)

class Index:
    def __init__(self, path):
        self.db = sqlite3.connect(path)
        rows = self.db.execute("SELECT id, vec FROM chunks ORDER BY id").fetchall()
        self.ids = np.array([r[0] for r in rows])
        self.mat = np.stack([np.frombuffer(r[1], dtype="<f4") for r in rows])
    def vec_top(self, q, k=12):
        v = embed(QUERY_PROMPT.format(q=q))
        s = self.mat @ v
        return [int(self.ids[i]) for i in np.argsort(-s)[:k]]
    def fts_top(self, q, k=12):
        toks = [t for t in re.findall(r"[\wऀ-ॿ]+", q.lower()) if len(t) > 2]
        if not toks: return []
        expr = " OR ".join('"%s"' % t.replace('"', '') for t in toks)
        try: return [r[0] for r in self.db.execute("SELECT rowid FROM fts WHERE fts MATCH ? ORDER BY bm25(fts) LIMIT ?", (expr, k))]
        except sqlite3.OperationalError: return []
    def row(self, i):
        r = self.db.execute("SELECT id,note,lang,title,head,text,source,url,date FROM chunks WHERE id=?", (i,)).fetchone()
        return dict(zip(["id","note","lang","title","head","text","source","url","date"], r))
    def search(self, q, k=4, want_lang=None, asked=None):
        """asked: the question in the student's own language when q is its translation (a third, vector-only list)."""
        score = {}
        lists = [self.vec_top(q), self.fts_top(q)] + ([self.vec_top(asked)] if asked and asked != q else [])
        for lst in lists:
            for r, i in enumerate(lst): score[i] = score.get(i, 0) + 1 / (60 + r)
        cands = [self.row(i) for i in sorted(score, key=lambda i: -score[i])]
        if want_lang:
            have = {c["note"] for c in cands if c["lang"] == want_lang}
            cands = [c for c in cands if c["lang"] == want_lang or c["source"] != "aspiran-notes" or c["note"] not in have]
        return cands[:k]
