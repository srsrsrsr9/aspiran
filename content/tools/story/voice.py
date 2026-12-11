#!/usr/bin/env python3
"""voice: record every shot of a story folder with Maya 2 (Aspiran Studio, on this Mac) and check the Hindi takes.

    python3 content/tools/story/voice.py <story folder> [--lang en --lang hi]

Writes audio/<lang>/<nn>.mp3 (the takes build-story.py uses) and audio/check.json. Shots listed in story.json
"original": {"voiced": [...]} are the old line in its own language (Sanskrit, Tamil…): one take in the Hindi
narrator's voice, used in both language versions. Voices: Siddhant (English), Ahana (Hindi and old-language lines);
Fish Audio is retired (owner, 11 Dec 2026). Hindi takes are checked by IndicConformer (up to 3 takes, the best is kept
and its score recorded); English and old-language lines have no local checker yet: one take, a person listens.
Needs the external drive and the GPU: run outside the sandbox.
"""
import argparse, json, shutil, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "cartesia")); sys.path.insert(0, str(Path(__file__).resolve().parent))
import build  # noqa: E402
from maya import Maya  # noqa: E402

NARRATORS = {"en": "Siddhant", "hi": "Ahana"}
_MAYA = []
NEED = {"en": 0.88, "hi": 0.80, "sa": 0.6, "ta": 0.6}   # old-language lines: the checker hears Sanskrit/Tamil less well


def take(text, voice, lang, dest):
    if not _MAYA: _MAYA.append(Maya())
    checked = lang == "hi"
    best = None
    for n in range(3 if checked else 1):
        f = dest.with_suffix(f".t{n}.mp3")
        _MAYA[0].say(text, "hi" if lang not in ("en", "hi") else lang, f, voice=voice)
        if not checked:
            best = {"file": f, "score": None, "heard": "(not checked: no local checker for this language yet)", "takes": 1}; break
        import explainer as E   # IndicConformer, through Aspiran Studio
        try: heard = E.studio_heard(f)
        except BaseException as e: heard = f"(checker failed: {e})"
        s = round(build.score(text, heard, "hi"), 3)
        if not best or s > best["score"]: best = {"file": f, "score": s, "heard": heard, "takes": n + 1}
        if s >= NEED["hi"]: break
    shutil.copy(best["file"], dest)
    for f in dest.parent.glob(dest.stem + ".t*.mp3"): f.unlink()
    ok = best["score"] is None or best["score"] >= NEED.get(lang, 0.8)
    return {"text": text, "score": best["score"], "heard": best["heard"], "takes": best["takes"], "ok": ok}


if __name__ == "__main__":
    ap = argparse.ArgumentParser(); ap.add_argument("folder"); ap.add_argument("--lang", action="append")
    a = ap.parse_args()
    folder = Path(a.folder); story = json.loads((folder / "story.json").read_text())
    orig = story.get("original", {}); voiced = set(orig.get("voiced", [])); olang = orig.get("lang", "sa")
    checks = {}
    for lang in a.lang or ["en", "hi"]:
        (folder / "audio" / lang).mkdir(parents=True, exist_ok=True)
        for i, s in enumerate(story["shots"], 1):
            dest = folder / "audio" / lang / f"{i:02d}.mp3"
            if dest.exists(): continue
            text = " ".join(s[lang])
            if i in voiced:
                shared = folder / "audio" / "orig" / f"{i:02d}.mp3"
                shared.parent.mkdir(exist_ok=True)
                if not shared.exists():
                    checks[f"orig-{i}"] = take(text, NARRATORS["hi"], olang, shared)
                shutil.copy(shared, dest); continue
            checks[f"{lang}-{i}"] = take(text, NARRATORS[lang], lang, dest)
            print(f"{folder.name} {lang} {i}: {checks[f'{lang}-{i}']['score']}", flush=True)
    old = json.loads((folder / "audio" / "check.json").read_text()) if (folder / "audio" / "check.json").exists() else {}
    old.update({k: v for k, v in checks.items()})
    (folder / "audio" / "check.json").write_text(json.dumps(old, ensure_ascii=False, indent=1))
    bad = [k for k, v in old.items() if not v["ok"]]
    print(f"{folder.name}: below the bar: {bad or 'none'}")
