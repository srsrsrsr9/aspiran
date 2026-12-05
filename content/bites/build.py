#!/usr/bin/env python3
"""Builds the web app's revision bites from the plain-text sources in content/bites/*.txt.

Writes server/public/app/bites/<subject>.json (one per subject) and index.json. Run from anywhere:
    python3 content/bites/build.py

Source format (one round per line; ' || ' separates parts; blank lines and lines starting with // are ignored):

    @subject gs2 | GS2: Polity | gs | One-line lead shown on the subject page
    # gs2-basic | gs2-1 | Basic structure in a minute        (bite id | syllabus node or - | title [| calm])
    tf: Statement || T || why                                (T or F)
    mcq: Question || wrong | *right | wrong || why           (* marks the answer)
    fill: Text with ___ gap || *right | wrong | wrong || why
    spot: Prompt (may be empty) || A sentence with one [wrong>right] word || why
    match: Prompt || left = right ; left = right ; ... || why
    sort: Prompt || Bucket A | Bucket B || item>1 ; item>2 ; ... || why
    order: Prompt || first ; second ; third ... || why
    flip: Front || Back
Groups: gs, optional, literature.
"""
import json, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "..", "server", "public", "app", "bites")
KINDS = {"tf", "mcq", "fill", "spot", "match", "sort", "order", "flip"}


def fail(where, msg):
    sys.exit(f"{where}: {msg}")


def opts(part, where):
    o = [x.strip() for x in part.split(" | ")]
    stars = [i for i, x in enumerate(o) if x.startswith("*")]
    if len(stars) != 1:
        fail(where, "needs exactly one *answer")
    o = [x.lstrip("*").strip() for x in o]
    if len(o) < 2 or any(not x for x in o):
        fail(where, "empty option")
    return o, stars[0]


def round_of(kind, parts, where):
    w = parts[-1] if len(parts) > {"tf": 2, "mcq": 2, "fill": 2, "spot": 2, "match": 2, "sort": 3, "order": 2, "flip": 2}[kind] else ""
    if kind == "tf":
        if parts[1] not in ("T", "F"):
            fail(where, "tf answer must be T or F")
        return {"k": "tf", "q": parts[0], "a": parts[1] == "T", "w": w}
    if kind in ("mcq", "fill"):
        o, a = opts(parts[1], where)
        if kind == "fill" and parts[0].count("___") != 1:
            fail(where, "fill needs one ___")
        return {"k": kind, "q": parts[0], "o": o, "a": a, "w": w}
    if kind == "spot":
        m = re.search(r"\[([^\]>]+)>([^\]]+)\]", parts[1])
        if not m or parts[1].count("[") != 1:
            fail(where, "spot needs one [wrong>right]")
        before, after = parts[1][: m.start()].split(), parts[1][m.end():].split()
        s = [[x] for x in before] + [[m.group(1).strip(), m.group(2).strip()]] + [[x] for x in after]
        return {"k": "spot", "q": parts[0], "s": s, "w": w}
    if kind == "match":
        p = [[y.strip() for y in x.split(" = ", 1)] for x in parts[1].split(" ; ")]
        if len(p) < 3 or any(len(x) != 2 or not all(x) for x in p):
            fail(where, "match needs 3+ 'a = b' pairs")
        if len({x[1] for x in p}) != len(p) or len({x[0] for x in p}) != len(p):
            fail(where, "match sides must be unique")
        return {"k": "match", "q": parts[0], "p": p, "w": w}
    if kind == "sort":
        b = [x.strip() for x in parts[1].split(" | ")]
        if len(b) != 2:
            fail(where, "sort needs two buckets")
        items = []
        for x in parts[2].split(" ; "):
            t, _, k = x.rpartition(">")
            if k.strip() not in ("1", "2") or not t.strip():
                fail(where, f"bad sort item {x!r}")
            items.append([t.strip(), int(k) - 1])
        if len(items) < 4:
            fail(where, "sort needs 4+ items")
        return {"k": "sort", "q": parts[0], "b": b, "i": items, "w": w}
    if kind == "order":
        i = [x.strip() for x in parts[1].split(" ; ")]
        if len(i) < 3:
            fail(where, "order needs 3+ items")
        return {"k": "order", "q": parts[0], "i": i, "w": w}
    if kind == "flip":
        return {"k": "flip", "q": parts[0], "a": parts[1], "w": ""}


def main():
    subjects, bites, seen = {}, [], set()
    cur_s = cur = None
    files = sorted(f for f in os.listdir(HERE) if f.endswith(".txt"))
    for f in files:
        for n, line in enumerate(open(os.path.join(HERE, f), encoding="utf-8"), 1):
            line = line.strip()
            where = f"{f}:{n}"
            if not line or line.startswith("//"):
                continue
            if line.startswith("@subject "):
                sid, name, group, *lead = [x.strip() for x in line[9:].split(" | ")]
                if group not in ("gs", "optional", "literature"):
                    fail(where, "bad group")
                subjects.setdefault(sid, {"id": sid, "name": name, "group": group, "lead": lead[0] if lead else ""})
                cur_s = sid
                continue
            if line.startswith("# "):
                bid, node, title, *flags = [x.strip() for x in line[2:].split(" | ")]
                if bid in seen:
                    fail(where, f"duplicate bite id {bid}")
                if not cur_s:
                    fail(where, "bite before @subject")
                seen.add(bid)
                cur = {"id": bid, "s": cur_s, "n": None if node == "-" else node, "t": title, "rounds": []}
                if "calm" in flags:  # serious subjects (disasters, tragedies): no chime, burst or medal
                    cur["calm"] = True
                bites.append(cur)
                continue
            kind, _, rest = line.partition(":")
            kind = kind.strip()
            if kind not in KINDS or cur is None:
                fail(where, f"unknown line {line[:40]!r}")
            parts = [x.strip() for x in rest.split(" || ")]
            cur["rounds"].append(round_of(kind, parts, where))
    for b in bites:
        if not 3 <= len(b["rounds"]) <= 8:
            fail(b["id"], f"{len(b['rounds'])} rounds (3 to 8)")
    os.makedirs(OUT, exist_ok=True)
    for old in os.listdir(OUT):
        if old.endswith(".json"):
            os.remove(os.path.join(OUT, old))
    order = {"gs": 0, "optional": 1, "literature": 2}
    subs = sorted(subjects.values(), key=lambda s: (order[s["group"]], list(subjects).index(s["id"]) if s["group"] == "gs" else s["name"]))
    for s in subs:
        mine = [b for b in bites if b["s"] == s["id"]]
        json.dump({"subject": s["id"], "bites": mine}, open(os.path.join(OUT, s["id"] + ".json"), "w", encoding="utf-8"), ensure_ascii=False, separators=(",", ":"))
    idx = {"v": 1, "subjects": [s for s in subs if any(b["s"] == s["id"] for b in bites)],
           "bites": [{"id": b["id"], "s": b["s"], "n": b["n"], "t": b["t"], "r": len(b["rounds"]), "k": [r["k"] for r in b["rounds"]]} for b in bites]}
    json.dump(idx, open(os.path.join(OUT, "index.json"), "w", encoding="utf-8"), ensure_ascii=False, separators=(",", ":"))
    rounds = sum(len(b["rounds"]) for b in bites)
    print(f"{len(idx['subjects'])} subjects, {len(bites)} bites, {rounds} rounds")


if __name__ == "__main__":
    main()
