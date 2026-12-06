"""Scores eval results against the questions' `must` (English/Hindi) or `gold` (other languages).

Usage: python -I eval/score.py QUESTIONS.json RESULTS.json
English/Hindi: every `must` group needs one of its words in the answer, and the answer is in the asked language;
out-of-scope questions must get the not-found reply. Other languages: the numbers and English names in `gold`
must appear (any script's digits count); NOT IN NOTES must get a not-found reply. Misses are listed for a human
to read: a right answer worded differently (for example "six to fourteen") is a scorer miss, not a model miss."""
import json, re, sys, unicodedata

NF = ["not in your aspiran notes", "नोट्स में नहीं", "source: not-found", "source: not found"]
NF_RE = re.compile(r"notes (do not|don't|does not) (contain|mention|cover|have)")


def not_found(a):
    al = a.lower()
    if any(x in al for x in NF) or (len(a) < 200 and NF_RE.search(al)): return True
    no = ["नहीं", "இல்லை", "లేదు", "নেই", "ಇಲ್ಲ", "નથી", "ലഭ്യമല്ല", "ਨਹੀਂ", "नाही"]
    notes = ["notes", "नोट्स", "टिप्पण", "ಟಿಪ್ಪಣಿ", "குறிப்பு", "నోట్స్", "নোট", "નોંધ", "ನೋಟ್ಸ್"]
    if len(a) < 160 and any(w in a for w in no) and any(w in al for w in notes): return True
    return "aspiran" in al and len(a) < 120 and any(w in a for w in no)


def ascii_digits(s):
    return "".join(str(unicodedata.digit(c)) if c.isdigit() and not c.isascii() else c for c in s)


def dev_ratio(s):
    s = re.sub(r"Source:.*", "", s, flags=re.S)
    letters = [c for c in s if c.isalpha()]
    return sum("ऀ" <= c <= "ॿ" for c in letters) / max(1, len(letters))


def score(qfile, rfile):
    qs = {q["id"]: q for q in json.load(open(qfile, encoding="utf-8"))}
    rows = json.load(open(rfile, encoding="utf-8"))
    ok, misses = 0, []
    for r in rows:
        q = qs[r["id"]]; a = r["answer"]; al = ascii_digits(a).lower()
        if "must" in q:
            if q.get("oos"): good = not_found(a)
            else: good = all(any(m in al for m in g) for g in q["must"])
            if q["lang"] == "hi": good = good and dev_ratio(a) > 0.5
            elif q["lang"] == "en": good = good and dev_ratio(a) < 0.05
        else:
            if q["gold"].startswith("NOT IN NOTES"): good = not_found(a)
            else:
                keys = [k for k in re.findall(r"[A-Z][a-z]+|\d+", q["gold"])]
                good = all(k.lower() in al for k in keys)
        ok += good
        if not good: misses.append((r["id"], q["q"], a[:200].replace("\n", " ")))
    over = [r["id"] for r in rows if r.get("prompt_tokens", 0) + 256 > 2048 or r["answer"].startswith("ERROR")]
    print(f"{rfile}: {ok}/{len(rows)}; prompt over the 2048-token engine: {over or 'none'}; "
          f"largest prompt {max(r.get('prompt_tokens', 0) for r in rows)} tokens; avg {sum(r['secs'] for r in rows) / len(rows):.1f} s")
    for m in misses: print("  MISS", *m, sep=" | ")


if __name__ == "__main__":
    score(sys.argv[1], sys.argv[2])
