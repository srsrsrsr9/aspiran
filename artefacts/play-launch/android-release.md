# Android: first public Play release (1 Dec 2026)

## Verdict: build version 20 (0.7.1). Don't ship 19.
Version 19 works, but it has: no way to block a member, no visible report button, privacy text that wasn't true, "checked by editors" claims, and account deletion that wiped the phone even when the server delete failed. Release lint also failed on it. Version 20 fixes these.

## Your decision first: Plus price while Play Billing is off
The app shows the ₹3,999 price, a free trial and your WhatsApp number to buy Plus. Google can reject an app that points people to pay outside Play.
Nothing was changed: the default keeps today's behaviour. **Recommended:** hide it until Play Billing is on. In `android/app/build.gradle.kts` line 43 change `!=` to `==`.
Where (in `ui/`): `PrepScreens.kt` about 687-716, 789, 1071, 1214, 1224; `Tour.kt` 171; `CurrentAffairsScreens.kt` 550, 556; `MockIntelScreen.kt` 253.
No Cashfree or web checkout link was found in the app. Admin announcements open any link: never link one to a checkout.

## What was fixed in 20
Report and block in pods, rooms, private notes, Answer hour and centre chat, with unblock in Me > Privacy; reports that really send; true privacy text with policy and terms links; consent wording; honest deletion; no editor or developer wording; two dead Need to talk buttons removed; 32-bit phones never offered the on-phone model; two lint errors; the tour's raw browser error when offline.

## Evidence
- 19: 39 unit tests pass; debug and release bundle build; release lint fails (2 errors).
- 20: unit tests (5 new), release APK, release bundle (throwaway key) and release lint all pass. **This run was before the last small edit** (the tour's offline page, `TryDemo.kt`). That edit built as a debug app; the full release run was restarted but not finished.
- Target SDK 36, min 26. Native code 16 KB aligned. No ad id, no foreground service, no open network traffic, no backup, no deep links. Only MainActivity and library parts are exported.
- App Links not added: the server has no assetlinks.json.
- Emulator (small 720x1280 screen, Android, local server, test sign-in): front door, offline cold start, onboarding, sign-in, consent, first Chai to the end, "Spot a mistake" reached the server, Adda, Pod, Chotu, Prep, Me, Need to talk, Privacy with links, room message menu, Block hides the messages.

## Not tested
- Real Google sign-in, Play Billing, notifications, a real phone, online Chotu, video.
- Hindi walk, large font, the Blocked people list and unblock on screen, pressing Report in a room, the offline deletion message, the tour's offline page on screen, the PLUS_OFFER-off build.
- Early on, the audit by mistake installed a debug build on the listing session's "Shots" emulator and overwrote its app settings. That session was told. Only test data.

## Known, not blocking
- After a sleep or restart nothing was lost in the walk. The Chotu notice says "Until now your chats stayed on this phone", which is odd for a new member.
- https://app.aspiran.in/legal/delete must be live before review. The report limit is 30 a day per person.

## Your steps (macOS)
1. Finish the check. In Terminal:
   ```
   cd ~/Documents/app/android
   ```
   Success: the prompt ends in `android`. Failure ("no such file"): check the folder name.
2. Make your choice on Plus above, then open the **main** folder's `android` in Android Studio (Firebase settings live only there). Success: Gradle sync finishes. Failure: send the red text.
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
7. Plus: shows what you chose. Back online, delete the spare account.

## Release notes (paste in Play)
Welcome to Aspiran. Short daily Chai cards, practice and mocks, study rooms, and Chotu, your study buddy. English, with Hindi where it's ready.
In this version: report or block anyone in a room or pod, a clearer privacy page with our policy and terms, safer account deletion, and fixes for small phones and poor internet.
