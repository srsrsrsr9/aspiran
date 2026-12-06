"""Prompts for Chotu's Prep answers from the notes. Keep in sync with
android/app/src/main/java/com/upscpods/app/data/notes/NotesPrompts.kt (the phone), which these mirror exactly,
including the notes budget: Chotu's engine holds 2048 tokens for prompt and answer together."""
import math

MASCOT = "Chotu"  # Brand.MASCOT_SHORT
SYSTEM = (f"You are {MASCOT}, the study buddy in a UPSC preparation app. Answer ONLY from the NOTES given below. "
"If the notes do not contain the answer, reply only with the not-found sentence given in the instructions and stop. "
"Never use outside knowledge and never guess current figures. When the notes give an old and a new figure, give the new one. "
"Be concise and exam-oriented: 2 to 5 sentences or bullet points, keep exact dates, article numbers and names from the notes. "
"End with: Source: <note title>.")
NOT_FOUND_EN = "This is not in your Aspiran notes."
NOT_FOUND_HI = "यह आपके Aspiran नोट्स में नहीं है।"
TRANSLATOR_SYSTEM = "You are a precise translator."
TRANSLATE = "Translate this UPSC study question into English. Output only the English question.\n\n{q}"

ENGINE_TOKENS = 2048        # Chotu's EngineConfig maxNumTokens
MAX_CHUNKS = 4
NOTES_BUDGET = 1400
MAX_ANSWER_TOKENS = 256
MAX_TRANSLATION_TOKENS = 80


def estimate_tokens(s):
    """A high estimate of Gemma tokens (never below the real count on any piece of the notes; eval/check_budget.py):
    digits 1 each, Latin letters and spaces 0.30, other punctuation 0.60, Devanagari 0.45, other scripts 0.55."""
    t = 0.0
    for ch in s:
        o = ord(ch)
        if "0" <= ch <= "9": t += 1.0
        elif o < 0x0900: t += 0.30 if (ch.isalpha() or ch == " ") else 0.60
        elif o <= 0x097F: t += 0.45
        else: t += 0.55
    return math.ceil(t) + 4


def label(c):
    s = c["title"] + " — " + c["head"]
    if c.get("source", "aspiran-notes") != "aspiran-notes":
        s += f" ({c['source']}, {c.get('date', '')})"
    return s


def trim_to(text, tokens):
    if estimate_tokens(text) <= tokens:
        return text
    lo, hi = 0, len(text)
    while lo < hi:
        mid = (lo + hi + 1) // 2
        if estimate_tokens(text[:mid]) + 1 <= tokens: lo = mid
        else: hi = mid - 1
    cut = text[:lo]
    end = max(cut.rfind("\n"), cut.rfind(". "), cut.rfind("। "), cut.rfind("।"))
    body = cut[:end + 1] if end >= len(cut) // 2 else cut
    return body.rstrip() + "…"


def fit(chunks, budget=NOTES_BUDGET):
    picked = chunks[:MAX_CHUNKS]
    left = budget; out = []
    for i, c in enumerate(picked):
        share = left // (len(picked) - i)
        head = estimate_tokens(f"[{i + 1}] {label(c)}\n") + 2
        room = share - head
        if room < 40:
            continue
        text = trim_to(c["text"], room)
        left -= head + estimate_tokens(text)
        out.append({**c, "text": text})
    return out


def notes_block(chunks):
    return "\n\n".join(f"[{i + 1}] {label(c)}\n{c['text']}" for i, c in enumerate(chunks))


def user_en_hi(q, chunks, script):
    if script == "Devanagari":
        lang = f"The question is in Hindi. Write the whole answer in Hindi (Devanagari). Not-found sentence: \"{NOT_FOUND_HI}\""
    else:
        lang = f"The question is in English. Write the whole answer in English only, even if some notes are in Hindi. Not-found sentence: \"{NOT_FOUND_EN}\""
    return f"NOTES:\n{notes_block(chunks)}\n\nINSTRUCTIONS: {lang}\n\nQUESTION: {q}"


def user_other(q, q_en, chunks, lang):
    return (f"NOTES:\n{notes_block(chunks)}\n\nINSTRUCTIONS: The student asked in {lang}. Answer in {lang} ({lang} script), in 1 to 3 short sentences, "
            f"using only facts stated in the notes. Do not add any detail that is not needed to answer. Write proper names and terms in {lang} script followed by the English name in brackets, e.g. Belgrade → in {lang} script (Belgrade). "
            f"If the notes do not answer it, say \"{NOT_FOUND_EN}\" in {lang}.\n\n"
            f"QUESTION ({lang}): {q}\nQUESTION (English): {q_en}")
