# Hand-over: mega job load (aspiran-mega-job-2026-12-14-complete.zip), 16 Dec 2026

All the work is in commit 15e82ce, already on GitHub main and deployed (server version 7c3ad6d4).
This branch is main plus this note. Full report: `artefacts/content-import-2026-12-16-mega.md`.

## Live in the database (approved, "Aspiran (owner publish)")
- 440 optional-subject items (English and Hindi), checked byte for byte against a local import:
  - anthropology (ant-AN1-9): 75
  - history (his-HI1-15): 148
  - public administration (pub-PA1-8): 73
  - starter notes for 20 more optionals (seed-N1-7): 60
  - syllabus maps and priority lists for 42 optionals (seed-Z1-5): 84
- Live totals: 675 optional-node, 48 optional-syllabus, 48 optional-priority.
- Web app fix, deployed: literature optional keys now match ("hindi-literature" in the packs = "lit-hindi" in the app; app.js and brief.js).
- Source files are in the repo: `content/brief/aspiran-content/optionals/…` plus 44 manifests in `checks/`.

## Not live
- 80 English explainer scripts, 301-380 (`content/motion/explainers/`). The videos aren't built yet: see `artefacts/video-playbook.md`. The Hindi scripts from 11 Dec are kept; only 310 and 312 changed.
- 9 workbooks in `artefacts/books/` (culture, environment, geography, history, science, security, society, ancient-medieval, IR). Stored, not published.
- CSAT 2025 and 2026 papers: not imported, because UPSC hasn't published an answer key.

## Flagged facts
Resolved:
- GERD 0.84% of GDP (DST): kept.
- 132nd Amendment Bill: now the Constitution (107th Amendment) Act, 2026, assent 12 Dec (PIB). Updated in the society workbook and in explainers 310 and 312 (English and Hindi). The Lok Sabha ceiling (850) was dropped because sources conflict.
- Gram: Madhya Pradesh leads, about 27% in 2023-24. Fixed in the geography workbook.
- Doctrine of lapse: NCERT order (Nagpur 1853, Jhansi 1854). Fixed in the history workbook.
- Second ARC terrorism report, 2008: correct.
- Sultanganj Buddha: correct.
- his-HI soft figures: Laos (1893/1899), partition deaths and the Bengal famine toll corrected. The rest checked against standard sources and found consistent.

Still open:
- The Lok Sabha ceiling under the 107th Amendment Act. Confirm it from the Act's text in the Gazette before adding it anywhere.
- No person has read any of this; all checks were done by Claude.

## What's left
1. Rebuild the society, history and geography workbook PDFs. They still show the old lines, and the job's layout builder (build_book.py / render.js) wasn't delivered.
2. Decide whether and where to publish the 9 workbooks (aspiran.in/books).
3. Build the videos for 301-380. Re-voice 310 segment 6 and 312 segment 5 if those Hindi videos already exist.
4. Import CSAT 2025 and 2026 once UPSC's keys are out (`node scripts/pyq.mjs key …`).
5. The owner's `~/Documents/app` checkout is about 20 commits behind main. It should pull (`git pull origin main`) before anyone deploys from it, or the deploy rolls the server back.
