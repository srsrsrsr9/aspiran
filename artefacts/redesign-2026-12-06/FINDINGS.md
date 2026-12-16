# Redesign check: feature/sell-on-install (a221e41), 6 Dec 2026

Emulator Pixel_10a, fresh install of the debug build. Local server (AUTH_MODE=dev, its own local database, flags plus / play_billing / password_login / chai_auto / institutes switched on locally only). No production flag touched.

## Build
- First run failed: `MainActivity.kt:1372:27 No value passed for parameter 'settings'` (plus 3 follow-on errors at 1401/1402).
  Cause: `MeTab` got a new `progress` parameter after `settings`, so the trailing `{ inner -> ... }` lambda bound to `progress`.
- Fix (not committed, not pushed), `android/app/src/main/java/com/upscpods/app/ui/MeScreens.kt`: move `progress` above `settings`.
- After the fix: unit tests, assembleDebug, lintRelease all pass.

## Works
- First open: splash, win 1 (right and wrong), win 2 rivers sort, win 3 Chai card, About you, Save your 3 leaves + 18+ box + sign-in, Chai at 7 am. English and Hindi.
- GET PLUS pill on Today, Learn, Practice, Me (Hindi: "PLUS लें"). It opens the Plus page, which shows "Connecting to Google Play… check your internet and open this page again." (no "coming soon"). The same at 23:30. Me → Get Plus row opens the same page.
- Light and dark mode both look right on Today and Me.
- Every Practice row opens. No crashes.

## Bugs and confusing moments (screenshot names)
1. A "How was joining your pod?" bar pops up over the screen without the person joining a pod. It covers "Start the 7-minute timer" in Answer Studio (16-shelf-marks) and pushes up over the Chai screen (15-shelf-chai).
2. A "New stamp: Pod lead" toast on the very first Today, though the person did nothing in a pod (13-after-nudge).
3. The first-week tiles tick as soon as a tile is opened, even when the screen behind it is empty ("Past papers land here soon", "Connect to the internet once…"). After 4 taps it reads "day 1 of 7" with days 1–4 ticked (30-today-light, 30b-today-light-2).
4. The numbers don't agree: Today "3 of 59 topics lit", Learn "297 lines · 20 leaves lit · 3 met" (21-learn). Me shows "0 questions" after two questions answered right (24-me, 29-me-light). In Hindi, Me shows "0 मिनट · 0 दिन" right after onboarding (53-hi-me), while English showed 8 min, 1 day.
5. Chotu's round button covers text on the right edge of Today, e.g. "Today: Three news cards, each with an exam que…" (13-after-nudge, 14-today-scroll-*).
6. Win 3 (Chai): after tapping an answer, the "Right." feedback and Next are below the fold. Nothing on screen changes until you scroll (07-win3-answered).
7. The bottom of Today repeats the old profile forms: "Which medium will you write Mains in?" and a long "Where are you in the journey / attempts / when do you study" card. They ask again what About you just asked, and the card is narrower than the rest (14-today-scroll-6..8).
8. Hindi is half-done on the most important screens:
   - The sign-in step: the 18+ consent sentence, Privacy policy, Terms, the kindness rule and "What we keep" are all English (50-hi-save-ticked).
   - Chai at 7 am: "6 am…10 am" and "No nudge" (51-hi-chai-7am).
   - Today: title "Today", "THE FULL UPSC SYLLABUS", "Good afternoon", the whole Next card ("Today's Chai, 3 cards", "Just 5 minutes", "All 7 min", "Then 2 more"), "How Aspiran teaches", the medium card, the pod card (52-hi-today*).
   - Bottom tabs; Me's Appearance / Profile / Stamp book.
   - Win 3 tag "चाय · Federalism".
9. Hindi 7 am screen says "about 4 minutes" for the three cards. Today says 7 min.
10. Plus page shows "0 full mock papers · 0 exam-format questions · 0 practice games · 0 long reads" when counts are empty (25-plus-page-s3). On a sales page this should hide rather than show zeros (the counts are 0 here because the local server has no content).
11. Users see internal wording: "Opens once approved", "Opens once the sets are approved", "Opens once checked CSAT questions are in the library" (22-practice*).
12. District Dispatch opens Chrome, i.e. leaves the app (23-row-10; on the emulator it landed on Chrome's first-run screen).
13. Small things: in the serif font the apostrophe renders as a gap ("Let' s", "they' re", "Today' s"; 01-first-open, 11-save-ticked). Hindi says "3 में से 1 पत्ते" (should be पत्ता for 1). In the rivers sort, a wrong pick stays in the wrong column with ✕ and can't be moved.
14. Chai screen shows "Tone: Neutral", which looks like an internal label (15-shelf-chai).
15. "Yes, nudge me" did not show Android's notification permission prompt on this fresh install. Worth checking on a phone.

## Not a bug, local only
Learn and play, PYQs, CSAT, skeletons, Ethics, essays, interview, terms and optionals are empty ("appear here soon"), and so are the Plus counts. The local server has no content packs. On production they should be full.
