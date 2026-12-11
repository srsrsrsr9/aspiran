"""Everyday Hindi in the plan's posts (P, 11 Dec 2026: "go with your choice"; Pooja: the Hindi read like the Samvidhan).
Run after apply_dec11.py; safe to run twice.

  python3 -I apply_dec12_hindi.py <server/src/campaign-plan.ts> <out migration.sql>

Style A (आप, relaxed) everywhere; style B (closer to street: तुम imperatives where a sentence has no आप) on Instagram,
Reels and Shorts. Polite -इए imperatives become -ें / -ो, formal words become everyday ones, and English words spelled
in Devanagari go back to English. Spoken scripts ([हुक] ...) keep Devanagari so they read aloud right.
Only posts due from 12 Dec, and in the migration only posts never posted. Rules: content/style/hindi-everyday.md.
"""
import json, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import hindi_style as hs

PLAN, SQL = sys.argv[1:3]
FROM = "2026-12-12"
src = open(PLAN, encoding="utf-8").read()
m = re.search(r"const POSTS: PlanPost\[\] = (\[.*?\]);\n", src, re.S)
posts = json.loads(m.group(1))

def style(p):
  return "B" if p["channel"] == "instagram" or p["format"] in ("reel", "short") else "A"

changed = []
for p in posts:
  if p["due"] < FROM:
    continue
  spoken = "[हुक]" in (p["body"] or "")
  body = hs.rewrite(p["body"], style(p), roman=not spoken)
  title = hs.rewrite(p["title"], "A", roman=False)
  if body != p["body"] or title != p["title"]:
    p["body"], p["title"] = body, title
    changed.append(p)

out = src[:m.start(1)] + json.dumps(posts, ensure_ascii=False, indent=1) + src[m.end(1):]
open(PLAN, "w", encoding="utf-8").write(out)

q = lambda v: "NULL" if v is None else "'" + str(v).replace("'", "''") + "'"
untouched = "status IN ('draft', 'ready') AND posted_at IS NULL"
L = ["-- Everyday Hindi in the plan's posts (artefacts/marketing-system-2026-12-04/apply_dec12_hindi.py). Safe to run twice.",
     "--   npx wrangler d1 execute upsc-pods --env production --remote --file=migrations/0029_everyday_hindi.sql",
     "-- Touches only posts that were never posted."]
for p in changed:
  L.append(f"UPDATE mkt_posts SET title = {q(p['title'])}, body = {q(p['body'])} WHERE id = {q(p['id'])} AND {untouched};")
open(SQL, "w", encoding="utf-8").write("\n".join(L) + "\n")
left = sum(1 for p in posts if p["due"] >= FROM and hs.formal_words(p["body"]))
print(f"{len(changed)} posts rewritten; {left} still have a word to look at")
