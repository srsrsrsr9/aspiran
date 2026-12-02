# Free-plan usage mail: switch it on (2 Dec 2026, Mac, about 5 minutes)

**What it does:** every half hour the server reads today's Cloudflare usage. When any free-plan daily limit reaches
60%, and again at 85%, it mails hello@aspiran.in, telling you it's time to buy Workers Paid ($5 a month).
It watches app and website requests (100,000 a day), database rows read (5 million) and written (100,000), and chat
room requests (100,000). The limits reset at 05:30 IST. You also get a mail at 80% of the daily model-call limit in Admin.

**What it needs:** a read-only Cloudflare key, which only you type. It can read usage numbers, nothing else.

## Step 1. Make the read-only key
1. https://dash.cloudflare.com → account **chotu** → **Manage account → Account API tokens** → **Create token** →
   **Create Custom Token**.
2. Name: `usage-watch`.
3. Permissions: **Account** → **Account Analytics** → **Read**. Only that one line.
4. Account resources: **Include → chotu**. Leave everything else as it is. **Continue to summary → Create token**.
- Success: a long key is shown once. Copy it. Don't paste it into chat, email or a file.
- Failure, no "Account API tokens": use **My Profile → API Tokens → Create token** instead, same settings.

## Step 2. Put it on the server
In Terminal:
```bash
cd ~/Documents/app/server
```
- Success: no output.
```bash
npx wrangler secret put CF_ANALYTICS_TOKEN --env production
```
Paste the key when asked and press Return. The key won't be shown while you paste.
- Success: `✨ Success! Uploaded secret CF_ANALYTICS_TOKEN`.
- Failure about logging in: run `npx wrangler login`, then repeat.

## Step 3. Check
Within half an hour, hello@aspiran.in gets **"Aspiran: needs a look"** saying "The free-plan usage check is working",
with today's percentages.
- If it says it "couldn't read Cloudflare's numbers": forward that mail's text to Claude.
- No mail after an hour: tell Claude.

## After you buy Workers Paid
Tell Claude. Claude switches this mail off. You can also delete the `usage-watch` key in Cloudflare then.
