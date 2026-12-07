-- Website lead follow-ups: days 1, 3 and 7 after someone leaves an email or WhatsApp number on aspiran.in (src/lead-followups.ts).
-- The server also creates this on first use (staff.ts). Safe to run twice.
--   npx wrangler d1 execute upsc-pods --env production --remote --file=migrations/0023_lead_followups.sql
CREATE TABLE IF NOT EXISTS lead_followups (code TEXT PRIMARY KEY, visitor_id TEXT NOT NULL UNIQUE, kind TEXT NOT NULL, lang TEXT NOT NULL,
  start_day TEXT NOT NULL, step INTEGER NOT NULL DEFAULT 0, tries INTEGER NOT NULL DEFAULT 0, last_sent_at TEXT, stopped_at TEXT, done_at TEXT,
  joined_at TEXT, created_at TEXT NOT NULL);
