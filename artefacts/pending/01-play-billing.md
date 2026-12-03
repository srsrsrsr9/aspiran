# Pending 1: Google Play Billing (selling Plus in the Android app)

3 December 2026. Version 21 is public on Google Play (India). It already contains the billing code, asleep.
Until the steps below are done, the app's Plus page says "Plus is coming to the app soon", with no price and no way to pay.
Web sales through Cashfree are separate and keep working. A Plus bought on the web also works in the app.

The full click-by-click steps are in `artefacts/play-billing-runbook-2026-12-01.md`. This page says what is still open
and what changed now that 21 is public.

## What changed since the runbook
- **Runbook step 2 is done.** Version 21 is in production and has the billing permission, so Google will let you create the product.
- **The switch now reaches everyone.** `play_billing` is one switch for every Android user. With 21 public, turning it on
  shows the Buy button to all members at once. The runbook assumed only testers had the app. See item C below.
- **Test buyers can install from production.** No internal testing track is needed.

## A. Yours: Google and money (about an hour, then waiting for Google)

| # | Step | Where | Done when |
|---|---|---|---|
| A1 | Payments profile for SnapSkill LLP, with the bank account | Play Console → Settings → Payments profile (runbook step 1) | The page shows SnapSkill LLP. If one already exists, check that its name and bank are right |
| A2 | Ask your accountant about GST and the tax category | Google takes a 15% service fee and deducts tax at source in India | You know which tax category to pick in A3 |
| A3 | Create the product `plus_yearly`, ₹3,999.00, India only, and **Activate** it | Play Console → Monetize with Play → One-time products (runbook step 3) | Product and purchase option both show **Active** |
| A4 | Turn on the Google Play Android Developer API and make the `play-billing` service account, with no Cloud roles | Google Cloud console, project `upsc-pods` (runbook step 4) | The account is listed, with an email ending `.iam.gserviceaccount.com` |
| A5 | Invite that email in Play Console with two permissions only: view financial data, and manage orders | Play Console → Users and permissions (runbook step 5) | It is listed. Google can take up to a day to honour it |
| A6 | Make its JSON key and put it on the server yourself, then delete the downloaded file | Terminal, `npx wrangler secret put PLAY_SERVICE_ACCOUNT_JSON --env production` (runbook step 6) | "Success! Uploaded secret". Admin shows Play check ready |
| A7 | Add two Google accounts as licence testers | Play Console → Settings → Licence testing (runbook step 7) | Saved. A tester's purchase is free and gives one day of Plus |

**Never paste the key or bank details into chat.** Claude doesn't sign in to Google, handle keys or change flags.

## B. Yours: two Play Console answers, once billing is on
| # | Step | Where |
|---|---|---|
| B1 | Content rating: change "digital purchases" to **Yes** and resubmit the questionnaire | App content → Content rating |
| B2 | Data safety: check whether "Purchase history" now needs declaring. Claude can draft the answers on request | App content → Data safety |

## C. Decide: how to test now that the app is public
Choose one:
1. **Testers-only first (recommended).** Claude adds a testers-only setting for `play_billing`, so Buy shows only to named
   test accounts. You run the runbook's step 9 tests in peace, then switch it on for everyone. Server only: no new app
   build, about half a day including tests. Claude can start this any time; it doesn't need A1 to A7 first.
2. **Straight on for everyone.** Turn on `play_billing` at a quiet hour, test at once with a licence tester, and switch it
   off at the first wrong result. Real members may buy during the test. If something fails mid-purchase, switch it back on
   within 3 days or refund them.

## D. Yours: the test (20 minutes, after A, and C if chosen)
Runbook step 9, eight tests: buy, wait 10 minutes, declined, back, slow card, app killed, second account, refund.
**Before every purchase, check that Google's sheet says "test card".** Any wrong result: switch `play_billing` off and
send Claude the test number and the exact message.

## E. Claude, after a clean test
- Watch the first real sales in Admin and the server logs. Check that Plus opens and ends a year later.
- Update the status page, `GO-LIVE.md` and the runbook.
- Check that the Android Plus page shows only the Google Play button and Google's price: no WhatsApp and no web link.

## Never proven yet
Our code has never completed a purchase with Google. The unit tests and an emulator check passed, but test D is the
first real proof. Until then, leave `play_billing` off for everyone.

## Emergency off
Admin → Feature flags → `play_billing` off. The button disappears. Members who already paid keep Plus.
