# Play listing pack for Aspiran (in.aspiran.app)

1 Dec 2026. For version 20 (0.7.1). **All 8 English and 8 Hindi screenshots are final.**
Read the mismatches at the top of `APP-CONTENT.md` before pasting anything.

## Paste order (Play Console)
1. Grow > Store presence > Main store listing, English (India):
   - Name: `text/name.en-IN.txt`. Short: `text/short.en-IN.txt`. Full: `text/full.en-IN.txt`.
   - Icon: `artefacts/play/play-icon-512.png` (checked, fine). Feature graphic: `feature-graphic.png`.
   - Phone screenshots: `screens/en-IN/`, in number order (1 to 8).
2. Manage translations > Hindi (hi-IN): the same three `.hi-IN.txt` files. Hindi screenshots: `screens/hi-IN/`, 1 to 8.
3. Policy > App content: follow `APP-CONTENT.md` top to bottom.
4. Data safety > Import from CSV: `data_safety_import-2026-12-01-v19.csv`. Read the preview before you submit.
5. Release notes: `text/release-20.*.txt` (version 20, 0.7.1, is the one to ship; the 19 notes are kept only in case).
6. Trader status, then Production countries: see the next section.

Open each text file and copy all of it. All counts are within Play's limits (`python3 count.py`).

## Trader status and countries (Google's help pages, read 1 Dec 2026)
**The "Declare your trader status" banner matters even for an India-only launch.** Every account must answer it by
**1 February 2027**, "regardless of where apps are targeted or distributed". If not, Google may block updates and remove
apps from Play everywhere. It isn't said to block a launch before that date. Do it now anyway.
- Where: Manage account > Account details > About you. Then confirm it for the app in App content.
- Google's page says you *can* declare non-trader if you don't distribute in the EEA or the UK. That fits an India-only
  launch. Aspiran sells Plus, so if you later add any EEA or UK country, revisit this first. A wrong answer can get the
  account suspended. This is your declaration and a legal call: ask your adviser if unsure. I have not answered it.
- From 1 March 2027 Play shows everyone your contact details. For an individual account that declares as a trader this
  includes a phone number and address; organisations show a D-U-N-S number.

**Production countries are set on their own page.** Production is inactive, so set this before the first release:
1. Test and release > Production > **Countries / regions** tab > Add countries / regions > tick **India** only > Save.
   Success: the list shows 1 country, India. If it lists more, remove them.
2. Testing > Closed testing > Manage track > Countries / regions: look only. A test track normally *syncs* with Production.
   "Unsync" keeps a separate list. If any tester's Play account is registered outside India, unsync before step 1.
3. Country means where the person's Play account is registered, not where they are standing.
   Internal testing ignores the country list.

**Play's India-specific rules**, from Google's country page: rules for real-money games and for stock-trading and investment
apps. Neither applies to Aspiran (no games for money; answer "no financial features"). Nothing else is listed for India.
Google's page doesn't replace Indian law (DPDP Act and consumer rules), which your adviser should confirm.

Sources: [trader status](https://support.google.com/googleplay/android-developer/answer/17594752?hl=en),
[countries](https://support.google.com/googleplay/android-developer/answer/7550024?hl=en),
[country rules](https://support.google.com/googleplay/android-developer/answer/6223646?hl=en).

## Seen in your Console screenshots (1 Dec)
Production is inactive. The closed track has 18 (0.6.0); 19 was never put there. The listing name is
"Aspiran: UPSC prep, together": replace it with `text/name.en-IN.txt`.

## Different from what is probably in Play now (the 3 Nov listing)
"Never prep alone" is gone from the text and feature graphic; the "AI" words and the "Always labelled AI" images are gone;
"3 cards a day" and "topic paths" are not claimed, because they aren't true on Android today.

## Screenshots: what they are
All 16 are final. They are the real Android app (a debug copy of 20, 0.7.1, changed only so it opens on the right screen)
on an emulator, against a local server with the project's own content. The status bar is cropped off.
- 1 Chai card. 2 flashcards. 3 syllabus note with Read aloud. 4 a Mains answer skeleton. 5 past papers. 6 practice question.
  7 syllabus garden. 8 pod chat.
- 4 replaces the made-up review: every word in it is published content. 5 is the full, uncut past-paper list.
- 8 is staged: Asha, Neha and Ravi are made-up members with typed-in messages, and the pod count (4 of 8) was set to match.
- English 1, 6 and 7 were taken a little earlier in the same build. Screen labels in the Hindi set are often English, as in the app.
- Hindi 5 shows an English question, because the Android past-papers page ignores the Hindi text we hold
  (`ui/PyqScreens.kt` reads only `q.en`). It is true of 20; retake it when that is fixed.

## Only you can see in Console
What is live in the listing now; the test tracks and their countries; the developer contact details; whether Data safety and
content rating are already submitted; the app access login; any policy warnings.
