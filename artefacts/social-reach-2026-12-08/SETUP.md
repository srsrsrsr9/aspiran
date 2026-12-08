# Social reach: setup for the owner (8 Dec 2026)

Admin → Marketing → Social reach pulls followers, views, reach and per-post numbers every afternoon (IST) from each
platform's official API, on Cloudflare's cron. Your computer does not need to be on. Nothing logs in with a password.
Every account below is the **snapskill12** one (never nirmanush).

Return addresses to register (exactly):
- Google: `https://admin.aspiran.in/admin/social/callback/youtube`
- Meta:   `https://admin.aspiran.in/admin/social/callback/meta`

## 1. Deploy (once, after the PR is merged)

```zsh
cd ~/Documents/app
git checkout main
git pull origin main
cd ~/Documents/app/server
npx wrangler d1 execute upsc-pods --env production --remote --file=migrations/0025_social_reach.sql
openssl rand -hex 32 | npx wrangler secret put SOCIAL_TOKEN_KEY --env production
npm run deploy
```

## 2. YouTube (about 10 minutes, free)

1. https://console.cloud.google.com as snapskill12 → new project "Aspiran Stats".
2. APIs & Services → Library: enable **YouTube Data API v3** and **YouTube Analytics API**.
3. OAuth consent screen (Google Auth Platform): External; app name "Aspiran Stats"; your email. Audience → **Publish app**
   (In production). Without this, Google drops the connection every 7 days. Unverified is fine: you'll see
   "Google hasn't verified this app" once; press Advanced → Continue.
4. Clients → Create client → Web application → Authorised redirect URI = the Google address above → Create.
5. Then:
```zsh
cd ~/Documents/app/server
npx wrangler secret put GOOGLE_OAUTH_CLIENT_ID --env production
npx wrangler secret put GOOGLE_OAUTH_CLIENT_SECRET --env production
```
   (paste each value when asked)
6. Admin → Social reach → YouTube → **Connect**, sign in with the Google account (or brand account) that owns the channel.

## 3. Facebook Page + Instagram (about 15 minutes, free)

0. Instagram must be a Professional account (Business or Creator) linked to Aspiran's Facebook Page
   (Instagram app → Settings → Account type; Page → Settings → Linked accounts).
1. https://developers.facebook.com as snapskill12's Facebook → My Apps → Create app "Aspiran Stats".
   Use cases: **Manage everything on your Page** and **Manage messaging & content on Instagram** (API setup with Facebook login).
   Business portfolio: Aspiran's, if asked.
2. Facebook Login → Settings → Valid OAuth Redirect URIs = the Meta address above → Save.
3. Leave the app in **Development** mode: as its admin you can use it on your own Page; no App Review needed.
4. App settings → Basic: copy App ID and App secret, then:
```zsh
cd ~/Documents/app/server
npx wrangler secret put META_APP_ID --env production
npx wrangler secret put META_APP_SECRET --env production
```
5. Admin → Social reach → Facebook + Instagram → **Connect**; tick Aspiran's Page and its Instagram, allow everything asked.
   The Page key it gets does not expire. If you change your Facebook password, press Connect again.

## 4. X (about 5 minutes, roughly ₹60 to ₹300 a month)

X's API is pay-per-use now (no free reads). Reading our own last 20 posts a day is about 600 reads a month: $0.60 at the owned-posts rate, $3 at the normal rate.
1. https://console.x.com as Aspiran's X account → create an app (Read permission).
2. Billing: add a card, buy the smallest credit pack (turn auto-recharge off).
3. Keys and tokens: generate API Key + Secret, and Access Token + Secret (for Aspiran's own account). Then:
```zsh
cd ~/Documents/app/server
npx wrangler secret put X_API_KEY --env production
npx wrangler secret put X_API_SECRET --env production
npx wrangler secret put X_ACCESS_TOKEN --env production
npx wrangler secret put X_ACCESS_SECRET --env production
```

## 5. Telegram (nothing new)

Uses the bot token and channel already saved for Daily posts (Admin → Daily posts). The bot must be an admin of the channel.

## Not covered

- LinkedIn page analytics: needs LinkedIn's Community Management API, which LinkedIn approves only for a registered
  company after review. Apply later if LinkedIn matters; until then type numbers in Campaigns.
- Quora, Reddit, ShareChat, Moj, Josh: no analytics API for our account. Type numbers in Campaigns (Numbers on a post).
- YouTube impressions and click-through rate are not in YouTube's API (Studio only). Views, watch time, subscribers,
  likes, comments and shares are.
