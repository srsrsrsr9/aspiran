# Play Billing: set it up and test it (1 Dec 2026, Mac)

For the owner. About an hour of work, plus waiting for Google. Claude doesn't sign in to Google, handle keys, or change flags.

**What you're setting up:** one product, `plus_yearly`, ₹3,999, a year of Plus, paid once. It doesn't renew by itself.
A member buys in the app, Google takes the money, our server checks the purchase with Google and opens Plus.

**The safe order:** profile → upload 20 → product → service account → key on the server → test buyers → switch on → test.
You can launch publicly before this is finished: billing stays asleep until step 8.

**Not proven yet:** our code has never run a purchase against Google. Step 9 is the first real test, so don't skip it.

Wait for Claude to say two things first: "version 20 is merged" and "the server is deployed". The server update makes a test
purchase give one day of Plus instead of a year. Without it, test buyers get a full year.

---

## Step 1. Payments profile (15 minutes, then Google checks it)
Play Console → **Manage account → Play apps settings → Monetization settings → Payments profile** → **Create payments profile**.
1. Business name and address: exactly as on SnapSkill LLP's PAN and GST papers.
2. Primary contact: someone authorised to sign for the LLP.
3. Submit, then add the LLP's bank account and any tax details Google asks for. You type these yourself.
- Success: the Payments profile page shows SnapSkill LLP.
- Failure "you don't have permission": use the account owner's login.
- Ask your accountant about GST. Google's India page says you decide your GST position on sales, and that Google deducts
  withholding tax and GST TCS from what it pays Indian sellers. Google also charges a service fee. Its general rate is 15%
  on the first US$1 million a year; check the rate shown in your Console, because I couldn't find India named in that table.

## Step 2. Upload version 20 to internal testing
Google only lets you create products after a build containing billing is uploaded. Any track counts.
Follow `artefacts/play-launch/android-release.md` to build it, then Play Console → **Testing → Internal testing → Create new release**.
- Success: 20 (0.7.1) is available to internal testers.
- Failure "version code already used": stop and tell Claude.

## Step 3. Create the product
Play Console → Aspiran → **Monetize with Play → Products → One-time products → Create one-time product**.
1. Product ID, exactly: `plus_yearly`. It can never be changed or reused.
2. Name: `Aspiran Plus, one year`
3. Description: `A year of Aspiran Plus. Paid once. It doesn't renew by itself.`
4. Tax, compliance and programs: choose the tax category for **digital content or app sales** that your accountant agrees with.
5. Purchase option: ID `year`, type **Buy** (not Rent). Leave quantities and limits as they are.
6. Availability: **India** only. Set the price so that the buyer sees **₹3,999.00**. Play prices in India include tax.
7. Save, then press **Activate** on the purchase option.
- Success: `plus_yearly` and its purchase option both show **Active**.
- Failure "upload an APK with the billing permission": version 20 isn't processed yet; wait an hour.
- Failure, purchase option says Draft: the app can't see it. Press Activate.

## Step 4. Let the server ask Google about purchases
1. https://console.cloud.google.com → pick the project `upsc-pods` (the Firebase one).
2. **APIs & Services → Library** → search **Google Play Android Developer API** → **Enable**.
   - Success: the page says "API enabled". (`androidpublisher.googleapis.com`.)
3. **IAM & Admin → Service Accounts → Create service account**. Name: `play-billing`. Give it **no** Cloud roles. Done.
   - Success: it's listed, with an email ending `.iam.gserviceaccount.com`. Copy that email.

## Step 5. Give it access in Play Console
Play Console → **Users and permissions → Invite new users**. Paste the service account's email.
1. Under **App permissions** add only Aspiran, and tick:
   - **View financial data, orders, and cancellation survey responses** (Google's pages name this box in different ways)
   - **Manage orders and subscriptions**
2. Nothing else. **Invite user**.
- Success: it's listed under Users and permissions.
- It can take up to a day or so before Google honours it. If step 9 says "couldn't reach Google Play", wait and retry.

## Step 6. Put the key on the live server
1. Cloud console → Service Accounts → `play-billing` → **Keys → Add key → Create new key → JSON**. A file downloads.
   - Failure "key creation is disabled": your Google organisation blocks it. Stop and tell Claude; don't weaken the rule.
2. Never open it in chat, email it, or put it in the app folder.
3. In Terminal:
   ```bash
   cd ~/Documents/app/server
   ```
   - Success: no output.
4. Type this, **drag the downloaded file** from Finder to the end of the line so its name appears after `<`, then press Return:
   ```
   npx wrangler secret put PLAY_SERVICE_ACCOUNT_JSON --env production < 
   ```
   - Success: `✨ Success! Uploaded secret PLAY_SERVICE_ACCOUNT_JSON`.
   - Failure about logging in or CLOUDFLARE_API_TOKEN: run the next line, sign in, then repeat.
   ```bash
   npx wrangler login
   ```
5. Put the downloaded file in the Trash and empty it. If it was ever shared, delete that key in the Cloud console and make a new one.

## Step 7. Add test buyers
Play Console → **Manage account → Play apps settings → Monetization settings → License testing**.
1. Make an email list with your phone's Google account and one other. Tick it. **Save changes**.
2. Put the same two accounts in the internal testing list, and join by its link on the phone.
- Success: both accounts can install 20 from Play.
- A license tester's purchase is free and gives one day of Plus.

## Step 8. Switch it on
**Do this before 20 goes public if you can:** then only testers can see Buy. The switch is for everyone who has version 20.
Admin → Feature flags → **play_billing** on. **plus** is already on. Nothing else.
- Success: on the test phone, as a free member, the Plus page has a Google Play purchase button.
- Failure, no button: close and reopen the app; check 20 was installed from Play, the secret is in (step 6) and the member isn't already on Plus.

## Step 9. Test (20 minutes, on the test phone)
**Before every purchase, check that Google's sheet says it's a test card. If it shows a real card, press Back.**
Use a spare free member for each test: someone already on Plus doesn't see Buy.

| Test | Pick in Google's sheet | Right result |
|---|---|---|
| 1. Buy | Test instrument, always approves | "Plus is on for a year. Thank you." Plus opens, and ends in one day because it's a test |
| 2. Wait 10 minutes after test 1 | | Plus still on. Google returns unconfirmed test purchases after 3 minutes, so this proves we confirmed it |
| 3. Declined | Test instrument, always declines | No Plus, no crash |
| 4. Back | Press Back on the sheet | No Plus, the button works again |
| 5. Slow | Slow test card, approves after a few minutes | No Plus at first; reopen the app later and it opens |
| 6. Killed | Approves, then close the app at once | Reopen: Plus opens |
| 7. Second account | Same phone, another member | The first purchase isn't given to the second member |
| 8. Refund | Play Console → Order management → test order → refund, and revoke/remove access | Plus ends after the next 05:30 IST check |

- The message says "for a year" even in a test. Only the end date shows one day.
- **Any wrong result:** Admin → **play_billing** off, and send Claude the test number and the exact message.

## Step 10. Go public with it
1. Tests 1 to 7 right: leave play_billing on and send 20 to Production.
2. Anything wrong, or not tested yet: **play_billing off**, and 20 can still go public. Switch it on later; no new upload is needed.
3. First real sale: check it in Play Console → Order management, and that the member's Plus ends in a year.

## Emergency off
Admin → **play_billing** off. The button goes. People who already paid keep Plus.
A purchase in the middle of being confirmed can't finish while it's off: if someone paid, switch it on again within three days or refund them.

## One decision: the WhatsApp contact
You chose on 1 Dec to keep the price and WhatsApp number in Android. Google's payments policy says an app may not lead users to
another payment method, and it lists buttons, links and **messaging**. India has a user choice billing programme, but you must enrol in it.
Once Play Billing works, the WhatsApp purchase contact is no longer needed. Recommended: show only the Google Play button.

## Sources (Google's pages, read 1 Dec 2026)
[Getting ready](https://developer.android.com/google/play/billing/getting-ready) ·
[One-time products](https://support.google.com/googleplay/android-developer/answer/16430488) ·
[Payments profile](https://support.google.com/googleplay/android-developer/answer/7161426) ·
[API access](https://developers.google.com/android-publisher/getting_started) ·
[License testing](https://support.google.com/googleplay/android-developer/answer/6062777) ·
[Testing](https://developer.android.com/google/play/billing/test) ·
[Payments policy](https://support.google.com/googleplay/android-developer/answer/9858738) ·
[Tax](https://support.google.com/googleplay/android-developer/answer/138000) ·
[Fees](https://support.google.com/googleplay/android-developer/answer/112622) ·
[Library versions](https://developer.android.com/google/play/billing/deprecation-faq) (ours, 8.0.0, is accepted until 31 Aug 2027)
