#!/usr/bin/env python3
"""night: build everything for a range of explainers in one go, on this Mac, with local models. Leave it running overnight.

    .venv-video/bin/python content/tools/story/night.py 201-300 [--lang hi] [--only explainer,quiz,versus,timeline,number]

For each explainer: the local writing model writes painting scenes, FLUX.2 paints, the voice reads (Maya 2 for Hindi),
the explainer video is built, then its Quick Quiz and Versus shorts. One failure never stops the night: it is logged
and the next video starts. At the end, a summary and out/night-<date>.txt list what was made and what failed.
"""
import datetime, subprocess, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2] / "content" / "motion" / "explainers"


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    if not args or "-" not in args[0]: sys.exit(__doc__)
    a, b = (int(x) for x in args[0].split("-"))
    lang = sys.argv[sys.argv.index("--lang") + 1] if "--lang" in sys.argv else "en"
    only = sys.argv[sys.argv.index("--only") + 1].split(",") if "--only" in sys.argv else ["explainer", "quiz", "versus", "timeline", "number"]
    spec_name = "explainer.hi.json" if lang == "hi" else "explainer.json"
    folders = [f for f in sorted(ROOT.iterdir()) if f.is_dir() and f.name[:3].isdigit() and a <= int(f.name[:3]) <= b and (f / spec_name).exists()]
    log, py = [], sys.executable
    for f in folders:
        steps = []
        if "explainer" in only: steps.append(("explainer", [py, str(HERE / "explainer.py"), str(f), "--lang", lang]))
        if "quiz" in only: steps.append(("quiz", [py, str(HERE / "formats.py"), "quiz", str(f), "--lang", lang]))
        if "versus" in only: steps.append(("versus", [py, str(HERE / "formats.py"), "versus", str(f), "--lang", lang]))
        if "timeline" in only: steps.append(("timeline", [py, str(HERE / "formats.py"), "timeline", str(f), "--lang", lang]))
        if "number" in only: steps.append(("number", [py, str(HERE / "formats.py"), "number", str(f), "--lang", lang]))
        for name, cmd in steps:
            print(f"== {f.name} {name}", flush=True)
            r = subprocess.run(cmd)
            log.append(f"{'ok  ' if r.returncode == 0 else 'FAIL'} {f.name} {name}")
    stamp = datetime.date.today().isoformat()
    report = ROOT / f"night-{stamp}-{lang}.txt"; report.write_text("\n".join(log) + "\n")
    bad = [l for l in log if l.startswith("FAIL")]
    print(f"\nDone: {len(log) - len(bad)} made, {len(bad)} failed. List: {report}")
    for l in bad: print("  " + l)


if __name__ == "__main__":
    main()
