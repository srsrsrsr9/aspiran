"""Checks that the phone's token estimate (NotesPrompts.estimateTokens, mirrored in prompts.py) never runs low,
against Gemma's own tokenizer, for every piece in an index, and that the worst case still fits Chotu's engine.

Usage: python -I eval/check_budget.py INDEX.db MODEL.litertlm"""
import sys, os, sqlite3
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "pipeline"))
import prompts as P
import litert_lm

db = sqlite3.connect(sys.argv[1]); eng = litert_lm.Engine(sys.argv[2], max_num_tokens=P.ENGINE_TOKENS)
rows = [dict(zip(["title", "head", "text", "source", "date", "lang"], r)) for r in db.execute("SELECT title,head,text,source,date,lang FROM chunks")]
low = []
for c in rows:
    block = P.notes_block([c]); real = len(eng.tokenize(block)); est = P.estimate_tokens(block)
    if est < real: low.append((c["title"], c["lang"], est, real))
print(f"{len(rows)} pieces; estimate below the real count for {len(low)}")
for x in low[:10]: print("  LOW", x)
# Worst case: the four longest pieces of each language, fitted, with the longest instructions.
for lang in ("en", "hi"):
    longest = sorted((c for c in rows if c["lang"] == lang), key=lambda c: -len(c["text"]))[:4]
    fitted = P.fit(longest)
    user = P.user_other("ಅಲಿಪ್ತ ಚಳವಳಿ ಯಾವ ಶೃಂಗಸಭೆಯಲ್ಲಿ ಮತ್ತು ಯಾವಾಗ ಸ್ಥಾಪನೆಯಾಯಿತು? " * 2, "At which summit and when was the Non-Aligned Movement founded?", fitted, "Kannada")
    total = len(eng.tokenize(P.SYSTEM)) + len(eng.tokenize(user)) + 30  # + chat template
    print(f"worst case ({lang}): notes {len(eng.tokenize(P.notes_block(fitted)))} tokens, prompt {total}, "
          f"+ answer {P.MAX_ANSWER_TOKENS} = {total + P.MAX_ANSWER_TOKENS} of {P.ENGINE_TOKENS}")
    assert total + P.MAX_ANSWER_TOKENS <= P.ENGINE_TOKENS
