#!/usr/bin/env python3
"""director: a local writing model on this Mac reads an explainer and writes one painting scene per diagram segment.

    "$VENV_PY" content/tools/story/director.py <explainer folder> [...]      (explainer.py runs it for you)

Runs inside Aspiran Studio's Python with mlx-lm (install once: uv pip install --python ~/AspiranStudio/.venv/bin/python mlx-lm).
Model: DIRECTOR_MODEL, default mlx-community/gemma-4-12B-it-4bit (Gemma 4 12B, Apache 2.0, about 7 GB, downloaded once):
the strongest open model that fits a 16 GB Mac in Dec 2026 (Qwen 4's smallest, 35B-A3B, needs about 27 GB).
Writes art/scenes.json: {"02": "scene", ...}. A segment's own "art" in explainer.json always wins over this file.
Nothing leaves the Mac.
"""
import json, os, re, sys
from pathlib import Path

MODEL = os.environ.get("DIRECTOR_MODEL", "mlx-community/gemma-4-12B-it-4bit")
RULES = ("You are the art director for short educational videos about India for students preparing for the UPSC exam. "
         "For each numbered narration line, describe ONE painting that shows literally and concretely what that line is about, "
         "so a viewer instantly sees the point being made. Name the main subject, what it is doing, the setting, the light and "
         "the camera angle, in 25 to 45 words. Rules: no text, letters, numbers, signs, logos, maps, flags or national borders "
         "in the picture; people are seen from behind or far away, never famous real people's faces; no religious symbols "
         "unless the line is about a monument; nothing gory or frightening; an Indian setting where it fits. If the tone is "
         "SERIOUS, keep the scenes calm and respectful, with no one in distress. "
         'Reply with JSON only, like {"2": "scene", "5": "scene"}, one key per numbered line given.')


def ask(model, tok, generate, prompt):
    msgs = [{"role": "system", "content": RULES}, {"role": "user", "content": prompt}]
    try: text = tok.apply_chat_template(msgs, add_generation_prompt=True, tokenize=False, enable_thinking=False)
    except TypeError: text = tok.apply_chat_template(msgs, add_generation_prompt=True, tokenize=False)
    out = generate(model, tok, prompt=text, max_tokens=1800, verbose=False)
    out = re.sub(r"<think>.*?</think>", "", out, flags=re.S)
    m = re.search(r"\{.*\}", out, re.S)
    return json.loads(m.group(0)) if m else {}


def main():
    from mlx_lm import load, generate
    model, tok = load(MODEL)
    for f in sys.argv[1:]:
        folder = Path(f); spec = json.loads((folder / "explainer.json").read_text(encoding="utf-8-sig"))
        todo = [(i, s) for i, s in enumerate(spec["segments"], 1) if isinstance(s.get("anim"), dict) and "src" not in s and not s.get("art")]
        out = folder / "art" / "scenes.json"; have = json.loads(out.read_text()) if out.exists() else {}
        todo = [(i, s) for i, s in todo if f"{i:02d}" not in have]
        if not todo: continue
        ctx = "\n".join(f"{i}. {s.get('say', '')}" for i, s in enumerate(spec["segments"], 1) if s.get("say"))
        want = "\n".join(f"{i}. {s.get('say', '')}  [diagram on screen: {s['anim'].get('title', '')}]" for i, s in todo)
        prompt = (f"Video: {spec.get('title', '')}. Tone: {spec.get('tone', 'NEUTRAL')}.\nWhole narration, for context:\n{ctx}\n\n"
                  f"Write a painting for each of these lines only:\n{want}")
        got = {}
        for _ in range(2):
            try: got = ask(model, tok, generate, prompt); break
            except (json.JSONDecodeError, ValueError): continue
        for i, _s in todo:
            sc = got.get(str(i)) or got.get(f"{i:02d}")
            if isinstance(sc, str) and len(sc.split()) >= 8: have[f"{i:02d}"] = sc.strip()
        out.parent.mkdir(exist_ok=True); out.write_text(json.dumps(have, ensure_ascii=False, indent=1))
        print(f"  scenes {folder.name}: {len(have)} written", flush=True)


if __name__ == "__main__":
    main()
