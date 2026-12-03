# Android version 22 (0.7.3): build and publish (4 Dec 2026, Mac)

## What's new in 22
- **Me → Plus has the Google Play Buy button**, the same as Prep's Plus page. It shows for a free member while Play
  Billing is on. From 22:30 to 06:00, and on paused, result or care days, it shows "Plus can be bought between 6 am and
  10:30 pm" instead, as Prep's page goes quiet then too. No price, website or WhatsApp is shown.
- **The version number** is at the bottom of **Me** ("Aspiran 0.7.3 (version 22)") and as the last line of the **⋮** menu
  at the top right of every screen.

Checked by Claude: 58 unit tests pass, and the release code compiles, release lint passes and the debug build works.
Not checked: the new screens weren't opened on a phone or an emulator, and no purchase has been made.

## Steps
1. In Terminal:
   ```bash
   cd ~/Documents/app && git pull origin main
   ```
   - Success: it lists the changed files, or "Already up to date".
   - Failure about local changes: stop and tell Claude.
2. Open `~/Documents/app/android` in Android Studio. Wait for Gradle sync to finish.
   - Check `app/build.gradle.kts` says versionCode 22, versionName "0.7.3".
3. **Build → Generate Signed App Bundle or APK → Android App Bundle** → your upload key and its passwords → **release** → Create.
   - Success: "generated successfully". The file is `android/app/build/outputs/bundle/release/app-release.aab`.
   - Failure "keystore password was incorrect": retype it. Claude never has it.
4. Play Console → Aspiran → **Test and release → Production → Create new release** → upload the .aab.
   - Success: it shows 22 (0.7.3).
   - Warnings about a deobfuscation file or native symbols are normal; ignore them.
5. Release notes: paste this, including the tags:
   ```
   <en-IN>
   Buy Plus with Google Play from Me → Plus as well as from Prep. The app version now shows at the bottom of Me and in the ⋮ menu.
   </en-IN>
   <hi-IN>
   अब Plus, Prep के साथ Me → Plus से भी Google Play पर लिया जा सकता है। ऐप का वर्शन Me के नीचे और ⋮ मेन्यू में दिखता है।
   </hi-IN>
   ```
6. **Next → Save → Publishing overview → Send changes for review.**
7. Managed publishing is on: when Google approves (often within a day, sometimes up to 7), press **Publish** in Publishing overview.

## After it's on your phone
1. Update from Play, then swipe the app away and reopen it.
2. **⋮** at the top right: the last line says "Version 0.7.3 (22)".
3. Between 6 am and 10:30 pm, signed in as your test buyer (a free account): **Me → Plus** shows "Get a year on Google Play".
4. Then run the 8 tests in `artefacts/play-billing-runbook-2026-12-01.md`, step 9. **Check that Google's sheet says "test card" before every purchase.**

You don't need 22 to test billing. Version 21 already has the Buy button on **Prep → "See what Plus adds"**,
between 6 am and 10:30 pm.
