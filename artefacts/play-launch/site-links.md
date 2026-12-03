# Play links: how to switch them on (1 Dec 2026)

Everything is built and off. Nothing here has been merged, pushed, deployed or published.

| Part | Where it is | Switch |
|---|---|---|
| Website (aspiran.in) | `artefacts/play-launch/site.patch`, one commit on top of aspiran-web main `ca3592f` | `LIVE` in `src/lib/play.ts` |
| Web app links | branch `claude/launch-site-dff503` | `PLAY_LISTING` var |
| assetlinks.json | same branch | `PLAY_SIGNING_SHA256` var |

The website is a patch because this session could not write to `~/Documents/aspiran-web`.
The three switches are separate. Any one can go on or off alone.

## Any time before the listing is public (changes nothing visitors see)
1. Merge `claude/launch-site-dff503`. No database changes. If another branch also bumped `SHELL` in
   `server/public/app/sw.js`, keep the higher number plus one, and keep `"get-android.js"` in the list under it.
2. `npm run check`, `npm run test:all`, `npm run deploy`.
3. Website: branch from the latest main, apply the patch, build:

   ```bash
   git -C ~/Documents/aspiran-web fetch origin
   ```
   ```bash
   git -C ~/Documents/aspiran-web worktree add ~/Documents/aspiran-web-play -b claude/play-launch origin/main
   ```
   ```bash
   git -C ~/Documents/aspiran-web-play am ~/Documents/app/artefacts/play-launch/site.patch
   ```
   ```bash
   cd ~/Documents/aspiran-web-play && npm ci && PLAY_LIVE=1 npx astro build
   ```
   Merging this with `LIVE = false` is safe.

## The fingerprint (owner gives it, any time)
Play Console → Aspiran → Test and release → App integrity → App signing → "App signing key certificate" → SHA-256.
Not the upload key. It looks like `AB:CD:…`, 32 pairs. It is public, so chat is fine.
Put it in `server/wrangler.jsonc`, env.production → vars, as `"PLAY_SIGNING_SHA256": "AB:CD:…"`, and deploy.
Two keys can be given, separated by a comma. A wrong or cut-off value gives a 404, never a broken file.
Today's app does not yet ask Android to open app.aspiran.in links (no `autoVerify` in its manifest), so this file
prepares the ground; links open in the app only after a later Android build.

## When the listing is public
1. Check signed out: https://play.google.com/store/apps/details?id=in.aspiran.app answers 200 and shows Install.
   ```bash
   curl -s -o /dev/null -w '%{http_code}\n' 'https://play.google.com/store/apps/details?id=in.aspiran.app'
   ```
   200 in India is what counts. 404: stop here.
2. Server: add `"PLAY_LISTING": "on"` to the same vars, `npm run check`, `npm run deploy`.
3. Website: set `LIVE = true` in `src/lib/play.ts`, commit, push to main. GitHub publishes it in a few minutes.
4. Status page and the store links in any scheduled posts.

## Check list
- `curl -s https://app.aspiran.in/config | grep -o '"play":[^}]*}'` shows the Play address.
- `curl -si https://app.aspiran.in/.well-known/assetlinks.json` is 200, JSON, with the owner's fingerprint (404 until it is set).
- aspiran.in and /hi/ on an Android phone: Join free and "Get the Android app" side by side at the top, in the dock and in the boxes.
- On a computer: Join free first, QR and small link in "Take Aspiran with you". Scan the QR with a phone.
- On an iPhone: no Play buttons; the app section says it runs in the browser.
- FAQ, for-coaching (both languages): nothing says "coming" or "soon".
- Web app on Android Chrome → Me: one card; "Not now" hides it for good. In the Android app's demo: nothing.
- A centre invite link on Android Chrome: sign-in as before, with one line under it that spells out the code.
- Install once from a site button. Admin → Growth shows `play:aspiran-…`, platform android, within the hour.

## Rollback
- Website: `LIVE = false`, push. Wording goes back to "coming soon" by itself.
- Web app: remove `PLAY_LISTING`, deploy. People see it go on their next open.
- assetlinks: remove `PLAY_SIGNING_SHA256`, deploy. Phones may remember the old file for a few days.

## Install tracking: what works
- Before: the server already kept android or web for each install, but Insights, Marketing and At a glance group by
  source only, so a Play install from a site link looked like plain "site", and in Marketing visits like "direct".
- Now (server only): an Android install with a Play referrer gets the source `play:<source>-<medium>`, for example
  `play:aspiran-hero`, `play:webapp-me`, `play:organic`. Every report, sign-up and Plus count follows. Marketing
  already has a "Play Store" channel. Old rows are not changed. Web sources are not changed.
- An install with no referrer at all (sideloaded, or Play didn't answer within 5 seconds) stays "direct", platform android.
- The medium is the placement (hero, dock-home, app-qr…). `utm_content` adds the language; only Play Console sees it.
- Links from other places should use `utm_source=telegram` (or whatsapp, youtube…) inside the Play `referrer`.
- Not possible without a new Android build: passing a centre's invite code through Play. Android keeps only the utm part.
  So the invite page writes the code out to type in Me → Coaching centre, and the browser keeps it as before.

## Legal pages: fixed 3 Dec 2026
aspiran.in/privacy and /terms rewritten for today's site and app (aspiran-web 050ad08): no draft bar, no early access; they link the app's privacy policy, terms, refunds and deletion page. How-it-works is unchanged.

## Before 3 Dec (history): legal pages
- aspiran.in/privacy and /terms both show "Draft for legal review. Placeholders in [square brackets] must be filled before launch."
- Privacy says "The Aspiran app will have its own privacy notice before it is released". Terms say the app and Plus will
  have their own terms. These read as untrue once the app is on Play. Check which address Play Console has as the privacy policy.
- Both still describe the old early-access sign-up, and are English only.
- Also old, not touched: how-it-works still has its own wording and "Try one topic" buttons, with no Play link.

## What was tested
- `npm run check` and the new `play-listing` suite pass; the other suites run are listed in the session report.
- Website built both ways (3,257 pages). Off: every page is the same as the live source apart from spaces. On: no page still
  says the app is coming; the search data has no rating; QR codes were decoded in both languages.
- On, in a browser: Android phone (360 px, en and hi), computer (hi app section with the QR, en home). iPhone was checked by taking away the Android
  mark on a phone-size page, not on a real iPhone. No sideways scroll. Nothing was tried on a real Android phone.
- Web app with the switch on, Android browser: the Me card shows, and "Not now" survives a reload. The invite line is
  covered by the suite's code checks, not seen on screen.
- Not possible to check yet: that Play really hands the referrer over, until the listing is public.
