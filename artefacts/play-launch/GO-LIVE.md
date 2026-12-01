# Aspiran on Google Play: your go-live steps (Mac)

Start here. 1 Dec 2026. The app to publish is **20 (0.7.1)**. Don't publish 18 or 19: both crash on past papers.
Claude doesn't sign in, upload, publish, change switches or type passwords. Do the steps in order.

## A. Before you build
**Done 1 Dec: 1 and 2.** The server is deployed (version c34036bf; the one to go back to is 232586b5, the same without the quiet-day Chai change).

**1. Sign in to Cloudflare.** In Terminal:
```bash
cd ~/Documents/app/server
```
- Success: no output. Failure "no such file": check the folder name.
```bash
npx wrangler login
```
- Success: "Successfully logged in". Tell Claude, who deploys.
- Failure: send Claude the message.

**2. Wait for Claude to say "the server is deployed".** Then open https://app.aspiran.in/legal/delete.
- Success: a page about deleting your account. Failure "Not found": don't send anything for review.

**3. Four settings** (details: `server-readiness.md`, musts 2, 3, 4 and 6). Leave **password_login on**: Google's reviewer needs it.
- Cloudflare → Plans says **Workers Paid**. If it says Free, buy it.
- Groq: paid plan with a $50 monthly cap.
- Admin → Helpers and usage: 1,500 calls and 5,000,000 tokens a day. Success: the new numbers stay after a reload.
- Admin → Staff has a moderator, and hello@aspiran.in receives your mail.

## B. Build and upload to internal testing
**4. Build.** Android Studio → open `~/Documents/app/android` → let it sync → Build → Generate Signed App Bundle → Android App Bundle
→ your upload key → release.
- Check first: `app/build.gradle.kts` says 20 and 0.7.1.
- Success: "generated successfully". Failure about Firebase: wrong folder. Any other red text: send it to Claude.

**5. Upload.** Play Console → Testing → Internal testing → Create new release →
`android/app/build/outputs/bundle/release/app-release.aab`. Notes: `listing/text/release-20.en-IN.txt` and `release-20.hi-IN.txt`.
- Success: 20 (0.7.1) is available to internal testers.
- Warnings about a deobfuscation file or native symbols are harmless. "Version code already used": stop, tell Claude.

**6. Signing key.** Play Console → Test and release → App integrity → App signing → "App signing key certificate" (not the upload key).
- SHA-1 → Firebase → Project settings → Android app `in.aspiran.app` → Add fingerprint. Success: listed. Already there: skip.
- SHA-256 → paste it to Claude. It's public, so chat is fine.

**7. Phone check.** Install from the internal testing link and do the 10-minute check in `android-release.md`.
- All pass: go on. Anything fails: stop, send a screenshot.

## C. Play Billing (best before Production)
**8.** Do `artefacts/play-billing-runbook-2026-12-01.md`. Its steps 1, 4, 5 and 7 can start today.
- Tested and switched on before review: the app shows only the Google Play button. **This is the safer way to go in.**
- Not ready: leave play_billing off. 20 then shows ₹3,999 and WhatsApp, and Google may reject it (your decision, 1 Dec).

## D. The listing and forms (about an hour)
**9. Listing.** Follow "Paste order" 1 and 2 in `listing/README.md`. Success: no red marks, and 8 pictures per language.
**10. App content.** Follow `listing/APP-CONTENT.md` from section 2. It's corrected for 20. Make the reviewer's account in the app first.
**11. Data safety.** Import `listing/data_safety_import-2026-12-01-v19.csv`, read the preview, submit.
- Success: it says data is collected and shared. Failure: send Google's message.
**12. Trader status.** Yours to answer: `listing/README.md`. Google's last date is 1 Feb 2027.
**13. Countries.** Production → Countries / regions → India only. Success: 1 country.

## E. Production
**14.** Test and release → Production.
- You see **Create new release**: create it, add 20 from the library, paste the notes, Next. Fix red errors only.
- You see **Apply for production access**: apply and tell Claude; you can't release until Google says yes.

**15.** If the Publishing overview page offers **Managed publishing**, switch it on first. Then Google's approval waits for your click.

**16.** Send for review. A first production release goes to everyone; it can't be staged.
- Rejected: send Claude the whole message. Change nothing. If it's about payments, the small fix and version 21 are in `android-release.md`.

**17. Launch.** The evening before, do the list at the top of `launch-day-ops.md` and keep that page open on the day. Then press Publish.

**18. Tell Claude when Play shows Install to a signed-out browser.** Claude switches on the website and web app links. Marketing after that:
`marketing/plan-14-days.md`. Nothing is sent by itself. A native Hindi reader should read the Hindi listing first.

## Never tested, so look closely in step 7
Google sign-in, notifications, video, voice and Chotu online on a real phone. Any purchase at all.

## Also yours, soon
- aspiran.in/privacy and /terms still say "Draft for legal review". Play uses the app's own pages, but buyers may see these.
- Chai cards don't go out every day: none on 29 and 30 Nov. The news feeds had one new story each day, and the automatic check sent neither.
