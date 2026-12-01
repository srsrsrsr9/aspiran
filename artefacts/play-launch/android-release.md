# Android: first public Play release (1 Dec 2026)

## Verdict: build version 20 (0.7.1). Don't ship 19.
**Versions 18 and 19 crash on past papers** (Prep > Practice > PYQ), so 18 is not a safe fallback either. Version 19 also has: no way to block a member, no visible report button, privacy text that wasn't true, "checked by editors" claims, and account deletion that wiped the phone even when the server delete failed. Release lint also failed on it. Version 20 fixes these.

## Plus price while Play Billing is off: decided, shown
Decided by the owner, 1 Dec 2026: keep it showing. Version 20 shows the ₹3,999 price, the free trial and the WhatsApp number.
**Known risk:** Google can reject the app under its payments policy, which doesn't allow pointing people to pay outside Play.
**Fallback if that happens:** in `android/app/build.gradle.kts` line 43 change `!=` to `==`, raise versionCode to 21 (or the next unused number), build and upload again.
Where (in `ui/`): `PrepScreens.kt` about 687-716, 789, 1071, 1214, 1224; `Tour.kt` 171; `CurrentAffairsScreens.kt` 550, 556; `MockIntelScreen.kt` 253.
No Cashfree or web checkout link was found in the app. Admin announcements open any link: never link one to a checkout.

## What was fixed in 20
Report and block in pods, rooms, private notes, Answer hour and centre chat, with unblock in Me > Privacy; reports that really send; true privacy text with policy and terms links; consent wording; honest deletion; no editor or developer wording; two dead Need to talk buttons removed; 32-bit phones never offered the on-phone model; two lint errors; the tour's raw browser error when offline.

## The past-papers crash (confirmed, fixed)
Tested with all 86 papers in `content/pyq/pyq.json` (2,753 questions; 2,750 show in the app) on a small emulator (720x1280, 3 GB, 192 MB app heap).
- **Before:** tapping Start froze the page for over 20 seconds, then the app closed with "out of memory". `ui/PyqScreens.kt:62` drew a whole paper at once (about 1,000 questions). Versions 18 and 19 have the same line.
- **After:** the page opens within the 2 seconds the test waits; 40 fast scrolls, no freeze or crash, 46 MB of app memory. A picked answer is still there after scrolling away and back. The papers are also read off the main thread, and a new test checks that no two questions share an id.

## What version 20 shows for Plus
As built by default (Play Billing off), seen on screen: "₹3,999 a year", "Special offer: eligible candidates can try Plus free", WhatsApp number 98766 56573 as a link, and a "WhatsApp us to know more" button. Same as 18 and 19.
With `PLUS_OFFER` off: that release build compiles, and no WhatsApp link is left anywhere in its code. It wasn't walked on screen. The list of what Plus does stays.

## Nothing you rely on was removed without saying so
Removed or reworded: "checked by / written by our editors" claims; two Need to talk buttons that did nothing; "your blocked apps stay closed" and "Timed" on mocks (blocking isn't in the Play build); "three" from "Three short cards" on Chai; the Focus row and list where focus blocking is off; the on-phone Chotu download on 32-bit phones; and the raw Google error (the friendly message keeps "Copy error details"). Price, trial and WhatsApp are unchanged.

## Evidence
- 19: 39 unit tests pass; debug and release bundle build; release lint fails (2 errors).
- 20, final code: 45 unit tests, 0 failed; release APK, release bundle (throwaway key) and release lint all BUILD SUCCESSFUL on 1 Dec.
- Target SDK 36, min 26. Native code 16 KB aligned. No ad id, no foreground service, no open network traffic, no backup, no deep links. Only MainActivity and library parts are exported.
- App Links not added: the server has no assetlinks.json.
- Emulator walk (debug build, local server, test sign-in), all working: front door, offline cold start, onboarding, sign-in, consent, first Chai to the end, "Spot a mistake", Adda, Pod, Chotu page, Prep, past papers, Mocks, Plus, Me, Need to talk, Privacy with links, report in a room (the report reached the server), block, Blocked people and unblock, deletion offline ("Not deleted yet…", nothing wiped), deletion online (done, back to the start), the tour offline ("The tour needs the internet", Try again).
- Largest text (1.5x): usable. The Plus strip is cut to "Every mock" and the fourth syllabus number runs off the edge. Cosmetic.
- Hindi: works, but most labels on Pod, Prep, Me and the start page stay in English. The listing must not promise a Hindi app.

## Not tested, ever
- Real Google sign-in, Play Billing, Play update card, notifications, a real phone, video, voice.
- Online Chotu and study helper replies (no keys locally), so their Report buttons were checked in code only. Centre chat and private lead notes likewise.
- The release APK was walked only at the front door and offline cold start, before the last changes. The walk above used the debug build of the same code.
- The past papers test used the repo's papers, not the live server's answer (it needs sign-in).
- Early on, this work by mistake installed a debug build on the listing session's "Shots" emulator and overwrote its test app settings. That session was told.

## Known, not blocking
- The Chotu notice says "Until now your chats stayed on this phone", which is odd for a new member.
- https://app.aspiran.in/legal/delete must be live before review. The report limit is 30 a day per person.

## Your steps (macOS)
1. Finish the check. In Terminal:
   ```
   cd ~/Documents/app/android
   ```
   Success: the prompt ends in `android`. Failure ("no such file"): check the folder name.
2. Open the **main** folder's `android` in Android Studio (Firebase settings live only there). Success: Gradle sync finishes. Failure: send the red text.
3. Check the version in `app/build.gradle.kts`: versionCode 20, 0.7.1. Failure (still 19): this branch isn't merged yet; stop.
4. Build > Generate Signed App Bundle > Android App Bundle > your upload key > release. Success: "generated successfully" and no Firebase warning. Failure (Firebase values missing): wrong folder; stop.
5. Play Console > Testing > Internal testing > new release > upload `android/app/build/outputs/bundle/release/app-release.aab`. Success: it shows 20 (0.7.1). Warnings about a deobfuscation file or native symbols are harmless. Failure "version code already used": stop and tell us.
6. Play Console > Test and release > App integrity > App signing: copy the **app signing key** SHA-1. Firebase > Project settings > Android app `in.aspiran.app` > Add fingerprint. Success: it is listed. Already there: skip.
7. Install from the internal testing link and do the phone check. Only if all pass, promote to production. A first production release can't be staged: it goes to everyone.

## Phone check (10 minutes, installed from Play)
1. Continue with Google. If it fails, tap "Copy error details" and send it: usually step 6.
2. Finish today's Chai; tap "Spot a mistake".
3. Pod: open a room, tap the dots by someone's message, Report, then Block; unblock in Me > Privacy.
4. Me > Need to talk: the call button opens the dialler (don't call).
5. Aeroplane mode: tour shows "needs the internet" with Try again. Delete my account (spare account) says nothing was deleted.
6. Hindi, then the phone's largest font: nothing cut off.
7. Plus: shows the price and the WhatsApp button. Back online, delete the spare account.

## Release notes (paste in Play)
Welcome to Aspiran. Short daily Chai cards, practice and mocks, study rooms, and Chotu, your study buddy. English, with Hindi where it's ready.
In this version: report or block anyone in a room or pod, a clearer privacy page with our policy and terms, safer account deletion, and fixes for small phones and poor internet.
