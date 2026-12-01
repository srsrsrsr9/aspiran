> Superseded 1 Dec 2026 by `artefacts/play-launch/listing/README.md`.

# Aspiran: Play Store listing (copy and paste)

3 Nov 2026, assets and copy updated 5 Nov. Everything Play Console asks for in the store listing and App content pages. The images are in this folder.

## Main store listing
**App name** (max 30): `Aspiran: UPSC prep, together`

**Short description** (max 80):
`See the whole UPSC syllabus light up as you learn it. Recall, review, together.`

**Full description:**
```text
The whole UPSC syllabus. Every line of it.

Aspiran shows the entire syllabus as a garden: 9 papers, 59 topics, 297 lines. Every leaf is one line. It lights up when you meet it, and deepens as you recall it and use it in an answer. You always know what you know.

How Aspiran teaches
• Recall, not re-reading: close the book and pull it out of your head. That's what makes it stay.
• Review just before you'd forget: short reviews, with gaps that grow from a day to a week to months.
• Write, mark, rewrite: Mains answers marked, then rewritten.
• News tied to the syllabus: every current-affairs card points back to the line it belongs to.

Never prep alone.

Aspiran is a study app for UPSC Civil Services aspirants. You join a small pod of aspirants at your stage, in your language, and prepare side by side.

What's inside
• Your pod: a small group at the same stage and in the same language, with a quiet chat and an Answer hour where you compare answers in pairs.
• Daily Chai: short current-affairs cards each morning, each with an exam angle and a question.
• Practice: Prelims questions, mock papers, CSAT sets, flashcards, timelines and matching games, Mains answer skeletons and GS4 case studies.
• Mains writing: write an answer, mark it yourself first, then get a second opinion from AI, and rewrite once.
• Your syllabus map: every topic, marked Not started, Met, Can recall or Can use. No percentages, no ranks.
• Review that comes back just before you'd forget.
• Chotu, your AI study buddy. Always labelled AI, quiet at night, and never comments on your feelings, ranks or results.
• Your room: a private journal, notes, sleep log and to-dos that stay on your phone.

How it feels
No streaks, no timers, no leaderboards. Sound is off by default. Every session has an end. You can pause the app for a week or a month, and result-day mode keeps things quiet for 72 hours.

English and Hindi.

Aspiran is free to use. Aspiran Plus adds more AI marking and more of the deeper tools.

Aspiran is an independent app run by SnapSkill LLP. It is not affiliated with, endorsed by or connected to the Union Public Service Commission or any government body. Past UPSC papers in the app come from upsc.gov.in.

Privacy policy: https://upsc-pods-production.chotu-aec.workers.dev/legal/privacy
```

**Graphics** (all in this folder)
- App icon: `play-icon-512.png` (512 × 512).
- Feature graphic: `feature-graphic-1024x500.png` (1024 × 500).
- Phone screenshots: the 7 files in `phone/` (1080 × 1920), in this order: 01-garden, 02-teach, 03-recall, 04-vine,
  05-mains, 06-chotu, 07-you. Drag all 7 into **Phone screenshots** at once, then drag to reorder if needed.
- Tablet screenshots: optional. Leave empty.
- Video: `aspiran-promo-1080p.mp4` (29 seconds, silent, 1920 × 1080). Play only takes a YouTube link:
  1. Open https://studio.youtube.com (signed in as the Aspiran Google account) → **Create** → **Upload videos**.
  2. Pick `aspiran-promo-1080p.mp4`. Title: `Aspiran: the whole UPSC syllabus, every line of it`.
  3. Audience: **No, it's not made for kids**. Skip the extras.
  4. Visibility: **Public** or **Unlisted** (both work for Play). Click **Save**.
  5. Copy the link (looks like `https://youtu.be/…`), paste it into **Video** on the store listing, and click **Save**.
  If Play says the link is invalid, use the `https://www.youtube.com/watch?v=…` form instead.
- Screenshots and video come from the test account "Ananya" on a local copy, with about four months of made-up progress.
  To rebuild them: `make-store-assets.cjs` and `make-promo-video.sh` (Claude runs these).

**Category:** Education. **Tags:** Education, Exam preparation (pick the closest offered).
**Contact details:** email hello@aspiran.in; website https://aspiran.in.

## App content (Policy → App content)
| Item | Answer |
|---|---|
| Privacy policy | `https://upsc-pods-production.chotu-aec.workers.dev/legal/privacy` |
| App access | "All or some functionality is restricted". Instructions: "Sign in with any Google account on the first screen ('Continue with Google'). No invite or code is needed. Everything is available after sign-in." |
| Ads | No, the app has no ads. |
| Content rating | Category: Reference, News or Educational. Users can interact with each other: **Yes** (pod chat, moderated, with a report button). Shares location: No. Digital purchases: Yes. Gambling, violence, sexual content: No. Expect a rating of about 12+ or Teen because of user chat. |
| Target audience | **18 and over** only. Not designed for children. |
| News app | No. |
| Government app | **No**. The listing says it isn't affiliated with UPSC. |
| Financial features | None. |
| Health | None. |
| Advertising ID | No, the app doesn't use the advertising ID. |
| Foreground service | Type **Data sync**. "When the user taps Download in Chotu settings, the app downloads the on-device AI model (a large file) as a visible foreground job with a progress notification, so the download survives leaving the app. User-initiated, one time." If Play asks for a video, screen-record that download on your phone and upload it to YouTube as Unlisted. |
| Data deletion | Users can delete their account in the app, and request deletion on the web: `https://upsc-pods-production.chotu-aec.workers.dev/legal/privacy#delete` |

## Data safety (Policy → App content → Data safety)
Collects data: **Yes**. Shares data with third parties: **No** (Firebase, Cloudflare, the AI providers, Cashfree and
Google Play process it on our behalf; Play counts those as service providers, not sharing).
Encrypted in transit: **Yes**. Users can request deletion: **Yes**.

| Data type | Collected | Why | Optional? | Kept or only processed |
|---|---|---|---|---|
| Personal info → Email address | Yes | Account management | Required | Kept |
| Personal info → User IDs | Yes (Google account id, member id) | Account management, app functionality | Required | Kept |
| Messages → Other in-app messages | Yes (pod and room chat) | App functionality | Optional | Kept |
| Photos | Yes (answer photos for AI marking) | App functionality | Optional | Processed only, not stored |
| App activity → Other user-generated content | Yes (questions to Chotu, typed answers for marking) | App functionality | Optional | Processed only, not stored |
| App activity → App interactions | Yes (which features were used, one-tap ratings) | Analytics | Required | Kept |
| Financial info → Purchase history | Yes (Plus order id and status) | App functionality | Optional | Kept |

Not collected: location, contacts, phone number, name, files, health, calendar, audio, device ids.
