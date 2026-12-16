BATCH: fc-security
CONTAINS: books/security-workbook (workbook.json, TO-CHECK.md, English and Hindi PDFs, FACTCHECK-security.md)
CHECKS: check_workbook.py no issues; both PDFs rebuilt and rendered; no open items left in TO-CHECK.md; banned Hindi words clean
FACTS TO LOOK AT:
- Second ARC Eighth Report 'Combating Terrorism': 2008 date not confirmed on an official page (darpg.gov.in did not answer).
- Naga People's Movement (1998) judgment and the 2019 J&K order were not opened directly; checked through summaries.
- Blocking Rules: the Cabinet Secretary as review committee chair was not shown on the page opened.
DONE SO FAR: Part 8 fact checks for the Internal Security workbook complete (no text changes)
RESUME AT: nothing left for this book

PLAIN HINDI (15 Dec 2026, final check): older Hindi text in this book still used banned formal words. Replaced across workbook.json and the .py files: द्वारा -> के ज़रिए, तथा and एवं -> और, हेतु -> के लिए, प्रारंभिक -> शुरुआती. Kept: the Skyroot mission name (प्रारंभ) and the official name वन (संरक्षण एवं संवर्धन) अधिनियम. check_workbook 0 issues after the change; Hindi PDF rebuilt.
