-- Social reach (admin → Marketing → Social reach), 8 Dec 2026: views, reach and followers pulled from the platforms'
-- official APIs by the cron (social.ts). The server also makes these tables on first use; safe to run twice.
--   npx wrangler d1 execute upsc-pods --env production --remote --file=migrations/0025_social_reach.sql
CREATE TABLE IF NOT EXISTS social_accounts (platform TEXT PRIMARY KEY, handle TEXT, ext_id TEXT, sub_id TEXT, sub_handle TEXT, token_enc TEXT, token_expires TEXT, connected_by TEXT, connected_at TEXT, last_pull_at TEXT, last_ok_at TEXT, last_error TEXT);
CREATE TABLE IF NOT EXISTS social_daily (day TEXT NOT NULL, platform TEXT NOT NULL, metric TEXT NOT NULL, value REAL NOT NULL, PRIMARY KEY (day, platform, metric));
CREATE TABLE IF NOT EXISTS social_items (platform TEXT NOT NULL, ext_id TEXT NOT NULL, url TEXT, title TEXT, kind TEXT, published_at TEXT, views INTEGER, reach INTEGER, likes INTEGER, comments INTEGER, shares INTEGER, saves INTEGER, watch_min REAL, post_id TEXT, fetched_at TEXT NOT NULL, PRIMARY KEY (platform, ext_id));
CREATE INDEX IF NOT EXISTS social_items_published ON social_items(published_at);
