# Launch day: what to watch, what to switch off, how to go back

For the owner. Plain steps. Admin is https://admin.aspiran.in/admin. All times IST.

## The evening before

- [ ] Everything under "Musts before public" in `server-readiness.md` is ticked.
- [ ] Send a mail to hello@aspiran.in from another account. You can read it on your phone.
- [ ] Name one person for the Safety queue, 07:00 to 23:30, and a second for nights. If it's only you, say so and keep your phone near.
- [ ] Install Aspiran from Play on a phone that never had it. Sign in with Google, open Chai, send Chotu one question, report that reply. The report appears in Admin → Moderation.
- [ ] Admin → Backups → **Back up now**. Success: today's file appears at the top.
- [ ] Admin → Feature flags: note down which are on.
- [ ] Note the server version you would go back to:

```bash
cd ~/Documents/app/server
```
- Success: no output. Failure "no such file": open a new Terminal window and try again.

```bash
npx wrangler deployments list --env production
```
- Success: a list of versions with dates. Copy the long id of the newest one.
- Failure "not logged in": run the next command, sign in, then repeat.

```bash
npx wrangler login
```
- Success: the browser says you may close it. Failure: use the account that owns "chotu".

## Hour by hour

| When | Look at | Fine | Act |
|---|---|---|---|
| Hour 0 | Open https://app.aspiran.in/health | `"ok":true` | Not answering: see "The app is down" |
| 0 to 2, every 15 min | Admin → Home; hello@aspiran.in | accounts going up | No sign-ups for 30 min while Play shows installs: test sign-in on your own phone. If it fails, pause any ads |
| 0 to 2 | Admin → Safety queue and Moderation | empty | Care alert: within 15 minutes. Report: within 24 hours, same hour today |
| 2 to 6, every 30 min | Admin → Helpers and usage | below 70% of today's limits | 70%: raise the limit if the spend is fine. 100%: Chotu says "offline"; nothing else breaks |
| 2 to 6 | Cloudflare → Workers → upsc-pods → Errors | under 1% | 1 to 5%: tell Claude, send a screenshot. Over 5% for 10 min: go back a version |
| 6 to 12, hourly | Groq console → Usage | under $5 today | $10 today: lower the limit in Admin. |
| 6 to 12 | Admin → Payments | every paid order shows Plus | Paid in Cashfree but not here: send Claude the order id. Two or more: switch **plus** off |
| 22:00 | Read the day's reports and reviews in Play Console | | Anything unsafe: hide, then Suspend the account |
| 23:30 to 07:00 | Chotu and study helpers are quiet (automatic) | | Care alerts still reach your mail |
| Next day 06:00 | Admin → Backups; https://app.aspiran.in/status | a file dated today | No file: Back up now, tell Claude |
| Days 2 to 7 | The same list at 09:00, 14:00 and 21:00 | | |

The server mails hello@aspiran.in by itself (checked every half hour) for: a new care alert, a new report, 10 or more server
errors in half an hour, the day's model limit used up, or a model provider set aside. It sends counts and a link only.
**A half-hour delay is possible, so still look at the queue.** It starts only after this branch is deployed, and needs mail
(Resend) to be working. It can't mail you if the whole server is down. For that, set up the outside watcher in `server-readiness.md`.

## A care alert

1. Open Admin → Safety queue. Read it first, before anything else on this page.
2. Open **Send a private care note** → **Send privately**. Leave the box empty for the standard note. It shows 112 only.
3. Someone in immediate danger: if you know them, call 112 yourself.
4. Write in the note who you told. Don't discuss it in a pod. Don't reply as Chotu.

## Switches (Admin → Feature flags), smallest first

| Trouble | Switch off | Students see |
|---|---|---|
| Spoken voices cost too much | **voice** | no Listen button |
| Chotu or marking is wrong or too costly | Admin → Helpers and usage: the **chotu** or **evaluate** switch | "offline right now" |
| All model calls | Admin → Helpers and usage: master switch | Chotu, Jeetu and marking offline; content works |
| Jeetu | **jeetu** | he disappears |
| Study helpers in pods | **pod_friends** | they stop posting |
| A room or pod goes bad | Admin → Accounts → **Suspend** that person | they're out of every pod and room at once |
| Chat trouble everywhere | **pod_chat** | all chat closes; study still works |
| Too many joining pods | **pod_join** | new people wait |
| Payment trouble | **plus** | nobody can buy; people who paid keep it |
| Coaching centre trouble | **institutes** | centre pages disappear |
| Fake accounts | **password_login** off (should be already) | Google only |

Leave **sign_in_required** on. Off would let calls work without an account. Leave **play_billing** off until Play Console is ready.
Never delete the Cashfree keys to stop payments. Use **plus**.

## Going back to the version before (a bad deploy)

Only if the trouble began right after a deploy. This goes back in code only. The database is not touched, and our changes
to it only add things, so the older code still runs. Tell Claude after.

```bash
cd ~/Documents/app/server
```
- Success: no output.

```bash
npx wrangler deployments list --env production
```
- Success: newest last or first with dates; find the id of the one **before** the bad one.
- Failure "not logged in": `npx wrangler login`, then repeat.

Put that id in place of `VERSION_ID`:

```bash
npx wrangler rollback VERSION_ID --env production
```
- Success: it asks for a reason, then yes; then says the version is at 100%.
- Failure "version not found": copy the id again, all of it.
- Failure about a Durable Object change: stop. Don't force it. Tell Claude.

```bash
curl -s https://app.aspiran.in/health
```
- Success: `{"ok":true,...}`. Failure or nothing: see below.

## The app is down

1. Open https://www.cloudflarestatus.com. If Cloudflare is down: wait, post in the Telegram channel, change nothing.
2. Cloudflare → Workers → Plans. "Free" and over a limit: buy Workers Paid (`artefacts/runbook-workers-paid-2026-11-24.md`). It works at once.
3. A deploy in the last hour: go back a version, as above.
4. None of these: send Claude a screenshot of Cloudflare → Workers → upsc-pods → Logs.

## Getting data back

Only for lost or damaged data, never for a code fault. **It also undoes every sign-up, payment and chat since that minute.**
First switch **pod_chat** and **plus** off. Use the time just before the damage, in UTC (IST minus 5:30).

```bash
cd ~/Documents/app/server
```

```bash
npx wrangler d1 time-travel info upsc-pods --env production --timestamp=2026-12-01T04:30:00Z
```
- Success: it prints a bookmark. Nothing has changed yet. Check with Claude before the next line.
- Failure "timestamp too old": on the free plan 7 days is the limit, 30 on paid.

```bash
npx wrangler d1 time-travel restore upsc-pods --env production --timestamp=2026-12-01T04:30:00Z
```
- Success: it asks you to confirm and prints the bookmark to undo it. **Keep that bookmark.**
- Failure: stop and tell Claude. Nothing is half-restored.

After: Admin → Data requests. Anyone deleted since that time must be erased again (do this before switching chat on), and
paid orders from Cashfree's dashboard since that time checked in Admin → Payments.
