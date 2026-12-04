# Android version 24 (0.8.1): build and publish (4 Dec 2026, Mac)

Version 24 includes everything in 22 and 23 (see `android-v23-runbook-2026-12-04.md` for what those add). If 22 or 23
isn't published yet, skip them and publish 24.

## What's new in 24: Marks Back in Answer Studio
- After a second opinion, the answer shows **marks out of 10** (15 for a 250-word answer), with marks per part and
  "N marks you can win back".
- Each part that fell short can carry a **"Win it back: play the … lab"** button that opens that lab on aspiran.in.
- **Two quick checks** (tap an option) on what the answer missed, before the rewrite.
- Older servers send none of this, and the screen looks as it did in 23.
- Not in Android yet: marking the rewrite (the web app has it). It comes in the next version.
- **Fixes Play's "DEX code optimization is below our threshold: Obfuscation (1%)" (fix by Feb 2027).** Release builds
  are now shrunk and obfuscated with R8 (`isMinifyEnabled` and `isShrinkResources` on, rules in `app/proguard-rules.pro`).
  This is the first release built this way, so it is the riskiest part of 24: a class R8 removed by mistake shows up as a
  crash on a screen, not as a build error. Step 4 below is a quick phone check before it goes to everyone.

**Not checked by Claude:** this build was written in the cloud, where there is no Android Studio, so it has not been
compiled or run. Step 3 below is the compile check: if it fails, send Claude the first red error line.

## Steps
1. In Terminal:
   ```bash
   cd ~/Documents/app && git pull origin main
   ```
   - Success: it lists the changed files, or "Already up to date".
   - Failure about local changes: stop and tell Claude.
2. Open `~/Documents/app/android` in Android Studio. Wait for Gradle sync to finish.
   - Check `app/build.gradle.kts` says versionCode 24, versionName "0.8.1".
3. **Build → Generate Signed App Bundle or APK → Android App Bundle** → your upload key and its passwords → **release** → Create.
   - Success: "generated successfully". The file is `android/app/build/outputs/bundle/release/app-release.aab`.
   - Failure with a red error in `AnswerStudio.kt` or `Community.kt`: copy the first error line to Claude.
   - Failure "keystore password was incorrect": retype it. Claude never has it.
4. **Phone check first (because of R8):** Play Console → **Test and release → Testing → Internal testing → Create new
   release** → upload the .aab → Save → Roll out. Install it on your phone from the internal testing link and open:
   sign-in, Today, Syllabus, Practice → Mains answer (get one answer marked), Me → Plus, and Chotu. If anything crashes,
   stop and tell Claude which screen.
5. Play Console → Aspiran → **Test and release → Production → Create new release** → **Add from library** → pick 24 (0.8.1).
   - Success: it shows 24 (0.8.1). The "no deobfuscation file" warning should be gone now (the mapping file is inside
     the .aab). The native-code debug symbols warning may remain: it is harmless, press Save.
6. Release notes (English): "Answer Studio now gives marks out of 10, shows the lab that wins each lost mark back, and two quick checks before you rewrite."
   Hindi: "आंसर स्टूडियो अब 10 में से अंक देता है, हर कटे अंक को वापस पाने वाली लैब दिखाता है, और दोबारा लिखने से पहले दो छोटे सवाल पूछता है।"
7. **Next → Save → Send for review.** Managed publishing is on, so after approval press **Publish** in Publishing overview.
