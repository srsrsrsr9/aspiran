BATCH: fc-culture
CONTAINS: books/culture-workbook (workbook.json, TO-CHECK.md, English and Hindi PDFs, FACTCHECK-culture.md)
CHECKS: check_workbook.py no issues; both PDFs rebuilt and rendered; no open items left in TO-CHECK.md; banned Hindi words clean
FACTS TO LOOK AT:
- Sultanganj Buddha (copper, Birmingham) rests on Wikipedia; the museum's own pages refuse automated access.
- The NCERT 'Colonial Cities' chapter (source s3) is only in the earlier edition (archive.org copy); the 2026-27 reprint drops it.
- CCRT pages had puppetry material only; architecture and painting items were checked against NCERT instead.
DONE SO FAR: Part 8 fact checks for the Art and Culture workbook complete (no text changes)
RESUME AT: nothing left for this book

PLAIN HINDI (15 Dec 2026, final check): older Hindi text in this book still used banned formal words. Replaced across workbook.json and the .py files: द्वारा -> के ज़रिए, तथा and एवं -> और, हेतु -> के लिए, प्रारंभिक -> शुरुआती. Kept: the Skyroot mission name (प्रारंभ) and the official name वन (संरक्षण एवं संवर्धन) अधिनियम. check_workbook 0 issues after the change; Hindi PDF rebuilt.
