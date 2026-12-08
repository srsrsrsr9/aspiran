# UPSC Pods server (Cloudflare Worker)

Runs pod chat, study rooms, the daily rituals, the news desk and the moderation queue.
Phones run Chotu themselves; the server never sees a member's questions to Chotu.

## Run it on your PC (no Cloudflare account needed)

Needs Node 20 or newer. In this `server` folder:

```
npm install
npm run db:init
```

Create a file called `.dev.vars` here, next to `.dev.vars.example`, and type two long random
passwords of your own (it is git-ignored and never leaves your PC):

```
EDITOR_TOKEN=<your own long random text>
MOD_TOKEN=<a different long random text>
```

Then start it:

```
npm run dev
```

Optional: to let the desk's Author tab write drafts with Claude, add a third line with your own
Anthropic key, `ANTHROPIC_API_KEY=...`, to the same `.dev.vars`, then switch it on in /admin → Helpers and usage → "Write
library drafts". Without a key the Author tab works by copy and paste, so nothing else needs it.
On Cloudflare the key goes in with `npx wrangler secret put ANTHROPIC_API_KEY`, never in a file.

- Editor desk: http://localhost:8787/desk (sign in with the EDITOR_TOKEN you typed).
- Test everything: in a second terminal, set `EDITOR_TOKEN` to the same value and run `npm test`.
- Run a cron by hand: `curl "http://localhost:8787/__scheduled?cron=0+0+*+*+*"` (the news fetch).

## Content packs (Chai cards, explainers, games, sounds)

A content pack is a folder with a `manifest.json` (every file listed with its SHA-256), like
`content/preview-2026-10-10`. Importing never publishes anything: cards land in the editor queue
and everything else in the desk's Library tab, all as drafts.

With the server running, in a second terminal (EDITOR_TOKEN is the value you typed into `.dev.vars`):

```
npm run import -- content/preview-2026-10-10
```

Or on the desk: Library → Import pack → pick the folder.

Then on the desk:
- Queue: the pack's Chai cards, with drawings, chips and takeaways. Approve English and Hindi, then Publish.
- Library: the explainer, timeline, Match the Article, quiz night, Map Chai, Number Sense, Myth vs Fact,
  Two Sides, Lamp Off, the two soundscapes, and the playful kinds: Scratch and reveal, Stamp trail,
  Chai stall radio, Snap together, Domino effect, Then and now and Postcards. Approve English to show it in the app; Hindi shows only
  after a Hindi editor approves it too. Any edit clears both approvals.
- Write something new: "Write a card" on the Queue, or pick a kind under Library → Start a draft.
  Upload a drawing or sound there to get a `/media/...` link to paste into the draft.

Phones pick up approved items from `/library` the next time the app opens.
Sound effects: the pack's `audio/sfx/sfx.json` lists them by id. Items name them by role
("stamp": "sfx/stamp"), and the import resolves each to its files, gain and loop flag, so phones never
need the list. Tragic items get no sound. Drafts written on the desk use the newest imported sound library.

The 30 template types (trap spotter, flashcards, bucket sort, versus and the rest) run on nine
engines: choose, sort, order, match, reveal, steps, compare, link web and fill the gap. The import and
every desk edit turn each one into its engine's shape (`play` in the item, see `src/engines.ts`), so the
app needs one player per engine. A new type on an existing engine only needs a case in `toPlay`.
"Start a draft" for these types copies the newest item of the same type with every text emptied.

Drafts a model wrote from a source text (`_generated/`) import too, flagged "check every fact against
the source". `templates/`, `tools/`, `jobs/` and `share/` are for writers and are skipped. If the
content library stamped C2PA data into SVGs or .m4a files, the import removes it before checking.

The reel (`reels/`) is a social-media video export and isn't imported; share PNGs are drawn on the phone.

Mock papers (kind `mock`). The import also takes papers written from the mock-paper template (stem, statements,
ask, options, why, one shared `answer`) and turns them into the apps' shape (`normalizeMock` in `src/content.ts`).
A paper with `"timer": {"default": "off", "counts": "up"}` never counts down on web or Android: the timer starts
off, can be switched on to count up, `minutes` is only the suggested time, and the paper never submits itself.
Papers without `timer` keep the countdown. The sample GS2 Polity paper is a pack of its own:
`npm run import -- content/mock-sample-2026-10-12`, then approve it on the desk (`npm run test:mocks` checks it).

Quotes (kind `quote`, Library → Start a draft → Quotes): text, author, source, chapter and the exact
edition, plus the moment it's for (night, if-then, know-yourself, monday, finish, exam-trap). Approving a
quote means an editor checked it word for word against that edition. Nothing is seeded.

## Writing new items: the desk's Author tab

One screen, "paste and pick":
1. Paste a source (a PIB note, a chapter, your own notes) or drop a PDF.
2. Pick up to three content types. The desk suggests some from the text.
3. With a Claude key: **Generate**. Without one: **Get the prompts**, copy each into Claude, and paste the
   reply back. Either way you get a draft.
4. The draft shows every text side by side: English, Hindi, and any pilot language. Fix a line in place
   and press Save changes. Lines that changed in English show which translations are now stale.
5. Approve each language with its own button. Approval needs your name and the right role.

Translations beyond Hindi: "Translate" (with a key) or "Copy translate prompt" and paste the reply back,
or add a translation file the content team made (`<item>.te.json`, schema `upsc-pods/translation@1`) under
Library → "Or one translation file". Pack imports attach these files automatically. A translation always
lands as a draft for that language's editor. Library → "Open in Author" opens any item side by side.

The prompts, schemas and checks are the content team's own (`src/vendor/`). When they publish a new
bundle, copy it in with `node scripts/sync-templates.mjs <bundle.json> [pods-templates.js]` and restart.

## Languages

English and Hindi are written inside every item. Other languages are added per item and approved per item.
In /admin → Languages each language is **Off**, **Pilot** (desk only) or **Live** (members see it).
A language can go live only when it has:
- an active staff member with the Language editor role for that language (/admin → Staff), and
- at least 5 distress phrases, in the script and in Roman letters, marked reviewed by a named reviewer.

Distress phrases count for safety as soon as they're saved, even in pilot. The web app's own words
(menus, buttons, the help box) are in `public/app/strings.js`; copy the `en` block to add a language.
These are instructions and helper text, so other languages use an everyday spoken tone; study content stays formal. The Hindi and Telugu strings there are drafts that need a native speaker's check. Fonts are Noto.
Telugu is the pilot: seven sample translations are in the library, and five more attach once their
English items are imported. News cards stay English and Hindi for now.

## Pod leads

The first member to join a pod is its lead. "Ask the lead privately" (`ask_lead`) reaches only the lead
and the asker, and the lead answers with `lead_reply`. Guardian checks these notes too. Private notes come
back in history only to the two people in them. Favours and offers are ordinary messages with
`kind: "favour"` or `"offer"`. To change a lead: `POST /mod/api/pods/<podId>/lead {memberId, name}`.
`node test/smoke.mjs` (with EDITOR_TOKEN set) covers all of this.

## Web and desktop app

The server also serves a web app at `/app/` (files in `public/app/`, no build step). It works for anyone
who'd rather not use the phone, and it's built for long sessions on a laptop. It uses the same cards,
editor checks, practice questions, library and pods as the phone.

- Today's 3 and Close the Day. The journal is encrypted in the browser with a key that can't be exported.
- Chai cards, with arrow keys to move between them.
- Practice: Prelims (missed questions come back after 3 days) and Mains with autosave.
- Mock papers: timed, full screen, with UPSC negative marking (GS1 is +2 / -0.66, CSAT is +2.5 / -0.83),
  a "Not sure" tick and a question palette.
  - Results show the last five papers as a range (playbook A8), whether your guesses beat break-even,
    and a review of every answer.
  - Papers come from the `mock` kind on the desk, which needs at least 10 questions with explanations.
    A quick mock is also built from checked Chai questions and the starter bank once there are 10 or more.
- Long reads (`read` kind on the desk): a reader with adjustable text size and a dark mode.
  At the end it asks you to "say it from memory" before showing the recall points.
- Focus blocks (25, 50, 90 or custom minutes). Stopping early asks for a short pause first.
  The site blocking comes from `../focus-extension`.
- Pod chat, chai pings, the study room, favours and private notes to the pod lead. Guardian and reports work as on the phone.
- Calm now (`#calm`): slow breathing (1, 3 or 5 minutes, 4 in and 6 out), double sighs and a 5-4-3-2-1
  grounding exercise. The helpline always comes first. Sound is off until you press it: calm tones (two
  close notes, one per ear, generated in the browser, headphones note shown) or soft noise, at a capped
  low volume, with no health claims. The circle follows the breath and stays still under reduced motion.
  Nothing is logged. It's linked from Today, the help box, a Heavy or Low day in Close the Day, and the
  end of a focus block. Approved `calm-script@1` items from the library appear after the built-in ones.
- My Routine (`#routine`, from My Path): build a day from blocks (study 25/50/90, revision, mock, walk,
  meals, family, wind-down, sleep and more), anchor them ("after lunch") or give them a time, reorder by
  dragging or with the arrows, and pick rest days. Templates for a full-time aspirant, someone studying
  around a job, a repeater, someone at home with caring duties, and exam month. Today's 3 go into the
  study blocks, and Today shows the next block. A Sunday review asks two questions and suggests one
  change. No scores or streaks. "Save a picture" draws the shape of the day without any hours. Approved
  `routine-card@1` items show under "Borrow from others", each with what not to copy.
- Languages: the reading language list comes from /config, so a language appears once it's live.

### Try one topic (`#try`, open to visitors)

One whole syllabus topic with no account: a topic path (`aspiran/topic-path@1`, source in `content/topic-paths/`, packed
by `node scripts/syllabus.mjs pack` with the notes and mocks; videos named `media:<path under content/>` ride in the pack).
The first is Federalism and Centre–state relations. Screens: `server/public/app/try.js` (frame, routes, core steps) and
`try-parts.js` (videos, the two games, essay snaps, news cards, tour, feedback).

- **Two routes** over one set of answers: Express (8 screens, about 15 min, the default) and Whole topic (17 screens,
  about 75 min in three sittings). Extras are optional side doors inside a step: two 52-second videos (synthetic voice,
  captions on, nothing loads on mobile data until tapped), the GST Council vote, essay in three snaps, four news cards,
  a tour of the app.
- **Learning design**: guess first; the text folds away before each check; mixed sort of lookalikes; recall checklist
  opens only after a try, with a second go on the misses; PYQs one per screen with three confidence levels and the
  negative-marking maths; skeleton opens only after you plan; Keep it brings back the warm-up guesses and asks each card
  cold, grading it into the FSRS review queue (a miss returns tomorrow). Each step has a "why we do it" note with its
  citation and evidence band. No timers, scores only private, no sound.
- `GET /try`, `GET /try/<id>`: approved paths only; Hindi only after a Hindi editor approves. Editors preview a draft at
  `/app/#try/<id>?preview` with their desk key.
- **Feedback**: `POST /try/feedback` (one-tap questions and the end survey, anonymous, a random id per browser, one
  answer per question, free text runs through the distress check and is marked CARE), `POST /try/contact` (only with the
  consent box), `POST /try/forget` (the visitor's "Delete what I sent"), `GET /try/summary` (chip counts only, from 20
  answers). Admin → **Try one topic** shows it all, with a CSV download. Tables `try_feedback`, `try_contacts`
  (migration 0009; also created on first use).
- **The day-3 email** (`src/try-recall.ts`, sales build order step 1): after Keep it and on the finish screen a visitor
  can leave an email, with a consent box, for "5 of these again on <day>". Three days later one plain-text email
  (Resend) links to `/app/#tryback/<code>`: the 5 questions (their own cards first, filled from the topic's others),
  then privately "You kept 4 of 5 after 3 days" and a join step; answering puts the 5 cards in that browser's review,
  so joining keeps them on any device. The address is deleted once the email is sent; one email only, a
  List-Unsubscribe header and one stop link (`/try/recall/<code>/stop`); "Delete what I sent" removes the row. Sent
  by the cron at 09:00, 09:30, 10:00, 11:00, 12:00 and 17:00 IST, at most 40 a run. Admin: `GET /admin/api/try/recall`
  (counts only) and `POST /admin/api/try/recall/run` (send what's due now; `{ day }` to act as another day). Table
  `try_recall` (migration 0015). Funnel events: `try_day3_offer`, `_signup`, `_cancel`, `_sent` (server), `_open`,
  `_done` (kept, of), `_join`.
- **K4, five study emails** (`src/try-series.ts`, words in `src/try-series-mail.ts` from
  `artefacts/marketing-2026-11-21/K4/email.json`): a second, unticked box in the same form, "Also send me 5 short
  study emails". Only `series: true` on `POST /try/recall` signs up (answer has `series: <code>`). Emails on days 0, 7,
  14 and 30 from the series, plus the day-3 email above, which then says "second of your five" and carries the series'
  stop link. The address is kept until day 30, then deleted. `/try/series/<code>/stop` (GET page or POST) stops
  everything still to come, day 3 included; cancelling day 3 in the demo stops the series too; "Delete what I sent" and
  Marketing's forget delete the row. A step that can't go within 7 days of its day is skipped, never sent late. Sent
  right after the day-3 emails in the same cron slots. Admin: `GET /admin/api/try/series` (counts only) and
  `POST /admin/api/try/series/run` (`{ day }`). Table `try_series` (migration 0021). Event `try_series_sent` (step).
- **First open**: `index.html` starts the topic's download and preloads the app's modules with the page, and the app
  draws a visitor's open page before sign-in setup; the offline copy installs 8 s later.
- `npm run test:try` checks the gate, the feedback rules and the day-3 email.

Locally, open http://localhost:8787/app/. To use it as a **desktop app**, open it in Chrome or Edge and
choose Install (the address-bar icon, or My Path → Install). It then opens in its own window, with shortcuts
to Focus, Mock papers and Chai, and works offline from the last copy. No separate desktop codebase is needed.

`GET /practice/questions?days=90` returns the Exam Corner MCQs from published (editor-approved) briefs,
plus the starter bank the phone bundles.

## Connect the phone

1. Phone and PC on the same Wi-Fi. Find the PC's address with `ipconfig` (IPv4, e.g. 192.168.1.10).
2. In the app: My Path → Pod server → `http://192.168.1.10:8787` → Save and connect.
3. Windows may ask to allow Node through the firewall the first time: allow on private networks.

Only debug builds can talk to plain `http://`. Release builds need the deployed `https://` address.

## The schedule (one half-hourly cron)

Cloudflare's free plan allows few cron strings, so one cron (`0,30 * * * *`) runs every half hour and
`scheduled()` in `src/index.ts` runs whatever is due at that IST time:

| IST            | Job |
|----------------|-----|
| 04:30 daily    | AI health check: one tiny call to each provider set aside after a billing or key error (settings key `ai_down`); if it answers, it's back in every route. Otherwise it stays aside up to 24 hours. |
| 05:00 daily    | Chai: fetch feeds, queue the day's 12 stories, draft 5 (06:00, 06:30 and later catch-up slots draft the rest, 5 a slot, and retry a failed draft once) |
| 05:30 daily    | Daily backup; merge forming pods 7+ days old; refresh pod states (quiet for 14 days → each member is asked privately to stay or move) |
| 06:00 Monday   | The weekly batch match: forming pods merge, into small pods with room where possible |
| 07:00 daily    | Publish what the editors approved, then the Chai post in every pod |
| 07:30 daily    | Daily posts (`daily_posts` flag, off): the Chai and a past question to the Telegram channel; again hourly to 12:30 if late or failed |
| Mon 08:00      | Chotu suggests the pod's week goal (skipped if the lead set one) |
| Tue, Thu 19:00 | Answer hour |
| Fri 20:00      | Pod Quiz Night (5 MCQs from the week's Chai, one shared pod score) |
| Sun 18:00      | Wins of the week |
| every tick     | Welcome nudge if a newcomer waited 2 hours without a hello from the lead; one prompt after 5 quiet days |
| every tick     | Operations mail to `SUPPORT_CONTACT` (`src/alerts.ts`): care alerts, reports, error bursts, model-call limit at 80% and 100%. With the secret `CF_ANALYTICS_TOKEN` (Account Analytics Read) and `WORKERS_PLAN` not `paid`, also today's Cloudflare free-plan usage (`src/usage-watch.ts`): one mail at 60% and one at 85% of any daily limit (requests, D1 rows read and written, Durable Object requests) |

Every Chotu post in a pod goes through the pod's host gate: none from 23:30 to 07:00 IST, at most 2 a day,
never about one member, and a ritual a member claimed is left to them. The old 13:00 / 18:00 / 21:30 daily
ritual posts are gone; those rituals live in Prep now. Run any job by hand from the admin console API:
`POST /admin/api/jobs/run {"job":"match|merge|states|host|chai","at":"<ISO time>"}`.
The old cron strings still work by hand with `/__scheduled?cron=...`.

Nothing reaches members until an editor approves it on the desk. Editors have 05:30 to 07:00
to review, or can press Publish on the desk themselves.
English and Hindi are approved separately, by their own editors.

## Chai: three cards a day

The brief holds **three cards** (`CHAI_CARDS` in `src/desk.ts`; "Three cards a day. Not three hundred pages."). The
Desk can approve more; Publish sends three. Cards an editor gave a Position go first, in that order; the other
places go to the best approved cards, taking a GS paper the brief doesn't have yet whenever there is one, so a usual
day is one GS1, one GS2, one GS3. The automatic Chai (`chai_auto`, off unless the owner switches it on) fills up to
three the same way, with the same checks as before. Briefs published before 14 Nov 2026 keep their 4 to 7 cards.
On a quiet day (fewer than three) it then takes unused drafts from the last three days: no flags, light or neutral tone, and
a second-model pass that also asks whether the story still reads right today. They move to today, so none goes out twice.
After the last card both apps say "That's today's Chai. It ends." Tests: `npm run test:chai`.

## Daily posts (Telegram, WhatsApp)

`src/posts.ts` builds one post a day from the published brief and the approved past papers: the three Chai cards
(never a tragic or not-shareable one) and a past question of the day (the same all day, new each day), every link to
app.aspiran.in with `utm_source` / `utm_medium` / `utm_campaign`. With the `daily_posts` flag on, the cron sends it to
the Telegram channel saved in Admin → Daily posts (settings key `daily_posts`), using the `TELEGRAM_BOT_TOKEN` secret;
a Prelims question with UPSC's official key follows as a Telegram quiz poll. Sends are kept in `daily_posts_log`, so a
day goes out once. WhatsApp has no posting API for channels, so Admin → Daily posts shows the WhatsApp text to copy
and the image (1080 × 1350) to download. Owner's runbook: `artefacts/daily-posts-2026-11-20/README.md`.
Samples: `node scripts/sample-posts.mjs <brief.json> <out> [day]`. Tests: `npm run test:posts` (or `test:all -- posts`).

## Feeds

Checked 14 Nov 2026 (`src/sources.ts`). Each morning up to 12 drafts are queued, spread across the papers.

| Source | Paper | How | Status |
|---|---|---|---|
| RBI press releases | GS3 Economy | RSS | on |
| PRS Legislative Research, bill tracker | GS2 Polity | press page (no feed) | on |
| UN News, Asia and the Pacific | GS2 International relations | RSS | on |
| ISRO press releases | GS3 Science and technology | press page (no feed) | on |
| UN News, climate | GS3 Environment | RSS | on |
| NASA Earth Observatory | GS1 Geography | RSS | on |
| UNESCO World Heritage news | GS1 Art and culture | RSS (headline and feed summary only: story pages refuse bots) | on |
| PIB, Supreme Court, MHA, MoHFW, MoES | | refuse any automated reader (403) | off: needs their permission |
| MoEFCC, MEA | | press pages are built in the browser, nothing to read | off |
| SEBI | | feed works, but it is recovery orders against named people | off |
| IMD | | only a weather-warnings feed | off |

We never disguise our reader. Watch the pipeline log for "fetched 0 items" or "failed": addresses change without notice.

Drafting: a reply that isn't whole JSON is repaired (code fences, stray commas, line breaks) and, failing that, asked
for once more with more room; the "Name not in source" check finds a short name inside a longer one ("The Reserve
Bank" in "Reserve Bank of India").

## Chotu: the on-phone model and the cloud fallback

**On-phone model.** Phones download Chotu's model from this server, never straight from Hugging Face, so no
account or token is involved. Locally the files sit in `server/models/` and a small file server hands
them out with resumable downloads:

1. Download the file(s) below into `server/models/` (same file names). Both are Apache-2.0 and ungated.
2. In `.dev.vars`, set `MODEL_FILES_URL=http://127.0.0.1:8788`.
3. Run `npm run models` in a second terminal, next to `npm run dev`.
4. Check `http://127.0.0.1:8787/models`: each file you placed should be listed. A file with the wrong size is left out.

| File | Size | SHA-256 | From |
|---|---|---|---|
| `gemma-4-E4B-it.litertlm` (optional, phones with 8 GB RAM or more) | 3,659,530,240 bytes | `0b2a8980ce155fd97673d8e820b4d29d9c7d99b8fa6806f425d969b145bd52e0` | https://huggingface.co/litert-community/gemma-4-E4B-it-litert-lm/resolve/2eee7ac325f20eb8c9ac1d0e972f7c84663062da/gemma-4-E4B-it.litertlm |
| `gemma-4-E2B-it.litertlm` (phones with 5 GB RAM or more; smaller phones use Chotu online) | 2,588,147,712 bytes | `181938105e0eefd105961417e8da75903eacda102c4fce9ce90f50b97139a63c` | https://huggingface.co/litert-community/gemma-4-E2B-it-litert-lm/resolve/b3ca0d2f076785a8f4b2219ddbd2bdb99954eae1/gemma-4-E2B-it.litertlm |

Deployed, leave `MODEL_FILES_URL` unset. Nothing needs uploading: when R2 doesn't hold a file, the server
passes the official Hugging Face file along (`litert-community/gemma-4-E2B-it-litert-lm` and
`gemma-4-E4B-it-litert-lm`, pinned to the commits in the table, which are byte-identical to `main` as of
12 Oct 2026), keeping Range so downloads resume. The phone still only ever talks to this server, sends
nothing to Hugging Face and checks the SHA-256 before keeping the file. Order: `MODEL_FILES_URL`, then R2
(`upsc-pods-media`, `models/<file name>`, if you ever upload them), then Hugging Face. The list and checksums
live in `src/chotu.ts`. Test the pass-through with `npm run test:models` against a server started without
`MODEL_FILES_URL` (see the top of `test/models-hf.mjs`).

**Cloud Chotu (until launch).** Phones without the on-phone model ask `POST /chotu`, which answers on Groq
(`openai/gpt-oss-120b`, falling back to `openai/gpt-oss-20b`). Put your own key in `.dev.vars` as
`GROQ_API_KEY=` (or `npx wrangler secret put GROQ_API_KEY --env production`). It goes through the same
admin switches and daily caps as the other AI ("Chotu (cloud)" in /admin, Helpers and usage). Only metadata is
logged, never the chat. Distress is checked on the phone and again here; a match never reaches the model.
The system prompt is `src/chotu-prompt.txt`. Test with `node test/chotu.mjs`.

**Jeetu · AI, the method coach.** `POST /jeetu` (`src/jeetu.ts`, prompt in `src/jeetu-prompt.txt`) answers questions
about how to study, in the trailer mentor's voice, on the same models and "chotu" AI switch as cloud Chotu. Before any
model is called the server checks the `jeetu` flag (off: 503), distress (the care reply), quiet hours (23:30 to 07:00
IST: one fixed line) and ranks, results or feelings (one fixed line each). `POST /jeetu/report` sends one reply to the
Chotu reports queue as "Jeetu · AI". His scripted lines live in the apps (`public/app/jeetu.js`, Android
`data/Jeetu.kt`). Design note: `artefacts/jeetu-2026-11-14.md`. Test with `npm run test:all -- jeetu`.

### Chotu facts and Jeetu plans (22 Nov 2026)
Rules: `artefacts/chotu-jeetu-behaviour-rules-2026-11-22.md`. Chotu keeps the member accountable to their own
commitments, points out small wins as totals (never streaks) and compares them only with their own past; Jeetu turns
the same facts into a plan. The app does all the counting; the models only read the numbers. Code: `src/coach.ts`
(facts, marker, plan), `src/chotu.ts`, `src/jeetu.ts`, `jeetuAccess` in `src/plus.ts`, `JEETU_ROUTES` in `src/ai.ts`.
Web app: `public/app/coach.js`. Test: `npm run test:coach` (no server, no keys) and `npm run test:all -- jeetu`.
**These field names are shared with the Android app; don't rename them.**

- **`facts`** (request, `POST /chotu` and `POST /jeetu`, optional): one JSON object from the app. Keys are letters,
  digits and `_` (up to 40 characters); values are strings (cut to 200 characters, one line, with `{}[]<>` and backticks
  removed), finite numbers, booleans, null, arrays (first 12) or objects, at most 3 levels deep and 40 keys per object,
  4,000 characters in all (keys dropped from the end past that). Anything else is dropped silently; a `facts` that isn't
  an object is a 400. It goes into the prompt as plain lines marked as data, never instructions. Distress phrases inside
  it get the care reply, as in a message. On result days `/chotu` leaves the facts out altogether. Keys both apps use:
  `checkin` (`after_practice`, `morning_after`, `return`, `sunday`), `today_plan` and `yesterday_plan` (lists of
  strings), `plan_status` (`done`, `half`, `not_yet`), `week` and `last_week` (`{minutes, questions, answers, reviews,
  mocks, days_active}`), `wins` (strings), `trends` (`[{subject, from, to, weeks, unit}]`, 2+ weeks only),
  `last_set` (`{kind: "practice" | "mock", questions, correct, minutes}`), `missed_plans` (number, last 2 weeks),
  `stuck_topics` (`[{topic, accuracy, weeks}]`), `minutes_per_day`, `review_gap_days`. Android also sends
  `week.planned_minutes`, a `month` object (same counts as `week`) and `quiet_days` (days since the last study, for the
  "coming back" check-in, never mentioned to the member). Plus-only refusals are `403 {plusOnly: true}`.
- **`offerJeetu: true`** (response, `/chotu`): Chotu offered Jeetu's take. The model ends such a reply with the hidden
  marker `[[JEETU]]`, which the server always strips. The flag is only set when this member can use Jeetu
  (`jeetuAccess`), outside quiet hours and result days. The apps show a "Want Jeetu's take?" chip; only a tap calls Jeetu.
- **`POST /jeetu`** takes `{messages?, facts?, context: {language}}`; `messages` may be empty when `facts` is sent (the chip
  tap). It answers `{reply, plan, ai: true, who: "Jeetu", model, lang, tasteLeft?}` where **`plan`** is
  **`{items: [{what, when, minutes}], why}`** (1 to 3 items; `minutes` a whole number from 5 to 240; `why` one line) or
  `null` when Jeetu answered without a plan. The model is asked for `{"reply", "plan"}` JSON; anything else becomes plain
  `reply` text with `plan: null`. "Use this plan" and "Change it" are app-side: an accepted plan goes back in `facts` as
  `today_plan`; "Change it" sends the member's change as the next message with the same facts.
- **Plus only, with a taste.** Free members get `LIMITS.free.jeetuTaste` sessions (3) within `LIMITS.free.jeetuTasteDays`
  (14) of their account being made, then `403 {plusOnly: true, error}`; Plus gets `LIMITS.plus.jeetuPerDay` (30), Plus
  given by the owner no cap; visitors none. Enforced whatever the `plus` flag says. A session is counted only after Jeetu
  answers (usage kind `jeetu`). Distress, quiet hours, ranks and feelings are answered before this check, for everyone.
  `/plus/status` carries `jeetu: {available, plus, tasteLeft, tasteEndsAt}`.
- **Models.** Jeetu uses `JEETU_ROUTES` (gpt-oss-120b on Groq with high reasoning first, then Qwen 3.8, Nemotron 3 Ultra
  for English and Hindi, Gemini last) through `callChat` under purpose `chotu`, logged as `plus` or `free`, so the Groq
  key and spend group follow the member.
- Both replies pass a last check that drops sentences with guilt, empty cheer or streak talk ("you've got this",
  "don't worry", "in a row"...), unless that would leave nothing.

**AI voices (Fish Audio).** `POST /voice` (`src/voice.ts`, members only) answers with an MP3 of one Chotu or Jeetu line:
a scripted line by key (`public/app/jeetu-lines.js`), or a reply the server signed for that member (`/chotu` and `/jeetu`
add `voice`, an HMAC, to replies that may be spoken). Never free text, care replies, Jeetu's quiet hours or result week.
Each line is made once and kept in R2 under `_cache/voice/`. Caps: 40 new lines a member a day (`VOICE_MEMBER_DAILY`
overrides), 3,000 a day overall, 1,200 characters. Calls are logged in `voice_calls` (sizes and timings only) and shown in
Admin → Helpers and usage, which can also pre-make the scripted lines (`POST /admin/api/voice/warm`). Off, and hidden in the apps
(`/config` `voice: false`), without the `FISH_AUDIO_API_KEY` secret or with the `voice` flag off. Voices, cost and terms:
`artefacts/voices-2026-11-15/README.md`. Test with `npm run test:all -- voice` (runs its own stand-in for Fish Audio).

## AI on the server (public news only)

Locally there is no AI: stories go into the queue as headline-and-link cards marked
"AI draft unavailable", and the notes library falls back to word matching. To try the
real drafting and embeddings you need your own Cloudflare account. Sign in on this PC:

```
npx wrangler login
npm run dev:ai
```

## Admin console

Open http://localhost:8787/admin. The first time, sign in with your owner key: `ADMIN_TOKEN`
if you've added one to `.dev.vars` yourself, otherwise `EDITOR_TOKEN`. Then go to **Staff and
roles** and make a personal key for each person. A key is shown once; only its hash is stored.
Approvals made with a personal key carry that person's name. Shared keys (`EDITOR_TOKEN`,
`MOD_TOKEN`) still work but must type a name to approve.

| Role | Can |
|---|---|
| Admin | everything, including staff, flags, AI controls, data requests and backups |
| Editor | write and approve English content, publish, announcements, AI usage |
| Hindi editor | write content and approve Hindi |
| Moderator | reports, safety queue, members (pause chat, move, remove) |
| Pod lead | view analytics |

Sections, grouped in the left rail: **Home** (`GET /admin/api/dashboard`: what needs someone first, then accounts,
activity, pods, Plus, money for roles that see Payments, today's Chai, the library, helper usage, website leads and
coaching centres; counts only), content and version history (any version can be restored as a draft),
moderation, safety queue (escalating needs a note saying who it went to; "Send care" posts
helplines privately), members, data requests (DPDP export and erasure), helpers and usage with their controls
(master switch, per-purpose switches, daily caps, model and temperature), analytics (daily
counts only, no identities), growth, website leads (searchable, with a coaching-centre filter), coaching centres,
payments, feature flags, announcements, status and incidents, staff, languages, backups
and the audit log. Every change is in the audit log; keys and message text never are.

**Coverage and review** (`src/content-review.ts`, `GET /admin/api/review/summary|queue|item`, `POST .../review/save|refresh`):
content counts by type, by paper and by language (English, Hindi, Telugu), the gaps in plain words, and the owner's
1-5 review of each piece (English and Hindi side by side, issues, a note, "mark reviewed"; table `content_reviews`,
migration 0017). The counts come from one pass over the library, the Chai cards and the video manifests, kept in R2 at
`_cache/content-summary.json` for 12 hours ("Count again" rebuilds it), so loading the page doesn't scan D1. The Content
section's topic table (`GET /admin/api/coverage`) reads the same kept summary; the desk's Coverage tab still counts live.
Reviews are internal to admin and never make a piece say it was "checked by a human editor". Test: `npm run test:reviews`.

**Feature flags** are enforced by the server, so they work on old app versions too. Each one is a switch that asks
before it changes and saves only that flag. Turning pod chat off closes every open chat.

**One look for every staff page.** `src/console-kit.html` holds the shared styles (the app's palette, light and dark,
Martel headings) and small helpers (`window.Kit`: tiles, cards, tables with search, sort, filters and CSV, empty states,
dialogs, the side rail). The server pastes it into Admin and the coaching-centre console where the page says
`<!--KIT-->`; the News desk uses the same palette. `npm run check` also parses every staff page's script.

**Announcements** show as a banner in the web app and can also be posted in every pod, which
reaches the Android app. Real push notifications need your own FCM or Web Push keys; not set up.

**Public endpoints:** `/status` (and `/status.json`), `/config` (flags and announcements for the
apps), `/consent`, `/privacy/export` and `/privacy/delete` (a member's own data, by member id).

**Backups** go to the `upsc-pods-backups` R2 bucket every day (last 30 kept), or on demand.
Restoring takes a fresh backup first and erases again anyone who asked to be deleted since.
Staff, audit log, settings and data requests are never overwritten. Pod chat history is not in
backups; in production also rely on D1 Time Travel.

In production, put Cloudflare Access in front of `/admin*` as well as the keys.

### Insights, and what we count

The scope is `artefacts/analytics-scope-2026-11-20.md` (owner approved, 20 Nov 2026).

**Studying events.** The web app (`public/app/metrics.js`, `track()`) and Android (`data/Metrics.kt`) send the same
names to `POST /events`; `src/metrics.ts` keeps only whitelisted props, all codes and numbers (`CLIENT_EVENTS`):
`note_open`, `note_done`, `audio_play`, `audio_done`, `video_play`, `video_done`, `practice_answer` (where, topic,
right, sure), `practice_piece`, `flashcard_session`, `review_done` (cards, kept), `mock_start`, `mock_done` (paper,
attempted, of, minutes: never the score), `pyq_open`, `answer_submit` (words, never the text), `answer_rewrite`,
`pod_session` and `pod_message` (minutes and a count; our server only, never PostHog), `plus_view`, `paywall_shown`,
`share`, `search` (results, never the words), `notification_open`, `install_referrer` (utm only). The server writes
`signup`, `paid` and the rest itself (`SERVER_EVENTS`), plus `inst_joined`, `inst_left`, `inst_attempt`, `inst_doubt`.
PRIVATE screens (pod, Chotu, Calm, journal) never reach PostHog on the web; Android skips pod events for PostHog.

**Admin → Insights** (`GET /admin/api/insights`, analytics role; `src/insights.ts`): eight cards, each with a title
and one sentence on what it counts: Today (against the same time last week), Funnel (website → demo → day-3 recall →
sign-up → active in week 1 → Plus page → paid), Where people come from, Return by signup week (the same numbers as
Growth), What gets used (features, and notes, audio and videos opened against finished), Learning health, Where it
breaks (errors by screen with a masked replay link) and Organisations (each coaching centre: students, active by week,
doubts answered, question-set answers, Plus share). Our own numbers come from D1. The website, screens and errors come
from PostHog's query API (HogQL), only when the secret `POSTHOG_PERSONAL_KEY` (a read-only personal key with the
"query" scope) is set: `npx wrangler secret put POSTHOG_PERSONAL_KEY --env production`, typed by the owner. Without it
those parts say "not connected" and everything else still shows. Answers are cached for an hour (in memory and in the
backups bucket under `_cache/insights/`); if PostHog fails, the last answer shows with a note. `POSTHOG_PROJECT_ID`
(default 729724) is a plain var.

## Centre marketing (admin → Marketing → Centre marketing)

Account-based marketing to coaching centres (8 Dec 2026, `src/abm.ts`). Students stay in Campaigns; centres are accounts here.
- Tables `abm_centres` (one row per centre: contacts, owner, stage, follow-up) and `abm_touches` (every call or message, with
  outcome, who picked up and the marketer's notes). Migration 0024 makes them and loads the researched list (sources in
  `artefacts/centre-marketing-2026-12-08/`); the server also makes the tables on first use.
- Stages: identified → owner found → contacted → replied → demo booked → trial → won, or lost (with a reason). Logging a
  touch moves the stage forward from its outcome and sets the follow-up; filling in an owner's name moves it to owner found.
- `nextFor()` suggests the next step (find the owner, ask for them by name, WhatsApp them, go round the front desk, try a
  teacher, park it); `scriptsFor()` gives copy-ready Hinglish and English scripts. Nothing is sent from the server.
- Each centre has its own short links in its campaign (a campaign whose short name starts with `abm-`):
  `/go/<campaign>-<centre>-wa|fd|em|li`, pointing at aspiran.in/for-coaching. Clicks, landings and website leads that carry
  those tags (a demo booked there arrives with source `coaching:demo:...`) show on the centre. These link rows live in
  `mkt_posts` but are left off the Campaigns list.
- API (`/admin/api/abm...`): GET `abm`, `abm/funnel?days=`, `abm/centres/<id>?lang=hi|en`; POST `abm/centres` (new, or
  `{id, field: value}` to change fields), `abm/centres/<id>/touch|stage|delete`, `abm/import` (`{data: [rows]}`),
  `abm/bulk`, `abm/campaigns`. Looking needs `analytics`; changing needs `campaigns` (admins and the Marketer role).
- Test: `npm run test:abm` (in `npm run test:all`).

## Coaching centres (institutes)

A coaching centre ("institute") runs its own students inside Aspiran: batches, a batch chat with announcements,
doubts, study plans, its own notes and question sets, and analytics. The plan is
`artefacts/coaching-centres-plan-2026-11-14.md`; the code is `src/institutes.ts`.

**The `institutes` flag** (/admin → Flags) is off by default. Off, every `/inst/...` route says "not found" and nothing
shows in the app. The Aspiran-staff routes still work, so institutes can be set up before it goes on.

**Tables:** `migrations/0014_institutes.sql`: `institutes`, `inst_members` (role, batch, consent time), `inst_batches`,
`inst_codes` (invite codes), `inst_messages` (chat and announcements), `inst_doubts` and `inst_doubt_replies`,
`inst_plans`, `inst_plan_items` and `inst_plan_done` (ticks), `inst_content` (notes and question sets) and
`inst_attempts` (answers, marked on the server). The server also creates them on first use, with the same SQL.
Every table carries `institute_id`. Logos and doubt photos go in the media bucket (`inst-logos/`, `inst-doubts/`).

**Routes** (all need a sign-in, whatever `sign_in_required` says; another institute's ids always answer "not found"):
- `/inst/*` for members: `me`, `join` (code, chosen name, consent tick, 18+ tick), `leave`, `feed` and `chat`
  (polled every 10 seconds), `chat/report`, `doubts` (with one JPEG photo under 1.5 MB), `plan` and `plan/done`,
  `content`, `attempts`, `progress` (your own numbers only). `/inst/logo/<id>` is public.
- `/inst/admin/*` for teachers and up: overview, dashboard (activity by day, batches at a glance, doubts waiting
  longest, lately, a getting-started checklist), batches, codes, roster, members, branding, logo, reported, messages
  (hide), content, plans, analytics and `analytics.csv`, reports and `reports.csv`. Each checks the role it needs.
- **Reports** (`src/inst-reports.ts`, `?batch=` to narrow): each batch's last 7 days (active students, study minutes,
  questions answered, doubts asked and answered, average hours to answer) and its weak topics (5+ answers, under 60%
  right), but only for batches of **5 or more** students; smaller ones say "hidden". Students who've gone quiet for 5
  days with what they last did, and one line per student by name. Only active students, only from when they joined,
  and only what the join screen says the centre sees: never their own practice, mocks, pod, Chotu, Calm or journal.
  No rankings (the console's number columns don't sort). Answer copies for checking aren't in Aspiran yet, so that
  card says so (`checking.available: false`).
- `/admin/api/institutes` for Aspiran staff (the admin key, Admin role): list, create (gives back a one-time owner
  code, 30 days), `/<id>/owner-code` for a new one, `/<id>/status` to pause or resume. Paused, its members get
  "paused for now" and its codes stop working. `/<id>/plan` sets `seats`, `pilotEndsAt` and `paidUntil` (YYYY-MM-DD,
  `paidUntil: null` clears it). The list gives each centre's `features`, `plan` (pilot, paid or ended), `pilotEndsAt`,
  `paidUntil`, `seats` and `plusUntil`, plus `pricing` (₹1,200 a student a year, 25 at least; staff only, never public).
  Each is in the audit log.

**Feature switches** (`src/inst-centre.ts`, decision 12 of `artefacts/decisions-2026-11-24.md`). A centre's admins
choose what its students get. The Android app reads the same settings, so this is the whole API:

| Switch | Default | Off means, for students |
|---|---|---|
| `chat` | on | `/inst/chat*` answers 403; `/inst/feed` still gives announcements, `messages: []` and `chat: false` |
| `doubts` | on | `/inst/doubts*` answers 403 |
| `firstAnswer` | off | no quick first answer on new doubts (the same as the older `aiFirstAnswer`, kept in step) |
| `plans` | on | `/inst/plan*` answers 403 |
| `content` | on | `/inst/content*` and `/inst/attempts` answer 403 |
| `pods` | **off** | `/pods/join`, `/pods/choose` (move) and `/rooms/join` answer 403 with code `centre_pods_off` |

- Read: `GET /inst/me` → `institute.features` (all six, as true or false), also in `join` and `admin/overview`. `GET /inst/admin/features` for teachers and up.
- Write (admins): `POST /inst/admin/features` with only the switches to change, e.g. `{"pods": true, "chat": false}`.
  Unknown keys are ignored; none known is a 400.
- A switched-off part answers students `403 {"error": "...", "code": "feature_off"}`. Teachers and up keep every tool
  (so they can get content ready first), except posting chat when chat is off; announcements always work.

**Plus for centre students** (decisions 4 and 9). A student (not staff) in an active centre, with the `institutes`
flag on, has Plus while the centre's free 30-day pilot runs (`pilot_ends_at`, set when the centre is made) or while it is
paid up (`paid_until`). It comes through the normal Plus check (`plus.ts` `entitlement()` falls back to
`inst-centre.ts` `centrePlus()`), so `/plus/status` shows `plan.source: "centre"` and every Plus limit follows.
`GET /inst/me` gives `plusUntil` (null when there's none). Seats are a record for staff; nobody is cut off by them.
Columns: `migrations/0020_institute_features.sql`.

**The console** is `/institute` (`src/institute.html`), signed in with the person's own Aspiran account. Its left rail
shows only what their role can use: Dashboard, Doubts, Chat and announcements, Batches and invites (codes, links and a
ready WhatsApp message), People, Study plans, Notes and tests, Weekly report, Analytics, Branding and switches (a live
preview, and the six feature switches). Tables search,
sort, filter and download as CSV in the browser. Aspiran staff set centres up in Admin → Coaching centres.

**The student side** is `public/app/institute.js`: `#inst` (or `#inst/<code>` from an invite link) to join, then the
institute's name, colour and logo, announcements and batch chat, doubts, the plan, its content and their own progress.
Tabs follow the centre's switches; with pods off, the pod and open-room screens point to the centre instead.

**Roles:** owner > admin > teacher > student, one per person, one institute per person.

| Role | Can |
|---|---|
| Owner | everything an admin can, plus invite admins and change or remove them. Can't leave and can't be changed by anyone in the institute |
| Admin | batches, invite teachers, roster changes (move, remove, change role), branding, logo and the feature switches |
| Teacher | invite students, answer doubts, announcements, hide messages, see reports, content, plans, analytics and CSV |
| Student | chat in their own batch, ask doubts, see their plan and the institute's published content, do its question sets |

Nobody can change their own place. A test can be taken once; practice sets any number of times. Students never get
the answers before they answer.

**Distress guard.** Every chat message, doubt and doubt reply goes through the same distress check as pods. One that
trips it is held, never posted: the writer gets the care box with helplines, and a `distress` report goes to Aspiran's
own care queue (the `reports` table, `pod_id` = `inst:<institute id>`), as in `community/crisis-protocol.md`.
The institute isn't told at all. The optional quick first answer (shown as "A quick first answer from Aspiran. Your teacher checks doubts too.",
never labelled "AI") never runs at night
(23:30 to 07:00 IST) or on feelings, ranks or results. Ten messages a minute per person across chat, doubts and replies.

**Leaving and erasure.** Leaving (or being removed) deletes their answers, ticks and personal plans; their doubts and
student messages stay with the name changed to "A former student". "Delete my data" (`privacy.ts`) calls
`forgetInstituteMember`, which removes everything of theirs in every institute: memberships, answers, ticks, personal
plans, doubts (with photos and replies) and messages. Their replies on other people's doubts stay as "A former member".

**Tests:** `test/institutes.mjs`, run with `npm run test:all -- institutes`. It switches the flag on for the run and
covers joining by code, every role limit, one institute never reaching another's data, chat and the distress guard,
doubts with a photo, plans, content, analytics and the CSV, the feature switches, centre Plus and the centre's plan,
leaving and erasure. `test/insights.mjs` (`-- insights`)
covers Admin → Insights without a PostHog key (every PostHog part "not connected", our numbers still there, codes only)
and the centre reports: scoping, the batch-of-5 rule, own practice never shared, leaving, and the CSV.

## Deploy

```
npx wrangler login
npx wrangler d1 create upsc-pods
```

Put the `database_id` it prints into `env.production` in `wrangler.jsonc`, then:

```
npx wrangler d1 execute upsc-pods --remote --env production --file=schema.sql
npx wrangler secret put EDITOR_TOKEN --env production
npx wrangler secret put MOD_TOKEN --env production
npx wrangler secret put ADMIN_TOKEN --env production
npx wrangler r2 bucket create upsc-pods-media
npx wrangler r2 bucket create upsc-pods-backups
npm run deploy
```

`secret put` asks you to type the value; it is stored by Cloudflare, not in any file.

On the Cloudflare website instead: paste `schema-console.sql` (not `schema.sql`) into the D1 Console. The console
joins everything into one line, so the `--` comments in `schema.sql` would swallow the rest. It is the same schema
without comments; regenerate it if `schema.sql` changes.
Never put keys or tokens in this folder, in chat, or in the app.
