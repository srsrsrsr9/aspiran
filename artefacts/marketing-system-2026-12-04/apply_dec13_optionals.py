"""Optionals, loudly (13 Dec 2026, owner: "I don't think anyone in the market gives optionals. We need to beat our own
trumpet, don't be shy"). Adds the campaign "optionals" and its posts to the plan. Safe to run twice (replaces its own).

  python3 -I apply_dec13_optionals.py <server/src/campaign-plan.ts> <content/brief/aspiran-content/optionals>

The claim, checked 13 Dec 2026: big coaching apps do sell optionals, each as its own course (about Rs 7,500 to 21,000 for
one, a handful of popular subjects, few literatures). So we never say "nobody else has optionals" or "only one in India".
We say what we give: all 48 (23 literatures too), Geography, PSIR and Sociology written in full in Hindi and English,
in the free app, no separate optional course to buy.
Every post teaches something (Pooja, 11 Dec): each subject post carries a real recall question from that subject's notes.
Hindi: friend talking, Hinglish, English words in Latin script (Exam, optional, topic), keep "आप". No testimonials, no
promised results.
"""
import json, re, sys, pathlib
from datetime import date, timedelta

PLAN, OPT = sys.argv[1:3]
src = open(PLAN, encoding="utf-8").read()
m = re.search(r"const POSTS: PlanPost\[\] = (\[.*?\]);\n", src, re.S)
posts = [p for p in json.loads(m.group(1)) if p["campaign"] != "optionals"]
DAY1 = date(2026, 12, 5)
due = lambda d: (DAY1 + timedelta(days=d - 1)).isoformat()
SITE = "https://aspiran.in/hi/optionals/"
ELSE_EN, ELSE_HI = "₹7,500 to ₹21,000", "₹7,500 से ₹21,000"

def count(sub):
  return len(list((pathlib.Path(OPT) / sub / "nodes").glob("*.json")))

def recall(sub, nid, i=0):
  """One recall question and answer from a topic's notes, English and Hindi."""
  d = json.loads((pathlib.Path(OPT) / sub / "nodes" / f"{nid}.json").read_text())
  r = d["recall"][i]
  return r["q"]["en"], r["a"]["en"], r["q"]["hi"], r["a"]["hi"]

# The topic and recall question each spotlight teaches (open topics on the website, so the link shows the note).
PICK = {"geography": ("geo-p1-03", 1), "psir": ("psir-p1-01", 0), "sociology": ("soc-p1-01", 2)}

N = {s: count(s) for s in ["geography", "psir", "sociology", "anthropology", "history", "public-administration"]}
FULL = N["geography"] + N["psir"] + N["sociology"] - 1  # geography has one extra map set beyond its 75 syllabus topics
new = []
def add(day, slot, channel, fmt, lang, title, body, target=SITE, notes=None):
  new.append({"id": f"d{day:03d}-opt-{slot}-{channel}" + ("-en" if lang == "en" and channel not in ("linkedin", "quora") else ""),
              "day": day, "due": due(day), "campaign": "optionals", "channel": channel, "format": fmt, "lang": lang,
              "title": title, "body": body, "target": target, "notes": notes})

# --- Launch day: Mon 14 Dec (day 10) -------------------------------------------------------------------------------
L_HI = (f"📢 सारे 48 UPSC optionals। हाँ, सारे।\n\n"
        f"Coaching apps एक optional अलग से बेचते हैं, {ELSE_HI} में एक।\n"
        f"Aspiran पर सारे 48 हैं, 23 literature भी। Notes फ़्री पढ़िए, और Plus उन पर लिखा हर answer check करता है।\n\n"
        f"✅ Geography, PSIR, Sociology: पूरा syllabus लिखा हुआ, {FULL} topics, हिंदी और English में\n"
        f"✅ हर topic: note, सवाल, answer का ढाँचा, recall cards\n"
        f"✅ Anthropology, History, Public Administration: notes आ गए, हर हफ़्ते और\n"
        f"✅ बाकी 42: दोनों papers का map, किताबें, लिखने के सवाल\n\n"
        f"💡 याद रखिए: optional 500 marks का है। किसी भी एक GS paper (250) से दोगुना।\n\n"
        f"अपना optional देखिए, फ़्री: {{link}}")
L_EN = (f"All 48 UPSC optionals. Yes, all of them.\n\n"
        f"Coaching apps sell one optional at a time, {ELSE_EN} each.\n"
        f"Aspiran has all 48, the 23 literatures too. Read the notes free. Plus checks every answer you write on them.\n\n"
        f"✅ Geography, PSIR, Sociology: the whole syllabus written, {FULL} topics, Hindi and English\n"
        f"✅ Every topic: a note, questions, an answer frame, recall cards\n"
        f"✅ Anthropology, History, Public Administration: notes in, more every week\n"
        f"✅ The other 42: both papers mapped, books, questions to write\n\n"
        f"Remember: your optional is 500 marks. Twice any single GS paper.\n\n"
        f"Find yours, free: {{link}}")
add(10, "launch", "whatsapp", "channel", "hi", "Optionals launch · WhatsApp", L_HI + "\n\nकिसी optional वाले दोस्त को भेजिए 🙏")
add(10, "launch", "telegram", "channel", "hi", "Optionals launch · Telegram", L_HI)
add(10, "launch", "x", "post", "en", "Optionals launch · X", L_EN)
add(10, "launch", "instagram", "carousel", "hi", "Optionals launch · Instagram carousel",
    L_HI.replace("{link}", "बायो में लिंक") + "\n\n#UPSC #UPSCOptional #UPSCHindi #PSIR #Sociology #Geography",
    notes="Carousel: slide 1 'सारे 48 optionals। हाँ, सारे।', slide 2 the price line, slides 3-5 the three ticks, slide 6 '500 marks', last slide 'बायो में लिंक'. Instagram captions don't make links clickable: the bio link counts these.")
add(10, "launch", "facebook", "post", "hi", "Optionals launch · Facebook", L_HI)
add(10, "launch", "linkedin", "post", "en", "Optionals launch · LinkedIn",
    f"A UPSC optional is two papers and 500 marks: twice any single GS paper. Yet most aspirants pay for it separately, {ELSE_EN} for one subject, and mostly in English.\n\n"
    f"We think that's backwards. Aspiran now covers all 48 optionals, the 23 literatures included. Geography, PSIR and Sociology are written in full ({FULL} topics), every topic with a note, questions, an answer frame and recall cards, in Hindi and English. You read the notes free, and Plus checks every answer you write on them.\n\n"
    f"If you teach, mentor or know someone choosing an optional, this is for them: {{link}}")

# --- Quora (day 12): honest answer to the "which optional / which coaching" question ------------------------------
add(12, "quora", "quora", "answer", "hi", "Quora (हिंदी): optional के लिए कहाँ से पढ़ें",
    "खोजिए: “UPSC optional के लिए कौन सी coaching लें” या “Hindi medium में कौन सा optional लें”. ऐसे सवाल चुनिए जिनके 1,000+ views हों।\n\n"
    "जवाब:\nOptional चुनने से पहले तीन बातें देखिए, coaching बाद में।\n\n"
    "1. Syllabus छोटा है या बड़ा? PSIR और Sociology का syllabus छोटा और स्थिर है। History बहुत बड़ा है।\n"
    "2. GS से कितना overlap है? Geography GS1, GS3 और Prelims तीनों में काम आती है। PSIR GS2 और Essay में।\n"
    "3. आपकी भाषा में अच्छा material है या नहीं? Hindi medium के लिए ये सबसे बड़ा सवाल है।\n\n"
    "चुनने से पहले हर optional के दोनों papers का पूरा syllabus, यूनिट दर यूनिट, और पिछले सवाल ख़ुद देखिए। "
    f"Geography, PSIR और Sociology के पूरे notes (हर topic, हिंदी और English में) और सारे 48 optionals का map यहाँ मुफ़्त है: {{link}}\n\n"
    "(खुलासा: यह जवाब Aspiran की टीम से है।)",
    notes="Answer as the Aspiran account, and keep the disclosure line. One link only, at the end.")

# --- Subject spotlights: Saturdays, each teaches one recall question ------------------------------------------------
SPOT = [(15, "geography", "Geography", "भूगोल"), (22, "psir", "PSIR", "PSIR"), (29, "sociology", "Sociology", "Sociology")]
for day, sub, en_name, hi_name in SPOT:
  qen, aen, qhi, ahi = recall(sub, *PICK[sub])
  tgt = f"https://aspiran.in/hi/optionals/{sub}/"
  hi_body = (f"📚 Optional: {hi_name}\n\nपूरा syllabus लिखा हुआ: {N[sub] - (1 if sub == 'geography' else 0)} topics, हिंदी और English में। "
             f"Coaching में यही एक optional {ELSE_HI} का है। यहाँ notes फ़्री पढ़िए, और Plus उन पर लिखा हर answer check करता है।\n\n"
             f"❓ एक सवाल, notes से: {qhi}\n✅ जवाब (पहले ख़ुद सोचिए): {ahi}\n\nपूरा {hi_name} देखिए: {{link}}")
  en_body = (f"Optional: {en_name}\n\nThe whole syllabus, written: {N[sub] - (1 if sub == 'geography' else 0)} topics, Hindi and English. "
             f"Coaching apps sell this one optional for {ELSE_EN}. Read it free here, and Plus checks every answer you write on it.\n\n"
             f"One question from the notes: {qen}\nAnswer (think first): {aen}\n\nAll of {en_name}: {{link}}")
  add(day, sub, "whatsapp", "channel", "hi", f"Optional spotlight: {en_name} · WhatsApp", hi_body, tgt)
  add(day, sub, "telegram", "channel", "hi", f"Optional spotlight: {en_name} · Telegram", hi_body, tgt)
  add(day, sub, "x", "post", "en", f"Optional spotlight: {en_name} · X", en_body, tgt)
  add(day, sub, "instagram", "post", "hi", f"Optional spotlight: {en_name} · Instagram",
      hi_body.replace("{link}", "बायो में लिंक") + f"\n\n#UPSC #UPSCOptional #{en_name.replace(' ', '')}Optional",
      tgt, notes="Picture: the question on one card, the answer on the next. Instagram captions don't make links clickable: the bio link counts these.")

# Literatures (day 36): the 23 nobody else bothers with in full
LIT_HI = ("📜 UPSC में 23 literature optionals हैं। Maithili, Tamil, Odia, Urdu, Sanskrit, Santhali...\n\n"
          "ज़्यादातर coaching apps इनमें से एक-दो ही पढ़ाते हैं। Aspiran पर सारे 23 हैं: दोनों papers, साहित्य के मुख्य पड़ाव, "
          "कहाँ से शुरू करें, किताबें और सवाल।\n\n💡 पता है? Literature optional में answer आमतौर पर उसी भाषा में लिखे जाते हैं। "
          "Notification में script के नियम ज़रूर देखिए।\n\nअपनी भाषा देखिए: {link}")
LIT_EN = ("UPSC has 23 literature optionals. Maithili, Tamil, Odia, Urdu, Sanskrit, Santhali...\n\n"
          "Most coaching apps teach one or two. Aspiran has all 23: both papers, the landmarks of each literature, where to start, books and questions.\n\n"
          "Did you know? Literature answers are normally written in that language. Check the notification for the script rules.\n\nFind yours: {link}")
add(36, "lit", "whatsapp", "channel", "hi", "Optionals: the 23 literatures · WhatsApp", LIT_HI)
add(36, "lit", "telegram", "channel", "hi", "Optionals: the 23 literatures · Telegram", LIT_HI)
add(36, "lit", "x", "post", "en", "Optionals: the 23 literatures · X", LIT_EN)
add(36, "lit", "facebook", "post", "hi", "Optionals: the 23 literatures · Facebook", LIT_HI)

# The growing three (day 43)
GROW_HI = (f"📈 Anthropology ({N['anthropology']}), History ({N['history']}) और Public Administration ({N['public-administration']}): "
           "इनके topic notes Aspiran पर आ चुके हैं, हिंदी और English में, और हर हफ़्ते बढ़ रहे हैं।\n\n"
           "Geography, PSIR और Sociology पहले से पूरे हैं। Optional का अलग course ख़रीदने से पहले एक बार देख लीजिए।\n\n{link}")
GROW_EN = (f"Anthropology ({N['anthropology']} topics), History ({N['history']}) and Public Administration ({N['public-administration']}): "
           "notes now in Aspiran, Hindi and English, growing every week.\n\nGeography, PSIR and Sociology are already complete. "
           "Have a look before you buy a separate optional course.\n\n{link}")
add(43, "grow", "whatsapp", "channel", "hi", "Optionals: the growing three · WhatsApp", GROW_HI)
add(43, "grow", "telegram", "channel", "hi", "Optionals: the growing three · Telegram", GROW_HI)
add(43, "grow", "x", "post", "en", "Optionals: the growing three · X", GROW_EN)

# --- More posts (P, 13 Dec 10:38 IST: "any marketing posts should go to Pooja via the daily plan on admin. You can add
# more posts"). Same rules: every post teaches something; Hindi as a friend talks.

# The first three spotlights also go to Facebook. (No YouTube: Pooja, 9 Dec, YouTube gets videos only.)
for day, sub, en_name, hi_name in SPOT:
  src_post = next(p for p in new if p["day"] == day and p["channel"] == "whatsapp")
  add(day, sub, "facebook", "post", "hi", f"Optional spotlight: {en_name} · Facebook", src_post["body"], src_post["target"])

# Spotlights for the growing three, with one recall question each.
GROW = [(50, "anthropology", "Anthropology", "Anthropology (नृविज्ञान)", "ant-p1-01", 1),
        (57, "history", "History", "History (इतिहास)", "hist-p1-01", 0),
        (64, "public-administration", "Public Administration", "Public Administration (लोक प्रशासन)", "pa-p1-01", 1)]
for day, sub, en_name, hi_name, nid, i in GROW:
  qen, aen, qhi, ahi = recall(sub, nid, i)
  tgt = f"https://aspiran.in/hi/optionals/{sub}/"
  hb = (f"📚 Optional: {hi_name}\n\n{N[sub]} topics के notes आ चुके हैं, हिंदी और English में, और हर हफ़्ते बढ़ रहे हैं। "
        f"अलग से optional course ख़रीदने से पहले एक बार देख लीजिए।\n\n❓ एक सवाल, notes से: {qhi}\n✅ जवाब (पहले ख़ुद सोचिए): {ahi}\n\nदेखिए: {{link}}")
  eb = (f"Optional: {en_name}\n\n{N[sub]} topic notes in, Hindi and English, more every week. Look before you buy a separate optional course.\n\n"
        f"One question from the notes: {qen}\nAnswer (think first): {aen}\n\nSee it: {{link}}")
  for ch in ("whatsapp", "telegram", "facebook"):
    add(day, sub, ch, "channel" if ch != "facebook" else "post", "hi", f"Optional spotlight: {en_name} · {ch.capitalize()}", hb, tgt)
  add(day, sub, "x", "post", "en", f"Optional spotlight: {en_name} · X", eb, tgt)
  add(day, sub, "instagram", "post", "hi", f"Optional spotlight: {en_name} · Instagram",
      hb.replace("{link}", "बायो में लिंक") + "\n\n#UPSC #UPSCOptional", tgt,
      notes="Picture: the question on one card, the answer on the next. The bio link counts these.")

# Literature of the week (Tuesdays): one literature, its landmarks, from the website's literature pages.
LITS = [(39, "hindi", "Hindi", "हिंदी", ["Adikal: Apabhramsha to early Hindi", "Bhaktikal: Kabir, Jayasi, Surdas, Tulsidas", "Ritikal", "Adhunik kal: Bharatendu and Dwivedi eras"]),
        (46, "maithili", "Maithili", "मैथिली", ["Origin and development of Maithili", "Jyotirishwar's Varnaratnakara", "Vidyapati", "Medieval drama (Kirtaniya Natak)"]),
        (53, "tamil", "Tamil", "तमिल", ["Tolkappiyam and Sangam literature", "Thirukkural and the post-Sangam age", "Silappatikaram and Manimekalai", "Bhakti: Alvars and Nayanmars; Kamban"]),
        (60, "urdu", "Urdu", "उर्दू", ["Origin of Urdu and Dakhni", "Wali Dakhni, Mir and Sauda", "Ghalib", "Aligarh movement and prose"]),
        (67, "sanskrit", "Sanskrit", "संस्कृत", ["Vedic literature", "Grammar: Panini and the Ashtadhyayi", "Epics: Ramayana and Mahabharata", "Classical poetry and drama: Kalidasa, Bhasa, Bhavabhuti"]),
        (74, "bengali", "Bengali", "बांग्ला", ["Charyapada and early Bengali", "Mangalkavya and Vaishnava padavali", "Bankim Chandra and the Bengali novel", "Rabindranath Tagore"]),
        (81, "telugu", "Telugu", "तेलुगु", ["Origin of Telugu", "Nannaya, Tikkana, Errana: the Andhra Mahabharatam", "Prabandha age and Srinatha", "Gurajada and Kandukuri: modern reform"]),
        (88, "marathi", "Marathi", "मराठी", ["Origin of Marathi", "Mahanubhava and Varkari literature: Dnyaneshwar, Namdev, Tukaram", "Pandit and Shahiri poetry", "Modern Marathi: Phule, Agarkar, Keshavsut"])]
for day, slug, en_l, hi_l, marks in LITS:
  tgt = f"https://aspiran.in/optionals/{slug}-literature/"
  ml = "\n".join(f"{k + 1}. {x}" for k, x in enumerate(marks))
  hb = (f"📜 इस हफ़्ते का literature optional: {hi_l} साहित्य\n\nसाहित्य के मुख्य पड़ाव, क्रम से:\n{ml}\n\n"
        f"ये क्रम याद हो गया तो Paper 1 का ढाँचा आपके दिमाग़ में है। दोनों papers, किताबें और सवाल, फ़्री: {{link}}\n\n"
        f"(Aspiran पर सारे 23 literature optionals हैं।)")
  eb = (f"Literature optional of the week: {en_l}\n\nThe landmarks, in order:\n{ml}\n\n"
        f"Know this order and you have the frame of Paper 1. Both papers, books and questions, free: {{link}}\n\n(All 23 literature optionals are on Aspiran.)")
  add(day, f"lit-{slug}", "whatsapp", "channel", "hi", f"Literature of the week: {en_l} · WhatsApp", hb, tgt)
  add(day, f"lit-{slug}", "facebook", "post", "hi", f"Literature of the week: {en_l} · Facebook", hb, tgt)
  add(day, f"lit-{slug}", "x", "post", "en", f"Literature of the week: {en_l} · X", eb, tgt)
  add(day, f"lit-{slug}", "instagram", "post", "hi", f"Literature of the week: {en_l} · Instagram",
      hb.replace("{link}", "बायो में लिंक") + f"\n\n#UPSC #{en_l}Literature #UPSCOptional", tgt,
      notes="Picture: the four landmarks as a timeline. The bio link counts these.")

# Optional facts: short posts between the big ones, each teaches one thing (X in English; WhatsApp status and an
# Instagram story in Hindi).
FACTS = [
  (13, "marks", "Your optional is 2 papers × 250 = 500 marks. Each GS paper is 250. One subject you pick decides more marks than any single GS paper. Choose it with care, and don't pay for it twice.",
   "आपका optional = 2 papers × 250 = 500 marks। हर GS paper 250 का है। यानी जो एक subject आप ख़ुद चुनते हैं, वो किसी भी एक GS paper से ज़्यादा marks तय करता है। सोचकर चुनिए, और उसके पैसे दो बार मत दीजिए।"),
  (17, "48", "UPSC has 48 optionals: 25 subjects (Agriculture to Zoology) and 23 literatures (Assamese to Urdu, plus English). Aspiran has a page for every one of them.",
   "UPSC में 48 optionals हैं: 25 subjects (Agriculture से Zoology तक) और 23 literature (Assamese से Urdu तक, और English)। Aspiran पर हर एक का page है।"),
  (20, "pick", "3 checks before you pick an optional:\n1. Syllabus size (PSIR and Sociology are short, History is long)\n2. Overlap with GS (Geography helps GS1, GS3 and Prelims)\n3. Good material in your language\nCoaching comes last.",
   "Optional चुनने से पहले 3 checks:\n1. Syllabus कितना बड़ा है (PSIR, Sociology छोटे; History लंबा)\n2. GS से overlap (Geography से GS1, GS3 और Prelims तीनों)\n3. आपकी भाषा में अच्छा material है या नहीं\nCoaching सबसे आख़िर में।"),
  (24, "geo", "Geography optional, one fact: evidence for continental drift = jigsaw fit of coastlines, matching fossils like Glossopteris, and glacial deposits in now-tropical lands. All 75 Geography topics are written on Aspiran.",
   "Geography optional का एक fact: महाद्वीपीय विस्थापन के सबूत = तटों का jigsaw जैसा मेल, Glossopteris जैसे मेल खाते fossils, और आज के गर्म इलाक़ों में glacier के निशान। Aspiran पर Geography के सारे 75 topics लिखे हैं।"),
  (27, "psir", "PSIR, one line: political theory asks two questions, what is (empirical) and what ought to be (normative). All 110 PSIR topics are written on Aspiran, Hindi and English.",
   "PSIR की एक line: political theory दो सवाल पूछती है, 'क्या है' (empirical) और 'क्या होना चाहिए' (normative)। Aspiran पर PSIR के सारे 110 topics लिखे हैं, हिंदी और English में।"),
  (31, "soc", "Sociology, one word: anomie. Durkheim's term for weak or confused norms, when fast change leaves people without clear rules. All 74 Sociology topics are written on Aspiran.",
   "Sociology का एक शब्द: anomie। Durkheim का शब्द, जब तेज़ बदलाव में समाज के नियम कमज़ोर या उलझे हो जाते हैं। Aspiran पर Sociology के सारे 74 topics लिखे हैं।"),
  (34, "lit", "Literature optional answers are normally written in that language. Check the current UPSC notification for the script rules before you pick one.",
   "Literature optional के answers आमतौर पर उसी भाषा में लिखे जाते हैं। चुनने से पहले UPSC notification में script के नियम ज़रूर देखिए।"),
  (38, "price", "Coaching apps sell one optional for ₹7,500 to ₹21,000. On Aspiran you read the notes free, and Plus checks every optional answer you write, GS too, for ₹3,999 a year.",
   "Coaching apps एक optional ₹7,500 से ₹21,000 में बेचते हैं। Aspiran पर notes फ़्री पढ़िए, और Plus आपका लिखा हर optional answer check करता है, GS भी, ₹3,999 साल में।"),
]
for day, slot, en_t, hi_t in FACTS:
  add(day, f"fact-{slot}", "x", "post", "en", f"Optional fact: {slot} · X", en_t + "\n\n{link}")
  add(day, f"fact-{slot}", "whatsapp", "story", "hi", f"Optional fact: {slot} · WhatsApp status", hi_t + "\n\n{link}")
  add(day, f"fact-{slot}", "instagram", "story", "hi", f"Optional fact: {slot} · Instagram story", hi_t,
      notes="Story: the text on one card, with the link sticker (the post's short link).")

CAMP = {"id": "optionals", "name": "All 48 optionals (say it loud)",
        "aim": "Make optionals a headline: all 48 (23 literatures too), Geography, PSIR and Sociology written in full in Hindi and English, in the free app. Launch burst, then a Saturday spotlight that teaches one real question.",
        "target": SITE, "magnet": "optionals", "starts": due(10), "ends": due(max(p["day"] for p in new))}
camps_m = re.search(r"export const PLAN_CAMPAIGNS: PlanCampaign\[\] = (\[.*?\n\]);\n", src, re.S)
camps = [c for c in json.loads(camps_m.group(1)) if c["id"] != "optionals"] + [CAMP]
src = src[:camps_m.start(1)] + json.dumps(camps, ensure_ascii=False, indent=1) + src[camps_m.end(1):]
allp = sorted(posts + new, key=lambda p: (p["day"], posts.index(p) if p in posts else 10**6))
m = re.search(r"const POSTS: PlanPost\[\] = (\[.*?\]);\n", src, re.S)
src = src[:m.start(1)] + json.dumps(allp, ensure_ascii=False, indent=1) + src[m.end(1):]
open(PLAN, "w", encoding="utf-8").write(src)
print(f"optionals: {len(new)} posts, plan now {len(allp)}")
