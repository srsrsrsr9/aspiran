"""Pooja's 10 and 11 Dec 2026 notes, applied to the plan (run after apply_dec9.py; safe to run twice).

  python3 -I apply_dec11.py <server/src/campaign-plan.ts> <out migration.sql>

1. ShareChat, Moj and Josh are dropped (10 Dec: "we are not going ahead with them"). Their campaign keeps its Facebook posts.
2. Every post must teach something (11 Dec): the daily Chai posts were captions for a 90-second video that doesn't exist
   ("3 stories in 90 seconds, question at the end"). From 11 Dec they carry the stories themselves: each headline with
   its one-line fact, and the day's quiz question with its answer, filled in from the published Chai at 6 am
   (campaigns.ts fillChai). Reels and video posts become picture posts (the Image button draws the stories).
   The weekly "Hafte ki chai" posts list the week's lead stories; "Yaad hai?" asks a real question from a week before.
3. 8 and 9 Dec posts were not posted (the start date wasn't fixed): the migration marks them skipped, with that note.
The migration does the same to the posts already loaded, touching only posts that were never posted.
"""
import json, re, sys
from datetime import date

PLAN, SQL = sys.argv[1:3]
src = open(PLAN, encoding="utf-8").read()
m = re.search(r"const POSTS: PlanPost\[\] = (\[.*?\]);\n", src, re.S)
posts = json.loads(m.group(1))
before = {p["id"]: dict(p) for p in posts}
FROM = "2026-12-11"
HI_MONTH = ["जनवरी", "फ़रवरी", "मार्च", "अप्रैल", "मई", "जून", "जुलाई", "अगस्त", "सितंबर", "अक्टूबर", "नवंबर", "दिसंबर"]
hi_date = lambda d: f"{date.fromisoformat(d).day} {HI_MONTH[date.fromisoformat(d).month - 1]}"
en_date = lambda d: date.fromisoformat(d).strftime("%a %-d %b")

# --- 1. ShareChat, Moj, Josh -------------------------------------------------------------------------------------------
DROP_CH = {"sharechat", "moj", "josh"}
dropped = [p["id"] for p in posts if p["channel"] in DROP_CH]
posts = [p for p in posts if p["channel"] not in DROP_CH]
CAMP_NAME = "आज की चाय on Facebook (Hindi)"
CAMP_AIM = "The day's Chai stories, with their facts and a quiz question, on the Aspiran Facebook page and in Hindi groups. (ShareChat, Moj and Josh dropped 10 Dec 2026.)"
src = re.sub(r'("id": "hindi-belt-video",\n  "name": )"[^"]*"(,\n  "aim": )"[^"]*"', lambda k: k.group(1) + json.dumps(CAMP_NAME, ensure_ascii=False) + k.group(2) + json.dumps(CAMP_AIM, ensure_ascii=False), src)

# --- 2. Posts that teach something -------------------------------------------------------------------------------------
STORIES_HI = "1. [ख़बर 1]\n→ [सार 1]\n\n2. [ख़बर 2]\n→ [सार 2]\n\n3. [ख़बर 3]\n→ [सार 3]"
QUIZ_HI = "❓ आज का सवाल: [सवाल]\n[विकल्प]\n✅ जवाब (पहले ख़ुद सोचिए): [जवाब]"
FILL_NOTE = "Fills in from the day's published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture."

def chai(p):
  d, hd = p["due"], hi_date(p["due"])
  ch = p["channel"]
  if ch == "telegram":
    return dict(format="channel", body=f"☕ आज की चाय, {hd}\nUPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:\n\n{STORIES_HI}\n\n{QUIZ_HI}\n\nहर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {{link}}")
  if ch == "whatsapp":
    return dict(format="channel", body=f"☕ आज की चाय, {hd}\n\n{STORIES_HI}\n\n{QUIZ_HI}\n\nकिसी पढ़ने वाले दोस्त को भेजिए 🙏\nरोज़ के कार्ड, मुफ़्त: {{link}}")
  if ch == "instagram":
    return dict(format="post", body=f"☕ आज की चाय, {hd}: UPSC के लिए आज की 3 ख़बरें\n\n{STORIES_HI}\n\n{QUIZ_HI}\n\nसेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक\n#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स",
                notes="Post the Image button's picture (Post 4:5) with this text. Instagram captions don't make links clickable: the bio link counts these. " + FILL_NOTE)
  if ch == "facebook":
    return dict(format="post", body=f"☕ आज की चाय, {hd}\nUPSC के लिए आज की 3 ख़बरें:\n\n{STORIES_HI}\n\n{QUIZ_HI}\n\nरोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {{link}}",
                notes="Post the Image button's picture (Square) with this text. " + FILL_NOTE)
  if ch == "x":
    return dict(format="thread", body=f"3 stories for UPSC today ({en_date(d)}) 🧵\n\n1/ [story 1]\n[gist 1]\n\n2/ [story 2]\n[gist 2]\n\n3/ [story 3]\n[gist 3]\n\n4/ Quiz: [question]\n[options]\n\n5/ Answer: [answer]\nDaily current-affairs cards for UPSC, free: {{link}}",
                notes="A thread: each numbered part is one post. " + FILL_NOTE)
  if ch == "linkedin":
    return dict(format="post", body=f"Three stories from today's news that matter for UPSC ({en_date(d)}):\n\n1. [story 1]\n→ [gist 1]\n\n2. [story 2]\n→ [gist 2]\n\n3. [story 3]\n→ [gist 3]\n\nQuiz: [question]\n[options]\nAnswer: [answer]\n\nWhy each one matters for Prelims and Mains, in today's free Chai cards: {{link}}\n\n#UPSC #CurrentAffairs #CivilServices",
                notes=FILL_NOTE)
  return None

def week(p):
  ch, f = p["channel"], p["format"]
  lst = "[हफ़्ते की ख़बरें]"
  if ch == "pinterest":
    return None  # one pin per card: no change
  if ch == "x":
    return dict(body=f"हफ़्ते की चाय ☕ इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए:\n{lst}\n\nहर ख़बर का कार्ड, मुफ़्त: {{link}}")
  intro = "☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।"
  tail = {"whatsapp": "किसी पढ़ने वाले दोस्त को भेजिए।\nहर ख़बर का कार्ड, मुफ़्त: {link}",
          "facebook": "रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।\nहर ख़बर का कार्ड, मुफ़्त: {link}"}.get(ch, "सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।\nहर ख़बर का कार्ड, मुफ़्त: {link}")
  return dict(body=f"{intro}\n\n{lst}\n\n{tail}")

def yaad(p):
  ch = p["channel"]
  if ch == "telegram":
    return dict(body="🤔 याद है? पिछले हफ़्ते की एक ख़बर से (बिना देखे जवाब दीजिए):\n\n[सवाल]\n[विकल्प]\n\nपोल में जवाब दीजिए। सही उत्तर रात 9 बजे: [जवाब]\n\nऐसे और सवाल, मुफ़्त: {link}",
                notes="Make a Telegram quiz poll with the question and the four options; post the answer line at 9 pm. Fills in from the Chai of a week before.")
  if ch == "x":
    return dict(body="याद है? 🤔 पिछले हफ़्ते की ख़बर से (बिना गूगल किए)\n[सवाल]\n[विकल्प]\n\nउत्तर रात 9 बजे, इसी थ्रेड में: [जवाब]\nऐसे और सवाल, मुफ़्त: {link}",
                notes="Poll with A/B/C/D; reply with the answer line at 9 pm. Fills in from the Chai of a week before.")
  return dict(body="याद है? 🤔 पिछले हफ़्ते की ख़बर से:\n[सवाल]\n[विकल्प]\n\nजवाब शाम को: [जवाब]\nरोज़ के सवाल, मुफ़्त: {link}",
              notes="Fills in from the Chai of a week before.")

changed = 0
for p in posts:
  if p["due"] < FROM:
    continue
  new = None
  if p["campaign"] in ("aaj-ki-chai", "hindi-belt-video") and "-chai-" in p["id"]:
    new = chai(p)
  elif p["campaign"] == "hafte-ki-chai":
    new = week(p)
  elif p["campaign"] == "yaad-hai":
    new = yaad(p)
  if new:
    p.update(new); changed += 1
    p["title"] = re.sub(r" · (Reel|X video|Video|Facebook Reel)$", lambda k: {"Reel": " · Post", "X video": " · X thread", "Video": " · Post", "Facebook Reel": " · Facebook post"}[k.group(1)], p["title"])

out = src[:src.index("const POSTS: PlanPost[] = ")] + "const POSTS: PlanPost[] = " + json.dumps(posts, ensure_ascii=False) + ";\n" + src[src.index("\n", src.index("const POSTS: PlanPost[] = ")) + 1:]
open(PLAN, "w", encoding="utf-8").write(out)

# --- The migration -----------------------------------------------------------------------------------------------------
q = lambda v: "NULL" if v is None else "'" + str(v).replace("'", "''") + "'"
untouched = "status IN ('draft', 'ready') AND posted_at IS NULL"
L = ["-- Pooja's 10 and 11 Dec 2026 notes (artefacts/marketing-system-2026-12-04/apply_dec11.py). Safe to run twice.",
     "--   npx wrangler d1 execute upsc-pods --env production --remote --file=migrations/0028_pooja_dec11.sql",
     "-- Touches only posts that were never posted.",
     f"UPDATE mkt_campaigns SET name = {q(CAMP_NAME)}, aim = {q(CAMP_AIM)} WHERE id = 'hindi-belt-video';",
     "-- ShareChat, Moj and Josh: dropped (any day, made by the plan or by hand).",
     f"DELETE FROM mkt_posts WHERE channel IN ('sharechat', 'moj', 'josh') AND {untouched} AND id NOT IN (SELECT content FROM mkt_touch);",
     "-- 8 and 9 Dec were not posted: the start date wasn't fixed then (Pooja, 11 Dec).",
     f"UPDATE mkt_posts SET status = 'skipped', notes = trim(coalesce(notes, '') || char(10) || 'Not posted: the posting start date was not fixed yet (Pooja, 11 Dec 2026).'), updated_at = '2026-12-11T00:00:00Z' WHERE due IN ('2026-12-08', '2026-12-09') AND {untouched};",
     "-- Chai, Hafte ki chai and Yaad hai posts carry the stories, facts and a question (filled from the published Chai)."]
for p in posts:
  b = before.get(p["id"])
  if not b or p["due"] < FROM:
    continue
  if (b["title"], b["body"], b.get("notes"), b["format"]) != (p["title"], p["body"], p.get("notes"), p["format"]):
    L.append(f"UPDATE mkt_posts SET title = {q(p['title'])}, format = {q(p['format'])}, body = {q(p['body'])}, notes = {q(p.get('notes'))} WHERE id = {q(p['id'])} AND {untouched};")
open(SQL, "w", encoding="utf-8").write("\n".join(L) + "\n")
print(f"posts {len(before)} -> {len(posts)}; dropped {len(dropped)}; rewritten {changed}; sql lines {len(L)}")
