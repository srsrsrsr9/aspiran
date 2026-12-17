"""Assemble <book>-workbook/workbook.json from chapter modules.
Usage (from tools/sources): python3 make_book.py <books dir> <book id> <batch> <module> [<module> ...]
Each module defines CHAPTERS (a list of chapters made with wbkit.chapter)."""
import importlib, json, pathlib, sys
root, book, batch, mods = pathlib.Path(sys.argv[1]), sys.argv[2], sys.argv[3], sys.argv[4:]
chs = [c for m in mods for c in importlib.import_module(m).CHAPTERS]
facts = {}
for m in mods:
    facts.update(getattr(importlib.import_module(m), "CHECKED", {}))
for c in chs:
    c["factsChecked"] = facts.get(c["n"], [])
wb = {"schema": "aspiran/workbook@1", "id": f"wb-{book}", "batch": batch, "version": 1, "asOf": "December 2026",
      "review": {"status": "draft"}, "chapters": chs}
out = root / f"{book}-workbook"; out.mkdir(exist_ok=True)
(out / "workbook.json").write_text(json.dumps(wb, ensure_ascii=False, indent=1))
print(out / "workbook.json", len(chs), "chapters")
