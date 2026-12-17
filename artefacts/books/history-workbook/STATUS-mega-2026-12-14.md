BATCH: fc-history
CONTAINS: books/history-workbook (workbook.json, his1_3.py, his4_6.py, TO-CHECK.md, English and Hindi PDFs, FACTCHECK-history.md)
CHECKS: check_workbook.py no issues; both PDFs rebuilt and rendered; no open items left in TO-CHECK.md; banned Hindi words clean
FACTS TO LOOK AT:
- Doctrine of Lapse years (ch01 answer key and his1_3.py): kept Jhansi (1853), Nagpur (1854) as in most reference works; NCERT Our Pasts III gives Nagpur (1853), Jhansi (1854). Owner may want the book to follow NCERT.
- Interim Government date (2 September 1946) rests on a coaching site and Wikipedia; no official page found.
DONE SO FAR: Part 8 fact checks for the Modern History workbook complete (no text changes)
RESUME AT: nothing left for this book

PLAIN HINDI (15 Dec 2026, final check): older Hindi text in this book still used banned formal words. Replaced across workbook.json and the .py files: द्वारा -> के ज़रिए, तथा and एवं -> और, हेतु -> के लिए, प्रारंभिक -> शुरुआती. Kept: the Skyroot mission name (प्रारंभ) and the official name वन (संरक्षण एवं संवर्धन) अधिनियम. check_workbook 0 issues after the change; Hindi PDF rebuilt.
