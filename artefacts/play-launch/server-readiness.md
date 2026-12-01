# Is the server ready for the public? (1 Dec 2026)

**Short answer: yes, after the seven musts below.** The code was reviewed route by route and the clear faults are fixed on
branch `claude/launch-server-904d6f`, with tests. Nothing here is deployed yet. Live was only read, never changed.

## Musts before public

| # | What | Who | Minutes |
|---|---|---|---|
| 1 | Merge and deploy this branch, then check `app.aspiran.in/legal/delete` opens | Claude (main session) | 20 |
| 2 | Buy **Cloudflare Workers Paid**, $5 a month (if not already) | Owner | 5 |
| 3 | Put **Groq on the paid plan** with a $50 monthly cap | Owner | 15 |
| 4 | Raise today's model limit in Admin | Owner | 2 |
| 5 | Switch **password_login** off (it is still on, seen today) | Owner | 1 |
| 6 | Say who watches the Safety queue, and check hello@aspiran.in works | Owner | 10 |
| 7 | Block a member; report every Chotu reply; age question | Android and website sessions | |

**2. Cloudflare.** Admin can't show the plan, so look: https://dash.cloudflare.com → Compute → Workers & Pages → Plans. "Free" means: follow
`artefacts/runbook-workers-paid-2026-11-24.md`. This is the one step that stops the app failing for everyone on a good day.

**3. Groq.** Follow `artefacts/groq-paid-runbook-2026-11-22.md`. Whether it was already done can't be seen from code: in
https://console.groq.com → Settings → Billing, look for a paid plan and a limit of $50.
One warning: if Groq reports a billing or key fault, the server leaves Groq alone for all members for up to 24 hours and
uses NVIDIA and Google instead. Chotu slows down but works. You now get a mail when this happens.

**4. Model limit.** Admin → Helpers and usage. As shipped, the limit is **300 calls and 400,000 tokens a day for everyone together**. At about 3,500 tokens a call
that is roughly 115 answers, so it can run out by lunch with 100 students. Set **1,500 calls and 5,000,000 tokens**.
Worst case about $6 to $7 a day. Success: the page shows the new numbers. Failure: it goes back to old numbers; you
are not signed in as admin.

**5. Password sign-in.** Admin → Feature flags → password_login → off. Success: the sign-in screen has only Google.
Anyone already signed in with a password stays in, for up to 30 days. First check nobody real (a Play reviewer's test
account, for instance) needs it. **If Play's "App access" form gives a username and password, keep it on and tell Claude.**

**6. People.** Admin → Staff: at least one named moderator besides you. Who is on the list can't be read from here.
`community/crisis-protocol.md` (now only in `project-files/`) is still an unapproved draft and names other helplines. The app shows 112 only. Approve
a short version that says the same.

**7. Play's rules for apps where people talk.** Play asks for a way to block a person as well as report them. There is none.
The server already sends the member code with every message, so a hide list on the phone (and web) is enough. The listing session's notes
hold the Android gaps. The 18+ rule is only a tick in the app; the server can't check it (coaching centres do ask).

## What was checked

| Area | Result |
|---|---|
| Sign-in | Good. Google tokens are checked for project, issuer, signature, expiry and Google as the provider. The Play app works only if its signing keys are in Firebase: the Android session checks |
| Who can do what | Good. Member, pod, centre and admin routes each check the caller; a member id in a request can't stand in for someone else |
| Password login when off | Good. Sign-in, sign-up and reset all refuse |
| Limits | Good, with gaps now closed: rooms, reports. Sign-up, login, chat, uploads, voice, Chotu already had them |
| Report and moderate | Works end to end. Suspending someone now also throws them out of open rooms |
| Distress | Missed curly apostrophes and some common wordings; fixed |
| Quiet hours | Good, 23:30 to 07:00 |
| A provider fails | Good. Chotu tries the next one, then says offline; a half-failed payment is now safe to retry |
| Cashfree | Good. Amount, currency, mode and signature are checked; a test payment can't give a year on live |
| Deletion | Missed several tables and rooms already left; fixed. Now with a web page |

**Fixed on this branch:** one payment could grant twice, or be recorded without Plus, when two notices came together; a refund could
take away a second year paid separately; refunds made in Cashfree's own dashboard were ignored; with the Cashfree keys missing,
free test Plus was possible; a Play tester's free purchase gave a full year; names like "Chotu" or "Aspiran team" could be
used in rooms; unknown errors had no JSON; distress wordings; report floods; the deletion gaps; no mail reached
anyone for care alerts; the backup left out payments.

## Tests

Run on 1 Dec, on local servers only.

- `npm run check`: passes.
- `npm run check:schema`: passes on the fixed code (d29f7f4).
- `npm run test:all`, 29 suites, in groups because the Mac kept sleeping. All on d29f7f4:
  - **26 passed:** smoke, auth, community, rooms, friends, chotu, jeetu, coach, voice, languages, mocks, metrics, roadmap, payments,
    password, ca, pyq, try, models-hf, factwatch, interactives, institutes, insights, site, reviews, marketing.
  - **1 failed: posts.** Not caused by this work: with 2,750 past questions in the library, the daily Telegram question moved along one
    question at a time and stayed in the same paper for weeks. Main has the same fault. Fixed after d29f7f4 in `src/posts.ts`, with a
    test at eight library sizes. Rerun: still running when this was written.
  - **chai, providers:** still running when this was written.

## How many students can it carry

Read from the code and the 24 Nov measurements. **Estimates, not measured under load.** No load test was run: live is off limits, and the Mac was too
busy for local timings to mean anything. Assumed per student per day: 40 requests, 300 rows read, 40 rows written, 10 to 20 room calls,
1.2 model calls (3,000 tokens in, 500 out). The first, pricier Chotu model is the high end.

| Students a day | Requests | Rows read | Rows written | Room calls | Model calls | Models, $ a day |
|---|---|---|---|---|---|---|
| 100 | 4,000 | 0.3M | 4,000 | 2,000 | 120 | 0.10 to 0.55 |
| 1,000 | 40,000 | 0.6M | 40,000 | 20,000 | 1,200 | 0.90 to 5.30 |
| 5,000 | 200,000 | 1.8M | 200,000 | 100,000 | 6,000 | 4.50 to 26 |
| **Free plan allows** | 100,000 | 5M | 100,000 | 100,000 | | |
| **Paid ($5) includes, a month** | 10M | 25,000M | 50M | 1M | | |

- 100: free would do, barely watched. 1,000: free is risky; one admin analytics page adds millions of rows read.
- 5,000: free **fails**. Paid carries it: room calls pass the included million (about 3M a month, well under $1 extra).
- Model spend at 5,000 could be $135 to $800 a month. Two hard stops exist: the daily limit in Admin (all models together) and
  Groq's monthly cap. Plus members have a monthly limit each, free members 15 questions a day, pods 20. Voice stops at 3,000 new lines a day
  (about $13 at the very most) and replays are free. When a limit is reached Chotu and marking say "offline"; everything else works.
- The daily limit counts finished calls, so a sudden rush can go over by the calls in flight. Groq's cap is the real wall.

## Payments on day one

| Setting | Day one |
|---|---|
| `CASHFREE_ENV` | `production` (already so in the code) |
| Cashfree keys | production ones. Check: Admin → Payments says PRODUCTION mode. Sandbox keys there make checkout fail; they can't grant anything |
| **plus** flag | on only after one real ₹1 order paid and refunded (`artefacts/cashfree-live-runbook-2026-11-17.md`, Part D). Otherwise off |
| **play_billing** flag | off |
| Test mode | gives nothing on live, whatever the keys |

Order, signature, Plus, refund and cancel were each read and tested. In Cashfree → Developers → Webhooks, also tick
**Refund status**, or a refund made in their dashboard won't end Plus here. A part refund keeps Plus.
Gifts made earlier in test mode can still be redeemed, and Admin has no list of them. Claude counts them in the database (a read) before **plus** is promoted.

## Backups and alarms

- Daily backup at 05:30, last 30 kept. It now includes payments and Plus, for the record; Restore doesn't put those back. It doesn't hold accounts,
  centres or chat. The real way back is Cloudflare Time Travel: 30 days on paid, 7 on free. Steps are in `launch-day-ops.md`.
- Time Travel brings back people who were deleted. Erase them again.
- Mail to hello@aspiran.in: new, from this branch (care alerts, reports, errors, limit used up, provider down).
- If the server itself is down, nothing mails you. Use an outside watcher (see below).

## Should this week

| What | Who |
|---|---|
| A free outside watcher on `https://app.aspiran.in/health`, every 5 minutes, mail to you (UptimeRobot or Cloudflare's own) | Owner |
| Rotate the Sarvam key if not done (`go-live-runbook-2026-11-14.md`, step 1) | Owner |
| Cloudflare billing alert (Workers Paid runbook, step 5) | Owner |
| `aspiran.in/privacy/` and `/terms/` still say "Draft for legal review" with square brackets; Play links to them | Website session, before public |
| `/delete`, `/delete-account`, `/refund` on aspiran.in should lead to the real pages | Website session |
| Deletion page into Play Console → Data safety: `https://app.aspiran.in/legal/delete` | Owner, after deploy |
| Restore rehearsal on a copy, never on live | Claude |
| Cheaper first Chotu model if spend passes $5 a day | Owner decides, Claude changes |
| A fixed place for the crisis protocol, short, 112 only | Owner approves |

## Can wait

- Rooms list makes 17 room calls each time it opens: keep the answer a minute. Worth doing before 5,000 a day. (Claude)
- The backup is built in memory as one file; split it before the library is several times bigger. (Claude)
- Admin analytics scan every event: a daily summary table. (Claude)
- Groq billing fault should set aside only the one key. (Claude)
- "Pause chat" doesn't find people who are only in open rooms: use Accounts → Suspend until then. (Claude)
- Old messages in a matched pod a member left before deleting their account stay (rooms are cleaned). The Google sign-in record in Firebase
  also stays; delete by hand on request. (Claude, owner)
- Old sandbox orders count in the revenue total. (Claude)
- The downloadable models (2.6 to 3.7 GB) are open to anyone; traffic from R2 is free, so cost isn't the worry. (Claude)
