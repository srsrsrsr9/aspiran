"""Everyday Hindi for Aspiran marketing (style guide: content/style/hindi-everyday.md, 11 Dec 2026).

  import hindi_style as hs
  hs.rewrite(text, style="A")   # A: आप, relaxed (website, app, Telegram, WhatsApp, Facebook, X, Quora)
  hs.rewrite(text, style="B")   # B: closer to street, तुम imperatives where a sentence has no आप (Instagram, Reels, Shorts)
  hs.formal_words(text)         # the formal words still in it, each with the everyday word to use

Study notes keep their exam Hindi: run this on marketing text only.
The swap list lives in content/style/hindi-swaps.json, so the admin and the generators share one list.
"""
import json, os, re

HERE = os.path.dirname(os.path.abspath(__file__))
SWAPS = json.load(open(os.path.join(HERE, "..", "..", "content", "style", "hindi-swaps.json"), encoding="utf-8"))

L = "[ऀ-ॣ०-ॿ]"            # a Devanagari letter (not the danda ।)
WORD = lambda w: r"(?<![ऀ-ॣ०-ॿ#])" + re.escape(w) + r"(?![ऀ-ॣ०-ॿ])"

NOT_VERBS = set(SWAPS["not_imperatives"])
SPECIAL_A = {"कीजिए": "करें", "दीजिए": "दें", "लीजिए": "लें", "पीजिए": "पिएँ"}
SPECIAL_B = {"कीजिए": "करो", "दीजिए": "दो", "लीजिए": "लो", "पीजिए": "पियो"}
YOU = re.compile(r"(?<!" + L + r")आप(?:का|की|के|को|ने|से|में|ही)?(?!" + L + r")")
IMP = re.compile(r"(?<![ऀ-ॣ०-ॿ#])" + L + r"+?(?:िए|इए)(?!" + L + r")")


def _imp(w, style):
  if w in NOT_VERBS:
    return w
  sp = (SPECIAL_B if style == "B" else SPECIAL_A).get(w)
  if sp:
    return sp
  if w.endswith("ाइए"):
    return w[:-2] + ("ओ" if style == "B" else "एँ")    # बताइए -> बताएँ / बताओ
  if w.endswith("िए") and len(w) > 3:
    return w[:-2] + ("ो" if style == "B" else "ें")    # पढ़िए -> पढ़ें / पढ़ो
  return w


def imperatives(text, style="A"):
  """Polite -इए imperatives become -ें (A). In B, a sentence with no आप gets -ो instead."""
  out = []
  for part in re.split(r"([।?!\n]+)", text):
    s = "B" if style == "B" and not YOU.search(part) else "A"
    # "पढ़िए मत" -> "मत पढ़ें"
    part = re.sub(r"(?<!" + L + r")(" + L + r"+?(?:िए|इए)) मत(?!" + L + r")",
                  lambda m: "मत " + _imp(m.group(1), s) if _imp(m.group(1), s) != m.group(1) else m.group(0), part)
    out.append(IMP.sub(lambda m: _imp(m.group(0), s), part))
  return "".join(out)


def words(text, roman=True):
  for a, b in SWAPS["replace"].items():
    text = re.sub(WORD(a), b, text)
  if roman:
    for a, b in SWAPS["roman"].items():
      text = re.sub(WORD(a), b, text)
    text = re.sub(r"(?<!" + L + r")(एक|का|हर|इस|उस|यह|वह|पहला|अगला|कोई) cards\b", r"\1 card", text)
    # a sentence that now starts with an English word starts with a capital
    text = re.sub(r"(^|[।?!]\s+|\n)([a-z])", lambda m: m.group(1) + m.group(2).upper(), text)
  return text


def rewrite(text, style="A", roman=True):
  if not text or not re.search(L, text):
    return text
  return words(imperatives(text, style), roman)


def formal_words(text):
  hits = []
  for a, b in {**SWAPS["replace"], **SWAPS["flag"]}.items():
    if re.search(WORD(a), text or ""):
      hits.append((a, b))
  return hits
