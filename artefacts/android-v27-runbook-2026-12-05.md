# Android version 27 (0.8.4): build and publish (5 Dec 2026, Mac)

Version 27 includes everything in 23, 24, 25 and 26. Production is on 22, so publishing 27 brings all of them at once.
**If 23 to 26 aren't published yet, skip them and publish only 27:** in Production, a new release replaces one that isn't
fully out yet.

## What's new in 27: Plus that feels like Plus
- **"Welcome to Plus"**, once per account: right after a Google Play purchase is granted, and once for anyone already on
  Plus the first time they open 27. A warm gold page with Chotu's cup (gold rim), "You're on Plus" and "Until <date>"
  (the plan's end date), then every unlocked feature arrives as a tile, one after another, with a short gold-leaf
  shower (about 1.5 s) and one light buzz. No sound. With the phone's animations off, everything is simply there, no
  shower. Each tile opens that feature. Buttons: **Let's start** (to Today) and **See everything in Plus** (Me → Plus).
  It waits during Chotu's tour and in a result week.
- **Always on for members:** a small gold **PLUS** pill beside the title on every tab (tap: Me → Plus); a gold rim on
  Chotu's corner cup; on Me, the Plus row becomes a gold card "Aspiran Plus · until <date>".
- **Me → Plus for members** is new: a gold card with the end date and "Paid once. It doesn't renew by itself." (or
  "A gift…" / "A free trial…" when that's how they got it), then **What's yours now**: every mock paper, mock insights,
  revise my misses, the weekly Chai test, the monthly compilation, every current-affairs scene, answer feedback with no
  limit, Chotu 100 a day, Chotu on the phone, Jeetu (while he's on) and the study profile. Each one opens its screen.
- **Gold "Plus" tags** for members on what Plus opened: the revision tools in Practice and Learn and play, the Plus tools
  page, the four mock-insight readings, and the Plus-only current-affairs scenes.
- Free members see exactly what they saw in 26, and the buy flow is unchanged. English and Hindi throughout.

## Also in this release (from 23 to 26, never published)
- **23:** new tabs Today · Syllabus · Practice · Pod · Me; Chotu in the corner with a daily topic bubble; the first run is
  a short chat with Chotu.
- **24:** Marks Back in Answer Studio (marks out of 10 or 15, "win it back" labs, two quick checks), and release builds
  shrunk with R8 (Play's obfuscation warning).
- **25:** Today opens on the 60-second win (one real UPSC question that lights its topic in the garden); honest leaves;
  Close the Day's guess at tomorrow. **The garden never shows a bare "0 Leaves Lit" any more** ("Light your first leaf"),
  and its counts can't wrap letter by letter.
- **26:** Practice → District Dispatch, the UPSC strategy game (opens aspiran.in/dispatch/ in the browser, silent to start).

Checked by Claude: unit tests (63, including new ones for the end date, the renew line and when the welcome shows),
release lint (0 errors) and debug and release builds pass. On an emulator with debug Plus on, Claude saw the welcome
(during and after the animation), the PLUS pill on Today, Me with the gold card, and Me → Plus, in light and dark, and a
free member's Today and Me unchanged. Screenshots: `artefacts/plus-feel-2026-12-05/`.
Not checked: a real Play purchase (the emulator has no Play billing set up), the welcome with real content, and a free
member's Me → Plus page (the test server's Plus flag is off, so that row is hidden there, as before; its code is unchanged).

## Steps
1. In Terminal:
   ```bash
   cd ~/Documents/app && git pull origin main
   ```
   - Success: it lists the changed files, or "Already up to date".
   - Failure about local changes: stop and tell Claude.
2. Open `~/Documents/app/android` in Android Studio. Wait for Gradle sync to finish.
   - Check `app/build.gradle.kts` says versionCode 27, versionName "0.8.4".
3. **Build → Generate Signed App Bundle or APK → Android App Bundle** → your upload key and its passwords → **release** → Create.
   - Success: "generated successfully". The file is `android/app/build/outputs/bundle/release/app-release.aab`.
   - Failure with a red error: copy the first error line to Claude.
   - Failure "keystore password was incorrect": retype it. Claude never has it.
4. **Phone check first (Internal testing):** Play Console → **Test and release → Testing → Internal testing → Create new
   release** → upload the .aab → Save → Roll out. Install it from the internal testing link and sign in with a
   **licence tester** account that doesn't have Plus yet, then:
   - Me → Plus → **Buy** (Google's test card, nothing is charged). Within a few seconds the **"You're on Plus"** page
     opens: Chotu's gold cup, "Until <a date a year away>" (shorter for a licence tester, as Google sets it), the tiles
     arriving one by one with gold leaves, one light buzz. Tap **Let's start**: Today shows the gold **PLUS** pill and
     Chotu's cup has a gold rim. Me shows the gold "Aspiran Plus · until …" card; Me → Plus shows "What's yours now".
   - Close the app and open it again: the welcome does **not** show a second time.
   - On an account that already has Plus, the welcome shows once on the first open of 27.
   - Quickly do the v25 and v26 checks: Today's 60-second win, the garden counts (no "0 Leaves Lit"), Practice →
     District Dispatch opens in the browser.
   If anything crashes or looks wrong, stop and tell Claude which screen.
5. Play Console → Aspiran → **Test and release → Production → Create new release** → **Add from library** → pick 27 (0.8.4).
   - Play may show the native-code debug symbols warning: it is harmless, press Save.
6. Release notes (English): "Plus now feels like Plus: a welcome when you join, a gold PLUS mark, and one page with everything that's yours. Today opens on a 60-second win: one real UPSC question that lights up its topic in your syllabus garden. New tabs (Today, Syllabus, Practice, Pod, Me), marks out of 10 in Answer Studio, and District Dispatch, a UPSC strategy game."
   Hindi: "अब Plus सच में Plus जैसा लगता है: जुड़ते ही स्वागत, सुनहरा PLUS निशान, और एक पेज पर वह सब जो अब आपका है। 'आज' अब 60 सेकंड की जीत से खुलता है: UPSC का एक असली सवाल, जो आपके syllabus बगीचे में उसका topic जला देता है। नए टैब (Today, Syllabus, Practice, Pod, Me), Answer Studio में 10 में से अंक, और डिस्ट्रिक्ट डिस्पैच, UPSC का गेम।"
7. **Next → Save → Send for review.** Managed publishing is on, so after approval press **Publish** in Publishing overview.
