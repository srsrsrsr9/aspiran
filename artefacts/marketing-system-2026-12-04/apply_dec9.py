"""Pooja's 9 Dec 2026 notes, applied to the plan (run after gen_plan.py; safe to run twice).

  python3 -I apply_dec9.py <server/src/campaign-plan.ts> <record_scripts.json> <explainers.json> <out migration.sql>

1. Day numbers count from Mon 7 Dec (posting day 1); 5-6 Dec are "Prep". Dates never move.
2. Explainer Tuesday uses only explainers that are online (checked 10 Dec), each post carrying its video link.
3. YouTube gets videos only: Chai Shorts, PYQ Shorts, community polls and Hindi Thursday long videos have no video, so they
   go; the day's free pick becomes the daily YouTube Short instead (from 10 Dec).
4. LinkedIn every day: an English "3 stories for UPSC" post (filled from the day's Chai) on days without another one.
5. Twelve Hindi videos for Pooja to record (record_scripts.json), as posts for YouTube, Instagram, Facebook and X.
The migration does the same to the posts already loaded, touching only drafts that were never posted.
"""
import json, re, sys

PLAN, SCRIPTS, EXPL, SQL = sys.argv[1:5]
SITE = "https://aspiran.in"
src = open(PLAN, encoding="utf-8").read()
m = re.search(r"const POSTS: PlanPost\[\] = (\[.*?\]);\n", src, re.S)
posts = json.loads(m.group(1))
before = {p["id"]: dict(p) for p in posts}
expl = json.load(open(EXPL, encoding="utf-8"))  # {"203": {"week": "2001-20", "slug": "203-basic-structure", "title": ..., "titleHi": ...}}
scripts = json.load(open(SCRIPTS, encoding="utf-8"))

from datetime import date
def posting_day(due):
  return (date.fromisoformat(due) - date(2026, 12, 7)).days + 1
def day_title(t, due):
  rest = re.sub(r"^(Day -?\d+|Prep) · ", "", t)
  n = posting_day(due)
  return (f"Day {n} · " if n >= 1 else "Prep · ") + rest
TODAY_DAY = 6  # plan day of Thu 10 Dec 2026: new daily posts start here

# --- 2. Explainers: only ones that are online ------------------------------------------------------------------------
SWAP = {"238": "203", "228": "229", "233": "209", "214": "202", "248": "219", "289": "230", "236": "231", "245": "251", "222": "267", "272": "204"}
def video_url(n):
  e = expl[n]
  return f"https://app.aspiran.in/media/ca/{e['week']}/{e['slug']}.mp4"
for p in posts:
  if p["campaign"] != "explainer-tuesday":
    continue
  mm = re.search(r"Explainer (\d+): (.+?) · ", p["title"])
  if not mm:
    continue
  old_n, old_name = mm.group(1), mm.group(2)
  n = SWAP.get(old_n, old_n)
  if n not in expl:
    raise SystemExit(f"explainer {n} is not online")
  name = expl[n]["title"]
  p["title"] = p["title"].replace(f"Explainer {old_n}: {old_name}", f"Explainer {n}: {name}")
  p["body"] = p["body"].replace(old_name, name).replace(" [वीडियो]", "")
  p["notes"] = f"Video (English, about a minute): {video_url(n)} . Open the link, then save or download the video. No Hindi cut of this one yet."

# --- 3. YouTube: videos only -------------------------------------------------------------------------------------------
NO_VIDEO = {("aaj-ki-chai", "short"), ("pyq-monday", "short"), ("yaad-hai", "community"), ("hindi-thursday", "video"),
            ("launch-1-jan", "short"), ("republic-day", "short"), ("budget-2027", "short")}  # add them back once their videos exist
for p in posts:
  if p["campaign"] == "dispatch" and p["channel"] == "youtube":
    p["notes"] = "Video for YouTube (a Short, 24 s): https://aspiran.in/dispatch/video/trailer-vertical.mp4 . Open the link, then save or download the video."
dropped = [p["id"] for p in posts if p["channel"] == "youtube" and (p["campaign"], p["format"]) in NO_VIDEO]
posts = [p for p in posts if p["id"] not in set(dropped)]

added = []
def add(p):
  if not any(q["id"] == p["id"] for q in posts):
    posts.append(p); added.append(p)

for p in [q for q in posts if q["campaign"] == "free-picks" and q["channel"] == "instagram"]:
  # Full addresses, so Admin shows them as links you can open and download.
  p["notes"] = re.sub(r"(?<![/\w])aspiran\.in/media/not-alone/(\S+?)\.hi\.mp4 and \.en\.mp4",
                      lambda k: f"https://aspiran.in/media/not-alone/{k.group(1)}.hi.mp4 (English: https://aspiran.in/media/not-alone/{k.group(1)}.en.mp4)", p["notes"] or "")
  if p["day"] < TODAY_DAY:
    continue
  name = re.sub(r"^.*?Free pick: |^.*?Not alone: ", "", p["title"])
  first = p["body"].split("\n")[0].replace("🎬", "").strip()
  hi_url = re.search(r"https://\S+?\.hi\.mp4|https://app\.aspiran\.in/media/ca/2002-\S+?\.mp4|https://\S+?\.mp4", p["notes"])
  add(dict(id=p["id"].replace("-instagram", "-youtube"), day=p["day"], due=p["due"], campaign="free-picks", channel="youtube", format="short", lang="hi",
           title=p["title"].replace("Free pick:", "YouTube Short:").replace("Not alone:", "YouTube Short (not alone):"),
           body=f"शीर्षक: {first} | UPSC #shorts\n\nविवरण:\n{first}। एक छोटी कहानी, UPSC के एक टॉपिक पर।\nपूरा वीडियो, नोट्स और PYQs, मुफ़्त: {{link}}\n#UPSC #UPSCHindi #IAS",
           target=p["target"],
           notes=(f"Video for YouTube: {hi_url.group(0)} . Open the link, then save or download the video. Upload it as a Short (it's vertical and under 3 minutes)." if hi_url else p["notes"])))

# --- 4. LinkedIn every day ---------------------------------------------------------------------------------------------
li_days = {p["day"] for p in posts if p["channel"] == "linkedin"}
dues = {}
for p in posts:
  dues.setdefault(p["day"], p["due"])
for d in range(TODAY_DAY, 101):
  if d in li_days or d not in dues:
    continue
  due = dues[d]
  label = date.fromisoformat(due).strftime("%a %-d %b")
  add(dict(id=f"d{d:03d}-chai-linkedin", day=d, due=due, campaign="aaj-ki-chai", channel="linkedin", format="post", lang="en",
           title=f"3 stories for UPSC, {label} · LinkedIn",
           body=f"Three stories from today's news that matter for UPSC ({label}):\n\n1. [story 1]\n2. [story 2]\n3. [story 3]\n\nWhy each one matters for Prelims and Mains, with a question to test yourself, in today's free Chai cards: {{link}}\n\n#UPSC #CurrentAffairs #CivilServices",
           target=SITE + "/current-affairs/",
           notes="The three stories fill in from the day's published Chai (6 am). Add the Image button's picture if you like."))

# --- 5. Videos to record -----------------------------------------------------------------------------------------------
CAMPAIGN = dict(id="on-camera", name="Aspiran on camera (recorded by the team)",
                aim="Short Hindi videos recorded on a phone: what Aspiran is, how to study, how to use the app. A real face builds trust; posted on YouTube, Instagram, Facebook and X.",
                target=SITE + "/hi/", starts="2026-12-11", ends="2027-01-08")
by_due = {}
for p in posts:
  by_due.setdefault(p["due"], p["day"])
for s in scripts:
  d = by_due[s["date"]]
  how = f"Record first (phone upright, 9:16, 45-60 s).\n\nShots: {s['shots']}\n\nScript:\n{s['script']}\n\nOn screen: {s['onscreen']}"
  common = dict(day=d, due=s["date"], campaign="on-camera", lang="hi", target=SITE + "/hi/")
  add(dict(id=f"d{d:03d}-rec-{s['slug']}-youtube", channel="youtube", format="short", title=f"Record: {s['title']} · YouTube Short",
           body=f"शीर्षक: {s['title']} | UPSC हिंदी #shorts\n\nविवरण:\n{s['onscreen']}\nमुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {{link}}\n#UPSC #UPSCHindi #IAS", notes=how, **common))
  same = f"The same video you record for today's YouTube Short ({s['en']}). Script and shots: in that post's notes."
  add(dict(id=f"d{d:03d}-rec-{s['slug']}-instagram", channel="instagram", format="reel", title=f"Record: {s['title']} · Reel",
           body=f"{s['title']} 🎥\n{s['onscreen']}\n\nलिंक बायो में।\n#UPSC #UPSCHindi #IAS", notes=same, **common))
  add(dict(id=f"d{d:03d}-rec-{s['slug']}-facebook", channel="facebook", format="reel", title=f"Record: {s['title']} · Facebook Reel",
           body=f"{s['title']}\n{s['onscreen']}\n\nमुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {{link}}", notes=same, **common))
  add(dict(id=f"d{d:03d}-rec-{s['slug']}-x", channel="x", format="video", title=f"Record: {s['title']} · X video",
           body=f"{s['title']} 🎥\n{s['onscreen']}\n\nमुफ़्त: {{link}}", notes=same, **common))

# --- 1. Day numbers ----------------------------------------------------------------------------------------------------
for p in posts:
  p["title"] = day_title(p["title"], p["due"])

posts.sort(key=lambda p: (p["day"], p["due"]))
camps_src = src
if '"id": "on-camera"' not in camps_src:
  camps_src = camps_src.replace("\n];\n\nconst POSTS", ",\n " + json.dumps(CAMPAIGN, ensure_ascii=False, indent=1).replace("\n", "\n ") + "\n];\n\nconst POSTS", 1)
out = camps_src[:camps_src.index("const POSTS: PlanPost[] = ")] + "const POSTS: PlanPost[] = " + json.dumps(posts, ensure_ascii=False) + ";\n" + camps_src[camps_src.index("\n", camps_src.index("const POSTS: PlanPost[] = ")) + 1:]
open(PLAN, "w", encoding="utf-8").write(out)

# --- The migration -----------------------------------------------------------------------------------------------------
q = lambda v: "NULL" if v is None else "'" + str(v).replace("'", "''") + "'"
now = "2026-12-10T00:00:00Z"
untouched = "status IN ('draft', 'ready') AND posted_at IS NULL"
L = ["-- Pooja's 9 Dec 2026 notes (artefacts/marketing-system-2026-12-04/apply_dec9.py). Safe to run twice.",
     "--   npx wrangler d1 execute upsc-pods --env production --remote --file=migrations/0027_pooja_dec9.sql",
     "-- Touches only posts that were never posted.",
     f"INSERT INTO mkt_campaigns (id, name, aim, magnet, target, status, starts, ends, notes, plan, created_by, created_at, updated_at) VALUES ({q(CAMPAIGN['id'])}, {q(CAMPAIGN['name'])}, {q(CAMPAIGN['aim'])}, NULL, {q(CAMPAIGN['target'])}, 'on', {q(CAMPAIGN['starts'])}, {q(CAMPAIGN['ends'])}, NULL, 1, 'plan', '{now}', '{now}') ON CONFLICT(id) DO NOTHING;",
     "-- YouTube: videos only (these had no video to post).",
     (f"DELETE FROM mkt_posts WHERE created_by = 'plan' AND {untouched} AND id NOT IN (SELECT content FROM mkt_touch) AND id IN ({', '.join(q(i) for i in dropped)});" if dropped else "-- (none)"),
     "-- Explainers that are online, with their video links; free-pick links in full; day numbers from 7 Dec."]
for p in posts:
  b = before.get(p["id"])
  if not b:
    continue
  if (b["title"], b["body"], b.get("notes")) != (p["title"], p["body"], p.get("notes")):
    L.append(f"UPDATE mkt_posts SET title = {q(p['title'])}, body = {q(p['body'])}, notes = {q(p.get('notes'))} WHERE id = {q(p['id'])} AND {untouched};")
L.append("-- New posts: daily LinkedIn, free pick as the daily YouTube Short, videos to record.")
for p in added:
  L.append("INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ("
           + ", ".join([q(p["id"]), q(p["campaign"]), str(p["day"]), q(p["title"]), q(p["channel"]), q(p["format"]), q(p["lang"]), q(p["body"]), q(p["target"]), q(p["due"]), "'draft'", q(p.get("notes")), "'plan'", f"'{now}'", f"'{now}'"])
           + ") ON CONFLICT(id) DO NOTHING;")
open(SQL, "w", encoding="utf-8").write("\n".join(L) + "\n")
print(f"posts {len(before)} -> {len(posts)}; dropped {len(dropped)}; added {len(added)}; sql lines {len(L)}")
