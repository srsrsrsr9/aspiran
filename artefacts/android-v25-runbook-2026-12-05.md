# Android version 25 (0.8.2): build and publish (5 Dec 2026, Mac)

Version 25 includes everything in 24 (Marks Back, and the first release shrunk with R8; see
`android-v24-runbook-2026-12-04.md`). **If 24 is still in review or rolling out,** you can either let it finish and then
publish 25 over it, or skip 24 and publish only 25: in Production, a new release replaces one that isn't fully out yet.

## What's new in 25: the 60-second win (the same as the web app since 5 Dec)
- **Today opens on one real UPSC Prelims question** (2013–2026, UPSC's own answer key) tied to its syllabus topic.
  One tap lights that topic in the garden, with a short leaf bloom and one light buzz (no bloom when the phone's
  animations are off). Then a short reveal that changes each time (when UPSC asked it, the same topic another year, how
  far into the paper). Three a day, then "Today's three are done" and a pick of tomorrow's topic.
- **Honest leaves:** a new topic answered turns light green, right or wrong; a wrong one comes back tomorrow. It turns
  deep green only when answered right again a week or more later.
- **Close the Day** has one optional guess at tomorrow's first question; the morning opens on it.
- **The garden never shows a bare 0** ("Light your first leaf"), and the four counts can no longer wrap letter by letter.
- "Late night" instead of "Good evening" between 11 pm and 4 am.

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
   - Check `app/build.gradle.kts` says versionCode 25, versionName "0.8.2".
3. **Build → Generate Signed App Bundle or APK → Android App Bundle** → your upload key and its passwords → **release** → Create.
   - Success: "generated successfully". The file is `android/app/build/outputs/bundle/release/app-release.aab`.
   - Failure with a red error in `QuickWin.kt`, `TodayScreen.kt`, `VineGarden.kt`, `CloseTheDayScreen.kt` or
     `MainActivity.kt`: copy the first error line to Claude.
   - Failure "keystore password was incorrect": retype it. Claude never has it.
4. **Phone check first (Internal testing):** Play Console → **Test and release → Testing → Internal testing → Create new
   release** → upload the .aab → Save → Roll out. Install it on your phone from the internal testing link, sign in, and:
   - Today: the "Your 60-second win" card is at the top (it needs the library to load once, so give it a few seconds
     online). Answer it: the leaf blooms, a line says what happened to the topic, and "One more" brings the next.
   - Answer all three, then "See today's garden": pick a topic for tomorrow.
   - Open Close the Day: "A guess for tomorrow (optional)" is there; tap an option. (You don't have to save the day.)
   - The Syllabus garden: the counts row reads on one or two clean lines, never one letter per line.
   - Also open Practice → Mains answer, Me → Plus and Chotu, since this build is still shrunk with R8.
   If anything crashes or looks wrong, stop and tell Claude which screen.
5. Play Console → Aspiran → **Test and release → Production → Create new release** → **Add from library** → pick 25 (0.8.2).
   - Play may show the native-code debug symbols warning: it is harmless, press Save.
6. Release notes (English): "Today opens on a 60-second win: one real UPSC question that lights up its topic in your syllabus garden. Plus a guess for tomorrow in Close the Day."
   Hindi: "अब 'आज' 60 सेकंड की जीत से खुलता है: UPSC का एक असली सवाल, जो आपके syllabus बगीचे में उसका topic जला देता है। साथ में Close the Day में कल के लिए एक अनुमान।"
7. **Next → Save → Send for review.** Managed publishing is on, so after approval press **Publish** in Publishing overview.
