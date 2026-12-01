#!/usr/bin/env python3
"""Counts the listing text the way Play does (characters), and fails if anything is over or a banned word is in it."""
import pathlib, re, sys
D = pathlib.Path(__file__).parent / "text"; bad = 0
for stem, cap in (("name", 30), ("short", 80), ("full", 4000), ("release-19", 500), ("release-20", 500)):
    for lang in ("en-IN", "hi-IN"):
        t = (D / f"{stem}.{lang}.txt").read_text().rstrip("\n"); u16 = len(t.encode("utf-16-le")) // 2
        hits = re.findall(r"\bAI\b|₹|\bfree to join\b|download now|install now|\bbest\b|#1|founding|human|checked by", t, re.I)
        ok = u16 <= cap and not hits; bad += not ok
        print(f"{'OK ' if ok else 'BAD'} {stem:11} {lang}  {u16:>5} / {cap}  {hits or ''}")
sys.exit(bool(bad))
