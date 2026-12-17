# Mega job import, 16 Dec 2026

Source: `aspiran-mega-job-2026-12-14-complete.zip` (63 batches). Every STATUS.md was read; this lists what went live, what was fixed and what didn't go live.

## Live now (approved as "Aspiran (owner publish)")

**440 optional-subject items**, English and Hindi, written straight to the live database and checked byte for byte against a local import.

| What | Items |
|---|---|
| Anthropology notes (ant-AN1 to AN9) | 75 |
| History notes (his-HI1 to HI15) | 148 |
| Public Administration notes (pub-PA1 to PA8; PA7's versions of pa-p1-37 and pa-p1-45 replace PA3's) | 73 |
| Starter notes across 20 more optionals (seed-N1 to N7) | 60 |
| Syllabus maps and priority lists, 42 optionals (seed-Z1 to Z5) | 84 |

Live totals: 675 optional notes, 48 syllabus maps, 48 priority lists.

**Web app fix (deployed):** the packs call literature optionals "hindi-literature" while the app uses "lit-hindi", so those notes and priority lists didn't show. app.js and brief.js now match both forms.

## Facts checked

| Fact | Finding | Action |
|---|---|---|
| GERD 0.84% of GDP, 2023-24 | DST, *R&D Statistics at a Glance 2025-26* | Kept |
| Women's reservation, 132nd Amendment Bill 2026 | PIB, 12 Dec 2026: assent given; now the **Constitution (107th Amendment) Act, 2026** | Society workbook, explainers 310 and 312 (English and Hindi) updated. The Lok Sabha ceiling (850 in some reports) was dropped because sources disagree |
| Leading gram producer | Madhya Pradesh, about 27% in 2023-24 (Economic Survey statistical appendix) | Geography workbook fixed |
| Doctrine of lapse order | NCERT: Satara 1848, Nagpur 1853, Jhansi 1854 | History workbook answer key now follows NCERT |
| Second ARC terrorism report | 8th report, *Combating Terrorism*, dated June 2008 | "2008" stands |
| Sultanganj Buddha | Copper, about 2.3 m, from Bihar, now in Birmingham | No change |
| his-HI soft figures | Three were off | Laos: protectorate 1893, Indochinese Union 1899. Partition deaths: "between about two hundred thousand and two million people; estimates differ widely". Bengal famine 1943: "an estimated two to three million" |

MGNREGA and its replacement, the VB-G RAM G Act, were already handled in the batches (pub-PA7, explainer 366).

## Stored, not live

- **80 English explainer scripts, 301 to 380**, in `content/motion/explainers/`. The Hindi scripts from 11 Dec were kept as they were, except the 107th Amendment update in 310 and 312 (re-voice those segments if the Hindi videos are already built). To make the videos, follow `artefacts/video-playbook.md`.
- **9 workbooks** in `artefacts/books/` (culture, environment, geography, history, science, security, society, ancient-medieval, IR), English and Hindi, each with `STATUS-mega-2026-12-14.md`. Not published. The fixes above are in `workbook.json`, but the **society, history and geography PDFs still show the old lines**. The job didn't include its page-layout tool, so the PDFs need laying out again. `check_workbook.py` flags the books' original practice Mains questions as "not in pyq.json"; that's expected.
- **CSAT 2025 and 2026 papers**: not imported. UPSC hasn't published an answer key, and Prelims answers come only from UPSC's key. They go in once the keys are out (`node scripts/pyq.mjs key …`).
