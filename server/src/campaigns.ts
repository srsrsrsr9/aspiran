import { type Env, bad, istDay, json } from "./shared";
import { type Staff, getSetting, label, setSetting, sha256Hex } from "./staff";
import { ensureMarketingSchema } from "./marketing";
import { shareableCards } from "./posts";
import { PLAN_CAMPAIGNS, PLAN_POST_COUNT, planPostsFor } from "./campaign-plan";

/**
 * Campaigns (admin → Marketing → Campaigns and Results). Owner's brief, 5 Dec 2026: make the marketing plan's posts
 * from the admin, with tagged links, and see what each thing we did brought in (visits, leads, sign-ups, Plus).
 *
 * The words used here:
 * - A campaign is one line of work with one aim, usually a weekly slot of the 100-day plan (PYQ Monday, the daily
 *   news video). Its short name is the link's utm_campaign.
 * - A post is one piece on one channel (an X thread, a Telegram poll, a Reel). Its id is the link's utm_content, so
 *   everything that link brings in counts for that post. utm_source is the channel, utm_medium the format.
 * - Every post gets a short link, app.aspiran.in/go/<post id>, which counts clicks (link previews from WhatsApp, X and
 *   others aren't counted) and forwards to the tagged long link.
 *
 * How results reach a post (mkt_touch: one counter per day, campaign, post and step):
 * - click: the short link, as it happens.
 * - land: a visitor arrives on aspiran.in with the tags (POST /web/land, once per browser per post per day).
 * - visit, lead, signup, plus: counted in the nightly marketing count (marketing.ts rollupDay) from the tags the app's
 *   first visit kept (installs.referrer: source/medium/campaign/content) and from the tags the website sends with a
 *   lead. The website carries the tags into every link to the app for 30 days.
 * Pages read mkt_touch, mkt_daily and the posts, never the events table.
 */

// --- Schema ------------------------------------------------------------------------------------------------------

export const CAMPAIGN_SCHEMA = [
  `CREATE TABLE IF NOT EXISTS mkt_campaigns (id TEXT PRIMARY KEY, name TEXT NOT NULL, aim TEXT, magnet TEXT, target TEXT, status TEXT NOT NULL DEFAULT 'on',
    starts TEXT, ends TEXT, notes TEXT, plan INTEGER NOT NULL DEFAULT 0, created_by TEXT, created_at TEXT NOT NULL, updated_at TEXT NOT NULL)`,
  // One piece on one channel. id = utm_content and the short link's code.
  `CREATE TABLE IF NOT EXISTS mkt_posts (id TEXT PRIMARY KEY, campaign TEXT NOT NULL, plan_day INTEGER, title TEXT NOT NULL, channel TEXT NOT NULL,
    format TEXT NOT NULL, lang TEXT NOT NULL DEFAULT 'hi', body TEXT, target TEXT NOT NULL, due TEXT, status TEXT NOT NULL DEFAULT 'draft',
    posted_at TEXT, posted_by TEXT, post_url TEXT, views INTEGER, likes INTEGER, shares INTEGER, comments INTEGER, followers INTEGER, numbers_at TEXT,
    notes TEXT, created_by TEXT, created_at TEXT NOT NULL, updated_at TEXT NOT NULL)`,
  `CREATE INDEX IF NOT EXISTS mkt_posts_due ON mkt_posts(due)`,
  `CREATE INDEX IF NOT EXISTS mkt_posts_posted ON mkt_posts(posted_at)`,
  `CREATE INDEX IF NOT EXISTS mkt_posts_campaign ON mkt_posts(campaign, due)`,
  // Results per day, campaign, post (content) and step (click, land, visit, lead, signup, plus).
  `CREATE TABLE IF NOT EXISTS mkt_touch (day TEXT NOT NULL, campaign TEXT NOT NULL, content TEXT NOT NULL, step TEXT NOT NULL, n INTEGER NOT NULL,
    PRIMARY KEY (day, campaign, content, step))`,
  `CREATE INDEX IF NOT EXISTS mkt_touch_content ON mkt_touch(content)`,
];

let done = false;
export async function ensureCampaignSchema(env: Env) {
  if (done) return;
  await ensureMarketingSchema(env);
  await env.DB.batch(CAMPAIGN_SCHEMA.map((s) => env.DB.prepare(s)));
  done = true;
}

export const CHANNELS: Record<string, string> = {
  x: "X", telegram: "Telegram", whatsapp: "WhatsApp", youtube: "YouTube", instagram: "Instagram", linkedin: "LinkedIn",
  facebook: "Facebook", reddit: "Reddit", quora: "Quora", threads: "Threads", // ShareChat, Moj and Josh dropped (Pooja, 10 Dec 2026)
  pinterest: "Pinterest", podcast: "Podcast", email: "Email", print: "Print / QR", sms: "SMS", other: "Other",
};
export const FORMATS: Record<string, string> = {
  thread: "Thread", post: "Post", short: "Short", reel: "Reel", video: "Video", poll: "Poll", carousel: "Carousel", story: "Story / status",
  forward: "Forward to groups", channel: "Channel post", bio: "Bio / pinned link", message: "Message", poster: "Poster",
  answer: "Answer", group: "Group post", community: "Community post", pin: "Pin", episode: "Episode", other: "Other",
};
export const TOUCH_STEPS = ["click", "land", "visit", "lead", "signup", "plus"] as const;
const LIVE_STEPS = ["click", "land"];
const ROLLUP_STEPS = ["visit", "lead", "signup", "plus"];

const now = () => new Date().toISOString();
const addDays = (day: string, n: number) => new Date(Date.parse(day + "T00:00:00Z") + n * 86400_000).toISOString().slice(0, 10);
const istDayOf = (iso: string) => new Date(Date.parse(iso) + 5.5 * 3600_000).toISOString().slice(0, 10);
const text = (v: unknown, n: number) => String(v ?? "").replace(/\r\n/g, "\n").trim().slice(0, n);
const line = (v: unknown, n: number) => text(v, n).replace(/\s+/g, " ");
const isDay = (v: unknown) => typeof v === "string" && /^\d{4}-\d{2}-\d{2}$/.test(v);
const count = (v: unknown) => (v === "" || v == null ? null : Number.isFinite(Number(v)) && Number(v) >= 0 ? Math.min(Math.round(Number(v)), 1e9) : undefined);
export const codeOk = (v: unknown, max = 40) => typeof v === "string" && new RegExp(`^[a-z0-9][a-z0-9-]{1,${max - 1}}$`).test(v);
const slug = (s: string, max = 30) => s.toLowerCase().normalize("NFKD").replace(/[^a-z0-9]+/g, "-").replace(/^-+|-+$/g, "").slice(0, max).replace(/-+$/, "");

// --- Links -------------------------------------------------------------------------------------------------------

/** The tagged long link: the target with utm_source (channel), utm_medium (format), utm_campaign and utm_content (post). */
export function longLink(p: { target: string; channel: string; format: string; campaign: string; id: string }) {
  let u: URL;
  try { u = new URL(p.target); } catch { u = new URL("https://aspiran.in/"); }
  u.searchParams.set("utm_source", p.channel);
  u.searchParams.set("utm_medium", p.format);
  u.searchParams.set("utm_campaign", p.campaign);
  u.searchParams.set("utm_content", p.id);
  return u.toString();
}
export const shortLink = (origin: string, id: string) => `${origin.replace(/\/$/, "")}/go/${id}`;

/**
 * The same page on the English or the Hindi website (aspiran.in/hi/... and aspiran.in/...), or the app in that language.
 * Pages the Hindi site doesn't have (the game, tools, labs, guides) stay as they are.
 */
const EN_ONLY = /^\/(dispatch|tools|labs|marks-back|guides|privacy|terms)(\/|$)/;
export function siteLangLink(target: string, lang: "en" | "hi") {
  let u: URL;
  try { u = new URL(target); } catch { return target; }
  if (u.hostname === "aspiran.in" || u.hostname === "www.aspiran.in") {
    const isHi = u.pathname === "/hi" || u.pathname.startsWith("/hi/");
    if (lang === "en" && isHi) u.pathname = u.pathname.slice(3) || "/";
    else if (lang === "hi" && !isHi && !EN_ONLY.test(u.pathname)) u.pathname = "/hi" + u.pathname;
  } else if (/(^|\.)aspiran\.in$/.test(u.hostname) && u.searchParams.has("lang")) u.searchParams.set("lang", lang);
  return u.toString();
}
/** Which website a link opens: "hi", "en", or null when it isn't a page with two languages. */
export function linkLang(target: string): "hi" | "en" | null {
  const en = siteLangLink(target, "en"), hi = siteLangLink(target, "hi");
  return en === hi ? null : target === hi ? "hi" : target === en ? "en" : null;
}
/**
 * Accounts that link to the English website, whatever the post's words (Pooja, marketing, 7 Dec 2026: the WhatsApp
 * Channel, X and Reddit accounts). English posts on any channel link to the English website too.
 */
export const ENGLISH_LINK_CHANNELS = new Set(["x", "whatsapp", "reddit"]);
export const defaultTarget = (target: string, channel: string, lang: string) =>
  ENGLISH_LINK_CHANNELS.has(channel) || lang === "en" ? siteLangLink(target, "en") : target;
/** The short links live on the app's own address, whatever host the admin was opened on. */
const linkOrigin = (_env: Env, url: URL) => /(^|\.)aspiran\.in$/.test(url.hostname) ? "https://app.aspiran.in" : url.origin;

/** Link previews and crawlers fetch a link without a person behind them: not a click. */
const BOT = /bot|crawl|spider|preview|facebookexternalhit|whatsapp|telegram|slack|discord|linkedin|embedly|vkshare|pinterest|skype|curl|wget|python|headless/i;

// --- Public routes: the short link and website landings -------------------------------------------------------------

async function bump(env: Env, day: string, campaign: string, content: string, step: string) {
  await env.DB.prepare("INSERT INTO mkt_touch (day, campaign, content, step, n) VALUES (?, ?, ?, ?, 1) ON CONFLICT(day, campaign, content, step) DO UPDATE SET n = n + 1")
    .bind(day, campaign, content, step).run();
}
/** One counter per network per day for clicks and landings, so a flood can't fill the counts. */
async function underCap(req: Request, env: Env, what: string, cap = 300) {
  const day = istDay();
  const k = what + ":" + (await sha256Hex((req.headers.get("cf-connecting-ip") ?? "local") + ":" + day)).slice(0, 24);
  const turn = await env.DB.prepare("INSERT INTO web_rate (k, day, n) VALUES (?, ?, 1) ON CONFLICT(k, day) DO UPDATE SET n = n + 1 RETURNING n").bind(k, day).first<{ n: number }>();
  return (turn?.n ?? 1) <= cap;
}

/** GET /go/<post id>[/en|/hi]: count the click, then go to the tagged link. An unknown code goes to aspiran.in. */
export async function goLink(req: Request, env: Env, id: string, lang?: string): Promise<Response> {
  if (!codeOk(id, 48)) return Response.redirect("https://aspiran.in/", 302);
  await ensureCampaignSchema(env);
  await englishLinksOnce(env).catch(() => {});
  const p = await env.DB.prepare("SELECT id, campaign, channel, format, target FROM mkt_posts WHERE id = ?").bind(id).first<any>();
  if (!p) return Response.redirect("https://aspiran.in/", 302);
  const ua = req.headers.get("user-agent") ?? "";
  if (req.method === "GET" && ua && !BOT.test(ua)) {
    try { if (await underCap(req, env, "go")) await bump(env, istDay(), p.campaign, p.id, "click"); } catch { /* a count never blocks the visitor */ }
  }
  // /go/<id>/en and /go/<id>/hi: the same post (counted the same), opening the English or the Hindi website.
  if (lang === "en" || lang === "hi") p.target = siteLangLink(p.target, lang);
  return new Response(null, { status: 302, headers: { location: longLink(p), "cache-control": "no-store", "referrer-policy": "no-referrer-when-downgrade" } });
}

/** POST /web/land { campaign, content, source }: a visitor arrived on aspiran.in with a campaign's tags. */
export async function webLand(req: Request, env: Env): Promise<Response> {
  const b = await req.json<any>().catch(() => null);
  const campaign = String(b?.campaign ?? "").toLowerCase(), content = String(b?.content ?? "").toLowerCase();
  if (!codeOk(campaign)) return bad("campaign is required");
  await ensureCampaignSchema(env);
  // Only campaigns made in the admin count, so made-up tags don't fill the table.
  if (!(await env.DB.prepare("SELECT 1 FROM mkt_campaigns WHERE id = ?").bind(campaign).first())) return json({ ok: false, unknown: true });
  if (!(await underCap(req, env, "land"))) return json({ ok: true, counted: false });
  await bump(env, istDay(), campaign, codeOk(content, 48) ? content : "", "land");
  return json({ ok: true, counted: true });
}

// --- The nightly count's share: tags into results ------------------------------------------------------------------

/** "source/medium/campaign/content" (installs.referrer, a website lead's utm) into its campaign and content. */
export function tagsOf(raw: string | null | undefined): { campaign: string; content: string } | null {
  const parts = String(raw ?? "").toLowerCase().split("/");
  const campaign = (parts[2] ?? "").replace(/[^a-z0-9-]/g, "").slice(0, 40);
  if (!campaign) return null;
  return { campaign, content: (parts[3] ?? "").replace(/[^a-z0-9-]/g, "").slice(0, 48) };
}

/** Collects results for one day; marketing.ts calls add() as it reads, then write() once. */
export function touchCollector(day: string) {
  const counts = new Map<string, number>();
  return {
    add(tags: { campaign: string; content: string } | null, step: string, n = 1) {
      if (!tags || !n) return;
      const k = `${tags.campaign}\t${tags.content}\t${step}`;
      counts.set(k, (counts.get(k) ?? 0) + n);
    },
    async write(env: Env) {
      await ensureCampaignSchema(env);
      const stmts = [env.DB.prepare(`DELETE FROM mkt_touch WHERE day = ? AND step IN (${ROLLUP_STEPS.map(() => "?").join(",")})`).bind(day, ...ROLLUP_STEPS)];
      for (const [k, n] of counts) {
        const [campaign, content, step] = k.split("\t");
        stmts.push(env.DB.prepare("INSERT INTO mkt_touch (day, campaign, content, step, n) VALUES (?, ?, ?, ?, ?) ON CONFLICT(day, campaign, content, step) DO UPDATE SET n = excluded.n").bind(day, campaign, content, step, n));
      }
      for (let i = 0; i < stmts.length; i += 50) await env.DB.batch(stmts.slice(i, i + 50));
      return counts.size;
    },
  };
}

// --- Campaigns and posts -----------------------------------------------------------------------------------------

export function cleanCampaign(b: any): Record<string, any> | string {
  const id = String(b?.id ?? "").trim().toLowerCase();
  if (!codeOk(id)) return "The short name (utm_campaign) needs 2 to 40 small letters, numbers or dashes, starting with a letter or number.";
  const name = line(b?.name, 80);
  if (!name) return "Give the campaign a name.";
  const target = line(b?.target, 300);
  if (target && !/^https:\/\//.test(target)) return "The default link must start with https://";
  if (b?.starts && !isDay(b.starts)) return "Start date: YYYY-MM-DD.";
  if (b?.ends && !isDay(b.ends)) return "End date: YYYY-MM-DD.";
  return { id, name, aim: text(b?.aim, 400) || null, magnet: line(b?.magnet, 24) || null, target: target || null, status: ["on", "paused", "done"].includes(b?.status) ? b.status : "on",
    starts: b?.starts || null, ends: b?.ends || null, notes: text(b?.notes, 2000) || null };
}

export function cleanPost(b: any, fallbackTarget?: string | null): Record<string, any> | string {
  const campaign = String(b?.campaign ?? "").toLowerCase();
  if (!codeOk(campaign)) return "Pick a campaign.";
  const channel = String(b?.channel ?? "");
  if (!(channel in CHANNELS)) return "Pick a channel.";
  const format = String(b?.format ?? "");
  if (!(format in FORMATS)) return "Pick a format.";
  const title = line(b?.title, 140);
  if (!title) return "Give the post a short title (only you see it).";
  const target = line(b?.target, 400) || fallbackTarget || "https://aspiran.in/";
  if (!/^https:\/\//.test(target)) return "The link must start with https://";
  if (b?.due && !isDay(b.due)) return "Date: YYYY-MM-DD.";
  return { campaign, channel, format, title, target, lang: ["hi", "en", "both"].includes(b?.lang) ? b.lang : "hi", body: text(b?.body, 6000) || null,
    due: b?.due || null, notes: text(b?.notes, 1000) || null };
}

/** A new post id: <due or today>-<campaign>-<channel>, made unique with a number. It is the utm_content and short code. */
async function newPostId(env: Env, base: string) {
  const root = slug(base, 40) || "post";
  for (let i = 0; i < 50; i++) {
    const id = i ? `${root}-${i + 1}` : root;
    if (!(await env.DB.prepare("SELECT 1 FROM mkt_posts WHERE id = ?").bind(id).first())) return id;
  }
  return `${root}-${crypto.getRandomValues(new Uint32Array(1))[0].toString(36)}`;
}

/** The 100-day plan's campaigns, made once (the owner can rename and edit them after). */
export async function ensurePlanCampaigns(env: Env, by = "plan") {
  await ensureCampaignSchema(env);
  const t = now();
  await env.DB.batch(PLAN_CAMPAIGNS.map((c) => env.DB.prepare(
    `INSERT INTO mkt_campaigns (id, name, aim, magnet, target, status, starts, ends, notes, plan, created_by, created_at, updated_at)
     VALUES (?, ?, ?, ?, ?, 'on', ?, ?, ?, 1, ?, ?, ?) ON CONFLICT(id) DO NOTHING`,
  ).bind(c.id, c.name, c.aim, c.magnet ?? null, c.target, c.starts ?? null, c.ends ?? null, c.notes ?? null, by, t, t)));
}

/** Puts the plan's posts for days from..to (1-100) on the list as drafts. Safe to run again: posts already there stay. */
export async function preparePlan(env: Env, s: Staff | null, from: number, to: number) {
  await ensurePlanCampaigns(env, s ? label(s) : "plan");
  const t = now();
  const posts = [];
  for (let d = Math.max(1, from); d <= Math.min(100, to); d++) posts.push(...planDay(d));
  let added = 0;
  for (let i = 0; i < posts.length; i += 50) {
    const res = await env.DB.batch(posts.slice(i, i + 50).map((p) => env.DB.prepare(
      `INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'draft', ?, 'plan', ?, ?) ON CONFLICT(id) DO NOTHING`,
    ).bind(p.id, p.campaign, p.day, p.title, p.channel, p.format, p.lang, p.body, defaultTarget(p.target, p.channel, p.lang), p.due, p.notes ?? null, t, t)));
    added += res.reduce((a, r) => a + (r.meta?.changes ?? 0), 0);
  }
  await setSetting(env, "campaign_plan_prepared", Math.max(to, await getSetting<number>(env, "campaign_plan_prepared", 0)), s ? label(s) : "plan");
  // The plan grows (new channels, 5 Dec 2026): remember which version of it was loaded, so the page can offer the new posts.
  await setSetting(env, "campaign_plan_version", PLAN_POST_COUNT, s ? label(s) : "plan");
  return { added, planned: posts.length };
}

// --- What the plan's posts say, as loaded ----------------------------------------------------------------------------

/**
 * Telegram: one post a day (Pooja, 8 Dec 2026: the free channel gets one story a day). When the plan has more than one
 * for a day, the one-off and weekly pieces win over the daily ones, so the week still has its variety. The optionals
 * posts (13 Dec 2026, owner: say it loud) win on their few days.
 */
const TELEGRAM_FIRST = ["launch-1-jan", "republic-day", "setup", "dispatch", "optionals", "pyq-monday", "sunday-quiz", "hafte-ki-chai", "yaad-hai", "aaj-ki-chai"];
export function oneTelegramADay<T extends { campaign: string; channel: string; format: string }>(posts: T[]): T[] {
  const tg = posts.filter((p) => p.channel === "telegram");
  if (tg.length <= 1) return posts;
  const rank = (p: T) => { const i = TELEGRAM_FIRST.indexOf(p.campaign); return (i < 0 ? 50 : i) * 2 + (p.format === "group" ? 1 : 0); };
  const keep = [...tg].sort((a, b) => rank(a) - rank(b))[0];
  return posts.filter((p) => p.channel !== "telegram" || p === keep);
}

/** The Dispatch trailer, stitched and ready (8 Dec 2026), in place of the "stitch these files" note. */
export const DISPATCH_VIDEO_NOTE = "Video, ready to post (24 s, with the game's music): https://aspiran.in/dispatch/video/trailer.mp4 for X, YouTube and Facebook; https://aspiran.in/dispatch/video/trailer-vertical.mp4 for Reels, Shorts, Moj, Josh and stories. Open the link, then save or download the video.";
const fixNotes = (n: string | null | undefined) => (n && /stitch oath\.mp4/.test(n) ? DISPATCH_VIDEO_NOTE : n ?? null);

export const planDay = (d: number) => oneTelegramADay(planPostsFor(d)).map((p) => ({ ...p, notes: fixNotes(p.notes) }));

/**
 * Current affairs posts (आज की चाय) and the weekly ones: the plan is written ahead, so its text has gaps for the day's
 * stories. Once that day's Chai is published (06:00 IST), the gaps fill from it, so the post is ready to copy as it is
 * (Pooja, 8 Dec 2026: "scripts are provided, not posts"). Before that the post says when.
 * Gaps (Hindi / English):
 *   [ख़बर N] / [story N]    the Nth story's headline
 *   [सार N] / [gist N]      its first sentence: the fact itself (Pooja, 11 Dec: every post must teach something)
 *   [सवाल] [विकल्प] [जवाब] / [question] [options] [answer]   a quiz question from the day's cards, with the answer
 *   [हफ़्ते की ख़बरें] / [this week]   the last seven days' lead stories, one line each
 * "याद है?" (yaad-hai) posts take their question from the Chai of a week before: a recall question, not a new one.
 */
const GAPS = /\[(ख़बर|story|सार|gist) \d\]|\[(सवाल|विकल्प|जवाब|question|options|answer|हफ़्ते की ख़बरें|this week)\]|\[वीडियो( यहाँ)?\]|\[video( here)?\]/i;
const isoMinus = (day: string, n: number) => new Date(Date.parse(day + "T00:00:00Z") - n * 864e5).toISOString().slice(0, 10);
const oneLine = (x: unknown) => String(x ?? "").replace(/\s+/g, " ").trim();
/** The first sentence of a summary, at most about 170 characters, cut at a word. */
export function gistOf(summary: unknown): string {
  const t = oneLine(summary);
  const first = t.split(/(?<=[.!?।])\s+/)[0] || t;
  if (first.length <= 170) return first;
  const cut = first.slice(0, 168);
  return cut.slice(0, cut.lastIndexOf(" ") > 100 ? cut.lastIndexOf(" ") : 168).replace(/[,;:–-]\s*$/, "") + "…";
}
const LETTERS = ["A", "B", "C", "D"];
function quizOf(cards: any[], hi: boolean) {
  for (const c of cards) {
    const m = (hi ? c.hi?.mcq : null) ?? c.examCorner?.mcq;
    if (m?.question && Array.isArray(m.options) && m.options.length === 4) return m;
  }
  return null;
}
export function fillPostBody(body: string, lang: string, cards: any[], week: any[] = []): string {
  const hi = lang !== "en";
  const head = (c: any, h: boolean) => (h ? oneLine(c?.hi?.headline) || oneLine(c?.headline) : oneLine(c?.headline));
  const gist = (c: any, h: boolean) => gistOf(h ? c?.hi?.summary || c?.summary : c?.summary);
  let out = body;
  for (let i = 0; i < 3; i++) {
    const c = cards[i];
    out = out.split(`[ख़बर ${i + 1}]`).join(c ? head(c, true) : "").replace(new RegExp(`\\[story ${i + 1}\\]`, "gi"), c ? head(c, false) : "")
      .split(`[सार ${i + 1}]`).join(c ? gist(c, true) : "").replace(new RegExp(`\\[gist ${i + 1}\\]`, "gi"), c ? gist(c, false) : "");
  }
  const qh = quizOf(cards, true), qe = quizOf(cards, false);
  const opts = (m: any) => (m ? m.options.map((o: string, i: number) => `${LETTERS[i]}) ${oneLine(o)}`).join("\n") : "");
  const ans = (m: any, h: boolean) => (m ? `${LETTERS[m.answerIndex]}) ${oneLine(m.options[m.answerIndex])}${m.explanation ? (h ? ". " : ". ") + gistOf(m.explanation) : ""}` : "");
  out = out.split("[सवाल]").join(oneLine(qh?.question)).split("[विकल्प]").join(opts(qh)).split("[जवाब]").join(ans(qh, true))
    .replace(/\[question\]/gi, oneLine(qe?.question)).replace(/\[options\]/gi, opts(qe)).replace(/\[answer\]/gi, ans(qe, false));
  const weekLines = (h: boolean) => week.filter(Boolean).map((c) => `• ${head(c, h)}`).join("\n");
  out = out.split("[हफ़्ते की ख़बरें]").join(weekLines(true)).replace(/\[this week\]/gi, weekLines(false));
  // Lines that only held a slot for a video, or a gap with nothing to fill it (no quiz that day): dropped.
  return out.split("\n").filter((l) => !/^\s*\[(वीडियो( यहाँ)?|video( here)?|कार्ड|card)\]\s*$/i.test(l))
    // A story, fact or quiz line whose gap had nothing to fill it (fewer than three stories, no quiz that day).
    .filter((l) => !/^\s*([1-9][./]|→|•)\s*$/.test(l) && !/^\s*([1-9]\/\s*)?(❓|✅|Quiz|Answer|जवाब|सवाल)[^\n]*:\s*$/i.test(l))
    .join("\n").replace(/\n{3,}/g, "\n\n");
}
export async function fillChai(env: Env, posts: any[]) {
  const need = posts.filter((p) => p.body && p.due && GAPS.test(p.body));
  if (!need.length) return posts;
  const dayOf = (p: any) => (p.campaign === "yaad-hai" ? isoMinus(p.due, 7) : p.due);
  const isWeek = (p: any) => /\[(हफ़्ते की ख़बरें|this week)\]/i.test(p.body);
  const days = new Set<string>();
  for (const p of need.slice(0, 40)) {
    days.add(dayOf(p));
    if (isWeek(p)) for (let i = 1; i <= 7; i++) days.add(isoMinus(p.due, i));
  }
  const briefs = new Map<string, any[]>();
  for (const d of [...days].slice(0, 60)) {
    const row = await env.DB.prepare("SELECT json FROM briefs WHERE day = ?").bind(d).first<{ json: string }>().catch(() => null);
    if (row) { try { briefs.set(d, shareableCards(JSON.parse(row.json)).slice(0, 3)); } catch { /* a bad brief leaves the gaps */ } }
  }
  for (const p of need) {
    const cards = briefs.get(dayOf(p));
    if (!cards?.length) { p.fill = "waiting"; continue; }
    const week = isWeek(p) ? Array.from({ length: 7 }, (_, i) => briefs.get(isoMinus(p.due, 7 - i))?.[0]).filter(Boolean) : [];
    let body = fillPostBody(p.body, p.lang, cards, week);
    // The old WhatsApp version names no stories: add them under the first line.
    if (p.campaign === "aaj-ki-chai" && !/\n\s*1\. /.test(body)) {
      const lines = body.split("\n"), hi = p.lang !== "en";
      lines.splice(1, 0, ...cards.map((c, i) => `${i + 1}. ${hi ? oneLine(c.hi?.headline) || oneLine(c.headline) : oneLine(c.headline)}`));
      body = lines.join("\n");
    }
    p.body = body; p.fill = "filled";
  }
  return posts;
}

/** Totals per post (all time) for the given post ids, from mkt_touch through its content index. */
async function totalsFor(env: Env, ids: string[]) {
  const out = new Map<string, Record<string, number>>();
  for (let i = 0; i < ids.length; i += 90) {
    const part = ids.slice(i, i + 90);
    const rows = (await env.DB.prepare(`SELECT content, step, SUM(n) AS n FROM mkt_touch WHERE content IN (${part.map(() => "?").join(",")}) GROUP BY content, step`)
      .bind(...part).all<{ content: string; step: string; n: number }>()).results ?? [];
    for (const r of rows) (out.get(r.content) ?? out.set(r.content, {}).get(r.content)!)[r.step] = r.n;
  }
  return out;
}
const zero = () => Object.fromEntries(TOUCH_STEPS.map((s) => [s, 0])) as Record<string, number>;

/** Posts in a date range (by due date, or posted date when not planned), with their links and results. */
export async function listPosts(env: Env, url: URL, origin: string) {
  await ensureCampaignSchema(env);
  await englishLinksOnce(env);
  const today = istDay();
  const from = isDay(url.searchParams.get("from")) ? url.searchParams.get("from")! : addDays(today, -7);
  const to = isDay(url.searchParams.get("to")) ? url.searchParams.get("to")! : addDays(today, 7);
  const campaign = url.searchParams.get("campaign");
  const binds: unknown[] = [from, to, from + "T", addDays(to, 1) + "T"];
  // Centre marketing's per-centre links (campaigns abm-...) live in Admin → Centre marketing, not on this list.
  let sql = `SELECT * FROM mkt_posts WHERE ((due >= ? AND due <= ?) OR (due IS NULL AND created_at >= ? AND created_at < ?)) AND campaign NOT LIKE 'abm-%'`;
  if (campaign && codeOk(campaign)) { sql += " AND campaign = ?"; binds.push(campaign); }
  const rows = (await env.DB.prepare(sql + " ORDER BY COALESCE(due, substr(created_at, 1, 10)), campaign, channel LIMIT 600").bind(...binds).all<any>()).results ?? [];
  // Unposted drafts from before the range still need doing: show the last 14 days of them as overdue.
  const overdue = (await env.DB.prepare("SELECT * FROM mkt_posts WHERE due >= ? AND due < ? AND status IN ('draft', 'ready') AND campaign NOT LIKE 'abm-%' ORDER BY due LIMIT 100")
    .bind(addDays(from, -14), from < today ? from : today).all<any>()).results ?? [];
  const all = await fillChai(env, [...overdue.map((p) => ({ ...p, overdue: true })), ...rows]);
  const totals = await totalsFor(env, all.map((p) => p.id));
  const campaigns = (await env.DB.prepare("SELECT id, name, target, status, plan FROM mkt_campaigns ORDER BY plan DESC, name").all<any>()).results ?? [];
  return {
    from, to, today,
    posts: all.map((p) => ({ ...p, short: shortLink(origin, p.id), long: longLink(p), site: linkLang(p.target), results: { ...zero(), ...(totals.get(p.id) ?? {}) } })),
    campaigns, channels: CHANNELS, formats: FORMATS,
    planPrepared: await getSetting<number>(env, "campaign_plan_prepared", 0),
    planNew: (await getSetting<number>(env, "campaign_plan_prepared", 0)) > 0 && (await getSetting<number>(env, "campaign_plan_version", 0)) < PLAN_POST_COUNT,
    planDay: planDayOf(today),
  };
}

/**
 * Once: posts already on the list for the WhatsApp Channel, X and Reddit (and English posts) move to the English
 * website. Their tags don't change, so what they brought in stays with them, and links already shared follow.
 */
let englishDone = false;
async function englishLinksOnce(env: Env) {
  if (englishDone) return;
  if ((await getSetting<number>(env, "campaign_links_en", 0)) >= 1) { englishDone = true; return; }
  const rows = (await env.DB.prepare(`SELECT id, channel, lang, target FROM mkt_posts WHERE channel IN (${[...ENGLISH_LINK_CHANNELS].map(() => "?").join(",")}) OR lang = 'en'`)
    .bind(...ENGLISH_LINK_CHANNELS).all<{ id: string; channel: string; lang: string; target: string }>()).results ?? [];
  const changes = rows.map((r) => [r.id, defaultTarget(r.target, r.channel, r.lang), r.target]).filter(([, to, from]) => to !== from);
  for (let i = 0; i < changes.length; i += 50)
    await env.DB.batch(changes.slice(i, i + 50).map(([id, to]) => env.DB.prepare("UPDATE mkt_posts SET target = ?, updated_at = ? WHERE id = ?").bind(to, now(), id)));
  await setSetting(env, "campaign_links_en", 1, "campaigns");
  englishDone = true;
}

/** Day of the 100-day plan (day 1 = 5 Dec 2026), or null outside it. */
export function planDayOf(day: string) {
  const d = Math.round((Date.parse(day + "T00:00:00Z") - Date.parse("2026-12-05T00:00:00Z")) / 86400_000) + 1;
  return d >= 1 && d <= 100 ? d : null;
}

export async function savePost(env: Env, s: Staff, body: any, origin: string) {
  await ensureCampaignSchema(env);
  const existing = body?.id ? await env.DB.prepare("SELECT * FROM mkt_posts WHERE id = ?").bind(String(body.id)).first<any>() : null;
  if (body?.id && !existing) return bad("No such post.", 404);
  const camp = await env.DB.prepare("SELECT id, target FROM mkt_campaigns WHERE id = ?").bind(String(body?.campaign ?? "")).first<any>();
  if (!camp) return bad("Pick a campaign (or make one first).");
  const p = cleanPost(body, camp.target ? defaultTarget(camp.target, String(body?.channel ?? ""), String(body?.lang ?? "")) : camp.target);
  if (typeof p === "string") return bad(p);
  const t = now();
  if (existing) {
    // The link's tags can't change once the post is out: what it brought in would split across two names.
    if (existing.status === "posted" && (existing.campaign !== p.campaign || existing.channel !== p.channel || existing.format !== p.format || existing.target !== p.target))
      return bad("This post is already out, so its link can't change. Use \"Same post elsewhere\" to make a new one.");
    await env.DB.prepare("UPDATE mkt_posts SET campaign = ?, channel = ?, format = ?, title = ?, target = ?, lang = ?, body = ?, due = ?, notes = ?, updated_at = ? WHERE id = ?")
      .bind(p.campaign, p.channel, p.format, p.title, p.target, p.lang, p.body, p.due, p.notes, t, existing.id).run();
    return json({ ok: true, id: existing.id });
  }
  const id = await newPostId(env, `${(p.due ?? istDay()).slice(5).replace("-", "")}-${p.campaign}-${p.channel}`);
  await env.DB.prepare(`INSERT INTO mkt_posts (id, campaign, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'draft', ?, ?, ?, ?)`).bind(id, p.campaign, p.title, p.channel, p.format, p.lang, p.body, p.target, p.due, p.notes, label(s), t, t).run();
  return json({ ok: true, id, short: shortLink(origin, id), long: longLink({ ...p, id } as any) });
}

/** The same post on another channel: a new post (new link), the words copied. */
export async function copyPost(env: Env, s: Staff, id: string, body: any, origin: string) {
  await ensureCampaignSchema(env);
  const p = await env.DB.prepare("SELECT * FROM mkt_posts WHERE id = ?").bind(id).first<any>();
  if (!p) return bad("No such post.", 404);
  const channel = String(body?.channel ?? ""), format = String(body?.format ?? p.format);
  if (!(channel in CHANNELS) || !(format in FORMATS)) return bad("Pick a channel and a format.");
  const nid = await newPostId(env, `${p.id.replace(new RegExp(`-(${Object.keys(CHANNELS).join("|")})(-en)?(-\\d+)?$`), "")}-${channel}`);
  const t = now();
  await env.DB.prepare(`INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'draft', ?, ?, ?, ?)`).bind(nid, p.campaign, p.plan_day, p.title, channel, format, p.lang, p.body, defaultTarget(p.target, channel, p.lang), p.due ?? istDay(), p.notes, label(s), t, t).run();
  return json({ ok: true, id: nid, short: shortLink(origin, nid) });
}

/** Marks a post as out (or back to draft, or skipped), with where it is and when. */
export async function markPost(env: Env, s: Staff, id: string, body: any) {
  await ensureCampaignSchema(env);
  const p = await env.DB.prepare("SELECT id, status FROM mkt_posts WHERE id = ?").bind(id).first<any>();
  if (!p) return bad("No such post.", 404);
  const status = String(body?.status ?? "posted");
  if (!["posted", "draft", "ready", "skipped"].includes(status)) return bad("Unknown status.");
  const url = line(body?.post_url, 400);
  if (url && !/^https:\/\//.test(url)) return bad("The post's address must start with https://");
  let at: string | null = null;
  if (status === "posted") {
    const when = String(body?.posted_at ?? "");
    at = /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}/.test(when) && Number.isFinite(Date.parse(when)) ? new Date(when).toISOString() : now();
    if (Date.parse(at) > Date.now() + 3600_000) return bad("That time is in the future.");
  }
  await env.DB.prepare("UPDATE mkt_posts SET status = ?, posted_at = ?, posted_by = ?, post_url = COALESCE(?, post_url), notes = COALESCE(?, notes), updated_at = ? WHERE id = ?")
    .bind(status, at, status === "posted" ? label(s) : null, url || null, body?.notes != null ? text(body.notes, 1000) || null : null, now(), id).run();
  return json({ ok: true });
}

/** The platform's own numbers for a post (views, likes, shares, comments, followers gained), typed in by hand. */
export async function postNumbers(env: Env, id: string, body: any) {
  await ensureCampaignSchema(env);
  const vals = ["views", "likes", "shares", "comments", "followers"].map((k) => count(body?.[k]));
  if (vals.some((v) => v === undefined)) return bad("Numbers only (leave a box empty if you don't know).");
  const r = await env.DB.prepare("UPDATE mkt_posts SET views = ?, likes = ?, shares = ?, comments = ?, followers = ?, numbers_at = ?, updated_at = ? WHERE id = ?")
    .bind(...vals, now(), now(), id).run();
  return r.meta?.changes ? json({ ok: true }) : bad("No such post.", 404);
}

export async function deletePost(env: Env, id: string) {
  await ensureCampaignSchema(env);
  const p = await env.DB.prepare("SELECT status FROM mkt_posts WHERE id = ?").bind(id).first<any>();
  if (!p) return bad("No such post.", 404);
  if (p.status === "posted") return bad("This post is out and its link may still bring people in. Mark it skipped instead.");
  const t = (await totalsFor(env, [id])).get(id);
  if (t && Object.values(t).some(Boolean)) return bad("This link has already brought clicks or visits; it stays so the numbers add up. Mark it skipped instead.");
  await env.DB.prepare("DELETE FROM mkt_posts WHERE id = ?").bind(id).run();
  return json({ ok: true });
}

export async function saveCampaign(env: Env, s: Staff, body: any) {
  await ensureCampaignSchema(env);
  const c = cleanCampaign(body);
  if (typeof c === "string") return bad(c);
  const t = now();
  const had = await env.DB.prepare("SELECT 1 FROM mkt_campaigns WHERE id = ?").bind(c.id).first();
  if (body?.isNew && had) return bad(`There is already a campaign called "${c.id}". Pick another short name.`);
  await env.DB.prepare(`INSERT INTO mkt_campaigns (id, name, aim, magnet, target, status, starts, ends, notes, created_by, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?) ON CONFLICT(id) DO UPDATE SET name = excluded.name, aim = excluded.aim, magnet = excluded.magnet,
    target = excluded.target, status = excluded.status, starts = excluded.starts, ends = excluded.ends, notes = excluded.notes, updated_at = excluded.updated_at`)
    .bind(c.id, c.name, c.aim, c.magnet, c.target, c.status, c.starts, c.ends, c.notes, label(s), t, t).run();
  return json({ ok: true, id: c.id });
}

// --- Results and insights ------------------------------------------------------------------------------------------

type Totals = Record<string, number>;
const sumInto = (a: Totals, b: Totals) => { for (const [k, v] of Object.entries(b)) a[k] = (a[k] ?? 0) + (v ?? 0); return a; };
const pct = (a: number, b: number) => (b ? Math.round((a / b) * 100) : null);
const WEEKDAY = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];

/**
 * What was done and what it brought in, for the last `days` days (IST):
 * - kpis: posts out, the six steps for tagged links, and all sign-ups (any source) for the share we can trace;
 * - timeline: per day, what went out and what came in (all sources, and through campaign links), with a rough
 *   "against a usual day" for sign-ups (the 7 days before);
 * - posts, campaigns, channels, formats, weekdays: results per thing we did;
 * - insights: short plain sentences, worked out from the above (what works, what to fix, what to try).
 */
export async function campaignInsights(env: Env, days: number, origin: string) {
  await ensureCampaignSchema(env);
  const today = istDay(), since = addDays(today, -(days - 1)), before = addDays(since, -days);
  const all = async <T = any>(sql: string, ...b: unknown[]) => ((await env.DB.prepare(sql).bind(...b).all<T>()).results ?? []);

  // Everything that came in, by day and step (all sources: marketing.ts rollup), this period and the one before.
  const overall = await all<{ day: string; step: string; n: number }>("SELECT day, step, SUM(n) AS n FROM mkt_daily WHERE day >= ? GROUP BY day, step", addDays(before, -7));
  const touch = await all<{ day: string; campaign: string; content: string; step: string; n: number }>(
    "SELECT day, campaign, content, step, SUM(n) AS n FROM mkt_touch WHERE day >= ? GROUP BY day, campaign, content, step", before);
  const posted = await all<any>("SELECT * FROM mkt_posts WHERE posted_at >= ? ORDER BY posted_at", new Date(Date.parse(since + "T00:00:00+05:30")).toISOString());
  const planned = await all<{ id: string; campaign: string; channel: string; due: string; status: string; title: string; plan_day: number | null }>(
    "SELECT id, campaign, channel, due, status, title, plan_day FROM mkt_posts WHERE due >= ? AND due <= ?", since, today);
  const campaigns = await all<any>("SELECT id, name, aim, status, plan FROM mkt_campaigns");
  const campName = new Map(campaigns.map((c) => [c.id, c.name]));

  const inWin = (d: string) => d >= since && d <= today;
  const dayList = Array.from({ length: days }, (_, i) => addDays(since, i));
  const allBy = new Map<string, Totals>();
  for (const r of overall) sumInto(allBy.get(r.day) ?? allBy.set(r.day, {}).get(r.day)!, { [r.step]: r.n });
  const taggedBy = new Map<string, Totals>();
  const byContent = new Map<string, Totals>(), byCampaign = new Map<string, Totals>(), prevTagged: Totals = {};
  for (const r of touch) {
    if (!inWin(r.day)) { sumInto(prevTagged, { [r.step]: r.n }); continue; }
    sumInto(taggedBy.get(r.day) ?? taggedBy.set(r.day, {}).get(r.day)!, { [r.step]: r.n });
    if (r.content) sumInto(byContent.get(r.content) ?? byContent.set(r.content, {}).get(r.content)!, { [r.step]: r.n });
    sumInto(byCampaign.get(r.campaign) ?? byCampaign.set(r.campaign, {}).get(r.campaign)!, { [r.step]: r.n });
  }
  // Posts out before this period still bring people in: add their lifetime results to the post list too.
  const knownIds = new Set(posted.map((p) => p.id));
  const lifetime = await totalsFor(env, posted.map((p) => p.id));
  const extraIds = [...byContent.keys()].filter((id) => !knownIds.has(id));
  const extra = extraIds.length ? await all<any>(`SELECT * FROM mkt_posts WHERE id IN (${extraIds.slice(0, 90).map(() => "?").join(",")})`, ...extraIds.slice(0, 90)) : [];

  const signupsOn = (d: string) => allBy.get(d)?.signup ?? 0;
  const usual = (d: string) => { let s = 0; for (let i = 1; i <= 7; i++) s += signupsOn(addDays(d, -i)); return s / 7; };

  const postRows: any[] = [...posted, ...extra.map((p) => ({ ...p, earlier: true }))].map((p): any => {
    const res = { ...zero(), ...(lifetime.get(p.id) ?? byContent.get(p.id) ?? {}) };
    const d = p.posted_at ? istDayOf(p.posted_at) : null;
    // A rough lift: all sign-ups on the day it went out and the day after, against two usual days before it.
    const lift = d && d <= today ? Math.round((signupsOn(d) + (addDays(d, 1) <= today ? signupsOn(addDays(d, 1)) : usual(d)) - 2 * usual(d)) * 10) / 10 : null;
    return {
      id: p.id, title: p.title, campaign: p.campaign, campaignName: campName.get(p.campaign) ?? p.campaign, channel: p.channel, format: p.format, lang: p.lang,
      plan_day: p.plan_day, posted_day: d, post_url: p.post_url, short: shortLink(origin, p.id), earlier: !!p.earlier,
      views: p.views, likes: p.likes, shares: p.shares, comments: p.comments, followers: p.followers, ...res, lift,
    };
  });

  const group = (key: (p: any) => string): any[] => {
    const m = new Map<string, any>();
    for (const p of postRows.filter((x) => !x.earlier)) {
      const g = m.get(key(p)) ?? m.set(key(p), { ...zero(), posts: 0, views: 0, withViews: 0 }).get(key(p))!;
      g.posts++; if (p.views != null) { g.views += p.views; g.withViews++; }
      for (const s of TOUCH_STEPS) g[s] += p[s] ?? 0;
    }
    return [...m.entries()].map(([id, g]) => ({ id, ...g, perPost: Math.round((g.signup / Math.max(g.posts, 1)) * 10) / 10 })).sort((a, b) => b.signup - a.signup || b.visit - a.visit || b.click - a.click);
  };
  const byChannel = group((p) => p.channel), byFormat = group((p) => p.format), byDow = group((p) => WEEKDAY[new Date(p.posted_day + "T00:00:00Z").getUTCDay()]);
  const campRows: any[] = campaigns.map((c): any => {
    const t = { ...zero(), ...(byCampaign.get(c.id) ?? {}) };
    const own = postRows.filter((p) => p.campaign === c.id && !p.earlier);
    const plan = planned.filter((p) => p.campaign === c.id);
    return { id: c.id, name: c.name, aim: c.aim, status: c.status, plan: c.plan, posts: own.length, due: plan.length, done: plan.filter((p) => p.status === "posted").length, ...t,
      views: own.reduce((a, p) => a + (p.views ?? 0), 0) };
  }).filter((c: any) => c.posts || c.due || TOUCH_STEPS.some((s) => c[s])).sort((a: any, b: any) => b.signup - a.signup || b.visit - a.visit || b.click - a.click);
  // Tags that reached us but aren't a campaign in the admin (an old link, a typo, a partner's own tag).
  const strays = [...byCampaign.entries()].filter(([id]) => !campName.has(id)).map(([id, t]) => ({ id, ...zero(), ...t }));

  const timeline = dayList.map((d) => ({
    day: d, all: { visit: 0, lead: 0, signup: 0, plus: 0, ...(allBy.get(d) ?? {}) }, tagged: { ...zero(), ...(taggedBy.get(d) ?? {}) },
    usual: Math.round(usual(d) * 10) / 10,
    posted: postRows.filter((p) => p.posted_day === d).map((p) => ({ id: p.id, title: p.title, channel: p.channel, campaign: p.campaign })),
  }));

  const sumDays = (step: string, from: string, to: string) => overall.filter((r) => r.day >= from && r.day <= to && r.step === step).reduce((a, r) => a + r.n, 0);
  const tagged: Totals = { ...zero() };
  for (const t of taggedBy.values()) sumInto(tagged, t);
  const kpis = {
    posts: postRows.filter((p) => !p.earlier).length, ...tagged,
    allVisits: sumDays("visit", since, today), allLeads: sumDays("lead", since, today), allSignups: sumDays("signup", since, today), allPlus: sumDays("plus", since, today),
    prevSignups: sumDays("signup", before, addDays(since, -1)), prevTaggedSignups: prevTagged.signup ?? 0,
    planDue: planned.length, planDone: planned.filter((p) => p.status === "posted").length,
  };

  return {
    days, since, today, kpis, timeline, posts: postRows.sort((a, b) => (b.signup - a.signup) || (b.visit - a.visit) || (b.click - a.click)),
    campaigns: campRows, strays, channels: byChannel, formats: byFormat, weekdays: byDow,
    missed: planned.filter((p) => p.status !== "posted" && p.status !== "skipped" && p.due < today).slice(0, 40),
    insights: writeInsights({ kpis, posts: postRows.filter((p) => !p.earlier), channels: byChannel, formats: byFormat, weekdays: byDow, campaigns: campRows, timeline, strays, days }),
    refreshed: await getSetting<string | null>(env, "marketing_refreshed", null),
  };
}

type Insight = { tone: "good" | "fix" | "try" | "info"; title: string; text: string; ref?: string };

/** Plain sentences from the numbers. Small numbers are called small, so a single sign-up isn't read as a trend. */
export function writeInsights(d: { kpis: any; posts: any[]; channels: any[]; formats: any[]; weekdays: any[]; campaigns: any[]; timeline: any[]; strays: any[]; days: number }): Insight[] {
  const out: Insight[] = [];
  const k = d.kpis, ch = (c: string) => CHANNELS[c] ?? c, fm = (f: string) => FORMATS[f] ?? f;
  const few = (n: number) => n < 5;

  if (!k.posts && !k.planDue) {
    out.push({ tone: "try", title: "Nothing marked as posted yet", text: "Open Campaigns, load the 100-day plan, and press \"Posted\" on each piece as it goes out. Then this page can say what each one brought in." });
    return out;
  }
  // 1. How much we can trace.
  if (k.allSignups) {
    const share = pct(k.signup, k.allSignups) ?? 0;
    out.push(share >= 50
      ? { tone: "good", title: `${share}% of sign-ups came through a campaign link`, text: `${k.signup} of ${k.allSignups} sign-ups in ${d.days} days carry a post's tags, so the numbers below mean something.` }
      : { tone: "fix", title: `Only ${share}% of sign-ups can be traced to a post`, text: `${k.allSignups - k.signup} of ${k.allSignups} sign-ups came without a campaign link (typed the address, an untagged share, the Play Store). Use the short link (app.aspiran.in/go/…) in every bio, pinned post and forward.` });
  }
  // 2. The plan.
  if (k.planDue) {
    const p = pct(k.planDone, k.planDue) ?? 0;
    out.push({ tone: p >= 80 ? "good" : p >= 50 ? "info" : "fix", title: `${k.planDone} of ${k.planDue} planned posts went out (${p}%)`, text: p >= 80 ? "The plan is on track." : "The list of missed posts is under \"Planned but not posted\". Skip the ones that no longer fit so the count stays honest." });
  }
  // 3. The best post.
  const best = [...d.posts].sort((a, b) => b.signup - a.signup || b.visit - a.visit || b.click - a.click)[0];
  if (best && (best.signup || best.visit || best.click)) {
    out.push({ tone: "good", title: `Best post: ${best.title}`, ref: best.id,
      text: `${ch(best.channel)} ${fm(best.format).toLowerCase()}, ${best.posted_day}: ${best.click} clicks, ${best.visit} app visits, ${best.lead} contacts, ${best.signup} sign-ups${best.plus ? `, ${best.plus} Plus` : ""}.${best.signup ? " Make another like it this week." : ""}` });
  }
  // 4. Channels: sign-ups per post.
  const chs = d.channels.filter((c) => c.posts >= 2);
  if (chs.length >= 2) {
    const sorted = [...chs].sort((a, b) => b.signup / b.posts - a.signup / a.posts || b.visit / b.posts - a.visit / a.posts);
    const top = sorted[0], low = sorted[sorted.length - 1];
    if (top.signup || top.visit) out.push({ tone: "good", title: `${ch(top.id)} brings the most per post`, text: `${top.posts} posts, ${top.visit} app visits, ${top.signup} sign-ups (${top.perPost} a post)${few(top.signup) ? ". Still small numbers: watch it another week before moving time to it" : ""}.` });
    if (low !== top && low.posts >= 4 && !low.signup && !low.visit) out.push({ tone: "fix", title: `${ch(low.id)}: ${low.posts} posts, nobody came through yet`, text: `${low.click} clicks and no app visits. Check the link is in the post itself (not just the bio), or spend that time on ${ch(top.id)}.` });
  }
  // 5. Formats.
  const fms = d.formats.filter((f) => f.posts >= 2);
  if (fms.length >= 2) {
    const top = [...fms].sort((a, b) => b.visit / b.posts - a.visit / a.posts)[0];
    if (top.visit) out.push({ tone: "info", title: `${fm(top.id)} posts get the most visits`, text: `${Math.round((top.visit / top.posts) * 10) / 10} app visits a post across ${top.posts} posts.` });
  }
  // 6. Campaigns.
  const camps = d.campaigns.filter((c) => c.posts >= 2);
  if (camps.length >= 2) {
    const top = camps[0], bottom = camps[camps.length - 1];
    if (top.signup) out.push({ tone: "good", title: `Strongest campaign: ${top.name}`, text: `${top.signup} sign-ups from ${top.posts} posts${top.views ? ` and ${top.views.toLocaleString("en-IN")} views` : ""}.` });
    if (bottom !== top && !bottom.signup && bottom.posts >= 4) out.push({ tone: "try", title: `${bottom.name} hasn't brought a sign-up yet`, text: `${bottom.posts} posts, ${bottom.click} clicks, ${bottom.visit} app visits. Try one change for a week (a stronger first line, the link higher up, a different time), then decide.` });
  }
  // 7. Leaks: clicks that don't become visits or contacts.
  const leaky = d.posts.filter((p) => p.click >= 15 && p.visit + p.lead + p.land <= Math.round(p.click * 0.1));
  if (leaky.length) out.push({ tone: "fix", title: `${leaky.length} post${leaky.length > 1 ? "s" : ""} got clicks but almost nobody stayed`, ref: leaky[0].id, text: `For example "${leaky[0].title}": ${leaky[0].click} clicks, ${leaky[0].land} landed on the website, ${leaky[0].visit} opened the app. The page it opens may not match what the post promised.` });
  const noSignup = d.posts.filter((p) => p.visit >= 10 && !p.signup);
  if (noSignup.length) out.push({ tone: "fix", title: "Visits without sign-ups", ref: noSignup[0].id, text: `"${noSignup[0].title}" brought ${noSignup[0].visit} app visits and no sign-up. People came but didn't stay: check the first screen they see from that link.` });
  // 8. Reach numbers.
  const withViews = d.posts.filter((p) => p.views != null && p.views > 0);
  if (withViews.length >= 3) {
    const per = withViews.reduce((a, p) => a + p.signup, 0) / withViews.reduce((a, p) => a + p.views, 0) * 1000;
    out.push({ tone: "info", title: `${Math.round(per * 10) / 10} sign-ups per 1,000 views`, text: `Across the ${withViews.length} posts with views typed in. Use it to compare channels: a channel with fewer views but more sign-ups per 1,000 is worth more time.` });
  }
  const missing = d.posts.filter((p) => p.views == null).length;
  if (missing >= 3) out.push({ tone: "try", title: `Add views for ${missing} posts`, text: "Type each post's views (from X, YouTube Studio, Instagram) a day or two after it goes out. Then this page can show sign-ups per 1,000 views." });
  // 9. Days that stood out.
  const lifted = d.timeline.filter((t) => t.posted.length && t.all.signup >= Math.max(3, t.usual * 2)).sort((a, b) => b.all.signup - a.all.signup)[0];
  if (lifted) out.push({ tone: "good", title: `${lifted.day}: ${lifted.all.signup} sign-ups, about ${Math.max(1, Math.round(lifted.all.signup / Math.max(lifted.usual, 0.5)))}× a usual day`, text: `What went out that day: ${lifted.posted.map((p: any) => p.title).slice(0, 3).join("; ")}.` });
  const dows = d.weekdays.filter((w) => w.posts >= 2);
  if (dows.length >= 3) {
    const top = [...dows].sort((a, b) => b.visit / b.posts - a.visit / a.posts)[0];
    if (top.visit) out.push({ tone: "info", title: `${top.id} posts do best`, text: `${Math.round((top.visit / top.posts) * 10) / 10} app visits a post on ${top.id}s.` });
  }
  // 10. Against the period before.
  if (k.prevSignups || k.allSignups) {
    const ch2 = k.allSignups - k.prevSignups;
    out.push({ tone: ch2 > 0 ? "good" : ch2 < 0 ? "fix" : "info", title: `Sign-ups ${ch2 > 0 ? "up" : ch2 < 0 ? "down" : "flat"}: ${k.allSignups} against ${k.prevSignups} the ${d.days} days before`,
      text: `Through campaign links: ${k.signup} against ${k.prevTaggedSignups}.` });
  }
  if (d.strays.length) out.push({ tone: "info", title: `${d.strays.length} tag${d.strays.length > 1 ? "s" : ""} that aren't a campaign here`, text: `Links tagged ${d.strays.slice(0, 3).map((s) => `"${s.id}"`).join(", ")} brought ${d.strays.reduce((a, s) => a + s.visit + s.lead + s.signup, 0)} visits, contacts and sign-ups. Make a campaign with that short name to see them here.` });
  return out;
}

// --- Admin routes --------------------------------------------------------------------------------------------------

type Route = (method: string, re: RegExp, perm: string, fn: (ctx: { req: Request; env: Env; s: Staff; body: any; url: URL; m: RegExpMatchArray }) => Promise<Response>) => void;
const daysParam = (url: URL) => Math.min(Math.max(Number(url.searchParams.get("days")) || 30, 7), 120);

/** Reading needs "analytics"; making and marking posts needs "campaigns" (admins and the Marketer role). */
export function campaignRoutes(route: Route) {
  route("GET", /^campaigns\/posts$/, "analytics", async ({ env, url, req }) => json(await listPosts(env, url, linkOrigin(env, new URL(req.url)))));
  route("GET", /^campaigns\/insights$/, "analytics", async ({ env, url, req }) => json(await campaignInsights(env, daysParam(url), linkOrigin(env, new URL(req.url)))));
  route("GET", /^campaigns$/, "analytics", async ({ env }) => {
    await ensureCampaignSchema(env);
    return json({ campaigns: (await env.DB.prepare("SELECT * FROM mkt_campaigns ORDER BY plan DESC, name").all()).results ?? [], channels: CHANNELS, formats: FORMATS });
  });
  route("POST", /^campaigns$/, "campaigns", async ({ env, s, body }) => saveCampaign(env, s, body));
  route("POST", /^campaigns\/plan$/, "campaigns", async ({ env, s, body }) => {
    const from = Math.max(1, Number(body?.from) || 1), to = Math.min(100, Number(body?.to) || from + 13);
    if (to < from) return bad("Pick days 1 to 100.");
    return json({ ok: true, ...(await preparePlan(env, s, from, to)) });
  });
  route("POST", /^campaigns\/posts$/, "campaigns", async ({ env, s, body, req }) => savePost(env, s, body, linkOrigin(env, new URL(req.url))));
  route("POST", /^campaigns\/posts\/([a-z0-9-]{2,48})\/mark$/, "campaigns", async ({ env, s, body, m }) => markPost(env, s, m[1], body));
  route("POST", /^campaigns\/posts\/([a-z0-9-]{2,48})\/numbers$/, "campaigns", async ({ env, body, m }) => postNumbers(env, m[1], body));
  route("POST", /^campaigns\/posts\/([a-z0-9-]{2,48})\/copy$/, "campaigns", async ({ env, s, body, m, req }) => copyPost(env, s, m[1], body, linkOrigin(env, new URL(req.url))));
  route("POST", /^campaigns\/posts\/([a-z0-9-]{2,48})\/delete$/, "campaigns", async ({ env, m }) => deletePost(env, m[1]));
}
