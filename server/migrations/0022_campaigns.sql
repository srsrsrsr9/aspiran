-- Campaigns (admin → Marketing → Campaigns and Results), 5 Dec 2026. The server also makes these on first use (campaigns.ts).
-- Optional to run by hand: npx wrangler d1 execute upsc-pods --remote --file=migrations/0022_campaigns.sql
CREATE TABLE IF NOT EXISTS mkt_campaigns (id TEXT PRIMARY KEY, name TEXT NOT NULL, aim TEXT, magnet TEXT, target TEXT, status TEXT NOT NULL DEFAULT 'on',
  starts TEXT, ends TEXT, notes TEXT, plan INTEGER NOT NULL DEFAULT 0, created_by TEXT, created_at TEXT NOT NULL, updated_at TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS mkt_posts (id TEXT PRIMARY KEY, campaign TEXT NOT NULL, plan_day INTEGER, title TEXT NOT NULL, channel TEXT NOT NULL,
  format TEXT NOT NULL, lang TEXT NOT NULL DEFAULT 'hi', body TEXT, target TEXT NOT NULL, due TEXT, status TEXT NOT NULL DEFAULT 'draft',
  posted_at TEXT, posted_by TEXT, post_url TEXT, views INTEGER, likes INTEGER, shares INTEGER, comments INTEGER, followers INTEGER, numbers_at TEXT,
  notes TEXT, created_by TEXT, created_at TEXT NOT NULL, updated_at TEXT NOT NULL);
CREATE INDEX IF NOT EXISTS mkt_posts_due ON mkt_posts(due);
CREATE INDEX IF NOT EXISTS mkt_posts_posted ON mkt_posts(posted_at);
CREATE INDEX IF NOT EXISTS mkt_posts_campaign ON mkt_posts(campaign, due);
CREATE TABLE IF NOT EXISTS mkt_touch (day TEXT NOT NULL, campaign TEXT NOT NULL, content TEXT NOT NULL, step TEXT NOT NULL, n INTEGER NOT NULL,
  PRIMARY KEY (day, campaign, content, step));
CREATE INDEX IF NOT EXISTS mkt_touch_content ON mkt_touch(content);
