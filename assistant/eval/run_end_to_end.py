"""End-to-end check of a notes index + Gemma, the same flow as Chotu's Prep answers on the phone
(data/notes + Chotu.prepareNotes/streamNotes): search, trim the notes to fit, answer at temperature 0, all inside
Chotu's 2048-token engine. Records each prompt's real token count, so an overflow shows up.

Usage: python -I eval/run_end_to_end.py INDEX.db MODEL.litertlm QUESTIONS.json OUT.json"""
import sys, os, json, time, re
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "pipeline"))
from reference_search import Index, detect_script, looks_hinglish
import prompts as P
import litert_lm

LANG_OF = {"Marathi": "Marathi", "Tamil": "Tamil", "Telugu": "Telugu", "Bengali": "Bengali", "Gujarati": "Gujarati",
           "Kannada": "Kannada", "Malayalam": "Malayalam", "Punjabi": "Punjabi", "Odia": "Odia"}


def main(index, model, qfile, out):
    I = Index(index)
    eng = litert_lm.Engine(model, backend=litert_lm.Backend.CPU(), max_num_tokens=P.ENGINE_TOKENS)

    def gen(user, system, n):
        c = eng.create_conversation(system_message=system, sampler_config=litert_lm.SamplerConfig(top_k=1, temperature=0.0, seed=1), max_output_tokens=n)
        m = c.send_message(user); used = getattr(c, "token_count", None); used = used() if callable(used) else used; c.close()
        return (m.text if hasattr(m, "text") else str(m)).strip(), used

    res = []
    for q in json.load(open(qfile, encoding="utf-8")):
        t0 = time.time(); s = detect_script(q["q"])
        hinglish = s == "Latin" and looks_hinglish(q["q"])
        if s in LANG_OF or hinglish:
            q_en, _ = gen(P.TRANSLATE.format(q=q["q"]), P.TRANSLATOR_SYSTEM, P.MAX_TRANSLATION_TOKENS)
            q_en = next((l.strip() for l in q_en.splitlines() if l.strip()), "")
            ch = P.fit(I.search(q_en, 4, "en", asked=q["q"]))
            lang = "Hinglish (romanised Hindi in Latin letters)" if hinglish else LANG_OF[s]
            user = P.user_other(q["q"], q_en, ch, lang)
        else:
            ch = P.fit(I.search(q["q"], 4, "hi" if s == "Devanagari" else "en"))
            user = P.user_en_hi(q["q"], ch, s)
        prompt_tokens = len(eng.tokenize(P.SYSTEM)) + len(eng.tokenize(user))
        try:
            a, used = gen(user, P.SYSTEM, P.MAX_ANSWER_TOKENS)
        except Exception as e:  # an overflow of the 2048-token engine lands here
            a, used = f"ERROR: {e}", None
        res.append(dict(id=q["id"], answer=a, secs=round(time.time() - t0, 1), prompt_tokens=prompt_tokens, conversation_tokens=used,
                        notes_estimate=P.estimate_tokens(P.notes_block(ch)), retrieved=[c["note"] + ":" + c["lang"] for c in ch]))
        print(q["id"], res[-1]["secs"], prompt_tokens, a[:100].replace("\n", " "), flush=True)
        json.dump(res, open(out, "w"), ensure_ascii=False, indent=1)


if __name__ == "__main__":
    main(*sys.argv[1:5])
