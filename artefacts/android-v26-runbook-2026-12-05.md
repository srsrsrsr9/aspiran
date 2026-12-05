# Android version 26 (0.8.3): build and publish (5 Dec 2026, Mac)

Version 26 includes everything in 25 (the 60-second win; see `android-v25-runbook-2026-12-05.md`) and 24. **If 25 is not
published yet, skip it and publish only 26:** in Production, a new release replaces one that isn't fully out yet.

## What's new in 26: District Dispatch
- **Practice → "District Dispatch: the UPSC game"** (right under Answer Studio). Start opens https://aspiran.in/dispatch/
  in the phone's browser, with sound off to begin with (the speaker button turns it on).

**Not checked by Claude:** written in the cloud, where there is no Android Studio, so it has not been compiled or run.
Step 3 is the compile check: if it fails, send Claude the first red error line.

## Steps
1. In Terminal:
   ```bash
   cd ~/Documents/app && git pull origin main
   ```
   - Success: it lists the changed files, or "Already up to date".
   - Failure about local changes: stop and tell Claude.
2. Open `~/Documents/app/android` in Android Studio. Wait for Gradle sync to finish.
   - Check `app/build.gradle.kts` says versionCode 26, versionName "0.8.3".
3. **Build → Generate Signed App Bundle or APK → Android App Bundle** → your upload key and its passwords → **release** → Create.
   - Success: "generated successfully". The file is `android/app/build/outputs/bundle/release/app-release.aab`.
   - Failure with a red error in `PracticeScreen.kt` (new in 26) or any file listed in the v25 runbook: copy the first error line to Claude.
   - Failure "keystore password was incorrect": retype it. Claude never has it.
4. **Phone check first (Internal testing):** Play Console → **Test and release → Testing → Internal testing → Create new
   release** → upload the .aab → Save → Roll out. Install it from the internal testing link, sign in, then:
   - Do the v25 checks (Today's 60-second win, Close the Day guess, the garden counts).
   - Practice → scroll to "District Dispatch: the UPSC game" → Start. The game opens in the browser, silent until you tap the speaker.
   If anything crashes or looks wrong, stop and tell Claude which screen.
5. Play Console → Aspiran → **Test and release → Production → Create new release** → **Add from library** → pick 26 (0.8.3).
   - Play may show the native-code debug symbols warning: it is harmless, press Save.
6. Release notes (English): "Today opens on a 60-second win: one real UPSC question that lights up its topic in your syllabus garden. New in Practice: District Dispatch, a UPSC strategy game. Run a district as IAS or IPS for five days."
   Hindi: "अब 'आज' 60 सेकंड की जीत से खुलता है: UPSC का एक असली सवाल, जो आपके syllabus बगीचे में उसका topic जला देता है। Practice में नया: डिस्ट्रिक्ट डिस्पैच, UPSC का गेम। IAS या IPS बनकर पाँच दिन ज़िला चलाइए।"
7. **Next → Save → Send for review.** Managed publishing is on, so after approval press **Publish** in Publishing overview.
