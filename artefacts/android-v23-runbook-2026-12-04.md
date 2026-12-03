# Android version 23 (0.8.0): build and publish (4 Dec 2026, Mac)

Version 23 includes everything in 22 (the Play Buy button on Me → Plus). If 22 isn't published yet, skip it and publish 23.

## What's new in 23: study in view, every day
- **New tabs: Today · Syllabus · Practice · Pod · Me.** Syllabus and Practice used to sit inside Prep, the 4th tab.
  - **Today** is the day's screen. It shows the syllabus chips and "Your syllabus" first, then the first-week path, Today's 3,
    the week in scenes, and "one topic, N ways". At the bottom are the pod strip and the Adda's extras.
  - **Syllabus** opens with the whole depth in one line: papers, topics, past UPSC questions, pieces to learn from.
  - **Practice** has three chips: Practice, Mocks, My Plan.
- **Chotu sits in the corner** of Today, Syllabus and Practice (the cup). Tap it to chat; ← or Back returns to where you were.
  Once a day a small bubble names one syllabus topic and how many times UPSC has asked about it. Tapping it opens that topic.
  It leans towards the paper the member worries about most. It never shows from 23:30 to 07:00, on result days or on paused days.
- **The first run is now a chat with Chotu**, replacing the "first five minutes" screen. There are four tap-only questions:
  target year, stage, optional and the paper that worries you. Each can be skipped. Then the syllabus fills in paper by
  paper with its counts, and a **Start here** card offers the most-asked topic in that paper. Tapping it opens the topic
  at the top of Syllabus, ready to study. "Today's Chai first" is the other choice. Someone who did the Federalism demo
  is told their demo cards are in Review, and starts on another GS2 topic.
- **Admin → Growth → Activation** now also counts "Answered Chotu's 4 setup questions" and "Opened a first syllabus topic".

Checked by Claude: debug and release builds compile, unit tests and release lint pass, and the server's metrics tests pass.
On an emulator, Claude ran a fresh install through the setup chat to the picked topic, and checked all five tabs, the
Chotu button and Back. Not checked: the emulator wasn't signed in, so the content library was empty there. The question
and piece counts, and Chotu's daily bubble, were not seen with real content. They use the same counting as each topic
card on the Syllabus page.

## Steps
1. In Terminal:
   ```bash
   cd ~/Documents/app && git pull origin main
   ```
   - Success: it lists the changed files, or "Already up to date".
   - Failure about local changes: stop and tell Claude.
2. Open `~/Documents/app/android` in Android Studio. Wait for Gradle sync to finish.
   - Check `app/build.gradle.kts` says versionCode 23, versionName "0.8.0".
3. **Build → Generate Signed App Bundle or APK → Android App Bundle** → your upload key and its passwords → **release** → Create.
   - Success: "generated successfully". The file is `android/app/build/outputs/bundle/release/app-release.aab`.
   - Failure "keystore password was incorrect": retype it. Claude never has it.
4. Play Console → Aspiran → **Test and release → Production → Create new release** → upload the .aab.
   - Success: it shows 23 (0.8.0).
   - Warnings about a deobfuscation file or native symbols are normal; ignore them.
5. Release notes: paste this, including the tags:
   ```
   <en-IN>
   A new home for your prep: Today, Syllabus and Practice are right on the bottom bar. Chotu sits in the corner of every study screen and points you to one topic a day. New here? Chotu asks four quick questions, shows you the whole syllabus and picks where to start.
   </en-IN>
   <hi-IN>
   तैयारी का नया घर: Today, Syllabus और Practice अब नीचे की पट्टी पर हैं। छोटू हर पढ़ाई वाली स्क्रीन के कोने में है और रोज़ एक टॉपिक दिखाता है। नए हैं? छोटू चार छोटे सवाल पूछकर पूरा सिलेबस दिखाता है और बताता है कहाँ से शुरू करें।
   </hi-IN>
   ```
6. **Next → Save → Publishing overview → Send changes for review.**
7. Managed publishing is on: when Google approves (often within a day, sometimes up to 7), press **Publish** in Publishing overview.

## After it's on your phone
1. Update from Play, then swipe the app away and reopen it. **⋮** at the top right: the last line says "Version 0.8.0 (23)".
2. The bottom bar reads Today · Syllabus · Practice · Pod · Me, with Chotu's cup in the bottom-right corner.
3. Syllabus: the line under the title shows the past-question and piece counts (not just papers and topics).
4. To see the new first run yourself: **Me → My Path → Redo the first-run steps**.
   Answer the four questions; the syllabus reveal should show PYQ counts per paper.
