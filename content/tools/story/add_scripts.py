#!/usr/bin/env python3
"""add_scripts: check explainer scripts that came back from a writer, then put them where the video tools find them.

    python3 content/tools/story/add_scripts.py <zip or folder>            check, then add
    python3 content/tools/story/add_scripts.py <zip or folder> --check    check only, change nothing
    python3 content/tools/story/add_scripts.py next                       print the next free explainer number

The zip (or folder) holds one folder per explainer, named NNN-slug, with explainer.json (English), explainer.hi.json
(Hindi), or both. A Hindi-only folder is added next to the English script already in the repo.

It checks what would otherwise break a night's build or break a content rule: the fields the builder needs, 3 quiz
questions with 4 options each, real syllabus ids (from server/public/app/syllabus.js), a painting scene ("art") for every
diagram, no photos or footage (the writer can't supply licensed files), no "AI" in what a learner sees, Hindi narration
with no Latin letters and the same diagrams in the same places as the English. Every problem is listed, with the folder
and segment, so it can be pasted back to the writer as is. Nothing is added while there is any problem.
New scripts land as "status": "draft"; the build doesn't need them approved, only packing for the app does.
Prints the night.py command that builds what was added.
"""
import json, re, shutil, sys, tempfile, zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[2]
EXP = REPO / "content" / "motion" / "explainers"
SYL = REPO / "server" / "public" / "app" / "syllabus.js"
ANIMS = {"cards", "flow", "compare", "timeline", "bars", "ring"}
TONES = {"NEUTRAL", "SERIOUS", "TRAGIC"}
FORMATS = {"calm", "fast", "photo"}
LATIN = re.compile(r"[A-Za-z]")
AI = re.compile(r"\b(AI|A\.I\.|artificial intelligence)\b|\bएआई\b|कृत्रिम बुद्धि")


def node_ids():
    ids = set()
    for line in SYL.read_text(encoding="utf-8").splitlines():
        line = line.strip().rstrip(",")
        if line.startswith('{"id":'):
            p = json.loads(line)
            ids |= {f"{'pre' if p['id'] == 'prelims' else p['id']}-{i + 1}" for i in range(len(p.get("topics", [])))}
    return ids


def words(s): return len(str(s).split())


def strings(o):
    if isinstance(o, str): yield o
    elif isinstance(o, dict):
        for k, v in o.items():
            if k not in ("src", "art", "_bg"): yield from strings(v)
    elif isinstance(o, list):
        for v in o: yield from strings(v)


def check_spec(spec, name, lang, ids, probs, en=None):
    P = lambda m: probs.append(f"{name} ({'Hindi' if lang == 'hi' else 'English'}): {m}")
    for k in ("n", "id", "title", "format", "syllabusNodes", "gsPaper", "tone", "sources", "quiz", "segments", "endcard", "reviewNote"):
        if k not in spec: P(f'missing "{k}"')
    if probs and any(p.startswith(name) and "missing" in p for p in probs): return
    m = re.match(r"(\d+)-(.+)$", name)
    if not m or int(m.group(1)) != spec["n"] or m.group(2) != spec["id"]:
        P(f'folder must be named "{spec["n"]}-{spec["id"]}" (n and id)')
    if spec["format"] not in FORMATS: P(f'"format" must be one of {sorted(FORMATS)}')
    if str(spec["tone"]).upper() not in TONES: P(f'"tone" must be one of {sorted(TONES)}')
    bad = [x for x in spec["syllabusNodes"] if x not in ids]
    if not spec["syllabusNodes"]: P('"syllabusNodes" is empty')
    if bad: P(f"unknown syllabus ids {bad} (use ids from the list in the prompt)")
    if not spec["sources"]: P('"sources" is empty')
    ec = spec["endcard"]
    if not (isinstance(ec, dict) and isinstance(ec.get("from"), int) and 1 <= ec["from"] < len(spec["segments"]) and "line" in ec):
        P('"endcard" must be {"from": a narrated segment number, "line": "..."}')
    q = spec["quiz"]
    if len(q) != 3: P(f"quiz needs exactly 3 questions, has {len(q)}")
    for j, x in enumerate(q, 1):
        if len(x.get("options", [])) != 4: P(f"quiz {j}: needs 4 options")
        if x.get("answerIndex") not in (0, 1, 2, 3): P(f"quiz {j}: answerIndex must be 0-3")
        if not x.get("q") or not x.get("why"): P(f'quiz {j}: needs "q" and "why"')
    segs = spec["segments"]
    if not segs or not segs[-1].get("end"): P('last segment must be {"end": true}')
    body = [s for s in segs if not s.get("end")]
    if not 4 <= len(body) <= 10: P(f"{len(body)} narrated segments; keep 4 to 10")
    total = sum(words(s.get("say", "")) for s in body)
    if lang == "en" and not 70 <= total <= 230: P(f"narration is {total} words; aim for 90-180 (about 40-75 seconds)")
    for i, s in enumerate(segs, 1):
        if s.get("end"): continue
        if not s.get("say"): P(f'segment {i}: no "say"')
        if "src" in s: P(f'segment {i}: "src" (a photo or clip) can\'t be built from a script alone; use a drawn diagram with "art"')
        a = s.get("anim")
        if not isinstance(a, dict): P(f'segment {i}: needs an "anim" diagram object'); continue
        if a.get("type") not in ANIMS: P(f'segment {i}: anim type "{a.get("type")}" is not one of {sorted(ANIMS)}')
        t = a.get("type")
        if t in ("cards", "flow", "timeline", "bars") and not a.get("items"): P(f"segment {i}: {t} needs items")
        if t == "compare" and not (isinstance(a.get("left"), dict) and isinstance(a.get("right"), dict)): P(f"segment {i}: compare needs left and right")
        if t == "timeline" and any(not isinstance(x, dict) or "year" not in x or "text" not in x for x in a.get("items", [])): P(f'segment {i}: timeline items need "year" and "text"')
        if t == "bars" and any(not isinstance(x, dict) or not isinstance(x.get("value"), (int, float)) for x in a.get("items", [])): P(f'segment {i}: bars items need a number "value"')
        if t == "ring" and not (isinstance(a.get("value"), (int, float)) and 0 <= a["value"] <= 1): P(f'segment {i}: ring "value" must be 0-1')
        if lang == "en":
            art = s.get("art", "")
            if not 15 <= words(art) <= 60: P(f'segment {i}: "art" (the painting scene) must be 15-60 words, has {words(art)}')
        elif en:
            es = en["segments"][i - 1] if i - 1 < len(en["segments"]) else {}
            if (es.get("anim") or {}).get("type") != t: P(f"segment {i}: diagram type differs from the English ({(es.get('anim') or {}).get('type')})")
        for nm in s.get("numbers", []) or []:
            if not nm.get("text"): P(f'segment {i}: a number needs "text"')
            w = str(nm.get("word", "")).lower().split()[:1]
            if w and w[0].strip(",.?!।") not in s.get("say", "").lower(): P(f'segment {i}: number word "{nm.get("word")}" is not in the narration')
    if lang == "hi":
        if en and len(segs) != len(en["segments"]): P(f"{len(segs)} segments, the English has {len(en['segments'])}")
        for i, s in enumerate(segs, 1):
            if LATIN.search(s.get("say", "")): P(f"segment {i}: Latin letters in the narration (write them in Devanagari, numbers as words)")
            if re.search(r"\d", s.get("say", "")): P(f"segment {i}: digits in the narration (write numbers as words)")
    if any(AI.search(x) for x in strings({k: v for k, v in spec.items() if k not in ("sources", "reviewNote")})):
        P('mentions "AI" in what learners see or hear (house rule: none)')


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    if not args: sys.exit(__doc__)
    if args[0] == "next":
        ns = [int(p.name.split("-")[0]) for p in EXP.iterdir() if re.match(r"\d+-", p.name)]
        print(max(ns) + 1); return
    src = Path(args[0]).expanduser()
    tmp = None
    if src.suffix == ".zip":
        tmp = Path(tempfile.mkdtemp()); zipfile.ZipFile(src).extractall(tmp); src = tmp
    found = sorted({p.parent for p in src.rglob("explainer*.json") if p.name in ("explainer.json", "explainer.hi.json") and "__MACOSX" not in p.parts})
    if not found: sys.exit("No explainer.json or explainer.hi.json found in there.")
    ids, probs, plan = node_ids(), [], []
    taken = {int(p.name.split("-")[0]): p.name for p in EXP.iterdir() if re.match(r"\d+-", p.name)}
    for d in found:
        name = d.name
        load = lambda f: json.loads(f.read_text(encoding="utf-8-sig"))
        try:
            en = load(d / "explainer.json") if (d / "explainer.json").exists() else None
            hi = load(d / "explainer.hi.json") if (d / "explainer.hi.json").exists() else None
        except json.JSONDecodeError as e:
            probs.append(f"{name}: not valid JSON ({e})"); continue
        repo = EXP / name
        if en is None:
            if not (repo / "explainer.json").exists(): probs.append(f"{name}: Hindi only, and there's no English script with that name in the repo"); continue
            en = load(repo / "explainer.json")
        else:
            n = int(name.split("-")[0]) if name.split("-")[0].isdigit() else -1
            if n in taken and taken[n] != name: probs.append(f"{name}: number {n} is already used by {taken[n]} (next free: {max(taken) + 1})")
            check_spec(en, name, "en", ids, probs)
        if hi is not None:
            check_spec(hi, name, "hi", ids, probs, en)
        plan.append((d, name, (d / "explainer.json").exists(), hi is not None))
    if probs:
        print(f"{len(probs)} problem(s). Nothing was added. Paste this list back to the writer:\n")
        print("\n".join(f"- {p}" for p in probs)); sys.exit(1)
    print(f"All {len(plan)} script folder(s) pass the checks.")
    if "--check" in sys.argv: return
    added = []
    for d, name, has_en, has_hi in plan:
        dest = EXP / name; dest.mkdir(exist_ok=True)
        for f, ok in (("explainer.json", has_en), ("explainer.hi.json", has_hi)):
            if not ok: continue
            spec = json.loads((d / f).read_text(encoding="utf-8-sig"))
            spec.setdefault("status", "draft")
            if f.endswith(".hi.json"): spec.setdefault("lang", "hi"); spec.setdefault("voice", "hi")
            (dest / f).write_text(json.dumps(spec, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
        added.append(int(name.split("-")[0]))
        print(f"  added {name}: {'English' if has_en else ''}{' + ' if has_en and has_hi else ''}{'Hindi' if has_hi else ''}")
    if tmp: shutil.rmtree(tmp, ignore_errors=True)
    lo, hi_ = min(added), max(added)
    py = "~/Documents/app/.venv-video/bin/python"
    print("\nBuild them (Hindi, free, on this Mac):")
    print(f"  cd ~/Documents/app && caffeinate -i {py} content/tools/story/night.py {lo}-{hi_} --lang hi")
    print("English (ElevenLabs, uses credits):")
    print(f"  cd ~/Documents/app && caffeinate -i {py} content/tools/story/night.py {lo}-{hi_}")


if __name__ == "__main__":
    main()
