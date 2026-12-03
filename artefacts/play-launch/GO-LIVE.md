# Aspiran on Google Play: every step to go live (Mac)

3 Dec 2026. **This is the only document you need.** Do the parts in order. Claude doesn't sign in, upload, publish,
change switches or type passwords; those are yours.

**What you're publishing: version 21 (0.7.2).** Don't publish 18 or 19 (they crash on past papers) or 20 (it shows
₹3,999 and a WhatsApp number). 21 shows **no price and no way to pay**. The Plus page describes Plus and says "Plus is
coming to the app soon". Play Billing stays off; you can switch it on later without a new build.

**Already done:** Cloudflare login and server deploy; version 20 uploaded to internal testing; Play's SHA-1 and SHA-256
in Firebase; the app-links file on app.aspiran.in; hello@aspiran.in receives mail.

---

## Part 1. Build 21 (Android Studio, about 10 minutes)

1. Android Studio → **File → Open** → `~/Documents/app/android` → wait until the sync at the bottom finishes.
   - Failure, red text: send it to Claude.
2. Open `app/build.gradle.kts` and check it says `versionCode = 21` and `versionName = "0.7.2"`.
   - Says 20: Android Studio has an old copy. Close it, open the folder again, check again.
3. **Build → Generate Signed App Bundle or APK → Android App Bundle → Next** → your upload key and its passwords → **Next** →
   **release** → **Create**.
   - Success: "generated successfully". The file is `~/Documents/app/android/app/build/outputs/bundle/release/app-release.aab`.
   - Failure that mentions Firebase: you opened the wrong folder. Any other red text: send it to Claude.

## Part 2. Upload 21 to internal testing (5 minutes)

1. Play Console → Aspiran → **Test and release → Testing → Internal testing → Create new release**.
2. Drag in `app-release.aab`. Wait for "21 (0.7.2)" to show.
   - Failure "version code 21 has already been used": stop and tell Claude.
3. Release notes. Paste this, including the tags:

```text
<en-IN>
Welcome to Aspiran. Short Chai current-affairs cards, practice and mocks, past papers, study rooms, and Chotu, your study buddy. English, with Hindi where it's ready.
In this version: report or block anyone in a pod or room, a clearer privacy page with our policy and terms, safer account deletion, and fixes for small phones and poor internet.
</en-IN>
<hi-IN>
Aspiran में स्वागत है। छोटे चाय कार्ड (करंट अफ़ेयर्स), अभ्यास और मॉक, पुराने प्रश्नपत्र, पढ़ाई के रूम, और आपका स्टडी साथी Chotu। अंग्रेज़ी में, और जहाँ तैयार है वहाँ हिंदी में।
इस वर्शन में: पॉड या रूम में किसी की रिपोर्ट या ब्लॉक, नीति और शर्तों के साथ साफ़ प्राइवेसी पेज, सुरक्षित अकाउंट डिलीट, और छोटे फ़ोन व कमज़ोर इंटरनेट के लिए सुधार।
</hi-IN>
```

4. **Next → Save and publish.** Two warnings ("no deobfuscation file", "native code without debug symbols") are normal.
   Ignore them.
   - Success: Internal testing shows 21 (0.7.2) as available.

## Part 3. Phone check (15 minutes)

On your phone, open the internal testing link and update Aspiran from Play (Play Store → Aspiran → Update). Then:

1. **Sign in with Google.** If it fails, tap "Copy error details" and send it to Claude.
2. **Plus:** Prep → Plus. You should see **no ₹ price, no WhatsApp**, and "Plus is coming to the app soon". Locked items
   elsewhere say only "🔒 Plus". On the first screen, the Federalism demo's last page shows no price either.
3. Open today's Chai and tap "Spot a mistake".
4. Pod: open a room, tap the three dots by someone's message → Report, then Block. Unblock in Me → Privacy.
5. Top-right ⋮ → Need to talk: the call button opens the dialler. Don't call.
6. Ask Chotu one question, then tap Report under the reply.
7. Switch to Hindi, then the phone's largest font: nothing important is cut off.
8. Aeroplane mode: the demo says it needs the internet, with Try again.

All fine: go on. Anything wrong: stop and send a screenshot to Claude.

## Part 4. Four settings (10 minutes)

Admin is https://admin.aspiran.in/admin.
1. **Admin → Helpers and usage:** set **1,500 calls** and **5,000,000 tokens** a day. Save, reload the page.
   - Success: the new numbers stay. You get a mail at 80% of these.
2. **Admin → Staff:** add at least one named moderator besides you.
3. **Admin → Feature flags:** leave **password_login on** (Google's reviewer uses it), and **play_billing off**.
4. **Optional, recommended: Cloudflare usage mail** (you're on the free plan). It mails you at 60% and 85% of any free
   daily limit, so you know when to buy Workers Paid ($5 a month).
   1. https://dash.cloudflare.com → account **chotu** → **Manage account → Account API tokens → Create token → Create Custom Token**.
   2. Name `usage-watch`. Permissions: **Account → Account Analytics → Read** (only that). Account resources: **Include → chotu**.
      **Continue to summary → Create token**. Copy the key. Don't paste it into chat or a file.
      - No "Account API tokens": use **My Profile → API Tokens** instead, same settings.
   3. In Terminal, one line at a time:
      ```bash
      cd ~/Documents/app/server
      ```
      ```bash
      npx wrangler secret put CF_ANALYTICS_TOKEN --env production
      ```
      Paste the key when asked and press Return. Nothing shows while you paste.
      - Success: `✨ Success! Uploaded secret CF_ANALYTICS_TOKEN`. Failure about logging in: run `npx wrangler login`, then repeat.
   4. Within half an hour, hello@aspiran.in gets "Aspiran: needs a look" saying "The free-plan usage check is working".
      If it says it couldn't read the numbers, forward it to Claude.

## Part 5. Store listing (30 minutes)

Play Console → **Grow users → Store presence → Store listings** → on the "Default listing" card, **Edit default listing**
(top right of the card). Its language should be English (India) – en-IN. Replace what is there with the text below.

**App name**
```text
Aspiran: UPSC prep, together
```
**Short description**
```text
UPSC prep that sticks: spaced recall in English and Hindi, beside your coaching
```
**Full description**
```text
Aspiran is a study app for the UPSC Civil Services exam, in English and Hindi. It is the layer that makes any prep stick. Keep your coaching, your YouTube teacher or your books. Aspiran helps you remember what you learn there.

WHY IT WORKS
Reading a page again feels like revision, but most of it fades. Recalling an answer from memory, after a gap, makes it last. This is spaced recall. Aspiran brings back what you studied as short questions and flashcards, spaced out over days and weeks. You choose when a card comes back.

TRY BEFORE YOU SIGN UP
A whole topic, Federalism, is open without an account. It takes about 15 minutes and ends in a small set of recall cards.

WHAT YOU GET
• Daily Chai: short current-affairs cards, each with its source
• Syllabus notes you can read or listen to
• Flashcards and spaced recall questions
• Practice questions and mocks
• More than 80 past UPSC papers (questions in English), with UPSC's own answer key wherever it is published
• Mains answer writing: your answer is marked in the app, and you can rewrite it
• The whole syllabus, line by line, with guided walks through topics
• Interactives and illustrated shorts
• Pods: small study groups, with pod friends as study helpers
• Chotu, your study buddy
• Focus blocks for steady study time
• Need to talk: in the menu on every tab, with the 112 emergency number

Marked answers and online Chotu chats have a limit for free members. Marking and Chotu's replies are written by software and can be wrong. You can report a message in the app.

FOR HINDI MEDIUM
Syllabus notes, flashcards and practice questions are written in Hindi too, in UPSC's own terms. Not a line-by-line translation. Current-affairs cards come in both languages. Some buttons and headings are in English.

WHERE THE FACTS COME FROM
Primary sources first: the Constitution, Acts of Parliament, Supreme Court judgments, PIB, RBI, ministry pages, the Economic Survey and NCERT. Cards and notes name their source.

WHAT ASPIRAN DOESN'T DO
• No promise of selection
• No ranks, leaderboards, streaks or public scores
• No ads
• It doesn't replace your teacher

For adults, 18 and over.

NOT A GOVERNMENT APP
Aspiran is an independent app. It is not affiliated with, linked to or endorsed by UPSC or any government body. For official notices, syllabus, question papers and answer keys, see UPSC's own site: https://upsc.gov.in

Privacy policy: https://app.aspiran.in/legal/privacy
Contact: hello@aspiran.in
```

**Pictures** (in Finder, `~/Documents/app/artefacts/`):
- App icon: `play/play-icon-512.png`
- Feature graphic: `play-launch/listing/feature-graphic.png`
- Phone screenshots: `play-launch/listing/screens/en-IN/`, files 1 to 8 in number order.

**Save.** Then for Hindi: left menu **Store presence → Translations** (open its arrow) → **Manage translations** or
**Add language** → **Hindi – hi-IN** → fill these in. If Translations offers only automatic translation, choose your own
translation instead:

**App name (Hindi)**
```text
Aspiran: UPSC तैयारी, साथ में
```
**Short description (Hindi)**
```text
UPSC तैयारी जो याद रहे: हिंदी-अंग्रेज़ी में दोहराव, आपकी कोचिंग के साथ
```
**Full description (Hindi)**
```text
Aspiran UPSC सिविल सेवा परीक्षा की तैयारी का ऐप है, हिंदी और अंग्रेज़ी दोनों में। यह वह परत है जो किसी भी तैयारी को टिकाती है। अपनी कोचिंग, यूट्यूब शिक्षक या किताबें वैसे ही रखिए। वहाँ जो सीखते हैं, Aspiran उसे याद रखने में मदद करता है।

यह काम क्यों करता है
पन्ना दोबारा पढ़ना दोहराव जैसा लगता है, पर उसका बड़ा हिस्सा भूल जाता है। कुछ अंतर के बाद याद से उत्तर निकालने पर बात टिकती है। इसे अंतराल पर दोहराव (spaced recall) कहते हैं। आपने जो पढ़ा, Aspiran उसे छोटे सवालों और फ़्लैशकार्ड के रूप में दिनों और हफ़्तों के अंतर पर वापस लाता है। कार्ड कब लौटे, यह आप चुनते हैं।

खाता बनाने से पहले देखिए
संघवाद का पूरा टॉपिक बिना खाते के खुला है। इसमें करीब 15 मिनट लगते हैं और अंत में दोहराव के कुछ कार्ड मिलते हैं।

आपको क्या मिलता है
• डेली चाय: छोटे करंट अफ़ेयर्स कार्ड, हर कार्ड के साथ उसका स्रोत
• पाठ्यक्रम नोट्स, पढ़ने या सुनने के लिए
• फ़्लैशकार्ड और अंतराल पर दोहराव वाले सवाल
• अभ्यास प्रश्न और मॉक टेस्ट
• UPSC के 80 से ज़्यादा पिछले प्रश्नपत्र (प्रश्न अंग्रेज़ी में), और जहाँ UPSC ने जारी की है वहाँ उसी की उत्तर-कुंजी
• मुख्य परीक्षा उत्तर लेखन: आपके उत्तर की जाँच ऐप में होती है, और आप उसे दोबारा लिख सकते हैं
• पूरा पाठ्यक्रम, पंक्ति दर पंक्ति, और टॉपिक पर गाइडेड वॉक
• इंटरैक्टिव और चित्रों वाले छोटे वीडियो
• पॉड: छोटे अध्ययन समूह, और अध्ययन सहायक के रूप में पॉड फ़्रेंड
• छोटू, आपका पढ़ाई का साथी
• एकाग्र पढ़ाई के लिए फ़ोकस ब्लॉक
• किसी से बात करनी है?: हर टैब के मेन्यू में, आपातकालीन नंबर 112 के साथ

फ़्री सदस्यों के लिए उत्तर की जाँच और ऑनलाइन छोटू से बातचीत की एक सीमा है। जाँच और छोटू के जवाब सॉफ़्टवेयर लिखता है और वे गलत हो सकते हैं। ऐप में किसी संदेश की शिकायत की जा सकती है।

हिंदी माध्यम के लिए
पाठ्यक्रम नोट्स, फ़्लैशकार्ड और अभ्यास प्रश्न हिंदी में भी लिखे गए हैं, UPSC की अपनी शब्दावली में। शब्दशः अनुवाद नहीं। करंट अफ़ेयर्स कार्ड दोनों भाषाओं में हैं। ऐप के कुछ बटन और शीर्षक अभी अंग्रेज़ी में हैं।

तथ्य कहाँ से आते हैं
पहले प्राथमिक स्रोत: संविधान, संसद के अधिनियम, सर्वोच्च न्यायालय के निर्णय, PIB, RBI, मंत्रालयों के पेज, आर्थिक समीक्षा और NCERT। कार्ड और नोट्स अपना स्रोत बताते हैं।

Aspiran क्या नहीं करता
• चयन का कोई वादा नहीं
• कोई रैंक, लीडरबोर्ड, स्ट्रीक या सार्वजनिक स्कोर नहीं
• कोई विज्ञापन नहीं
• यह आपके शिक्षक की जगह नहीं लेता

18 साल और उससे बड़ों के लिए।

यह सरकारी ऐप नहीं है
Aspiran एक स्वतंत्र ऐप है। इसका UPSC या किसी सरकारी संस्था से कोई संबंध नहीं है, और न ही उनका समर्थन मिला है। आधिकारिक सूचना, पाठ्यक्रम, प्रश्नपत्र और उत्तर-कुंजी के लिए UPSC की अपनी साइट देखिए: https://upsc.gov.in

निजता नीति: https://app.aspiran.in/legal/privacy
संपर्क: hello@aspiran.in
```
Hindi screenshots: `play-launch/listing/screens/hi-IN/`, 1 to 8. **Save.**

**Store settings** (left menu: Store presence → **Store settings**): category **Education**. Contact email **hello@aspiran.in**.
Website **https://aspiran.in**.

- Success: no red marks on the listing, 8 screenshots in each language.
- A native Hindi reader should read the Hindi text when you can. It can be corrected after launch.

## Part 6. App content (30 minutes)

Play Console → **Monitor and improve → Policy and programs → App content**. Answer each section.

**Privacy policy:** `https://app.aspiran.in/legal/privacy`. Not aspiran.in/privacy: that page is still a draft.

**App access:** first make a reviewer account. On your phone, open Aspiran signed out, tap **Join free**, tick 18+,
choose **Use username and password** and create a new account just for Google. Open the app once with it and finish the
last screen. Then in Console choose **All or some functionality is restricted → Add instructions**:
- Name: `Reviewer sign-in`. Username and password: type them yourself. Don't send them to Claude.
- Instructions, paste:

```text
1. Open the app. On the first screen, tap "I already have an account".
2. Tap "Use username and password" and enter the username and password given here. No email, phone number or one-time code is needed.
3. If a last screen asks for a name, type any name, tick the 18+ box and continue.
4. Main areas are the five tabs: Adda, Pod, Chotu, Prep and Me.
5. Chat with the study buddy: Chotu tab. Each reply has a Report button under it.
6. Member chat: Pod tab. Tap the three dots by someone's message to report it or block the person.
7. Need to talk (emergency number 112): the three-dot menu, top right, on every tab.
8. Paid membership: the app describes "Plus", but nothing can be bought in this version and no price or outside payment is shown. Google Play Billing will be used when Plus goes on sale. No Plus account is needed to review the rest.
9. Account deletion: Me > My Path > Delete my account and data.
The Federalism topic on the first screen also opens without any account.
Coaching centre screens need a code from a centre and are not needed for review.
```

**Short answers:**

| Section | Answer |
|---|---|
| Ads | **No, my app does not contain ads** |
| Advertising ID | **No** |
| Target audience | **18 and over** only. Not appealing to children |
| News app | **No** |
| Government app | **No** |
| Financial features | **My app doesn't provide any financial features** |
| Health apps | **My app does not have any health features**. If offered, "Stress management, relaxation, mental acuity" alone is the careful tick. Never a medical one |
| Data deletion URL | `https://app.aspiran.in/legal/delete` |
| Delete some data without deleting the account | **Yes**, same link |
| Trader status (also asked here) | Your answer from Part 7 |

**Content rating:** start the questionnaire. Category **Reference, News or Educational**. Email hello@aspiran.in.
- Violence, sex, bad language, drugs, gambling: **No** to all.
- Users interact or exchange content: **Yes**. Users can block others: **Yes**. Users can report: **Yes**. Moderated: **Yes**.
- Shares location: **No**. Unrestricted internet: **No**. Cash rewards: **No**.
- **Digital purchases: No** (nothing can be bought in 21). When Play Billing is switched on later, change this to Yes.
- Questions on self-harm: the app doesn't show or encourage it. Distress wording points to the emergency number 112.

**Data safety:** **Import from CSV** → `~/Documents/app/artefacts/play-launch/listing/data_safety_import-2026-12-01-v19.csv`.
- Read the preview. It should say data **is collected** and **is shared**, encrypted in transit, and that people can ask
  for deletion. Change the deletion link on the form to `https://app.aspiran.in/legal/delete`. Submit.
- Import refused: send Google's message to Claude.

- Success: every App content section shows a green tick.

## Part 7. Trader status and country (10 minutes)

**Trader status** (the blue "Declare your trader status" banner): **Manage account → Account details → About you**.
This is your legal declaration; Claude hasn't answered it. Google allows "not a trader" if you don't distribute in the
EEA or UK, which fits India only. If you later add any EEA or UK country, revisit it first. Google's deadline is
1 Feb 2027, but answer it now. If unsure, ask your adviser.

**Country:** **Test and release → Production → Countries / regions → Add countries / regions** → tick **India** only → Save.
- Success: the list shows 1 country, India.

## Part 8. Production release

1. **Test and release → Production.**
   - You see **Create new release**: go on to step 2.
   - You see **Apply for production access**: apply, answer Google's questions honestly (12 testers for 14 days ran on
     the closed track) and tell Claude. You can't release until Google says yes.
2. **Create new release → Add from library → 21 (0.7.2)**. Paste the same release notes as in Part 2. **Next.**
   Fix red errors only; the two warnings are normal.
3. **Publishing overview:** if it offers **Managed publishing**, switch it on. Google's approval then waits for your click.
4. **Send for review** (from Publishing overview). A first production release goes to everyone in India; it can't be staged.
   - Review usually takes a few days.
   - **Rejected:** send Claude Google's whole message. Change nothing in Console meanwhile.

## Part 9. Launch day

**The evening before**
- [ ] Admin → Backups → **Back up now**. Success: today's file is at the top.
- [ ] Admin → Feature flags: write down which are on.
- [ ] Someone watches Admin → Safety queue from 07:00 to 23:30. If it's only you, keep your phone near.
- [ ] Send a mail to hello@aspiran.in from another account and read it on your phone.

**Publish:** Publishing overview → **Publish** (if you used Managed publishing). Then:

| When | Look at | Fine | If not |
|---|---|---|---|
| First hour | https://app.aspiran.in/health | `"ok":true` | Tell Claude at once |
| First 2 hours, every 15 min | Admin → Home; hello@aspiran.in | accounts going up | Play shows installs but no sign-ups for 30 min: try sign-in on your phone, tell Claude |
| All day | Admin → Safety queue and Moderation | empty | Care alert: act within 15 minutes. Report: within 24 hours |
| Every few hours | Admin → Helpers and usage | below 70% | Raise the limit if spend is fine. At 100% Chotu says "offline"; nothing else breaks |
| 22:00 | Play Console → Ratings and reviews; Admin → reports | | Anything unsafe: hide it, then suspend the account |

The server mails hello@aspiran.in by itself for care alerts, reports, error bursts, the model limit and (with Part 4.4)
Cloudflare's free limits.

**When Play shows "Install" to someone signed out:** tell Claude. Claude switches on the Play links on the website and
web app. Nothing is posted or sent for marketing by itself.

## Later: selling Plus in the app

When you're ready, tell Claude and ask for the Play Billing steps. In short: payments profile, the `plus_yearly` product
(₹3,999, India), a service account and its key on the server, test buyers, then the **play_billing** switch and a test
purchase. Everyone on 21 then sees the Google Play button; no new build. At that point change "Digital purchases" to Yes
in the content rating.

## If something goes wrong with the server
Tell Claude. Claude can put back the previous server version in a minute; nothing on your side changes.
