"""Builds server/src/campaign-plan.ts from the 100-day plan (days.json) and the free picks list.

Every post's words are ready to paste. {link} is swapped for the post's own short link when it is copied in the admin.
Square brackets [like this] mark what can only be filled on the day (today's three stories, the video's address).
Run: python3 -I gen_plan.py <days.json> <free-shorts.csv> <out.ts>
Then run apply_dec9.py (Pooja's 9 Dec changes) on the result.
"""
import csv, json, re, sys

days = json.load(open(sys.argv[1]))
shorts = list(csv.DictReader(open(sys.argv[2], encoding="utf-8")))
OUT = sys.argv[3]

SITE = "https://aspiran.in"
APP = "https://app.aspiran.in/app/?lang=hi"

NOT_ALONE = [
  ("01-five-desks", "Five desks", "पाँच मेज़ें"), ("15-lonely-room", "Alone is not lonely", "अकेले हैं, तन्हा नहीं"), ("02-one-dot", "One dot", "एक बिंदु"),
  ("08-khana-khaya", "Khana khaya?", "खाना खाया?"), ("05-forgetting-curve", "The forgetting curve", "भूलने का ग्राफ़"), ("04-four-marks", "Four marks", "चार नंबर"),
  ("03-study-for-her", "Study for her", "उसके लिए पढ़िए"), ("07-chapter-three", "Their chapter 20, your chapter 3", "उनका चैप्टर 20, आपका चैप्टर 3"),
  ("06-one-percent", "One percent", "एक प्रतिशत"), ("09-buzz", "Bzzz", "भिन्न्न"), ("10-nine-minutes", "Nine minutes", "नौ मिनट"), ("11-i-dont-know", "\"I don't know, sir\"", "\"नहीं पता, सर\""),
  ("12-sleep", "Sleep is on the syllabus", "नींद भी सिलेबस में है"), ("13-never-miss-twice", "Never miss twice", "दो बार मत छोड़िए"), ("14-attempt-two", "Attempt two", "दूसरा अटेम्प्ट"),
  ("16-newspaper", "The syllabus, happening live", "सिलेबस, लाइव"), ("17-mock-fear", "The cheapest mistakes", "सबसे सस्ती ग़लतियाँ"), ("18-one-topic-today", "One topic today", "आज बस एक टॉपिक"),
  ("19-thirty-years", "Rank is a day", "रैंक एक दिन की है"), ("20-no-one-checking", "When no one is checking", "जब कोई नहीं देख रहा"), ("21-plan-b", "Plan B is not betrayal", "प्लान B धोखा नहीं"),
  ("22-five-books", "Fifty books or five", "पचास किताबें या पाँच"), ("23-night-before", "The night before Prelims", "प्रीलिम्स से पहले की रात"), ("24-your-language", "Your language is not a weakness", "आपकी भाषा कमज़ोरी नहीं"),
]

CAMPAIGNS = [
  dict(id="setup", name="Set-up: bios and pinned posts", aim="One tagged link in every bio and pinned post, so people who find us from a profile are counted.", target=SITE + "/hi/", magnet="site", starts="2026-12-05", ends="2026-12-11"),
  dict(id="aaj-ki-chai", name="आज की चाय: daily Hindi news video", aim="The daily driver: a 75-90 second Hindi news video at 08:00, three stories from Chai, quiz at the end. English cut for X.", target=SITE + "/hi/current-affairs/", magnet="chai", starts="2026-12-10", ends="2027-03-14"),
  dict(id="pyq-monday", name="PYQ Monday", aim="What UPSC asked on one topic, year by year: Hindi cards, a Short and a free PYQ page.", target=SITE + "/hi/pyq/", magnet="pyq", starts="2026-12-07", ends="2027-03-08"),
  dict(id="explainer-tuesday", name="Explainer Tuesday", aim="One explainer a week, Hindi first: a Short, the full video and its page on aspiran.in.", target=SITE + "/hi/binge/", starts="2026-12-08", ends="2027-03-09"),
  dict(id="yaad-hai", name="याद है? (Remember Wednesday)", aim="Three questions from last week's videos and topic, as polls. The recall habit, shown in public.", target=SITE + "/hi/pyq/", magnet="pyq", starts="2026-12-09", ends="2027-03-10"),
  dict(id="hindi-thursday", name="Hindi Thursday", aim="A 5-8 minute Hindi video on the week's topic with PYQs on screen (skip in a heavy week).", target=SITE + "/hi/binge/", starts="2026-12-10", ends="2027-03-11"),
  dict(id="for-teachers", name="For teachers (English)", aim="An English thread for teachers and centres each Friday: how students forget the week's topic and how a batch can revise it. Feeds the centre pipeline.", target=SITE + "/for-coaching/", magnet="coaching", starts="2026-12-11", ends="2027-03-12"),
  dict(id="hafte-ki-chai", name="हफ़्ते की चाय (weekly pack)", aim="The week's 21 news items as a 10-card Hindi revision pack, made to be forwarded.", target=SITE + "/hi/current-affairs/", magnet="chai", starts="2026-12-12", ends="2027-03-13"),
  dict(id="sunday-quiz", name="Sunday quiz", aim="The week's news in 10 questions in the app. Recall, no score shown.", target=APP, starts="2026-12-13", ends="2027-03-14"),
  dict(id="launch-1-jan", name="1 January launch", aim="\"हर सुबह 8 बजे, आज की चाय\": the trailer and the day's video, pinned everywhere.", target=SITE + "/hi/", starts="2027-01-01", ends="2027-01-07"),
  dict(id="republic-day", name="Republic Day", aim="A calm news video and the Preamble explainer.", target=SITE + "/hi/binge/", starts="2027-01-26", ends="2027-01-26"),
  dict(id="budget-2027", name="Budget 2027", aim="Live Hindi thread, an English one for teachers, and \"बजट 10 कार्ड में\".", target=SITE + "/hi/current-affairs/", starts="2027-02-01", ends="2027-02-03"),
  dict(id="quora", name="Quora answers", aim="Three real answers a week on Hindi and English Quora, as ourselves (each says it's from the Aspiran team). Search traffic that lasts for years.", target=SITE + "/hi/pyq/", starts="2026-12-07", ends="2027-03-14"),
  dict(id="reddit", name="Reddit (r/UPSC and others)", aim="One useful text post a week, as ourselves, following each subreddit's self-promotion rule. Ask the mods first; the link only at the end.", target=SITE + "/pyq/", starts="2026-12-09", ends="2027-03-14"),
  dict(id="hindi-belt-video", name="ShareChat, Moj, Josh and Facebook", aim="The same Hindi videos where the Hindi belt already watches: ShareChat, Moj, Josh and Facebook Reels and groups.", target=SITE + "/hi/current-affairs/", magnet="chai", starts="2026-12-10", ends="2027-03-14"),
  dict(id="binge", name="YouTube library (Binge videos)", aim="Every video in the Binge library on YouTube, its description linking back to its page on aspiran.in. utm_content is the video's slug.", target=SITE + "/hi/binge/", starts="2026-12-05"),
  dict(id="dispatch", name="District Dispatch: the UPSC game", aim="Launch and weekly challenge for the free game at aspiran.in/dispatch/: run a district as IAS or IPS for five days. The film clips make the Reels; every post dares people to survive the week and share their grade.", target=SITE + "/dispatch/", magnet="dispatch", starts="2026-12-06", ends="2027-01-03"),
  dict(id="free-picks", name="Free picks (social, daily)", aim="One free video a day from the free picks: 40 two-minute stories, then the 24 \"Not alone\" shorts. Instagram first; use \"Same post elsewhere\" for YouTube, Facebook or X.", target=SITE + "/hi/binge/", starts="2026-12-07", ends="2027-02-08"),
]

def topic_of(x):
  m = re.search(r"“([^”]+)”", x["post"])
  return m.group(1) if m else ""

explainer = {}
for x in days:
  if x["slot"] == "Explainer Tuesday":
    m = re.search(r"Explainer (\d+) (.+?), Hindi first", x["post"])
    explainer[x["d"]] = (m.group(1), m.group(2)) if m else ("", "")

def nice_date_hi(x):
  months = {"Dec": "दिसंबर", "Jan": "जनवरी", "Feb": "फ़रवरी", "Mar": "मार्च"}
  d, mo = x["label"].split(" ")[1:3]
  return f"{d} {months[mo]}"

posts = []
def add(day, campaign, slot, channel, fmt, lang, title, body, target=None, notes=None):
  pid = f"d{day['d']:03d}-{slot}-{channel}" + ("" if lang != "en" or channel in ("linkedin",) else "-en")
  posts.append(dict(id=pid, day=day["d"], due=day["date"], campaign=campaign, channel=channel, format=fmt, lang=lang,
                    title=f"Day {day['d']} · {title}", body=body.strip(), target=target, notes=notes))

HASH_HI = "#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स"
CH_NAME = {"quora": "Quora", "reddit": "Reddit", "sharechat": "ShareChat", "moj": "Moj", "facebook": "Facebook", "pinterest": "Pinterest", "josh": "Josh", "threads": "Threads"}

for x in days:
  d = x["d"]
  thi = ten = prev_hi = topic_of(x)
  date_hi = nice_date_hi(x)
  slot = x["slot"]

  # --- Set-up (days 1 and 2) ---
  if d == 1:
    add(x, "setup", "bio", "x", "bio", "hi", "X bio and pinned post",
        "बायो:\nUPSC की तैयारी, हिंदी में। हर सुबह 8 बजे आज की चाय: आज की ख़बरें, UPSC की नज़र से। PYQs, नोट्स और रोज़ के 3 सवाल, मुफ़्त।\nFor teachers: aspiran.in/for-coaching\n\nबायो का लिंक: {link}\n\nपिन की हुई पोस्ट:\nपढ़ा हुआ याद कैसे रहे? दोबारा पढ़कर नहीं, याद करके।\nAspiran पर हर दिन: आज की ख़बरें UPSC की नज़र से, पिछले वर्षों के प्रश्न (PYQs), और कल पढ़े हुए से 3 सवाल।\nहिंदी और अंग्रेज़ी में, मुफ़्त: {link}")
    add(x, "setup", "bio", "instagram", "bio", "hi", "Instagram bio link",
        "बायो:\nUPSC, हिंदी में 🇮🇳\nहर सुबह 8 बजे: आज की चाय (ख़बरें, UPSC की नज़र से)\nPYQs · नोट्स · रोज़ 3 सवाल, मुफ़्त ↓\n\nबायो का लिंक (Instagram में 'Links' में डालिए): {link}")
    add(x, "setup", "bio", "youtube", "bio", "hi", "YouTube channel description and links",
        "चैनल विवरण:\nAspiran: UPSC की तैयारी, हिंदी और अंग्रेज़ी में।\nहर सुबह 8 बजे 'आज की चाय': दिन की तीन ख़बरें, UPSC की नज़र से, अंत में एक सवाल।\nहर मंगलवार एक्सप्लेनर, हर गुरुवार एक लंबा हिंदी वीडियो PYQs के साथ।\n\nमुफ़्त PYQs, नोट्स और रोज़ के सवाल: {link}\n\n(यही लिंक चैनल के 'Links' में भी डालिए।)")
    add(x, "setup", "bio", "telegram", "bio", "hi", "Telegram channel description",
        "चैनल विवरण:\nहर सुबह आज की चाय: UPSC के लिए दिन की ख़बरें। दोपहर एक PYQ पोल, रात को उत्तर।\nमुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}")
    add(x, "setup", "bio", "whatsapp", "bio", "hi", "WhatsApp Channel description",
        "चैनल विवरण:\nAspiran: हर सुबह 8 बजे UPSC के लिए आज की ख़बरें, हिंदी में। फ़ॉरवर्ड नहीं, असली तैयारी।\nमुफ़्त PYQs और नोट्स: {link}")
    add(x, "setup", "bio", "linkedin", "bio", "en", "LinkedIn page: about and link",
        "About:\nAspiran helps UPSC aspirants remember what they study: a daily current-affairs video in Hindi, past questions (PYQs) with UPSC's keys, notes, and three recall questions a day from what they read before. For coaching centres and study libraries, a batch can revise together and teachers see where students slip.\n\nWebsite link: {link}", target=SITE + "/for-coaching/")
    for ch, fmt, body in [
      ("quora", "bio", "Profile credential: Aspiran टीम · UPSC हिंदी में (PYQs, करंट अफ़ेयर्स)\nBio: हम UPSC की तैयारी हिंदी और अंग्रेज़ी में आसान बनाते हैं: रोज़ की ख़बरें UPSC की नज़र से, PYQs उत्तर-कुंजी के साथ। यहाँ जवाब हमारी टीम लिखती है, और हर जवाब में यह बताया जाता है।\nWebsite: {link}\n\nएक Space भी बनाइए: 'UPSC हिंदी में: PYQ और करंट अफ़ेयर्स'।"),
      ("reddit", "bio", "Username: u/aspiran_team (or the closest free one)\nAbout: The team behind Aspiran, a free UPSC study app in Hindi and English. We post as ourselves and say so.\nLink: {link}\n\nBefore the first post: read r/UPSC and r/UPSCHindi rules, and message the mods to ask what they allow."),
      ("sharechat", "bio", "प्रोफ़ाइल: Aspiran · UPSC हिंदी में\nहर सुबह 8 बजे आज की चाय: UPSC की नज़र से आज की ख़बरें। PYQs और नोट्स मुफ़्त: {link}"),
      ("moj", "bio", "बायो: UPSC हिंदी में ☕ हर सुबह 8 बजे आज की ख़बरें, 90 सेकंड में। मुफ़्त PYQs: {link}"),
      ("facebook", "bio", "Page name: Aspiran · UPSC हिंदी में\nAbout: हर सुबह 8 बजे आज की चाय: UPSC की नज़र से आज की ख़बरें, हिंदी में। PYQs, नोट्स और रोज़ के सवाल, मुफ़्त।\nWebsite button: {link}\n\nJoin 5 active Hindi UPSC groups as the page; read each group's rules before posting."),
      ("pinterest", "bio", "Profile: Aspiran · UPSC हिंदी में\nAbout: UPSC के लिए PYQ कार्ड, नक़्शे और रिवीज़न शीट, हिंदी में।\nWebsite: {link}\nBoards: PYQ सोमवार · हफ़्ते की चाय · इतिहास · भूगोल · राजव्यवस्था"),
    ]:
      add(x, "setup", "bio", ch, fmt, "hi", f"{CH_NAME[ch]} profile", body)
  if d == 2:
    add(x, "setup", "first-script", "x", "thread", "hi", "First script as a Hindi X thread",
        "आज की चाय, " + date_hi + ": UPSC की नज़र से आज की 3 ख़बरें 🧵\n\n1/ [ख़बर 1: एक लाइन में क्या हुआ]\nUPSC के लिए क्यों: [सिलेबस का हिस्सा, जैसे GS2: संघवाद]\n\n2/ [ख़बर 2]\nUPSC के लिए क्यों: [...]\n\n3/ [ख़बर 3]\nUPSC के लिए क्यों: [...]\n\n4/ आज का सवाल: [एक लाइन का प्रश्न]. जवाब रिप्लाई में लिखिए, सही उत्तर रात 9 बजे।\n\n5/ रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}\nकल सुबह 8 बजे फिर।")
    add(x, "setup", "first-script", "telegram", "channel", "hi", "First script as a Telegram post",
        "☕ आज की चाय, " + date_hi + "\n\n1. [ख़बर 1]: [UPSC के लिए क्यों]\n2. [ख़बर 2]: [UPSC के लिए क्यों]\n3. [ख़बर 3]: [UPSC के लिए क्यों]\n\nआज का सवाल: [प्रश्न]\n(उत्तर रात 9 बजे)\n\nपूरे कार्ड, मुफ़्त: {link}")

  # --- The daily news video, from day 6 ---
  if d >= 6:
    add(x, "aaj-ki-chai", "chai", "youtube", "short", "hi", f"आज की चाय, {date_hi} · YouTube Short",
        f"शीर्षक: आज की चाय, {date_hi} | UPSC की नज़र से आज की 3 ख़बरें\n\nविवरण:\n1. [ख़बर 1]\n2. [ख़बर 2]\n3. [ख़बर 3]\nअंत में एक सवाल: जवाब कमेंट में लिखिए।\n\nहर सुबह 8 बजे। रोज़ के करंट अफ़ेयर्स कार्ड, मुफ़्त: {{link}}\n{HASH_HI}")
    add(x, "aaj-ki-chai", "chai", "instagram", "reel", "hi", f"आज की चाय, {date_hi} · Reel",
        f"आज की चाय ☕ {date_hi}\nUPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।\n\nरोज़ के कार्ड: बायो में लिंक\n{HASH_HI}",
        notes="Instagram captions don't make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.")
    add(x, "aaj-ki-chai", "chai", "x", "video", "en", f"Today's Chai, {x['label']} · X video (English cut)",
        f"Today's three stories for UPSC, in 90 seconds:\n1. [story 1]\n2. [story 2]\n3. [story 3]\nQuiz at the end. Every morning at 8.\n\nDaily current-affairs cards, free: {{link}}")
    add(x, "aaj-ki-chai", "chai", "telegram", "channel", "hi", f"आज की चाय, {date_hi} · Telegram",
        f"☕ आज की चाय, {date_hi}\n[वीडियो यहाँ]\n\n1. [ख़बर 1]\n2. [ख़बर 2]\n3. [ख़बर 3]\n\nसवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {{link}}")
    add(x, "aaj-ki-chai", "chai", "whatsapp", "channel", "hi", f"आज की चाय, {date_hi} · WhatsApp Channel",
        f"☕ आज की चाय, {date_hi}\n[वीडियो]\nUPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।\n\nकिसी पढ़ने वाले दोस्त को भेजिए 🙏\nरोज़ के कार्ड, मुफ़्त: {{link}}")

  if d >= 6:
    add(x, "hindi-belt-video", "chai", "sharechat", "video", "hi", f"आज की चाय, {date_hi} · ShareChat",
        f"☕ आज की चाय, {date_hi}\nUPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।\nरोज़ के कार्ड, मुफ़्त: {{link}}\n#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी")
    add(x, "hindi-belt-video", "chai", "moj", "short", "hi", f"आज की चाय, {date_hi} · Moj",
        f"आज की चाय ☕ {date_hi} · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!\nप्रोफ़ाइल के लिंक पर रोज़ के कार्ड।\n#UPSC #IAS #करंटअफ़ेयर्स",
        notes="Moj captions don't make links clickable: the profile link (setup) counts these.")
    add(x, "hindi-belt-video", "chai", "facebook", "reel", "hi", f"आज की चाय, {date_hi} · Facebook Reel",
        f"☕ आज की चाय, {date_hi}\nUPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।\n\nरोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {{link}}")

  # --- Quora: Mon, Wed, Fri; Reddit: Wed ---
  wd = x["wd"]
  qtopic = topic_of(x) or "मौलिक अधिकार और पाँच रिट"
  if d >= 3 and wd == "Mon":
    add(x, "quora", "quora", "quora", "answer", "hi", f"Quora (हिंदी): {qtopic}",
        f"खोजिए: “UPSC के लिए {qtopic} कैसे तैयार करें” या “{qtopic} UPSC में कितना पूछा जाता है”. ऐसे सवाल चुनिए जिनके 1,000+ views हों और अच्छा जवाब न हो।\n\nजवाब:\n{qtopic} पर UPSC का पैटर्न साफ़ है, अगर पिछले वर्षों के प्रश्न साथ रखकर देखें।\n\n1. पहले PYQs देखिए, किताब बाद में। [2-3 प्रश्न, साल के साथ]. इससे पता चलता है कि किस हिस्से पर कितना समय देना है।\n2. जो बार-बार आया: [एक लाइन]. जो कभी नहीं आया: [एक लाइन].\n3. पढ़ने के बाद दोबारा पढ़िए मत, ख़ुद से पूछिए। अगले दिन 3 सवाल, फिर 3 दिन बाद, फिर एक हफ़्ते बाद। यही चीज़ परीक्षा तक याद रखती है।\n4. मेन्स के लिए: [एक प्रश्न] पर 150 शब्द लिखकर देखिए।\n\nइस विषय के सारे PYQs उत्तर-कुंजी के साथ यहाँ एक जगह हैं (मुफ़्त): {{link}}\n\n(खुलासा: यह जवाब Aspiran की टीम से है।)",
        notes="Answer as the Aspiran account, and keep the disclosure line. Fill the brackets from the PYQ Monday cards. One link only, at the end.")
  if d >= 3 and wd == "Wed":
    add(x, "quora", "quora", "quora", "answer", "en", f"Quora (English): how to remember {qtopic}",
        f"Search for: “How do I remember what I study for UPSC?”, “How to revise current affairs for UPSC”, “Is re-reading NCERTs enough?”. Pick questions with 1,000+ views and weak answers.\n\nAnswer:\nMost of what we read is gone within a few days. Not because we're careless: that's how memory works. Re-reading feels like progress because the page looks familiar, but familiar isn't the same as being able to recall it in an exam hall.\n\nTwo things fix it:\n1. Recall, don't re-read. Close the book and answer three questions on what you just read. The effort of pulling it out is what makes it stay.\n2. Space it out. Ask again after a day, then three days, then a week. Each time the gap can grow.\n\nExample with this week's topic: [3 recall questions on the topic].\n\nFor current affairs: one short look each morning, three questions the next day, and a 10-question recap on Sunday.\n\nIf you want this done for you, in Hindi or English, it's free here: {{link}}\n\n(Disclosure: I'm part of the team behind Aspiran.)",
        notes="Answer as the Aspiran account. Keep the disclosure. One link, at the end.")
  if d >= 3 and wd == "Fri":
    add(x, "quora", "quora", "quora", "answer", "hi", "Quora (हिंदी): करंट अफ़ेयर्स कैसे याद रखें",
        "खोजिए: “UPSC के लिए करंट अफ़ेयर्स कैसे पढ़ें”, “अख़बार पढ़ने में कितना समय दें”, “करंट अफ़ेयर्स याद नहीं रहते”.\n\nजवाब:\nकरंट अफ़ेयर्स में दिक़्क़त पढ़ने की नहीं, याद रखने की है। रोज़ 2 घंटे अख़बार पढ़कर भी महीने के अंत में ज़्यादा कुछ हाथ नहीं आता।\n\nजो काम करता है:\n1. हर ख़बर को सिलेबस से जोड़िए: यह GS के किस हिस्से में बैठती है? नहीं बैठती, तो छोड़िए।\n2. रोज़ बस 3 ख़बरें गहराई से, 20 ख़बरें सतह पर नहीं।\n3. अगले दिन उन्हीं 3 पर ख़ुद से एक-एक सवाल। रविवार को पूरे हफ़्ते पर 10 सवाल।\n4. महीने के अंत में नोट्स नहीं, सवाल दोहराइए।\n\nइस हफ़्ते का उदाहरण: [इस हफ़्ते की एक ख़बर, और उस पर एक प्रश्न].\n\nहम रोज़ सुबह 8 बजे यही करते हैं, हिंदी में, मुफ़्त: {link}\n\n(खुलासा: यह जवाब Aspiran की टीम से है।)",
        notes="Answer as the Aspiran account and keep the disclosure. Change the example each week.")
  if d >= 5 and wd == "Wed":
    add(x, "reddit", "reddit", "reddit", "post", "en", f"Reddit r/UPSC: PYQ pattern, {qtopic}",
        f"Subreddit: r/UPSC (check the rules first; if self-promotion needs a mod's OK, ask before posting). Flair: Prelims / Resources.\n\nTitle: What UPSC actually asked on “{qtopic}”, year by year (Prelims + Mains PYQs in one place)\n\nBody:\nI put every past question on this topic side by side to see the pattern. Short version:\n- Asked most: [the part asked most, with years]\n- Asked in Mains: [1-2 questions with years]\n- Never asked so far: [one line]\n- Trap that keeps coming back: [one line]\n\nHow I'd spend time on it: [2 lines]\n\nFull list with UPSC's answer keys, in English and Hindi (free, no sign-up): {{link}}\n\nDisclosure: I'm on the team that makes Aspiran. Happy to take corrections on any of the above.",
        notes="Post as yourself on the Aspiran account. Reply to every comment for the first two hours. If a subreddit says no links, post without it.")

  # --- Weekly slots ---
  if slot == "PYQ Monday":
    t = thi or "मौलिक अधिकार"
    add(x, "pyq-monday", "pyq", "x", "thread", "hi", f"PYQ Monday: {t} · X thread",
        f"UPSC ने “{t}” पर साल-दर-साल क्या पूछा? 🧵\n\n1/ पिछले वर्षों के प्रश्न (PYQs) एक जगह, हिंदी में। पहले ख़ुद हल कीजिए, फिर उत्तर देखिए। [कार्ड 1-4 की तस्वीरें]\n\n2/ पैटर्न: [कौन-सा हिस्सा बार-बार आया, जैसे 'अनुच्छेद 32 पर 5 बार']\n\n3/ जो कभी नहीं पूछा गया: [एक लाइन]. वहाँ कम समय दीजिए।\n\n4/ सारे प्रश्न, UPSC की उत्तर-कुंजी के साथ, मुफ़्त: {{link}}\n\nदोबारा पढ़ने से नहीं, याद करने से याद रहता है।")
    add(x, "pyq-monday", "pyq", "telegram", "channel", "hi", f"PYQ Monday: {t} · Telegram",
        f"📌 PYQ सोमवार: {t}\n\nUPSC ने इस पर साल-दर-साल क्या पूछा, एक जगह। पहले ख़ुद हल कीजिए, फिर उत्तर-कुंजी देखिए।\n[कार्ड की तस्वीरें]\n\nमुफ़्त, बिना साइन-अप: {{link}}")
    add(x, "pyq-monday", "pyq", "youtube", "short", "hi", f"PYQ Monday: {t} · YouTube Short",
        f"शीर्षक: {t}: UPSC ने क्या पूछा? | PYQ एक मिनट में\n\nविवरण:\nसाल-दर-साल प्रश्न, और पैटर्न एक लाइन में।\nसारे प्रश्न उत्तर-कुंजी के साथ, मुफ़्त: {{link}}\n#UPSC #PYQ #UPSCHindi")
    if d > 3:
      add(x, "pyq-monday", "pyq", "instagram", "reel", "hi", f"PYQ Monday: {t} · Reel",
          f"{t}: UPSC ने साल-दर-साल क्या पूछा? 📌\nसेव कर लीजिए, परीक्षा से पहले काम आएगा।\n\nसारे प्रश्न उत्तर-कुंजी के साथ: बायो में लिंक\n#UPSC #PYQ #UPSCHindi")
  elif slot == "Explainer Tuesday":
    num, name = explainer.get(d, ("", ""))
    add(x, "explainer-tuesday", "explainer", "youtube", "short", "hi", f"Explainer {num}: {name} · YouTube Short",
        f"शीर्षक: {name} | आसान भाषा में, UPSC के लिए #shorts\n\nविवरण:\n60 सेकंड में बात। पूरा वीडियो, नोट्स और इससे जुड़े PYQs, मुफ़्त: {{link}}\n{HASH_HI}")
    add(x, "explainer-tuesday", "explainer", "instagram", "reel", "hi", f"Explainer {num}: {name} · Reel",
        f"{name}: एक मिनट में, आसान भाषा में।\nUPSC में यह कैसे पूछा जाता है, वीडियो के अंत में।\n\nपूरा वीडियो: बायो में लिंक\n{HASH_HI}")
    add(x, "explainer-tuesday", "explainer", "moj", "short", "hi", f"Explainer {num}: {name} · Moj",
        f"{name}: एक मिनट में, आसान भाषा में 📚 UPSC के लिए।\nपूरा वीडियो: प्रोफ़ाइल का लिंक\n#UPSC #IAS #UPSCHindi")
    add(x, "explainer-tuesday", "explainer", "josh", "short", "hi", f"Explainer {num}: {name} · Josh",
        f"{name}: एक मिनट में, UPSC के लिए 📚\nपूरा वीडियो: प्रोफ़ाइल का लिंक\n#UPSC #IAS")
    add(x, "explainer-tuesday", "explainer", "x", "post", "hi", f"Explainer {num}: {name} · X",
        f"आज का एक्सप्लेनर: {name} [वीडियो]\n\nपहले एक मिनट का वीडियो, फिर पूरा पेज: नोट्स और इससे जुड़े PYQs। मुफ़्त: {{link}}")
  elif slot == "Remember Wednesday":
    add(x, "yaad-hai", "yaad", "telegram", "poll", "hi", f"याद है? ({prev_hi}) · Telegram poll",
        f"🤔 याद है?\nपिछले हफ़्ते की ख़बरों और “{prev_hi}” से 3 सवाल। पोल में जवाब दीजिए, बिना देखे।\n\nपोल 1: [प्रश्न] (A/B/C/D)\nपोल 2: [प्रश्न]\nपोल 3: [प्रश्न]\n\nसही उत्तर और कारण रात 9 बजे। और अभ्यास, मुफ़्त: {{link}}")
    add(x, "yaad-hai", "yaad", "x", "poll", "hi", f"याद है? ({prev_hi}) · X poll",
        f"याद है? 🤔 (बिना गूगल किए)\n[प्रश्न]\n\nउत्तर और कारण रात 9 बजे, इसी थ्रेड में।\nऐसे और सवाल, मुफ़्त: {{link}}")
    add(x, "yaad-hai", "yaad", "whatsapp", "story", "hi", f"याद है? ({prev_hi}) · WhatsApp status",
        f"याद है? 🤔\n[प्रश्न, एक लाइन में]\nजवाब मुझे भेजिए। सही उत्तर शाम को।\n\nरोज़ के 3 सवाल, मुफ़्त: {{link}}")
    add(x, "yaad-hai", "yaad", "youtube", "community", "hi", f"याद है? ({prev_hi}) · YouTube community poll",
        f"याद है? 🤔 बिना देखे जवाब दीजिए:\n[प्रश्न]\nA) [ ] B) [ ] C) [ ] D) [ ]\n\nसही उत्तर कल के वीडियो में। ऐसे और सवाल, मुफ़्त: {{link}}")
  elif slot == "Hindi Thursday":
    add(x, "hindi-thursday", "long", "youtube", "video", "hi", f"Hindi Thursday: {thi} · YouTube video",
        f"शीर्षक: {thi} | पूरी बात, PYQs के साथ | UPSC हिंदी\n\nविवरण:\nइस वीडियो में: [3 बातें, एक-एक लाइन में]\nस्क्रीन पर UPSC के पिछले प्रश्न, साल के साथ।\n\n00:00 शुरुआत\n[00:00 हिस्से]\n\nनोट्स और सारे PYQs, मुफ़्त: {{link}}\n{HASH_HI}")
    add(x, "hindi-thursday", "long", "instagram", "carousel", "hi", f"Hindi Thursday: {thi} · Instagram carousel",
        f"{thi}: 8 स्लाइड में पूरी बात 📚\nआख़िरी स्लाइड पर UPSC का एक पुराना प्रश्न है: कमेंट में जवाब दीजिए।\n\nपूरा वीडियो YouTube पर, नोट्स: बायो में लिंक\n{HASH_HI}")
    add(x, "hindi-thursday", "long", "pinterest", "pin", "hi", f"Hindi Thursday: {thi} · Pinterest pins",
        f"हर स्लाइड एक पिन (बोर्ड: विषय के हिसाब से)।\nशीर्षक: {thi} | UPSC रिवीज़न कार्ड (हिंदी)\nविवरण: {thi} की पूरी बात एक कार्ड में, UPSC PYQs के साथ। पूरा वीडियो और नोट्स: {{link}}")
  elif slot == "For teachers (English)":
    add(x, "for-teachers", "teachers", "x", "thread", "en", f"For teachers: {ten} · X thread (English)",
        f"For teachers and coaching centres: your batch studied “{ten}”. How much of it will they remember in a month? 🧵\n\n1/ Most of what students read is gone within days. Not carelessness: that is how memory works. Re-reading feels like learning, but it isn't.\n\n2/ What works is recall, spaced out: close the book, answer, and come back after a day, a few days, a week.\n\n3/ For “{ten}” that means [3 questions a teacher can ask on day 1, day 3 and day 7].\n\n4/ Doing this by hand for a whole batch is a lot of bookkeeping. Aspiran does it in Hindi and English, and the teacher sees which topics the batch is losing.\n\n5/ We're starting pilots with a few centres and libraries this term: {{link}}")
    add(x, "for-teachers", "teachers", "linkedin", "post", "en", f"For teachers: {ten} · LinkedIn",
        f"Your students studied “{ten}” last month. Ask them three questions on it today and see what is left.\n\nMost of what we read fades within days. The fix is old and well tested: recall instead of re-reading, and spacing it out.\n\nFor a batch of 60, keeping track of who needs which question when is real work. Aspiran does that bookkeeping, in Hindi and English, and shows the teacher where the batch is slipping.\n\nIf you run a coaching centre or a study library and want to try it with one batch: {{link}}")
  elif slot == "हफ़्ते की चाय":
    add(x, "hafte-ki-chai", "week", "whatsapp", "forward", "hi", "हफ़्ते की चाय · WhatsApp forward",
        "☕ हफ़्ते की चाय\nइस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। रविवार को एक बार पलट लीजिए, सोमवार को याद रहेगा।\n[10 कार्ड की तस्वीरें या PDF]\n\nकिसी पढ़ने वाले दोस्त को भेजिए।\nरोज़ के कार्ड, मुफ़्त: {link}")
    add(x, "hafte-ki-chai", "week", "telegram", "channel", "hi", "हफ़्ते की चाय · Telegram",
        "☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।\n[कार्ड]\n\nसेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।\nरोज़ के कार्ड: {link}")
    add(x, "hafte-ki-chai", "week", "x", "post", "hi", "हफ़्ते की चाय · X",
        "हफ़्ते की चाय ☕ इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। [4 कार्ड की तस्वीरें]\n\nबाक़ी कार्ड और रोज़ की चाय, मुफ़्त: {link}")
    add(x, "hafte-ki-chai", "weekgroup", "facebook", "group", "hi", "हफ़्ते की चाय · Facebook groups",
        "☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में।\n[कार्ड]\nरविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।\nबाक़ी कार्ड, मुफ़्त: {link}",
        notes="Post from the Aspiran page in groups that allow it (read each group's rules). Same text in each group is fine; use \"Same post elsewhere\" if you want each group counted separately.")
    add(x, "hafte-ki-chai", "weekgroup", "telegram", "group", "hi", "हफ़्ते की चाय · Telegram study groups",
        "☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।\n[कार्ड या PDF]\nकाम आए तो सेव कर लीजिए। रोज़ के कार्ड: {link}",
        notes="Only in groups where the admins allow it; ask first.")
    add(x, "hafte-ki-chai", "week", "pinterest", "pin", "hi", "हफ़्ते की चाय · Pinterest",
        "हर कार्ड एक पिन (बोर्ड: हफ़्ते की चाय)।\nशीर्षक: हफ़्ते की चाय: UPSC करंट अफ़ेयर्स, [तारीख़] वाला हफ़्ता\nविवरण: इस हफ़्ते की ख़बरें 10 कार्ड में, हिंदी में। रोज़ के कार्ड: {link}")
  elif slot == "Sunday quiz":
    add(x, "sunday-quiz", "quiz", "x", "post", "hi", "रविवार क्विज़ · X",
        "रविवार क्विज़ 📝 इस हफ़्ते की ख़बरें, 10 सवालों में।\nकोई स्कोर नहीं दिखेगा, किसी से तुलना नहीं। बस देखिए क्या याद रहा।\n\nऐप में, मुफ़्त: {link}")
    add(x, "sunday-quiz", "quiz", "telegram", "channel", "hi", "रविवार क्विज़ · Telegram",
        "📝 रविवार क्विज़: इस हफ़्ते की ख़बरें, 10 सवाल।\nबिना स्कोर, बिना रैंक। जो भूल गए, वह अगले हफ़्ते फिर पूछा जाएगा।\n\n{link}")
  elif slot == "नया साल, रोज़ की चाय":
    for ch, fmt, lang, body in [
      ("x", "video", "hi", "नया साल, नई आदत ☕\nहर सुबह 8 बजे, आज की ख़बर, UPSC की नज़र से। 90 सेकंड, अंत में एक सवाल।\n[ट्रेलर]\n\nआज से रोज़: {link}"),
      ("x", "post", "en", "Every morning at 8: the day's news for UPSC, in 90 seconds, with one question at the end. In Hindi, with an English cut here on X.\n[trailer]\n\n{link}"),
      ("youtube", "short", "hi", "शीर्षक: हर सुबह 8 बजे, आज की चाय | UPSC की नज़र से आज की ख़बर\n\nविवरण: नए साल से रोज़। 90 सेकंड, तीन ख़बरें, एक सवाल।\nरोज़ के कार्ड, मुफ़्त: {link}\n#UPSC #UPSCHindi"),
      ("instagram", "reel", "hi", "नया साल, नई आदत ☕ हर सुबह 8 बजे आज की चाय: UPSC की नज़र से आज की ख़बर।\nफ़ॉलो कीजिए, कल सुबह से रोज़। लिंक बायो में।\n#UPSC #UPSCHindi"),
      ("telegram", "channel", "hi", "☕ नया साल, रोज़ की चाय\nआज से हर सुबह 8 बजे: आज की 3 ख़बरें, UPSC की नज़र से, 90 सेकंड में, अंत में एक सवाल।\n[ट्रेलर]\n\nइस चैनल को पिन कर लीजिए, और एक दोस्त को भेजिए: {link}"),
      ("whatsapp", "forward", "hi", "☕ नया साल, नई आदत\nहर सुबह 8 बजे: आज की ख़बर, UPSC की नज़र से। 90 सेकंड, हिंदी में।\n[ट्रेलर]\n\nपढ़ने वाले दोस्तों को भेजिए 🙏 {link}"),
    ]:
      posts.append(dict(id=f"d{d:03d}-launch-{ch}" + ("-en" if lang == "en" else ""), day=d, due=x["date"], campaign="launch-1-jan", channel=ch, format=fmt, lang=lang,
                        title=f"Day {d} · 1 January launch · {ch}" + (" (English)" if lang == "en" else ""), body=body, target=None, notes="Pin it."))
  elif slot == "गणतंत्र दिवस":
    add(x, "republic-day", "republic", "x", "post", "hi", "गणतंत्र दिवस · X",
        "गणतंत्र दिवस पर प्रस्तावना, शब्द-दर-शब्द 🇮🇳\n'संप्रभु' से 'बंधुता' तक, हर शब्द का अर्थ, और UPSC ने इनमें से क्या-क्या पूछा।\n[वीडियो]\n\n{link}")
    add(x, "republic-day", "republic", "telegram", "channel", "hi", "गणतंत्र दिवस · Telegram",
        "🇮🇳 गणतंत्र दिवस की शुभकामनाएँ।\nआज: प्रस्तावना, शब्द-दर-शब्द, और UPSC ने इस पर क्या पूछा।\n[वीडियो]\n\n{link}")
    add(x, "republic-day", "republic", "youtube", "short", "hi", "गणतंत्र दिवस · YouTube Short",
        "शीर्षक: प्रस्तावना, शब्द-दर-शब्द | गणतंत्र दिवस विशेष | UPSC\n\nविवरण: हर शब्द का अर्थ, और UPSC ने क्या पूछा। पूरा पेज: {link}\n#UPSC #RepublicDay #UPSCHindi")
  elif slot == "बजट 2027":
    add(x, "budget-2027", "budget", "x", "thread", "hi", "बजट 2027 · live Hindi thread",
        "बजट 2027, लाइव, UPSC की नज़र से 🧵\nहर बड़ी घोषणा, और वह सिलेबस में कहाँ बैठती है।\n\n1/ राजकोषीय घाटा: [लक्ष्य] (पिछला: [ ])\n2/ [घोषणा]: GS3 · [विषय]\n3/ [घोषणा]\n...\nशाम को पूरा बजट 10 कार्ड में: {link}")
    add(x, "budget-2027", "budget", "x", "thread", "en", "Budget 2027 · thread for teachers (English)",
        "Budget 2027 for your UPSC batch, in one thread 🧵\nThe numbers students will be asked about, and where each sits in GS3.\n\n1/ Fiscal deficit: [target]\n2/ [announcement]\n...\nThe whole budget in 10 revision cards, Hindi and English: {link}")
    add(x, "budget-2027", "budget", "youtube", "short", "hi", "बजट 10 कार्ड में · YouTube Short",
        "शीर्षक: बजट 2027, 10 कार्ड में | मई में भी याद रहे\n\nविवरण: बजट की 10 बातें जो प्रीलिम्स और मेन्स में काम आएँगी।\nपूरे कार्ड, मुफ़्त: {link}\n#Budget2027 #UPSC #UPSCHindi")

# --- Free picks: one a day for Pooja, from day 3 (40 stories), then the 24 "Not alone" shorts ---
by_day = {x["d"]: x for x in days}
for i, s in enumerate(shorts):
  x = by_day[3 + i]
  slug = s["page"].rstrip("/").split("/")[-1]
  target = s["page"].replace("https://aspiran.in/binge/", "https://aspiran.in/hi/binge/")
  posts.append(dict(id=f"d{x['d']:03d}-pick-{slug[:24].rstrip('-')}-instagram", day=x["d"], due=x["date"], campaign="free-picks", channel="instagram", format="reel", lang="hi",
    title=f"Day {x['d']} · Free pick: {s['Hindi title']}", target=target,
    body=f"{s['Hindi title']} 🎬\n{s['length'].rstrip('s')} सेकंड की कहानी, UPSC के एक टॉपिक पर।\n\nसवाल: {s['question to post with it']}\n(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)\n{HASH_HI}",
    notes=f"Video: {s['video (Hindi)']} (English: {s['video (English)']}). Poster: {s['poster']}. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use \"Same post elsewhere\" so each gets its own link."))
for j, (nid, en, hi) in enumerate(NOT_ALONE):
  x = by_day[3 + len(shorts) + j]
  posts.append(dict(id=f"d{x['d']:03d}-notalone-{nid[3:][:20].rstrip('-')}-instagram", day=x["d"], due=x["date"], campaign="free-picks", channel="instagram", format="reel", lang="hi",
    title=f"Day {x['d']} · Not alone: {hi}", target=SITE + "/hi/#not-alone",
    body=f"{hi}\nकुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।\n\nतैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍\nऐसी और छोटी फ़िल्में: बायो में लिंक\n#UPSC #UPSCHindi #NotAlone",
    notes=f"Files: aspiran.in/media/not-alone/{nid}.hi.mp4 and .en.mp4 (English title: {en}). Music only, no voice."))

# --- District Dispatch, the UPSC game (launch on day 2, then a Sunday challenge for four weeks) ---
GAME_HI = "#UPSC #IAS #IPS #UPSCHindi #DistrictDispatch"
x = by_day[2]
for ch, fmt, lang, title, body, notes in [
  ("x", "video", "hi", "Game launch · X video", "आपने UPSC पास कर लिया। अब 5 दिन ज़िला आपके हाथ में 🎬\n\nपानी का संकट, बाढ़, ज़हरीली शराब, लाइव TV इंटरव्यू। IAS या IPS चुनिए, सही क़ानून याद कीजिए, मास्टरस्ट्रोक लगाइए।\n\nक्या आप एक हफ़्ता टिकेंगे? मुफ़्त खेलिए: {link}\n" + GAME_HI, "Video: stitch oath.mp4 + flood.mp4 + raid.mp4 + finale.mp4 from aspiran.in/dispatch/video/ (24 s). Add the game's music-day.mp3 under it."),
  ("x", "thread", "en", "Game launch · English thread", "We built a free UPSC game 🧵\n\n1/ District Dispatch: you are the new DM (or SP) of Suryapur for 5 days.\n2/ Water riots, floods, a missing child, a hooch tragedy. Your teams drive across the map; every choice has a consequence.\n3/ Recall the right law in 10 seconds for a masterstroke. Every flashback is a real UPSC topic.\n4/ Each evening: a live TV interview. At the end: your ACR grade.\n\nCan you survive the week? {link}", None),
  ("instagram", "reel", "hi", "Game launch · Reel", "क्या आप एक हफ़्ता DM टिक पाएँगे? 🎬\nशपथ, बाढ़ की रात, हाईवे पर छापा, और सुबह का ACR।\n\nमुफ़्त UPSC गेम: District Dispatch। IAS या IPS चुनिए, 5 दिन ज़िला चलाइए। अपना ग्रेड कमेंट में बताइए 👇\nलिंक बायो में।\n" + GAME_HI, "Reel: the six clips from aspiran.in/dispatch/video/ in order (36 s), captions from the game, music-day.mp3. End card: aspiran.in/dispatch"),
  ("youtube", "short", "hi", "Game launch · YouTube Short", "शीर्षक: UPSC के बाद पहला हफ़्ता: क्या आप टिकेंगे? | District Dispatch गेम\n\nविवरण: IAS या IPS बनकर 5 दिन एक ज़िला चलाइए। पानी, बाढ़, छापे, TV इंटरव्यू। हर फ़्लैशबैक असली UPSC टॉपिक। मुफ़्त खेलिए: {link}\n" + GAME_HI, "Same cut as the Reel, 9:16 crop."),
  ("telegram", "channel", "hi", "Game launch · Telegram", "🎮 नया: District Dispatch\nUPSC के बाद आपका पहला हफ़्ता, एक गेम में। IAS या IPS चुनिए, 5 दिन ज़िला चलाइए, शाम को TV इंटरव्यू, अंत में ACR ग्रेड।\n\nमुफ़्त, फ़ोन पर, हिंदी में: {link}\nअपना ग्रेड यहाँ कमेंट कीजिए 👇", None),
  ("whatsapp", "channel", "hi", "Game launch · WhatsApp Channel", "🎮 क्या आप एक हफ़्ता DM टिक पाएँगे?\nमुफ़्त UPSC गेम District Dispatch: IAS या IPS, 5 दिन, असली UPSC टॉपिक।\n{link}\nपढ़ाई वाले ग्रुप में भेजिए, देखें किसका ग्रेड सबसे अच्छा आता है।", None),
  ("facebook", "video", "hi", "Game launch · Facebook video", "UPSC पास करने के बाद का पहला हफ़्ता कैसा होता है? खेलकर देखिए 🎬\nDistrict Dispatch: मुफ़्त UPSC गेम, हिंदी और इंग्लिश में। {link}\n" + GAME_HI, "Same video as the X post."),
  ("linkedin", "post", "en", "Game launch · LinkedIn", "We made a free strategy game for UPSC aspirants: District Dispatch.\n\nPlayers pick IAS or IPS and run a fictional district for five days: crises with countdowns, teams on a map, a 10-second recall of the right law for a 'masterstroke', and an evening interview. It ends with an ACR grade they can share.\n\nEvery flashback is a real syllabus topic, so the fun is also revision. Play it on any phone: {link}", None),
  ("reddit", "post", "en", "Game launch · r/UPSC text post", "Title: We made a free browser game about your first week as a DM/SP (feedback welcome)\n\nHi all, we're the Aspiran team (a free UPSC prep app), posting as ourselves. We built District Dispatch: pick IAS or IPS and run a fictional district for 5 days. Crises have consequences that come back later, and each 'flashback' is a real UPSC topic you recall in 10 seconds.\n\nNo sign-up needed, works on phones, English and Hindi. We'd love feedback on what scenarios to add next (IFS and IRS are next if people want them).\n\n{link}", "Check the subreddit's self-promotion rule and ask the mods first; flair as Discussion or Resource."),
]:
  add(x, "dispatch", "game-launch", ch, fmt, lang, title, body, notes=notes)
for k, dd in enumerate([8, 15, 22, 29]):
  x = by_day[dd]
  for ch, fmt in [("x", "post"), ("instagram", "story"), ("telegram", "channel")]:
    add(x, "dispatch", f"game-challenge{k + 1}", ch, fmt, "hi", f"Sunday game challenge {k + 1} · {ch}",
        ["इस हफ़्ते का चैलेंज: IPS बनकर बिना एक भी दिल खोए 5 दिन पूरे कीजिए। अपना ग्रेड कमेंट में 👇 {link}",
         "चैलेंज: सिर्फ़ मास्टरस्ट्रोक से कितने केस सुलझा सकते हैं? 10 सेकंड, सही क़ानून। स्कोर बताइए 👇 {link}",
         "चैलेंज: A+ ग्रेड। अब तक कितनों ने पाया? आप ट्राई कीजिए, स्क्रीनशॉट शेयर कीजिए 👇 {link}",
         "आपने कौन सी सेवा चुनी, IAS या IPS? और अगली कौन सी चाहिए: IFS, IRS या IFoS? गेम में वोट कीजिए 👇 {link}"][k] + "\n" + GAME_HI,
        notes="Use a screenshot of the game's report card or a clip from aspiran.in/dispatch/video/." if fmt != "channel" else None)

ids = [p["id"] for p in posts]
assert len(ids) == len(set(ids)), [i for i in ids if ids.count(i) > 1][:5]
assert all(len(i) <= 48 and re.fullmatch(r"[a-z0-9][a-z0-9-]+", i) for i in ids), [i for i in ids if len(i) > 48 or not re.fullmatch(r"[a-z0-9][a-z0-9-]+", i)][:5]

with open(OUT, "w", encoding="utf-8") as f:
  f.write("// Made by artefacts/marketing-system-2026-12-04/gen_plan.py from the 100-day plan (days.json) and the free picks list.\n")
  f.write("// Do not edit by hand: change the generator and run it again. {link} becomes each post's short link when copied.\n\n")
  f.write("export type PlanCampaign = { id: string; name: string; aim: string; target: string; magnet?: string; starts?: string; ends?: string; notes?: string };\n")
  f.write("export type PlanPost = { id: string; day: number; due: string; campaign: string; channel: string; format: string; lang: string; title: string; body: string; target: string; notes?: string | null };\n\n")
  f.write("export const PLAN_CAMPAIGNS: PlanCampaign[] = " + json.dumps(CAMPAIGNS, ensure_ascii=False, indent=1) + ";\n\n")
  target_of = {c["id"]: c["target"] for c in CAMPAIGNS}
  out = [{**p, "target": p["target"] or target_of[p["campaign"]]} for p in posts]
  f.write("const POSTS: PlanPost[] = " + json.dumps(out, ensure_ascii=False) + ";\n\n")
  f.write("/** The plan's posts for one day (1 = Sat 5 Dec 2026, 100 = Sun 14 Mar 2027). */\n")
  f.write("export const planPostsFor = (day: number): PlanPost[] => POSTS.filter((p) => p.day === day);\n")
  f.write("export const PLAN_POST_COUNT = POSTS.length;\n")
print(len(posts), "posts;", len(CAMPAIGNS), "campaigns")
