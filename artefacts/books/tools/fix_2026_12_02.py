"""Fact-check pass of 2 December 2026 on the two workbooks.

Applies the corrections found, and moves each checked item from `factsToCheck` to `factsChecked`
(with its outcome). Only items that are still open stay in `factsToCheck`.

Usage: python3 -I fix_2026_12_02.py <books folder>
"""
import json, sys, pathlib

root = pathlib.Path(sys.argv[1])
B2 = root / "polity-workbook" / "workbook.json"
B1 = root / "syllabus-companion" / "workbook.json"
b2 = json.loads(B2.read_text())
b1 = json.loads(B1.read_text())
ch = {c["n"]: c for c in b2["chapters"]}


def swap(obj, key, lang, old, new):
    s = obj[key][lang] if lang else obj[key]
    assert old in s, (key, lang, old[:60])
    if lang:
        obj[key][lang] = s.replace(old, new)
    else:
        obj[key] = s.replace(old, new)


# ch01: each House held its own two-day debate.
swap(ch[1], "indianExample", "en",
     "Parliament then held a two-day debate on the Constitution's 75-year journey in December 2024.",
     "Each House of Parliament then held a two-day debate on the Constitution's 75-year journey in December 2024 "
     "(the Lok Sabha on 13 and 14 December, the Rajya Sabha on 16 and 17 December).")
swap(ch[1], "indianExample", "hi",
     "इसके बाद दिसंबर 2024 में संसद ने संविधान की 75 वर्ष की यात्रा पर दो दिन की चर्चा की।",
     "इसके बाद दिसंबर 2024 में संसद के दोनों सदनों ने संविधान की 75 वर्ष की यात्रा पर दो-दो दिन चर्चा की "
     "(लोक सभा में 13 और 14 दिसंबर को, राज्य सभा में 16 और 17 दिसंबर को)।")

# ch03: where the court case stands.
swap(ch[3], "indianExample", "en",
     "argued that it classifies by religion.",
     "argued that it classifies by religion. In February 2026 the Supreme Court listed the challenges to the 2019 "
     "amendment and the 2024 Rules for final hearing from 5 May 2026.")
swap(ch[3], "indianExample", "hi",
     "तर्क दिया कि यह धर्म के आधार पर वर्गीकरण करता है।",
     "तर्क दिया कि यह धर्म के आधार पर वर्गीकरण करता है। फ़रवरी 2026 में सर्वोच्च न्यायालय ने 2019 के संशोधन "
     "और 2024 के नियमों को दी गई चुनौतियों को 5 मई 2026 से अंतिम सुनवाई के लिए सूचीबद्ध किया।")

# ch05: the CrPC has been replaced.
ak = next(a for a in ch[5]["answerKey"] if "Code of Criminal Procedure" in a["en"])
swap(ak, "en", None, "Code of Criminal Procedure, 1973 (separate judicial magistrates)",
     "Code of Criminal Procedure, 1973 (separate judicial magistrates; replaced from 1 July 2024 by the "
     "Bharatiya Nagarik Suraksha Sanhita, 2023, which keeps the separation)")
swap(ak, "hi", None, "दंड प्रक्रिया संहिता, 1973 (अलग न्यायिक मजिस्ट्रेट)",
     "दंड प्रक्रिया संहिता, 1973 (अलग न्यायिक मजिस्ट्रेट; 1 जुलाई 2024 से इसकी जगह भारतीय नागरिक सुरक्षा "
     "संहिता, 2023 ने ली, जिसमें यह पृथक्करण बना रहा)")

# ch08: the Act's assent, and the 2025 tribunals judgment.
swap(ch[8], "indianExample", "en",
     "and PRS lists it as passed in both Houses in August 2026.",
     "Parliament passed it in August 2026, and it received the President's assent on 11 August 2026 as Act No. 14 "
     "of 2026, counted from 16 May 2026.")
swap(ch[8], "indianExample", "hi",
     "और PRS के अनुसार अगस्त 2026 में दोनों सदनों से पारित हुआ।",
     "संसद ने इसे अगस्त 2026 में पारित किया, और 11 अगस्त 2026 को राष्ट्रपति की स्वीकृति से यह 2026 का "
     "अधिनियम संख्या 14 बना, जो 16 मई 2026 से लागू माना गया।")
ak = next(a for a in ch[8]["answerKey"] if a.get("block") == "ch08-timeline")
swap(ak, "en", None, "2021 Tribunals Reforms Act (several appellate tribunals abolished, their work moved to courts);",
     "2021 Tribunals Reforms Act (several appellate tribunals abolished, their work moved to courts; on 19 November "
     "2025 the Supreme Court, in Madras Bar Association v Union of India, struck down its provisions on members' "
     "tenure and conditions);")
swap(ak, "hi", None, "2021 अधिकरण सुधार अधिनियम (कई अपीलीय अधिकरण समाप्त, उनका काम न्यायालयों को);",
     "2021 अधिकरण सुधार अधिनियम (कई अपीलीय अधिकरण समाप्त, उनका काम न्यायालयों को; 19 नवंबर 2025 को "
     "मद्रास बार एसोसिएशन बनाम भारत संघ में सर्वोच्च न्यायालय ने सदस्यों के कार्यकाल और सेवा-शर्तों वाले "
     "प्रावधान रद्द किए);")
swap(ch[8], "asOf", "en", "the date the 2026 amending Act received assent; ", "")
swap(ch[8], "asOf", "en", "any judgment on the Tribunals Reforms Act, 2021.",
     "any new law on tribunals after the Supreme Court's judgment of 19 November 2025.")
swap(ch[8], "asOf", "hi", "2026 के संशोधन अधिनियम को स्वीकृति की तारीख़; ", "")
swap(ch[8], "asOf", "hi", "अधिकरण सुधार अधिनियम, 2021 पर कोई फ़ैसला।",
     "19 नवंबर 2025 के सर्वोच्च न्यायालय के फ़ैसले के बाद अधिकरणों पर कोई नया क़ानून।")

# ch09: a current GST example.
swap(ch[9], "indianExample", "en", "Use it as a dated example of cooperative federalism under Article 279A.",
     "Use it as a dated example of cooperative federalism under Article 279A. A later one: the Council's 56th meeting, "
     "on 3 September 2025, moved most goods and services to two main rates, 5% and 18%, from 22 September 2025.")
swap(ch[9], "indianExample", "hi", "इसे अनुच्छेद 279A के तहत सहकारी संघवाद के तारीख़ वाले उदाहरण की तरह लिखिए।",
     "इसे अनुच्छेद 279A के तहत सहकारी संघवाद के तारीख़ वाले उदाहरण की तरह लिखिए। बाद का एक उदाहरण: 3 सितंबर "
     "2025 की 56वीं बैठक ने 22 सितंबर 2025 से अधिकांश वस्तुओं और सेवाओं को दो मुख्य दरों, 5% और 18%, में रखा।")

# ch12: the 106th Amendment was brought into force on 16 April 2026.
swap(ch[12], "indianExample", "en",
     "The official text of 1 May 2024 still marked its date of commencement 'yet to be notified'.",
     "The Act itself was brought into force on 16 April 2026; the reservation still waits for that census and "
     "delimitation.")
swap(ch[12], "indianExample", "hi",
     "1 मई 2024 के आधिकारिक पाठ में इसके प्रारंभ की तिथि 'अभी अधिसूचित होनी है' लिखी थी।",
     "अधिनियम स्वयं 16 अप्रैल 2026 से लागू किया गया; आरक्षण अब भी उस जनगणना और परिसीमन की प्रतीक्षा में है।")
swap(ch[12], "asOf", "en", "whether the 106th Amendment has been brought into force;",
     "the census and delimitation that start the 106th Amendment's reservation;")
swap(ch[12], "asOf", "hi", "क्या 106वाँ संशोधन लागू हो गया;",
     "106वें संशोधन का आरक्षण शुरू करने वाली जनगणना और परिसीमन;")
ch[12]["sources"].append({
    "id": "s9", "name": "Ministry of Law and Justice notification under section 1(2) of the Constitution (106th Amendment) Act, 2023, as reported by LiveLaw",
    "url": "https://www.livelaw.in/top-stories/centre-brings-2023-womens-reservation-law-into-force-from-april-16-while-parliament-debates-new-amendments-530608",
    "opened": "2026-12-02", "what": "16 April 2026 appointed as the date the 106th Amendment comes into force"})

# Outcomes for every checked item (2 Dec 2026). Key = (chapter, item number from 1).
C = "checked 2 Dec 2026: correct as printed"
outcomes = {
    (1, 1): "closed: the numbers it refers to were checked item by item below",
    (1, 7): "checked 2 Dec 2026: correct; wording made exact (each House debated two days: Lok Sabha 13-14 Dec, Rajya Sabha 16-17 Dec 2024)",
    (1, 8): C + " (Lok Sabha 20 Sep, Rajya Sabha 21 Sep 2023)",
    (2, 1): C + " (Preamble wording and Articles 74(1), 75(3), 326, 368)",
    (2, 2): C + " (Dr Balram Singh v Union of India, 25 Nov 2024)",
    (2, 5): C + " (matches the official Hindi Preamble)",
    (3, 1): C + " (no change in 2026; the J&K Assembly's statehood resolution of Sep 2026 is not law)",
    (3, 3): "checked 2 Dec 2026: added that the Supreme Court listed the challenges for final hearing from 5 May 2026; no judgment found",
    (3, 8): "checked 2 Dec 2026: printed as a paraphrase, not a quote; fine",
    (4, 7): C + " (no such law has been made)",
    (4, 8): "checked 2 Dec 2026: the question is UPSC's own wording; the amendment exists (Act of 30 March 2026, in force 25 May 2026)",
    (5, 4): C + " (official key: (c), all three pairs)",
    (5, 5): "checked 2 Dec 2026: correct; added that the BNSS, 2023 replaced the CrPC from 1 July 2024",
    (6, 6): C + " (official keys: 2024 Q 94 (b); 2026 Q 58 (c), provisional key)",
    (6, 7): C + " (still pending before a larger bench)",
    (7, 1): C + " (article numbers spot-checked)",
    (7, 2): C + " (Kehar Singh was decided in Dec 1988 and reported in 1989; 1989 is the usual citation)",
    (7, 3): C + " (kept out of the text on purpose)",
    (7, 5): C + " (the 2021 Haryana v Raj Kumar reading is real but debated; kept as disputed on purpose)",
    (8, 1): C + " (article numbers spot-checked)",
    (8, 2): "checked 2 Dec 2026: assent 11 Aug 2026, Act No. 14 of 2026, effective 16 May 2026; added to the text",
    (8, 5): "checked 2 Dec 2026: added the Supreme Court's 19 Nov 2025 judgment (Madras Bar Association) striking down provisions of the 2021 Act",
    (9, 1): C + " (article numbers spot-checked)",
    (9, 4): "checked 2 Dec 2026: added the 56th meeting (3 Sep 2025; 5% and 18% from 22 Sep 2025) as a later example",
    (10, 4): C + " (ten states; the text keeps no number)",
    (11, 3): C + " (briefly multi-member in 1989-90; three members since 1 Oct 1993)",
    (11, 7): C + " (blank on purpose; the case is Lok Prahari v Union of India, 2018)",
    (12, 4): "checked 2 Dec 2026: brought into force on 16 April 2026; text, as-of note and sources updated",
}
for c in b2["chapters"]:
    done = []
    for i, f in enumerate(c["factsToCheck"], 1):
        done.append({"fact": f, "outcome": outcomes.get((c["n"], i), C)})
    c["factsChecked"] = done
    c["factsToCheck"] = []

# Syllabus Companion
def close_b1(node, outs):
    node["factsChecked"] = [{"fact": f, "outcome": o} for f, o in zip(node["factsToCheck"], outs) if o]
    node["factsToCheck"] = [f for f, o in zip(node["factsToCheck"], outs) if not o]

P = b1["parts"]
close_b1(P["syllabus-map"], [None])  # Hindi topic names vs UPSC's Hindi notice: still open
close_b1(P["pyq-counts"], [
    "checked 2 Dec 2026: a method note, true of the counts as printed",
    "checked 2 Dec 2026: 19 items a year, except 2013, 2015 and 2016 (18); the note is internal and not printed"])
close_b1(P["mains-planning"], [
    "checked 2 Dec 2026: all named items exist with the years given (FHI Jan 2025; TN v Governor Apr 2025 and the reference opinion Nov 2025; Transgender amendment Act Mar 2026; Public Examinations Act 2024; IT Rules on synthetic media notified 10 Feb 2026)",
    "checked 2 Dec 2026: correct (Articles 153-162 Governor, 163 aid and advice, 200 assent; RPA s.123)",
    "checked 2 Dec 2026: correct (Satyashodhak Samaj, 24 Sep 1873)",
    "checked 2 Dec 2026: questions match the PYQ file"])
close_b1(P["sections"], ["closed 23 Nov 2026: 100 questions confirmed"])
close_b1(b1, [
    "checked 2 Dec 2026: matches UPSC's standing instructions (black ballpoint pen; admit card and photo ID)",
    "checked 2 Dec 2026: a method note, true as printed"])

B2.write_text(json.dumps(b2, ensure_ascii=False, indent=1) + "\n")
B1.write_text(json.dumps(b1, ensure_ascii=False, indent=1) + "\n")
print("polity open:", sum(len(c["factsToCheck"]) for c in b2["chapters"]),
      "| companion open:", sum(len(n.get("factsToCheck", [])) for n in [b1, *P.values()] if isinstance(n, dict)))
