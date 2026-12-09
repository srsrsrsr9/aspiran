#!/usr/bin/env python3
"""director: a local model on this Mac (1) reviews the painting scenes written into an explainer ("art"), and
(2) writes a scene for any diagram segment that has none.

Review (9 Dec 2026, owner): scenes come from elsewhere (another writer); the local model checks each against the narration
and the picture rules and writes art/review.json ({"02": {"ok": true, "note": ""}, ...}). Flagged scenes are listed at the
end of the run; they are still painted, so nothing stops. Fix them in explainer.json and delete art/NN.png to repaint.

    "$VENV_PY" content/tools/story/director.py <explainer folder> [...]      (explainer.py runs it for you)

Runs inside Aspiran Studio's Python with mlx-lm (install once: uv pip install --python ~/AspiranStudio/.venv/bin/python mlx-lm).
Model: DIRECTOR_MODEL, default mlx-community/gemma-4-12B-it-4bit (Gemma 4 12B, Apache 2.0, about 7 GB, downloaded once):
the strongest open model that fits a 16 GB Mac in Dec 2026 (Qwen 4's smallest, 35B-A3B, needs about 27 GB).
Writes art/scenes.json: {"02": "scene", ...} for segments with no "art". A segment's own "art" always wins over this file.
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


REVIEW = ("You check painting descriptions for short educational videos about India for UPSC students. For each numbered "
          "item you get the narration line and the painting planned behind it. Mark ok false if the painting does not clearly show "
          "what the line is about, or if it asks for any of: text, letters, numbers, signs, logos, maps, flags or national borders; "
          "a recognisable real person's face; religious symbols when the line is not about a monument; anything gory or frightening; "
          "people in distress when the tone is SERIOUS. Otherwise ok true. Keep each note under 20 words and say what to change. "
          'Reply with JSON only, like {"2": {"ok": true, "note": ""}, "5": {"ok": false, "note": "shows a map; show the river from a hillside instead"}}.')


def review(model, tok, generate, folder, spec):
    items = [(i, s) for i, s in enumerate(spec["segments"], 1) if isinstance(s.get("anim"), dict) and "src" not in s and s.get("art")]
    out = folder / "art" / "review.json"; have = json.loads(out.read_text()) if out.exists() else {}
    items = [(i, s) for i, s in items if have.get(f"{i:02d}", {}).get("art") != s["art"]]
    if not items: return have
    want = "\n".join(f"{i}. Line: {s.get('say', '')}\n   Painting: {s['art']}" for i, s in items)
    msgs = [{"role": "system", "content": REVIEW}, {"role": "user", "content": f"Video: {spec.get('title', '')}. Tone: {spec.get('tone', 'NEUTRAL')}.\n{want}"}]
    try: text = tok.apply_chat_template(msgs, add_generation_prompt=True, tokenize=False, enable_thinking=False)
    except TypeError: text = tok.apply_chat_template(msgs, add_generation_prompt=True, tokenize=False)
    raw = re.sub(r"<think>.*?</think>", "", generate(model, tok, prompt=text, max_tokens=1500, verbose=False), flags=re.S)
    m = re.search(r"\{.*\}", raw, re.S)
    try: got = json.loads(m.group(0)) if m else {}
    except json.JSONDecodeError: got = {}
    for i, s in items:
        r = got.get(str(i)) or got.get(f"{i:02d}")
        if isinstance(r, dict): have[f"{i:02d}"] = {"ok": bool(r.get("ok", True)), "note": str(r.get("note", "")), "art": s["art"]}
    out.parent.mkdir(exist_ok=True); out.write_text(json.dumps(have, ensure_ascii=False, indent=1))
    bad = {k: v["note"] for k, v in have.items() if not v["ok"]}
    print(f"  review {folder.name}: {len(have)} checked, {len(bad)} flagged" + "".join(f"\n    {k}: {n}" for k, n in bad.items()), flush=True)
    return have


def main():
    from mlx_lm import load, generate
    model, tok = load(MODEL)
    for f in sys.argv[1:]:
        folder = Path(f); spec = json.loads((folder / "explainer.json").read_text(encoding="utf-8-sig"))
        review(model, tok, generate, folder, spec)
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
