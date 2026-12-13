#!/usr/bin/env python3
"""Turn the Prelims trap bank (content/trap-bank/traps-<subject>.json, aspiran/trapbank@1) into six 50-question
practice sets in the mock-paper source format (content/mocks/trap-<subject>.json, upsc-pods/mock-source@1).

    python3 content/tools/trapbank_to_mocks.py

Then, as for every mock: cd server && node scripts/syllabus.mjs check, node scripts/syllabus.mjs pack <folder>,
npm run import -- <folder>. Each question's "why" lists every statement as right or wrong and ends with the trap it sets.
"""
import json, re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC, OUT = ROOT / "content" / "trap-bank", ROOT / "content" / "mocks"

TITLES = {
    "polity": ("Polity", "राजव्यवस्था"), "economy": ("Economy", "अर्थव्यवस्था"), "environment": ("Environment", "पर्यावरण"),
    "history": ("History", "इतिहास"), "geography": ("Geography", "भूगोल"), "science": ("Science", "विज्ञान"),
}
MODERN = re.compile(r"Gandhi|1857|Congress|Company|reform|Constitutional Acts|Charter|British|Governor-General|national|Swadeshi|partition|Quit India|Non-Cooperation|Civil Disobedience", re.I)


def nodes(subject, topic):
    t = topic.lower()
    if subject == "polity":
        gs = ("gs2-3" if "parliament" in t else "gs2-2" if "federal" in t or "local" in t else
              "gs2-4" if any(k in t for k in ("president", "prime minister", "judiciary")) else
              "gs2-5" if "election" in t else "gs2-6" if "bodies" in t else "gs2-1")
        return ["pre-4", gs]
    if subject == "economy":
        gs = ("gs3-2" if any(k in t for k in ("tax", "budget", "fiscal")) else "gs3-3" if "agricult" in t else
              "gs3-4" if "industry" in t else "gs3-1")
        return ["pre-5", gs]
    if subject == "environment": return ["pre-6", "gs3-6"]
    if subject == "geography": return ["pre-3", "gs1-7"]
    if subject == "science": return ["pre-7", "gs3-5"]
    if subject == "history": return ["pre-2", "gs1-2" if MODERN.search(topic) else "gs1-1"]
    raise SystemExit(f"unknown subject {subject}")


def fmt(q):
    s = json.dumps(q["en"])
    return "statement-i-ii" if "Statement-I" in s else "how-many" if q["en"]["question"].startswith("How many") else "statement-code"


strip = lambda o: re.sub(r"^\s*\([a-d]\)\s*", "", o)


def why(q, lang):
    lines = [f"{w['n']}. {w[lang]}" for w in q["why"]]
    lines.append(("The trap: " if lang == "en" else "जाल: ") + q["trap"][lang])
    return "\n".join(lines)


def convert(path):
    d = json.loads(path.read_text())
    subject = d["subject"]; en, hi = TITLES[subject]
    qs = []
    for q in d["questions"]:
        qs.append({
            "topic": q["topic"], "nodes": nodes(subject, q["topic"]), "format": fmt(q), "difficulty": "medium",
            "q": q["en"]["stem"], "statements": q["en"]["statements"], "ask": q["en"]["question"],
            "options": [strip(o) for o in q["en"]["options"]], "answerIndex": q["answerIndex"], "why": why(q, "en"),
            "hi": {"q": q["hi"]["stem"], "statements": q["hi"]["statements"], "ask": q["hi"]["question"],
                   "options": [strip(o) for o in q["hi"]["options"]], "why": why(q, "hi")},
            **({"verify": q["checkFlag"]} if q.get("checkFlag") else {}),
            "trapType": q["trapType"], "sourceId": q["id"],
        })
    return {
        "schema": "upsc-pods/mock-source@1", "id": f"trap-{subject}",
        "title": f"Prelims traps: {en}", "hi": {"title": f"प्रीलिम्स के जाल: {hi}"},
        "paper": "prelims-gs1", "section": "Trap set", "minutes": 60, "marking": {"right": 2, "wrong": -0.66, "blank": 0},
        "note": f"50 original {en.lower()} questions built around the traps UPSC sets: swapped institutions, reversed causes, "
                "half-true statements, extreme words. Each answer explains every statement and names the trap.",
        "sources": ["NCERT textbooks (Classes VI to XII)", "Constitution of India (legislative.gov.in)", "PIB, PRS and ministry websites"],
        "verify": f"Check every answer. Facts as of {d['asOf']}; open items are in content/trap-bank/TO-CHECK.md.",
        "questions": qs,
    }


if __name__ == "__main__":
    for p in sorted(SRC.glob("traps-*.json")):
        m = convert(p); out = OUT / f"{m['id']}.json"
        out.write_text(json.dumps(m, ensure_ascii=False, indent=1) + "\n")
        print(f"{out.relative_to(ROOT)}: {len(m['questions'])} questions")
