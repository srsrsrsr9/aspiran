# Aspiran content pack, 11 December 2026

Draft content for Aspiran (English + Hindi). **Nothing here has been checked line by line or read by a Hindi-medium reviewer.** Every part has a `TO-CHECK.md` listing facts to confirm, and the place each one appears. Facts were written to a June 2026 knowledge line; anything that may have moved since then is marked (may have changed). All questions and answers are original; no past-paper or book text is copied.

## Counts

| Part | What | Count |
|---|---|---|
| 1 | Science and Technology workbook | 6 chapters, 18 diagrams, 90 prelims MCQs, 18 Mains questions with model outlines, 18 facts to check |
| 1 | Internal Security workbook | 6 chapters, 18 diagrams, 90 prelims MCQs, 18 Mains questions with model outlines, 0 facts to check |
| 1 | Indian Society workbook | 6 chapters, 18 diagrams, 90 prelims MCQs, 18 Mains questions with model outlines, 12 facts to check |
| 1 | Art and Culture workbook | 6 chapters, 18 diagrams, 90 prelims MCQs, 18 Mains questions with model outlines, 4 facts to check |
| 2 | Hindi explainers 301-380 | 80 scripts, 3 quiz items each, narration 940-1383 characters |
| 3 | Prelims trap bank | 300 questions: polity 50, economy 50, environment 50, history 50, geography 50, science 50; 0 carry a check flag |
| 4 | 30-day Mains plan | 30 days: GS1 7, GS2 6, GS3 7, GS4 6, Essay 4 |

Facts to check per part: part1-workbooks/culture-workbook/TO-CHECK.md (19), part1-workbooks/science-workbook/TO-CHECK.md (39), part1-workbooks/security-workbook/TO-CHECK.md (18), part1-workbooks/society-workbook/TO-CHECK.md (36), part2-hindi-explainers/TO-CHECK.md (22), part3-trap-bank/TO-CHECK.md (0), part4-mains-plan/TO-CHECK.md (14).

## Decisions made (the brief says: where the prompt and the reference files differ, follow the files)

**Workbooks.** Each chapter uses the `aspiran/workbook@1` blocks of the Economy sample, with the prompt's counts fitted in:
- the 1-page concept summary is the fill-in notes block (about 300 words, 14-16 gaps, key in `answerKey`);
- 3 `diagram` blocks described in words, with labels to fill and an answer key;
- one `upsc` block with 15 original MCQs, each with a 'because' line per statement or option;
- 3 `mains` blocks (10 marks/150 words, 15/250, 15/250); the model answer outline for each is its `answerKey` entry;
- the 'common traps' box is the chapter's `usualMistake` (three traps);
- kept from the sample: opener, own-words, recall, news log, close. Left out to save space: the sort/timeline table.
- `-en.md` and `-hi.md` are rendered from `workbook.json` (the sample's HTML/PDF builder needs the `segno` package and fonts, not available here).
- Book ids are one word (`science`, `security`, `society`, `culture`) because the QR check requires it. All four pass `check_workbook.py` with 0 issues.
- The house checker bans the words 'AI' and 'artificial intelligence', so the Science and Technology book has no chapter on it.

**Explainers.** The fields follow `262-ballistic-or-cruise/explainer.hi.json`, not the prompt's field list:
- the hook is segment 1, on-screen text is in the `anim` cards, and the syllabus tag is `syllabusNodes` / `gsPaper`;
- `quiz` has 3 MCQs, as in the references (the prompt asked for 1);
- no pictures were chosen, so picture segments carry `needsPicture` (an English visual prompt) in place of `src`, and the endcard says pictures are still to be sourced;
- `syllabusNodes` are best guesses and need mapping to the app's syllabus ids (the same applies to workbook `nodes`).
- 12 scripts in 301-320 run 1,160-1,290 characters (about 90 seconds or a little over); they are listed in the explainers' TO-CHECK.

**Trap bank.** One JSON per subject (`aspiran/trapbank@1`), with en and hi in each question, plus `traps-en.md` and `traps-hi.md`. Formats: 'is/are correct', 'how many', 'NOT correct' and Statement-I/II. Each question has the answer, a true/false reason for every statement, the trap and a trap type.

**Mains plan.** `mains-plan.json` (`aspiran/mainsplan@1`) plus `-en.md` and `-hi.md`. Each day has the question, what the directive asks, a model answer, a rubric (intro, body, way forward, examples, diagram) whose marks add up to the question's, 3 data points or cases with sources, and a diagram idea. Essays have no drawn diagram, so their 'diagram' marks go to a visible plan. Model answers run a little long (15-mark answers about 260-330 words). GS4 cases and essay openings use invented people.

## Fact-check passes (11 and 12 December 2026)

Checked items are ticked `[x]` in each TO-CHECK.md with the result, source and date opened; 148 lines are still open. Two passes were run. 78 of the open lines are reading lists ('Open source: ...') and several more are notes on narration length, not facts. The fact lines left open are mostly ones no reachable source settled; each says why. Where an official site would not open, some items rest on reputable news or PRS, and the line says so.

Main corrections made:
- **MGNREGA** was repealed from 1 July 2026 and replaced by the VB-G RAM G Act, 2025 (125 days). Explainer 366 is rewritten; 367, 380 and Mains days 7 and 22 are fixed.
- **Newer data** swapped in: NFHS-6 (May 2026), Time Use Survey 2024, PLFS 2025, National Health Accounts 2022-23, NDC 2031-35 (April 2026), the 16th Finance Commission's 41% share, the 2026-27 Budget deficit, the 2026 CPI series.
- **Events since mid-2026**: Sarnath added as India's 45th World Heritage site; LWE districts declared cleared; Manipur President's Rule ended; India signed the UN cybercrime convention; the SHANTI Act, 2025 replaced the nuclear liability law; the PFBR reached criticality; heatwave added to the notified-disaster list; JJM extended to 2028; the Quad met in Manila; the UPI merchant-fee change.
- **Second pass**: Ganga Water Treaty now described as expired (12 December 2026, no renewal); March 2026 easing of the land-border FDI rule (335); 2025 Supreme Court Article 143 opinion on Governor timelines (303); 13 (not 14) original PLI sectors (334); Free Movement Regime tightened to 10 km rather than scrapped; Assam Rifles listed apart from the CAPFs; Humayun's tomb begun 1569; 333 no longer says the farmers' commission recommended C2 + 50%; NFHS-6 stunting 29.3% (day 21); Saudi Arabia not yet a full BRICS member (day 11).

## Decisions for the owner

- **Ganga Water Treaty** (Mains day 25): the text says it expired on 12 December 2026 with no renewal; re-check on publishing day in case a late extension is announced.
- **Constitution (132nd Amendment) Bill, 2026** (Lok Sabha 850 seats, freeze to 2051, women's reservation trigger) passed Parliament per PRS and news, awaiting State ratification. Explainers 310 and 312 and trap polity-020 carry an 'as of December 2026' note; update them when it is notified.
- **Possible errors flagged but not changed**: 353 ('very few countries' have green tribunals; over 1,200 environmental courts exist worldwide); 310 (delimitation orders 'never' reviewable); 364 (PM-KISAN central sector vs centrally sponsored); 346 (whether to mention the US Paris withdrawal, effective 27 January 2026); science ch03 (Green Hydrogen Standard date).
- **Classical dances**: the culture book now says eight everywhere. A Rajya Sabha answer (6 February 2025, seen only in search snippets) reportedly says the Sangeet Natak Akademi designates no form as classical; if so, call the eight the conventional list rather than an Akademi list.
- **Jal Jeevan Mission 2.0** (explainer 368): settled on 13 December 2026 from the official guidelines PDF; nothing to decide.
- 27 explainers run over the 1,150-character narration target; the longest (303, 304, 335, 329, 324) are 1,290-1,385 after fact-check additions. Trim if the videos run over 90 seconds.

## Every file

- `part1-workbooks/culture-workbook/TO-CHECK.md` (28 KB)
- `part1-workbooks/culture-workbook/book-text.json` (5 KB)
- `part1-workbooks/culture-workbook/culture-workbook-en.md` (162 KB)
- `part1-workbooks/culture-workbook/culture-workbook-hi.md` (357 KB)
- `part1-workbooks/culture-workbook/workbook.json` (587 KB)
- `part1-workbooks/science-workbook/TO-CHECK.md` (25 KB)
- `part1-workbooks/science-workbook/book-text.json` (5 KB)
- `part1-workbooks/science-workbook/science-workbook-en.md` (169 KB)
- `part1-workbooks/science-workbook/science-workbook-hi.md` (383 KB)
- `part1-workbooks/science-workbook/workbook.json` (619 KB)
- `part1-workbooks/security-workbook/TO-CHECK.md` (28 KB)
- `part1-workbooks/security-workbook/book-text.json` (5 KB)
- `part1-workbooks/security-workbook/security-workbook-en.md` (170 KB)
- `part1-workbooks/security-workbook/security-workbook-hi.md` (368 KB)
- `part1-workbooks/security-workbook/workbook.json` (605 KB)
- `part1-workbooks/society-workbook/TO-CHECK.md` (29 KB)
- `part1-workbooks/society-workbook/book-text.json` (5 KB)
- `part1-workbooks/society-workbook/society-workbook-en.md` (180 KB)
- `part1-workbooks/society-workbook/society-workbook-hi.md` (401 KB)
- `part1-workbooks/society-workbook/workbook.json` (649 KB)
- `part2-hindi-explainers/301-basic-structure-doctrine/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/302-anti-defection-law/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/303-presidents-veto/explainer.hi.json` (10 KB)
- `part2-hindi-explainers/304-ordinances/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/305-money-bill/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/306-why-rajya-sabha/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/307-finance-commission/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/308-gst-council/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/309-choosing-election-commissioners/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/310-delimitation/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/311-one-nation-one-election/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/312-womens-reservation-act/explainer.hi.json` (10 KB)
- `part2-hindi-explainers/313-73rd-amendment-panchayats/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/314-74th-amendment-cities/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/315-fifth-and-sixth-schedules/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/316-five-writs/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/317-fundamental-duties/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/318-dpsp-vs-rights/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/319-three-emergencies/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/320-cag-watchdog/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/321-collegium-system/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/322-public-interest-litigation/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/323-right-to-privacy/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/324-article-370-change/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/325-cooperative-federalism/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/326-repo-rate-and-mpc/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/327-inflation-targeting/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/328-fiscal-deficit/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/329-how-gst-works/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/330-how-upi-works/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/331-bad-loans-and-ibc/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/332-balance-of-payments/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/333-how-msp-is-fixed/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/334-pli-scheme/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/335-fdi-or-fpi/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/336-digital-rupee/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/337-priority-sector-lending/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/338-jam-trinity/explainer.hi.json` (7 KB)
- `part2-hindi-explainers/339-disinvestment/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/340-what-sebi-does/explainer.hi.json` (7 KB)
- `part2-hindi-explainers/341-why-the-rupee-falls/explainer.hi.json` (10 KB)
- `part2-hindi-explainers/342-measuring-unemployment-plfs/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/343-direct-benefit-transfer/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/344-what-is-an-msme/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/345-forex-reserves/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/346-paris-agreement-and-ndcs/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/347-net-zero-2070/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/348-mission-life/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/349-cites-wildlife-trade/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/350-ramsar-sites/explainer.hi.json` (10 KB)
- `part2-hindi-explainers/351-project-tiger/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/352-environmental-impact-assessment/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/353-national-green-tribunal/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/354-forest-rights-act/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/355-ozone-montreal-kigali/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/356-green-hydrogen-mission/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/357-coral-bleaching/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/358-mangroves/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/359-invasive-species/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/360-e-waste-rules/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/361-single-use-plastic-ban/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/362-heatwaves/explainer.hi.json` (10 KB)
- `part2-hindi-explainers/363-national-clean-air-programme/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/364-pm-kisan/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/365-ayushman-bharat/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/366-mgnrega/explainer.hi.json` (13 KB)
- `part2-hindi-explainers/367-pm-awas-yojana/explainer.hi.json` (10 KB)
- `part2-hindi-explainers/368-jal-jeevan-mission/explainer.hi.json` (10 KB)
- `part2-hindi-explainers/369-swachh-bharat-mission/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/370-pm-ujjwala/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/371-food-security-act/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/372-pm-vishwakarma/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/373-mudra-and-stand-up-india/explainer.hi.json` (10 KB)
- `part2-hindi-explainers/374-pm-surya-ghar/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/375-ondc/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/376-the-quad/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/377-brics-expansion/explainer.hi.json` (8 KB)
- `part2-hindi-explainers/378-india-g20-presidency/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/379-nep-2020/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/380-social-audit/explainer.hi.json` (9 KB)
- `part2-hindi-explainers/TO-CHECK.md` (104 KB)
- `part3-trap-bank/TO-CHECK.md` (12 KB)
- `part3-trap-bank/traps-economy.json` (152 KB)
- `part3-trap-bank/traps-en.md` (250 KB)
- `part3-trap-bank/traps-environment.json` (173 KB)
- `part3-trap-bank/traps-geography.json` (153 KB)
- `part3-trap-bank/traps-hi.md` (530 KB)
- `part3-trap-bank/traps-history.json` (138 KB)
- `part3-trap-bank/traps-polity.json` (172 KB)
- `part3-trap-bank/traps-science.json` (131 KB)
- `part4-mains-plan/TO-CHECK.md` (36 KB)
- `part4-mains-plan/mains-plan-en.md` (125 KB)
- `part4-mains-plan/mains-plan-hi.md` (287 KB)
- `part4-mains-plan/mains-plan.json` (413 KB)
