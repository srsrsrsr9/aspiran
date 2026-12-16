"""Small helpers to author aspiran/workbook@1 chapters in Python instead of raw JSON."""

def L(en, hi): return {"en": en, "hi": hi}

def opener(cid, title, will, wwk, lines=6):
    return {"id": f"{cid}-opener", "type": "opener", "tone": "NEUTRAL",
            "en": {"title": title[0], "youWillBeAbleTo": will[0], "writeWhatYouKnow": wwk[0], "lines": lines},
            "hi": {"title": title[1], "youWillBeAbleTo": will[1], "writeWhatYouKnow": wwk[1], "lines": lines}}

def fillin(bid, title, text, key):
    """key: list of (en, hi) in gap order."""
    return {"id": bid, "type": "fillin", "tone": "NEUTRAL",
            "en": {"title": title[0], "text": text[0]}, "hi": {"title": title[1], "text": text[1]},
            "key": [{"n": i, "en": k[0], "hi": k[1]} for i, k in enumerate(key, 1)]}

def diagram(bid, en, hi, key):
    return {"id": bid, "type": "diagram", "tone": "NEUTRAL", "en": en, "hi": hi, "_key": key}

def own_words(bid, terms, prompt=("Explain each in one line, as you would to a friend",
                                  "हर एक को एक पंक्ति में ऐसे समझाइए जैसे किसी दोस्त को समझा रहे हों")):
    return {"id": bid, "type": "own-words", "tone": "NEUTRAL",
            "en": {"title": "Say it in your own words", "terms": terms[0], "prompt": prompt[0]},
            "hi": {"title": "अपने शब्दों में कहिए", "terms": terms[1], "prompt": prompt[1]}}

def table_block(bid, typ, title, task, bank, columns, rows, key):
    """rows: list of (en_row, hi_row); each row a list of cells ('' for blanks)."""
    out = {"id": bid, "type": typ, "tone": "NEUTRAL", "_key": key}
    for i, lang in enumerate(("en", "hi")):
        out[lang] = {"title": title[i], "task": task[i], "items": [r[i][0] for r in rows], "wordBank": bank[i],
                     "table": {"columns": columns[i], "rows": [r[i] for r in rows]}}
    return out

def recall(bid, qs, key, title=("Close the book and answer", "किताब बंद कीजिए और जवाब दीजिए")):
    return {"id": bid, "type": "recall", "tone": "NEUTRAL",
            "en": {"title": title[0], "questions": qs[0]}, "hi": {"title": title[1], "questions": qs[1]}, "_key": key}

def q(qid, stem, options, answer, because, statements=None):
    """stem/options/because are (en, hi) pairs; statements optional (en_list, hi_list)."""
    en = {"stem": stem[0], "options": options[0]}; hi = {"stem": stem[1], "options": options[1]}
    if statements: en["statements"], hi["statements"] = statements
    return {"id": qid, "en": en, "hi": hi, "answerIndex": answer, "isPYQ": False,
            "because": [{"en": b[0], "hi": b[1]} for b in because]}

def upsc(bid, questions):
    return {"id": bid, "type": "upsc", "tone": "NEUTRAL",
            "en": {"title": "UPSC-style practice (original questions)"},
            "hi": {"title": "UPSC जैसे अभ्यास प्रश्न (मौलिक प्रश्न)"}, "questions": questions}

def mains(bid, marks, words, question, plan, check, miss, example):
    return {"id": bid, "type": "mains", "tone": "NEUTRAL",
            "pyq": {"id": "original", "n": "", "marks": marks, "words": words},
            "en": {"question": question[0], "planningBox": plan[0], "selfCheck": check[0],
                   "whatMostAnswersMiss": miss[0], "indianExample": example[0]},
            "hi": {"question": question[1], "planningBox": plan[1], "selfCheck": check[1],
                   "whatMostAnswersMiss": miss[1], "indianExample": example[1]}}

def newslog(bid, title, prompts, rows=6):
    return {"id": bid, "type": "newslog", "tone": "NEUTRAL",
            "en": {"title": title[0], "prompts": prompts[0], "rows": rows},
            "hi": {"title": title[1], "prompts": prompts[1], "rows": rows}}

CLOSE = L("Go back to your opener page. Read what you wrote before you started. Add, in a different colour, the three things you now know that you did not. Then shade the 'after' circle. Come back in a month, try the recall page again with the key covered, and shade the last circle.",
          "अपने शुरुआती पन्ने पर लौटिए। शुरू करने से पहले जो लिखा था, उसे पढ़िए। दूसरे रंग से वे तीन बातें जोड़िए जो अब आप जानते हैं और पहले नहीं जानते थे। फिर 'बाद में' वाला गोला भरिए। एक महीने बाद लौटिए, key ढककर recall वाला पन्ना फिर से कीजिए, और आख़िरी गोला भरिए।")

def close(cid):
    return {"id": f"{cid}-close", "type": "close", "tone": "NEUTRAL", "en": {"text": CLOSE["en"]}, "hi": {"text": CLOSE["hi"]}}

def chapter(book, n, title, nodes, read_first, blocks, usual, example, sources, facts_to_check, as_of):
    cid = f"ch{n:02d}"
    key = []
    for b in blocks:
        if b["type"] == "fillin":
            key.append({"block": b["id"], "en": "; ".join(f"{k['n']} {k['en']}" for k in b["key"]) + ".",
                        "hi": "; ".join(f"{k['n']} {k['hi']}" for k in b["key"]) + "।"})
        elif "_key" in b:
            k = b.pop("_key"); key.append({"block": b["id"], "en": k[0], "hi": k[1]})
    return {"id": f"wb-{book}-{cid}", "book": book, "n": n, "title": {"en": title[0], "hi": title[1]},
            "nodes": nodes, "tone": "NEUTRAL", "pages": 10, "qr": f"{{{{qr:wb-{book}-{cid}}}}}",
            "readFirst": {"en": read_first[0], "hi": read_first[1]},
            "confidence": {"en": "How sure do I feel about this chapter? Shade a circle (only you see this).",
                           "hi": "इस अध्याय पर आपका भरोसा कितना है? एक गोला भरिए (इसे सिर्फ़ आप देखते हैं)।",
                           "circles": ["before", "after", "a month later"]},
            "blocks": blocks, "answerKey": key,
            "usualMistake": {"en": usual[0], "hi": usual[1]},
            "indianExample": {"en": example[0], "hi": example[1], "source": example[2]},
            "pastQuestions": [], "asOf": {"en": as_of[0], "hi": as_of[1]},
            "sources": sources, "factsToCheck": facts_to_check, "version": 1, "review": {"status": "draft"}, "factsChecked": []}
