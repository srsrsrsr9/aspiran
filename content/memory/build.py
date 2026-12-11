#!/usr/bin/env python3
"""Builds Memory tricks (server/public/app/memory.js) from the plain-text sources in content/memory/*.txt.

Writes server/public/app/memory/tricks.json. Run from anywhere:
    python3 content/memory/build.py

Each trick is a block. It starts with a header line, then `key: value` lines. Every text key has a Hindi twin with
`.hi` added (title.hi, cues.hi...). Hindi is written in Hindi, never English initials or a word-for-word translation.
Lists are separated by ' ; '. Blank lines and lines starting with // are ignored.

    # trick-id | syllabus node or - | kind [| calm]

Kinds and their keys (all need title):
    hook     ask, cues (cue = item ; ...), hook (the phrase; every cue appears in it, in order), picture, facts?
    peg      ask, pegs (number = fact = picture ; ...), facts?
    palace   ask, place, stops (stop = item = picture ; ...), facts?
    story    ask, story (text with [cue>item] marks, in order), facts?
    apart    a, b, key (the line that splits them), items (statement>1 or >2 ; ...)
    why      fact, step (repeat the key: Question? || *right | wrong | wrong), chain
    blank    ask, points (key points ; ...)
    explain  ask, points, jargon (words a 13-year-old wouldn't know ; ...), model (a simple model explanation)
    frame    question, hook, cues (cue = dimension ; ...), dims (*right = note ; wrong ; ...)

Calm (disasters, tragedies): no silly picture or story, no chime or burst at the end.
"""
import json, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "..", "server", "public", "app", "memory")
NEEDS = {
    "hook": ["ask", "cues", "hook", "picture"],
    "peg": ["ask", "pegs"],
    "palace": ["ask", "place", "stops"],
    "story": ["ask", "story"],
    "apart": ["a", "b", "key", "items"],
    "why": ["fact", "step", "chain"],
    "blank": ["ask", "points"],
    "explain": ["ask", "points", "jargon", "model"],
    "frame": ["question", "hook", "cues", "dims"],
}
OPTIONAL = {"facts"}
DEVANAGARI = re.compile(r"[ऀ-ॿ]")
NODE = re.compile(r"^(pre|csat|gs[1-4]|essay)-\d+$")


def fail(where, msg):
    sys.exit(f"{where}: {msg}")


def split(v, sep=" ; "):
    return [x.strip() for x in v.split(sep) if x.strip()]


def eqs(v, n, where, what):
    out = []
    for x in split(v):
        p = [y.strip() for y in x.split(" = ")]
        if len(p) != n or not all(p):
            fail(where, f"{what}: each entry needs {n} parts joined by ' = ': {x!r}")
        out.append(p)
    return out


def cues_in_order(cues, hook, where):
    """Every cue appears in the hook, in order (letters or words). Returns [start, end] spans for highlighting."""
    at, spans = 0, []
    for c, _ in cues:
        i = hook.find(c, at)
        if i < 0:
            fail(where, f"cue {c!r} not found in the hook {hook!r} after position {at}")
        spans.append([i, i + len(c)])
        at = i + len(c)
    return spans


def lang_part(raw, kind, where, hi):
    """One language's version of a trick, checked."""
    g = lambda k: raw.get(k + (".hi" if hi else ""))
    tag = f"{where} ({'hi' if hi else 'en'})"
    for k in NEEDS[kind] + ["title"]:
        if not g(k):
            fail(tag, f"missing {k}{'.hi' if hi else ''}")
    t = {"title": g("title")}
    if hi:
        # Hindi must be Hindi: the title and the main text carry Devanagari.
        main = {"hook": "hook", "frame": "hook", "peg": "pegs", "palace": "stops", "story": "story", "apart": "key", "why": "fact", "blank": "points", "explain": "model"}[kind]
        if not DEVANAGARI.search(g("title")) or not DEVANAGARI.search(g(main)):
            fail(tag, f"title.hi and {main}.hi must be written in Hindi")
    if g("facts"):
        t["facts"] = split(g("facts"))
    if kind in ("hook", "frame"):
        cues = eqs(g("cues"), 2, tag, "cues")
        if len(cues) < 3:
            fail(tag, "a hook needs 3+ cues")
        t.update({"hook": g("hook"), "cues": cues, "spans": cues_in_order(cues, g("hook"), tag)})
        if kind == "hook":
            t.update({"ask": g("ask"), "picture": g("picture")})
            if len({c[1] for c in cues}) != len(cues):
                fail(tag, "items must be unique")
        else:
            dims = []
            for x in split(g("dims")):
                right = x.startswith("*")
                name, _, note = x.lstrip("*").partition(" = ")
                dims.append([name.strip(), note.strip(), right])
            if sum(d[2] for d in dims) < 3 or sum(not d[2] for d in dims) < 1:
                fail(tag, "dims needs 3+ *right and 1+ wrong")
            t.update({"question": g("question"), "dims": dims})
    elif kind == "peg":
        pegs = eqs(g("pegs"), 3, tag, "pegs")
        if len(pegs) < 3:
            fail(tag, "peg needs 3+ pegs")
        t.update({"ask": g("ask"), "pegs": pegs})
    elif kind == "palace":
        stops = eqs(g("stops"), 3, tag, "stops")
        if len(stops) < 4:
            fail(tag, "a palace needs 4+ stops")
        t.update({"ask": g("ask"), "place": g("place"), "stops": stops})
    elif kind == "story":
        s = g("story")
        marks = re.findall(r"\[([^\]>]+)>([^\]]+)\]", s)
        if len(marks) < 3 or s.count("[") != len(marks):
            fail(tag, "story needs 3+ [cue>item] marks, all well formed")
        # Plain parts between marks, so the player can rebuild the text: [text, [cue, item], text, ...]
        parts, at = [], 0
        for m in re.finditer(r"\[([^\]>]+)>([^\]]+)\]", s):
            parts.append(s[at:m.start()])
            parts.append([m.group(1).strip(), m.group(2).strip()])
            at = m.end()
        parts.append(s[at:])
        t.update({"ask": g("ask"), "story": parts})
    elif kind == "apart":
        items = []
        for x in split(g("items")):
            txt, _, k = x.rpartition(">")
            if k.strip() not in ("1", "2") or not txt.strip():
                fail(tag, f"bad item {x!r}")
            items.append([txt.strip(), int(k) - 1])
        if len(items) < 4 or {i[1] for i in items} != {0, 1}:
            fail(tag, "apart needs 4+ items in both groups")
        t.update({"a": g("a"), "b": g("b"), "key": g("key"), "items": items})
    elif kind == "why":
        steps = []
        for st in g("step"):
            q, _, o = st.partition(" || ")
            opts = [x.strip() for x in o.split(" | ")]
            stars = [i for i, x in enumerate(opts) if x.startswith("*")]
            if not q.strip() or len(opts) < 2 or len(stars) != 1:
                fail(tag, f"step needs 'Question? || *right | wrong': {st[:50]!r}")
            steps.append({"q": q.strip(), "o": [x.lstrip("*").strip() for x in opts], "a": stars[0]})
        if len(steps) < 2:
            fail(tag, "a why chain needs 2+ steps")
        t.update({"fact": g("fact"), "steps": steps, "chain": g("chain")})
    elif kind in ("blank", "explain"):
        pts = split(g("points"))
        if len(pts) < 3:
            fail(tag, "needs 3+ points")
        t.update({"ask": g("ask"), "points": pts})
        if kind == "explain":
            t.update({"jargon": split(g("jargon")), "model": g("model")})
    return t


def main():
    tricks, seen, raw, cur = [], set(), None, None

    def close():
        if not cur:
            return
        tid, node, kind, calm, where = cur
        en, hi = lang_part(raw, kind, where, False), lang_part(raw, kind, where, True)
        if kind == "why" and len(en["steps"]) != len(hi["steps"]):
            fail(where, "English and Hindi need the same number of steps")
        if kind in ("hook", "frame", "peg", "palace") and len(en.get("cues") or en.get("pegs") or en.get("stops")) != len(hi.get("cues") or hi.get("pegs") or hi.get("stops")):
            fail(where, "English and Hindi need the same number of items")
        if kind == "hook" and en["hook"] == hi["hook"]:
            fail(where, "the Hindi hook must be its own phrase, not the English one")
        t = {"id": tid, "k": kind, "n": node, "en": en, "hi": hi}
        if calm:
            t["calm"] = True
        tricks.append(t)

    files = sorted(f for f in os.listdir(HERE) if f.endswith(".txt"))
    for f in files:
        for n, line in enumerate(open(os.path.join(HERE, f), encoding="utf-8"), 1):
            line = line.strip()
            where = f"{f}:{n}"
            if not line or line.startswith("//"):
                continue
            if line.startswith("# "):
                close()
                tid, node, kind, *flags = [x.strip() for x in line[2:].split(" | ")]
                if tid in seen:
                    fail(where, f"duplicate id {tid}")
                if kind not in NEEDS:
                    fail(where, f"unknown kind {kind!r}")
                if node != "-" and not NODE.match(node):
                    fail(where, f"bad syllabus node {node!r}")
                seen.add(tid)
                cur, raw = (tid, None if node == "-" else node, kind, "calm" in flags, where), {}
                continue
            key, sep, val = line.partition(": ")
            key = key.strip()
            base = key[:-3] if key.endswith(".hi") else key
            if not sep or cur is None or base not in set(NEEDS[cur[2]]) | OPTIONAL | {"title"}:
                fail(where, f"unexpected line {line[:50]!r}")
            if base == "step":
                raw.setdefault(key, []).append(val.strip())
            elif key in raw:
                fail(where, f"{key} given twice")
            else:
                raw[key] = val.strip()
    close()
    os.makedirs(OUT, exist_ok=True)
    out = {"v": 1, "tricks": tricks}
    json.dump(out, open(os.path.join(OUT, "tricks.json"), "w", encoding="utf-8"), ensure_ascii=False, separators=(",", ":"))
    by = {}
    for t in tricks:
        by[t["k"]] = by.get(t["k"], 0) + 1
    print(f"{len(tricks)} tricks: " + ", ".join(f"{k} {v}" for k, v in by.items()))


if __name__ == "__main__":
    main()
