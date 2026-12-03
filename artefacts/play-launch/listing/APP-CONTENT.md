# App content answers for version 20 (0.7.1), and 21 (0.7.2)

## For version 21 (3 Dec 2026): use these two answers instead
21 is 20 with the price, the free-trial offer and the WhatsApp number removed everywhere (owner, 3 Dec). The Plus page
describes Plus and says "Plus is coming to the app soon"; locked items say "🔒 Plus". The in-app demo hides the price too.
- **Reviewer instructions, step 8:** `8. Paid membership: the app describes "Plus", but nothing can be bought in this version and no price or outside payment is shown. Google Play Billing will be used when Plus goes on sale. No Plus account is needed to review the rest.`
- **Content rating, digital purchases: No** for 21. When Play Billing is switched on, change it to Yes.
- Everything else below holds for 21. Mismatch 1 is fixed in 21.

**Sections 2 to 6 are corrected for 20. Sections 0 and 1 are history: what was wrong in 19.** Order of steps: `../GO-LIVE.md`.

1 Dec 2026. Checked against the Android code, the server code and the live `/config` and privacy page. Play Console →
**Monitor and improve → Policy and programs → App content**. Paths below are under `android/app/src/main/java/com/upscpods/app/`.

## 0. If you ship version 20 (0.7.1): what is still open
Checked in the code on the Android branch (e21d65b) and server branch (89fc6df). Not merged or live when this was written.
- **Mismatch 1 (price and WhatsApp number): owner decided 1 Dec, shown, known rejection risk.** Build 20 ships with them showing to everyone, Google's reviewer included. Nothing in these answers hides it. If Google rejects for this, the two honest ways out are turning Play Billing on or removing the price and number for everyone in the next build.
- **Fixed in code, 20:** block and report for members (2); report on software replies (3); "Spot a mistake" sends (4); policy link in the app (5); privacy text (6).
- **Fixed on the server branch, not deployed yet:** privacy page gaps (7) and `https://app.aspiran.in/legal/delete`. Deploy before review, then use that as the deletion link.
- **Mocks, Chai card count and the slow past-papers page:** fixed in dcac6ae. **Still to check in 20:** Answer Studio says it blocks apps (`ui/AnswerStudio.kt:211`), which the Play build doesn't do.
- The Data safety CSV still holds for 20: turning analytics off stops only the outside analytics; our own usage counts still go.

## 1. Mismatches: fix or decide before you send 19 for review

| # | What's wrong | Where | Who | How serious |
|---|---|---|---|---|
| 1 | **The app shows ₹3,999 and a WhatsApp link to get Plus, while Play Billing is off in 19.** Google can read this as taking people outside Play to pay. | `ui/PrepScreens.kt:687-716, 791-799, 1071-1072, 1214-1215, 1224`; `ui/Tour.kt:171`; `ui/CurrentAffairsScreens.kt:550,556`; `ui/MockIntelScreen.kt:253` | Owner | **Owner decided 1 Dec, shown, known rejection risk.** Still the most likely reason for a rejection |
| 2 | **No way to block or hide another member.** Play asks for report *and* block wherever people chat. | pods, rooms and centre chat. Report exists: `ui/PodScreen.kt:158,174`, `ui/InstituteScreen.kt:433,450` | Android + server | Blocks launch |
| 3 | **Some written-by-software replies have no Report button.** Play's AI-generated content policy asks for in-app reporting of them. Present for Chotu chat (`ui/ChotuScreen.kt:344-349, 418-443` → `/chotu/report`) and Jeetu (`ui/Jeetu.kt:276` → `/jeetu/report`). **Missing:** Explain simpler (`ui/ChotuScreen.kt:494`); Chotu in the pod (`ui/PodScreen.kt:482-485`); pod friends (`ui/PodScreen.kt:486, 546-556`, and line 158 leaves them out); answer marking (`ui/AnswerStudio.kt:402`); interview follow-up (`ui/InterviewScreen.kt:125-126`); centre first answer (`ui/InstituteScreen.kt:555` on) | Android | Blocks launch |
| 4 | **Chai card "Spot a mistake? Tell us" sends nothing** but says it was reported. | `ui/ChaiScreen.kt:303` | Android | High: untrue to members |
| 5 | **No privacy policy link inside the Android app.** Play wants it in the app and in Console. | nowhere in `android/` | Android | Blocks launch |
| 6 | **"What leaves this phone" is wrong:** says Chotu questions aren't saved (they're kept 180 days) and mentions a phone number (19 has no phone sign-in). | `ui/MeScreens.kt:283-291` | Android | High: contradicts Data safety |
| 7 | **The privacy page leaves things out:** says sign-in is Google only (username and password is on); Fish Audio, which gets a reply's text when someone taps Listen; photos sent to a pod or room (kept 7 days); centre doubt photos (kept); recovery email. | `server/public/legal/privacy.html` | Server | High |
| 8 | **aspiran.in/privacy must not be the policy link.** It is headed "Draft for legal review", mentions unfilled placeholders, and says the app's notice comes later. | website | Site | High. Use the link in section 2 |
| 9 | **The Data safety form made for 18 is wrong.** Use the new file. | section 6 | You | Blocks launch |
| 10 | **"3 current-affairs cards a day" isn't true.** Of the 30 days to 30 Nov, 13 had no cards, and several had 1 or 2. The caption and text no longer say it. | live content | Content | Already fixed in this pack |

A name rule to know: your "no AI labels" rule is fine with Google. Its AI policy asks for reporting and safe output,
not a visible label. Data safety and these answers still have to tell Google the truth.

## 2. Privacy policy
`https://app.aspiran.in/legal/privacy`

(Not `aspiran.in/privacy`, see mismatch 8. Not `aspiran.in/legal/privacy.html`: it doesn't exist.)

## 3. App access
Choose **All or some functionality is restricted**, then add one instruction.

- Before you start: install 20 on your phone, tap **Join free**, tick 18+, choose **Use username and password**, and make
  a fresh account just for Google. Type its username and password into Console yourself. Don't save them in this folder
  or send them to Claude. Open the app once with that account and finish the last screen, so the reviewer lands in the app.
- Name: `Reviewer sign-in`
- Instructions to paste:

```text
1. Open the app. On the first screen, tap "I already have an account".
2. Tap "Use username and password" and enter the username and password given here. No email, phone number or one-time code is needed.
3. If a last screen asks for a name, type any name, tick the 18+ box and continue.
4. Main areas are the five tabs: Adda, Pod, Chotu, Prep and Me.
5. Chat with the study buddy: Chotu tab. Each reply has a Report button under it.
6. Member chat: Pod tab. Tap the three dots by someone's message to report it or block the person.
7. Need to talk (emergency number 112): the three-dot menu, top right, on every tab.
8. Paid membership: the app shows "Plus" at Rs 3,999 a year on the tour and on locked Prep features, with a WhatsApp number to ask about it. Nothing is paid for inside this version, and Google Play Billing is not switched on yet. No Plus account is needed to review the rest.
9. Account deletion: Me > My Path > Delete my account and data.
The Federalism topic on the first screen also opens without any account.
Coaching centre screens need a code from a centre and are not needed for review.
```

**If Play Billing is switched on before review, replace step 8 with:** `8. Paid membership: Plus, Rs 3,999 for one year, is bought with Google Play inside the app. It does not renew. No Plus account is needed to review the rest.`

## 4. Short answers

| Section | Answer | Checked against |
|---|---|---|
| Ads | **No ads** | No ad library in `android/app/build.gradle.kts` |
| Advertising ID | **No** | No ad library and no permission in the app's manifest. Look at the merged list in Console → App bundle explorer; if `AD_ID` shows there, tell Claude |
| Target audience | **18 and over only.** Not appealing to children | 18+ tick at sign-up |
| News app | **No** | Current-affairs study cards, not a news service. **Don't** choose the News category: use Education |
| Government app | **No**, not made by or for a government | Full description says so and links upsc.gov.in |
| Financial features | **My app doesn't provide any financial features** | No lending, wallet or trading |
| Health apps | **My app does not have any health features** | There's a breathing exercise and sleep or mood notes kept on the phone, as study wellbeing. If Console offers "Stress management, relaxation, mental acuity", ticking that alone is the careful answer. Never tick a medical one |
| Foreground service | Not asked: the permission is removed in 19 | Merged manifest |
| Accessibility service | Not asked: the Play build removes it | `src/release/AndroidManifest.xml`. So the listing must not say Focus blocks apps on Android; it doesn't |
| Camera, microphone, location, contacts | None asked for | Only internet and notifications. Photos come from the phone's own camera app or picker |
| Account deletion URL | `https://app.aspiran.in/legal/delete` | Only after Claude says it's live. The imported Data safety file fills in `/legal/privacy#delete`, which also works: change it on the form |
| Delete some data without the account | **Yes**, same link, as in the v18 form. In 19 the app itself only deletes everything at once; part-deletion is by writing to hello@aspiran.in | `server/public/legal/privacy.html` |

## 5. Content rating (IARC questionnaire)
Category: **Reference, News or Educational** (or All other app types). Then:

- Violence, sex, language, drugs, gambling: **No** to all.
- Do users interact or exchange content? **Yes** (pods, rooms, centre chat; text and photos)
- Can users block other users? **Yes** (20 has Block on pod, room, private note, Answer hour and centre messages)
- Can users report users or content? **Yes**
- Is chat moderated? **Yes** (reports go to the admin queue)
- Shares the user's location with others? **No**
- Digital purchases? **Yes.** Plus is a paid digital membership the app advertises (₹3,999 a year). Members ask for it on WhatsApp; there is no Play checkout while billing is off. Say exactly that if Google asks. Once billing is on: bought through Google Play only
- Cash rewards, unrestricted internet: **No**

Distress wording exists, and Need to talk offers the emergency number 112 (no other helplines). If a question asks about self-harm: the app doesn't show or encourage it.

## 6. Data safety
Import `data_safety_import-2026-12-01-v19.csv` from this folder (Data safety → **Import from CSV**). 29 rows differ from the v18 file:

| Change | Why |
|---|---|
| Other user content: no longer "processed temporarily" | Chotu chats are kept 180 days, Plus study profiles are written nightly, centre doubts are kept |
| Other user content: purposes add **Analytics** and **Personalisation** | Chats improve the app; profiles personalise it |
| Other user content, Photos, Messages: now also **Shared**, for App functionality | Chotu, answer photos and @Chotu pod text go to Google, Groq or NVIDIA. Some run on free or developer terms that let them keep and use it, so they don't count as simple service providers |
| App interactions, Other actions, Device ID: now **required** | The privacy switch stops PostHog only; our own usage counts still go |
| Other actions: adds **Personalisation** | Study facts feed the study profile |
| Email: now **optional** | Username accounts don't need one |
| Files and docs: **removed** | 19 uploads no files, only photos |
| Phone number: **removed** | 19 has no phone sign-in or phone field |

Unchanged and right: encrypted in transit, account by username and password or Google, deletion link, name, purchase
history, crash logs. Answer photos themselves aren't stored (only marked and dropped); Photos stays "kept" because
pod photos last 7 days and centre doubt photos stay.

After importing, read the preview: it should say **data is shared** and **data is collected**. If the import is refused,
copy Google's message to Claude. If billing is on by then, purchases stay as they are.

## Added later on 1 Dec
- Build 20 (0.7.1, commit 806c892 on the Android branch) says it adds report and block and true privacy text. These answers were checked against 19. Re-check them against 20 if that is the build you upload.
- Deletion link: the server branch adds `https://app.aspiran.in/legal/delete`. It is 404 until deployed; switch to it only after that.
- Never use aspiran.in/privacy as the policy link: it is a draft that covers only the website.
- False on screen in 19: Mocks says "written by our editors" and that blocked apps stay closed; Answer Studio says it blocks apps in Focus (not in the Play build); PyqScreens.kt:66 says "once our editors have checked them"; Adda says three Chai cards even on days with fewer.
- Past papers page (PyqScreens.kt:62) draws about 1,000 questions at once and crashed here. The Mac was often asleep during the test, so the freeze needs a retest; drawing them all at once is true in the code.
- Content typos: Prelims 2025 Q21 "Til. Croatia", Q83 "space missions 4". Some Hindi Chai cards are badly broken (20 Nov).
