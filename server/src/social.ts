import { type Env, bad, istDay, json } from "./shared";
import { type Staff } from "./staff";
import { postSettings } from "./posts";
import { ensureCampaignSchema } from "./campaigns";

/**
 * Social reach (admin → Marketing → Social reach): views, reach, followers and per-post numbers pulled from the
 * platforms' own official APIs on the half-hourly cron, so nobody's computer has to be on and nobody types numbers in.
 * Owner's ask, 8 Dec 2026: "pull the analytics you can't see without logging in, regularly, without my computer".
 *
 * How it works:
 * - Each platform is connected once from the admin page with the platform's own sign-in (OAuth), by the owner, as the
 *   account that owns the channel/page (snapskill12, never a personal account). Long-lived tokens are kept encrypted
 *   (AES-GCM) in D1, under the secret SOCIAL_TOKEN_KEY. Nothing here ever logs in with a password or reads a logged-in
 *   web page; app keys stay Worker secrets (`wrangler secret put`).
 * - YouTube: Data API + Analytics API (secrets GOOGLE_OAUTH_CLIENT_ID / GOOGLE_OAUTH_CLIENT_SECRET).
 *   Facebook Page + Instagram (professional account linked to the Page): Graph API (META_APP_ID / META_APP_SECRET).
 *   X: API v2 with the app owner's own OAuth 1.0a keys (X_API_KEY, X_API_SECRET, X_ACCESS_TOKEN, X_ACCESS_SECRET);
 *   pay-per-use, so it reads only the last 20 posts a day. Telegram: the existing bot (member count) and the channel's
 *   public preview page t.me/s/<name> (views per post, no login).
 *   LinkedIn pages, Quora, Reddit, ShareChat, Moj, Josh: no open analytics API for us; their numbers stay hand-typed
 *   in Campaigns ("Numbers" on a post).
 * - The pull runs once a day in quiet afternoon slots (IST), one platform per slot, so each run stays far under the
 *   free plan's 50 outside calls and its CPU limit: 14:00 YouTube, 14:30 Facebook + Instagram, 15:00 X, 15:30 Telegram.
 *   "Pull now" on the page runs one platform at once.
 * - Results: account numbers by day (social_daily), each post's numbers (social_items), and when a post's link was saved
 *   on a Campaigns post (post_url), its views, likes, comments and shares are copied onto that post, so Results' "Views"
 *   and "Sign-ups per 1,000 views" fill in by themselves.
 */

// --- Schema ------------------------------------------------------------------------------------------------------

export const SOCIAL_SCHEMA = [
  `CREATE TABLE IF NOT EXISTS social_accounts (platform TEXT PRIMARY KEY, handle TEXT, ext_id TEXT, sub_id TEXT, sub_handle TEXT,
    token_enc TEXT, token_expires TEXT, connected_by TEXT, connected_at TEXT, last_pull_at TEXT, last_ok_at TEXT, last_error TEXT)`,
  `CREATE TABLE IF NOT EXISTS social_daily (day TEXT NOT NULL, platform TEXT NOT NULL, metric TEXT NOT NULL, value REAL NOT NULL,
    PRIMARY KEY (day, platform, metric))`,
  `CREATE TABLE IF NOT EXISTS social_items (platform TEXT NOT NULL, ext_id TEXT NOT NULL, url TEXT, title TEXT, kind TEXT, published_at TEXT,
    views INTEGER, reach INTEGER, likes INTEGER, comments INTEGER, shares INTEGER, saves INTEGER, watch_min REAL, post_id TEXT, fetched_at TEXT NOT NULL,
    PRIMARY KEY (platform, ext_id))`,
  `CREATE INDEX IF NOT EXISTS social_items_published ON social_items(published_at)`,
];

let done = false;
export async function ensureSocialSchema(env: Env) {
  if (done) return;
  await ensureCampaignSchema(env);
  await env.DB.batch(SOCIAL_SCHEMA.map((s) => env.DB.prepare(s)));
  done = true;
}

// --- Platforms ---------------------------------------------------------------------------------------------------

export type Platform = "youtube" | "meta" | "x" | "telegram";
export const PLATFORMS: Record<Platform, { name: string; slot: string; secrets: string[]; oauth: boolean }> = {
  youtube: { name: "YouTube", slot: "14:00", secrets: ["GOOGLE_OAUTH_CLIENT_ID", "GOOGLE_OAUTH_CLIENT_SECRET", "SOCIAL_TOKEN_KEY"], oauth: true },
  meta: { name: "Facebook + Instagram", slot: "14:30", secrets: ["META_APP_ID", "META_APP_SECRET", "SOCIAL_TOKEN_KEY"], oauth: true },
  x: { name: "X", slot: "15:00", secrets: ["X_API_KEY", "X_API_SECRET", "X_ACCESS_TOKEN", "X_ACCESS_SECRET"], oauth: false },
  telegram: { name: "Telegram", slot: "15:30", secrets: ["TELEGRAM_BOT_TOKEN"], oauth: false },
};
const isPlatform = (p: string): p is Platform => p in PLATFORMS;
const envOf = (env: Env) => env as unknown as Record<string, string | undefined>;
const missing = (env: Env, p: Platform) => PLATFORMS[p].secrets.filter((k) => !envOf(env)[k]);

const GRAPH = "https://graph.facebook.com/v26.0";
const META_SCOPES = ["pages_show_list", "pages_read_engagement", "read_insights", "instagram_basic", "instagram_manage_insights", "business_management"];
const GOOGLE_SCOPES = ["https://www.googleapis.com/auth/youtube.readonly", "https://www.googleapis.com/auth/yt-analytics.readonly"];

/** Where the platforms send the owner back after sign-in. Must match what's registered with Google and Meta exactly. */
export function redirectUri(env: Env, reqUrl: URL, p: Platform) {
  const base = envOf(env).SOCIAL_REDIRECT_BASE || reqUrl.origin;
  return `${base.replace(/\/$/, "")}/admin/social/callback/${p}`;
}

// --- Crypto: tokens at rest and the sign-in round trip -----------------------------------------------------------

const enc = new TextEncoder(), dec = new TextDecoder();
const b64 = (b: ArrayBuffer | Uint8Array) => btoa(String.fromCharCode(...new Uint8Array(b)));
const unb64 = (s: string) => Uint8Array.from(atob(s), (c) => c.charCodeAt(0));
const b64url = (b: ArrayBuffer) => b64(b).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");

async function aesKey(env: Env) {
  const secret = envOf(env).SOCIAL_TOKEN_KEY;
  if (!secret) throw new Error("SOCIAL_TOKEN_KEY is not set");
  const raw = await crypto.subtle.digest("SHA-256", enc.encode("social-tokens:" + secret));
  return crypto.subtle.importKey("raw", raw, "AES-GCM", false, ["encrypt", "decrypt"]);
}
export async function seal(env: Env, value: unknown): Promise<string> {
  const iv = crypto.getRandomValues(new Uint8Array(12));
  const ct = await crypto.subtle.encrypt({ name: "AES-GCM", iv }, await aesKey(env), enc.encode(JSON.stringify(value)));
  return b64(iv) + "." + b64(ct);
}
export async function unseal<T>(env: Env, sealed: string): Promise<T> {
  const [iv, ct] = sealed.split(".");
  return JSON.parse(dec.decode(await crypto.subtle.decrypt({ name: "AES-GCM", iv: unb64(iv) }, await aesKey(env), unb64(ct))));
}
async function hmac(alg: "SHA-256" | "SHA-1", key: string, data: string) {
  const k = await crypto.subtle.importKey("raw", enc.encode(key), { name: "HMAC", hash: alg }, false, ["sign"]);
  return crypto.subtle.sign("HMAC", k, enc.encode(data));
}
/** The OAuth `state`: platform, who started it and when it runs out, signed, so a stray callback can't connect anything. */
export async function makeState(env: Env, p: Platform, staff: string, now = Date.now()) {
  const body = `${p}.${b64url(enc.encode(staff).buffer as ArrayBuffer)}.${now + 15 * 60_000}`;
  return body + "." + b64url(await hmac("SHA-256", "state:" + (envOf(env).SOCIAL_TOKEN_KEY ?? ""), body));
}
export async function checkState(env: Env, p: Platform, state: string, now = Date.now()): Promise<string | null> {
  const parts = state.split(".");
  if (parts.length !== 4 || parts[0] !== p || Number(parts[2]) < now) return null;
  const body = parts.slice(0, 3).join(".");
  if (b64url(await hmac("SHA-256", "state:" + (envOf(env).SOCIAL_TOKEN_KEY ?? ""), body)) !== parts[3]) return null;
  return dec.decode(unb64(parts[1].replace(/-/g, "+").replace(/_/g, "/")));
}

// --- Small helpers -----------------------------------------------------------------------------------------------

const nowIso = () => new Date().toISOString();
const n = (v: unknown) => (v == null || v === "" || !Number.isFinite(Number(v)) ? null : Math.round(Number(v)));
async function getJson(url: string, init?: RequestInit): Promise<any> {
  const res = await fetch(url, init);
  const text = await res.text();
  let data: any; try { data = JSON.parse(text); } catch { data = { raw: text.slice(0, 200) }; }
  if (!res.ok) {
    const msg = data?.error?.message ?? data?.error_description ?? data?.detail ?? data?.title ?? (typeof data?.error === "string" ? data.error : null) ?? data?.raw ?? res.statusText;
    const e = new Error(`${res.status} ${String(msg).slice(0, 200)}`) as Error & { status?: number; code?: unknown };
    e.status = res.status; e.code = data?.error?.code ?? data?.error;
    throw e;
  }
  return data;
}
const qs = (o: Record<string, string | number | undefined>) => Object.entries(o).filter(([, v]) => v !== undefined).map(([k, v]) => `${encodeURIComponent(k)}=${encodeURIComponent(String(v))}`).join("&");

async function account(env: Env, p: Platform) {
  return env.DB.prepare("SELECT * FROM social_accounts WHERE platform = ?").bind(p).first<any>();
}
async function putDaily(env: Env, rows: [string, string, number | null][], p: Platform) {
  const ok = rows.filter(([, , v]) => v != null) as [string, string, number][];
  if (!ok.length) return 0;
  await env.DB.batch(ok.map(([day, metric, v]) => env.DB.prepare(
    "INSERT INTO social_daily (day, platform, metric, value) VALUES (?, ?, ?, ?) ON CONFLICT (day, platform, metric) DO UPDATE SET value = excluded.value").bind(day, p, metric, v)));
  return ok.length;
}
export type Item = { ext_id: string; url: string | null; title: string | null; kind: string | null; published_at: string | null;
  views?: number | null; reach?: number | null; likes?: number | null; comments?: number | null; shares?: number | null; saves?: number | null; watch_min?: number | null };
async function putItems(env: Env, p: string, items: Item[]) {
  if (!items.length) return 0;
  const t = nowIso();
  await env.DB.batch(items.map((i) => env.DB.prepare(
    `INSERT INTO social_items (platform, ext_id, url, title, kind, published_at, views, reach, likes, comments, shares, saves, watch_min, fetched_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
     ON CONFLICT (platform, ext_id) DO UPDATE SET url = excluded.url, title = excluded.title, kind = excluded.kind, published_at = excluded.published_at,
       views = COALESCE(excluded.views, views), reach = COALESCE(excluded.reach, reach), likes = COALESCE(excluded.likes, likes),
       comments = COALESCE(excluded.comments, comments), shares = COALESCE(excluded.shares, shares), saves = COALESCE(excluded.saves, saves),
       watch_min = COALESCE(excluded.watch_min, watch_min), fetched_at = excluded.fetched_at`)
    .bind(p, i.ext_id, i.url, i.title?.slice(0, 200) ?? null, i.kind, i.published_at, i.views ?? null, i.reach ?? null, i.likes ?? null,
      i.comments ?? null, i.shares ?? null, i.saves ?? null, i.watch_min ?? null, t)));
  return items.length;
}

/** The id a post link carries, per channel: what a Campaigns post's saved link is matched on. */
export function extIdFromUrl(channel: string, url: string | null | undefined): string | null {
  if (!url) return null;
  const u = url.trim();
  const m = (re: RegExp) => u.match(re)?.[1] ?? null;
  switch (channel) {
    case "youtube": return m(/(?:youtu\.be\/|[?&]v=|\/shorts\/|\/live\/|\/embed\/)([A-Za-z0-9_-]{11})/);
    case "instagram": return m(/instagram\.com\/(?:[^/]+\/)?(?:p|reel|reels|tv)\/([A-Za-z0-9_-]+)/);
    case "x": return m(/(?:x|twitter)\.com\/[^/]+\/status(?:es)?\/(\d+)/);
    case "telegram": return m(/t\.me\/(?:s\/)?([A-Za-z0-9_]+\/\d+)/)?.toLowerCase() ?? null;
    case "facebook": return m(/facebook\.com\/(?:.*?\/posts\/|.*?\/videos\/|reel\/|permalink\.php\?story_fbid=|watch\/?\?v=)([A-Za-z0-9]+)/);
    default: return null;
  }
}
/** The key an item is stored and matched under, per channel (Instagram by its shortcode, so a pasted link finds it). */
const CHANNEL_OF: Record<string, string> = { youtube: "youtube", instagram: "instagram", facebook: "facebook", x: "x", telegram: "telegram" };

/** Copies each pulled item's numbers onto the Campaigns post whose saved link points at it. */
export async function matchPosts(env: Env, platformKey: string) {
  const channel = CHANNEL_OF[platformKey];
  if (!channel) return 0;
  const posts = (await env.DB.prepare("SELECT id, post_url FROM mkt_posts WHERE channel = ? AND post_url IS NOT NULL AND post_url != ''").bind(channel).all<any>()).results ?? [];
  if (!posts.length) return 0;
  const byKey = new Map<string, string>();
  for (const p of posts) { const k = extIdFromUrl(channel, p.post_url); if (k) byKey.set(k.toLowerCase(), p.id); }
  const items = (await env.DB.prepare("SELECT ext_id, url, views, likes, comments, shares FROM social_items WHERE platform = ?").bind(platformKey).all<any>()).results ?? [];
  const t = nowIso(), stmts: D1PreparedStatement[] = [];
  for (const i of items) {
    const key = (extIdFromUrl(channel, i.url) ?? i.ext_id).toLowerCase();
    const post = byKey.get(key) ?? byKey.get(String(i.ext_id).toLowerCase());
    if (!post) continue;
    stmts.push(env.DB.prepare("UPDATE mkt_posts SET views = COALESCE(?, views), likes = COALESCE(?, likes), comments = COALESCE(?, comments), shares = COALESCE(?, shares), numbers_at = ? WHERE id = ?")
      .bind(i.views, i.likes, i.comments, i.shares, t, post));
    stmts.push(env.DB.prepare("UPDATE social_items SET post_id = ? WHERE platform = ? AND ext_id = ?").bind(post, platformKey, i.ext_id));
  }
  if (stmts.length) await env.DB.batch(stmts);
  return stmts.length / 2;
}

// --- YouTube -----------------------------------------------------------------------------------------------------

async function googleAccess(env: Env, refresh: string) {
  const e = envOf(env);
  const t = await getJson("https://oauth2.googleapis.com/token", { method: "POST", headers: { "content-type": "application/x-www-form-urlencoded" },
    body: qs({ client_id: e.GOOGLE_OAUTH_CLIENT_ID, client_secret: e.GOOGLE_OAUTH_CLIENT_SECRET, refresh_token: refresh, grant_type: "refresh_token" }) });
  return t.access_token as string;
}

/** "PT1M5S" → 65. */
export function isoSeconds(d: string | undefined): number {
  const m = String(d ?? "").match(/^P(?:(\d+)D)?T?(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?$/);
  return m ? (+(m[1] ?? 0)) * 86400 + (+(m[2] ?? 0)) * 3600 + (+(m[3] ?? 0)) * 60 + (+(m[4] ?? 0)) : Infinity;
}

async function pullYoutube(env: Env, acc: any) {
  const { refresh } = await unseal<{ refresh: string }>(env, acc.token_enc);
  const token = await googleAccess(env, refresh);
  const auth = { headers: { authorization: "Bearer " + token } };
  const today = istDay();
  const ch = (await getJson("https://www.googleapis.com/youtube/v3/channels?" + qs({ part: "snippet,statistics,contentDetails", mine: "true" }), auth)).items?.[0];
  if (!ch) throw new Error("No YouTube channel on the connected Google account");
  const daily: [string, string, number | null][] = [
    [today, "followers", n(ch.statistics?.subscriberCount)], [today, "total_views", n(ch.statistics?.viewCount)], [today, "posts", n(ch.statistics?.videoCount)]];
  // Day by day, the last 30 days (YouTube's numbers settle over two or three days, so recent days are re-read).
  const start = istDay(new Date(Date.now() - 30 * 864e5)), end = today;
  const rep = await getJson("https://youtubeanalytics.googleapis.com/v2/reports?" + qs({ ids: "channel==MINE", startDate: start, endDate: end,
    metrics: "views,estimatedMinutesWatched,subscribersGained,subscribersLost,likes,comments,shares", dimensions: "day", sort: "day" }), auth);
  for (const r of rep.rows ?? []) {
    const [day, views, mins, gained, lost, likes, comments, shares] = r;
    daily.push([day, "views", n(views)], [day, "watch_min", n(mins)], [day, "followers_gained", n(gained) != null ? n(gained)! - (n(lost) ?? 0) : null],
      [day, "likes", n(likes)], [day, "comments", n(comments)], [day, "shares", n(shares)]);
  }
  // The latest 50 uploads with their lifetime numbers; watch time per video from Analytics.
  const uploads = ch.contentDetails?.relatedPlaylists?.uploads;
  const items: Item[] = [];
  if (uploads) {
    const list = await getJson("https://www.googleapis.com/youtube/v3/playlistItems?" + qs({ part: "contentDetails", playlistId: uploads, maxResults: 50 }), auth);
    const ids = (list.items ?? []).map((i: any) => i.contentDetails?.videoId).filter(Boolean);
    if (ids.length) {
      const vids = await getJson("https://www.googleapis.com/youtube/v3/videos?" + qs({ part: "snippet,statistics,contentDetails", id: ids.join(",") }), auth);
      let mins = new Map<string, number>();
      try {
        const w = await getJson("https://youtubeanalytics.googleapis.com/v2/reports?" + qs({ ids: "channel==MINE", startDate: "2020-01-01", endDate: end,
          metrics: "estimatedMinutesWatched", dimensions: "video", filters: "video==" + ids.join(","), maxResults: 50, sort: "-estimatedMinutesWatched" }), auth);
        mins = new Map((w.rows ?? []).map((r: any[]) => [r[0], Number(r[1])]));
      } catch { /* watch time per video is a nice-to-have */ }
      for (const v of vids.items ?? []) {
        const short = isoSeconds(v.contentDetails?.duration) <= 180;
        items.push({ ext_id: v.id, url: `https://www.youtube.com/watch?v=${v.id}`, title: v.snippet?.title ?? null, kind: short ? "short" : "video",
          published_at: v.snippet?.publishedAt ?? null, views: n(v.statistics?.viewCount), likes: n(v.statistics?.likeCount),
          comments: n(v.statistics?.commentCount), watch_min: mins.get(v.id) ?? null });
      }
    }
  }
  return { handle: ch.snippet?.customUrl || ch.snippet?.title, ext_id: ch.id, daily, items: { youtube: items } };
}

// --- Facebook Page + Instagram -----------------------------------------------------------------------------------

/** Tries a Graph call with the fields asked; a metric Meta has retired fails the whole call, so fall back to fewer. */
async function graphTry(urls: string[]) {
  let last: unknown;
  for (const u of urls) { try { return await getJson(u); } catch (e) { last = e; if ((e as any).code === 190) throw e; } }
  throw last;
}
const metricValue = (data: any[], name: string) => {
  const m = data?.find((x: any) => x.name === name);
  return m ? n(m.total_value?.value ?? m.values?.[m.values.length - 1]?.value) : null;
};

async function pullMeta(env: Env, acc: any) {
  const { page_token } = await unseal<{ page_token: string }>(env, acc.token_enc);
  const T = "access_token=" + encodeURIComponent(page_token);
  const today = istDay(), daily: [string, string, number | null][] = [];
  const fb: Item[] = [], ig: Item[] = [];
  // Facebook Page: followers today, views and reach by day (the metrics Meta kept after Nov 2025), the last 25 posts.
  const page = await getJson(`${GRAPH}/${acc.ext_id}?fields=followers_count,fan_count,name&${T}`);
  daily.push([today, "fb_followers", n(page.followers_count ?? page.fan_count)]);
  const since = Math.floor((Date.now() - 28 * 864e5) / 1000), until = Math.floor(Date.now() / 1000);
  try {
    const ins = await graphTry([
      `${GRAPH}/${acc.ext_id}/insights?metric=page_media_view,page_total_media_view_unique,page_post_engagements,page_follows&period=day&since=${since}&until=${until}&${T}`,
      `${GRAPH}/${acc.ext_id}/insights?metric=page_media_view,page_post_engagements&period=day&since=${since}&until=${until}&${T}`]);
    const NAME: Record<string, string> = { page_media_view: "fb_views", page_total_media_view_unique: "fb_reach", page_post_engagements: "fb_engagement", page_follows: "fb_followers" };
    for (const m of ins.data ?? []) for (const v of m.values ?? []) {
      const day = istDay(new Date(Date.parse(v.end_time) - 864e5));
      if (NAME[m.name] && !(m.name === "page_follows" && day === today)) daily.push([day, NAME[m.name], n(v.value)]);
    }
  } catch (e) { if ((e as any).code === 190) throw e; console.log("social meta page insights", String(e)); }
  const posts = await graphTry([
    `${GRAPH}/${acc.ext_id}/posts?fields=id,permalink_url,created_time,message,shares,reactions.summary(total_count).limit(0),comments.summary(total_count).limit(0),insights.metric(post_media_view,post_total_media_view_unique)&limit=25&${T}`,
    `${GRAPH}/${acc.ext_id}/posts?fields=id,permalink_url,created_time,message,shares,reactions.summary(total_count).limit(0),comments.summary(total_count).limit(0)&limit=25&${T}`]);
  for (const p of posts.data ?? []) {
    const ins = p.insights?.data ?? [];
    fb.push({ ext_id: p.id, url: p.permalink_url ?? null, title: p.message?.split("\n")[0] ?? null, kind: "post", published_at: p.created_time ?? null,
      views: metricValue(ins, "post_media_view"), reach: metricValue(ins, "post_total_media_view_unique"),
      likes: n(p.reactions?.summary?.total_count), comments: n(p.comments?.summary?.total_count), shares: n(p.shares?.count) ?? 0 });
  }
  // Instagram (the professional account linked to the Page).
  if (acc.sub_id) {
    const u = await getJson(`${GRAPH}/${acc.sub_id}?fields=username,followers_count,media_count&${T}`);
    daily.push([today, "ig_followers", n(u.followers_count)], [today, "ig_posts", n(u.media_count)]);
    // Account totals by day for the last 28 days: one call per metric group, total_value per day is not offered, so
    // reach comes as a daily series and the rest as one total for "yesterday", re-read each day.
    try {
      const r = await getJson(`${GRAPH}/${acc.sub_id}/insights?metric=reach&period=day&since=${since}&until=${until}&${T}`);
      for (const m of r.data ?? []) for (const v of m.values ?? []) daily.push([istDay(new Date(Date.parse(v.end_time) - 864e5)), "ig_reach", n(v.value)]);
    } catch (e) { if ((e as any).code === 190) throw e; console.log("social ig reach", String(e)); }
    try {
      const y0 = Math.floor((Date.now() - 2 * 864e5) / 1000), y1 = Math.floor((Date.now() - 864e5) / 1000);
      const t = await getJson(`${GRAPH}/${acc.sub_id}/insights?metric=views,profile_views,accounts_engaged,total_interactions,follows_and_unfollows&period=day&metric_type=total_value&since=${y0}&until=${y1}&${T}`);
      const yday = istDay(new Date(Date.now() - 864e5));
      for (const [k, name] of [["views", "ig_views"], ["profile_views", "ig_profile_views"], ["accounts_engaged", "ig_engaged"], ["total_interactions", "ig_interactions"]] as const)
        daily.push([yday, name, metricValue(t.data, k)]);
    } catch (e) { if ((e as any).code === 190) throw e; console.log("social ig totals", String(e)); }
    const media = await graphTry([
      `${GRAPH}/${acc.sub_id}/media?fields=id,caption,permalink,shortcode,timestamp,media_type,media_product_type,like_count,comments_count,insights.metric(views,reach,saved,shares)&limit=30&${T}`,
      `${GRAPH}/${acc.sub_id}/media?fields=id,caption,permalink,shortcode,timestamp,media_type,media_product_type,like_count,comments_count,insights.metric(reach,saved)&limit=30&${T}`,
      `${GRAPH}/${acc.sub_id}/media?fields=id,caption,permalink,shortcode,timestamp,media_type,media_product_type,like_count,comments_count&limit=30&${T}`]);
    for (const m of media.data ?? []) {
      const ins = m.insights?.data ?? [];
      ig.push({ ext_id: m.shortcode || extIdFromUrl("instagram", m.permalink) || m.id, url: m.permalink ?? null, title: m.caption?.split("\n")[0] ?? null,
        kind: m.media_product_type === "REELS" ? "reel" : m.media_type === "CAROUSEL_ALBUM" ? "carousel" : "post", published_at: m.timestamp ?? null,
        views: metricValue(ins, "views"), reach: metricValue(ins, "reach"), likes: n(m.like_count), comments: n(m.comments_count),
        shares: metricValue(ins, "shares"), saves: metricValue(ins, "saved") });
    }
  }
  return { handle: page.name, ext_id: acc.ext_id, daily, items: { facebook: fb, instagram: ig } };
}

// --- X (OAuth 1.0a, the app owner's own keys) --------------------------------------------------------------------

const pct = (s: string) => encodeURIComponent(s).replace(/[!'()*]/g, (c) => "%" + c.charCodeAt(0).toString(16).toUpperCase());
export async function oauth1Header(method: string, url: string, keys: { ck: string; cs: string; t: string; ts: string }, nonce = crypto.randomUUID().replace(/-/g, ""), time = Math.floor(Date.now() / 1000)) {
  const u = new URL(url);
  const o: Record<string, string> = { oauth_consumer_key: keys.ck, oauth_nonce: nonce, oauth_signature_method: "HMAC-SHA1", oauth_timestamp: String(time), oauth_token: keys.t, oauth_version: "1.0" };
  const params: [string, string][] = [...Object.entries(o), ...[...u.searchParams.entries()]].map(([k, v]) => [pct(k), pct(v)]);
  params.sort((a, b) => (a[0] === b[0] ? (a[1] < b[1] ? -1 : 1) : a[0] < b[0] ? -1 : 1));
  const base = [method.toUpperCase(), pct(u.origin + u.pathname), pct(params.map(([k, v]) => `${k}=${v}`).join("&"))].join("&");
  o.oauth_signature = b64(await hmac("SHA-1", `${pct(keys.cs)}&${pct(keys.ts)}`, base));
  return "OAuth " + Object.entries(o).map(([k, v]) => `${pct(k)}="${pct(v)}"`).join(", ");
}

async function pullX(env: Env) {
  const e = envOf(env), keys = { ck: e.X_API_KEY!, cs: e.X_API_SECRET!, t: e.X_ACCESS_TOKEN!, ts: e.X_ACCESS_SECRET! };
  const base = e.X_API_BASE || "https://api.x.com";
  const get = async (url: string) => getJson(url, { headers: { authorization: await oauth1Header("GET", url, keys) } });
  const me = (await get(`${base}/2/users/me?user.fields=public_metrics,username`)).data;
  const today = istDay();
  const daily: [string, string, number | null][] = [[today, "followers", n(me.public_metrics?.followers_count)], [today, "posts", n(me.public_metrics?.tweet_count)]];
  // Owned reads are billed per post returned: 20 a day is about ₹2 a month.
  const max = Math.min(Math.max(Number(e.X_POSTS_PER_DAY) || 20, 5), 100);
  let tw: any;
  try { tw = await get(`${base}/2/users/${me.id}/tweets?max_results=${max}&exclude=retweets&tweet.fields=created_at,public_metrics,non_public_metrics`); }
  catch { tw = await get(`${base}/2/users/${me.id}/tweets?max_results=${max}&exclude=retweets&tweet.fields=created_at,public_metrics`); }
  const items: Item[] = (tw.data ?? []).map((t: any) => ({
    ext_id: t.id, url: `https://x.com/${me.username}/status/${t.id}`, title: String(t.text ?? "").split("\n")[0], kind: "post", published_at: t.created_at ?? null,
    views: n(t.non_public_metrics?.impression_count ?? t.public_metrics?.impression_count), likes: n(t.public_metrics?.like_count),
    comments: n(t.public_metrics?.reply_count), shares: n((t.public_metrics?.retweet_count ?? 0) + (t.public_metrics?.quote_count ?? 0)), saves: n(t.public_metrics?.bookmark_count),
  }));
  return { handle: "@" + me.username, ext_id: me.id, daily, items: { x: items } };
}

// --- Telegram (the bot for members; the public preview for views) ------------------------------------------------

/** Views per post from the channel's public web preview (t.me/s/<name>): the page anyone sees without signing in. */
export function parseTelegramPreview(html: string, channel: string): Item[] {
  const out: Item[] = [];
  const blocks = html.split('class="tgme_widget_message_wrap').slice(1);
  for (const b of blocks) {
    const post = b.match(/data-post="([A-Za-z0-9_]+\/\d+)"/)?.[1];
    if (!post) continue;
    const viewsTxt = b.match(/tgme_widget_message_views">([^<]+)</)?.[1]?.trim() ?? "";
    const views = (() => { const m = viewsTxt.match(/^([\d.]+)\s*([KM]?)$/i); if (!m) return null; return Math.round(Number(m[1]) * (m[2].toUpperCase() === "M" ? 1e6 : m[2].toUpperCase() === "K" ? 1e3 : 1)); })();
    const time = b.match(/<time[^>]*datetime="([^"]+)"/)?.[1] ?? null;
    const text = (b.match(/tgme_widget_message_text[^>]*>([\s\S]*?)<\/div>/)?.[1] ?? "").replace(/<br\s*\/?>/g, "\n").replace(/<[^>]+>/g, "").replace(/&amp;/g, "&").replace(/&quot;/g, '"').replace(/&#39;/g, "'").replace(/&lt;/g, "<").replace(/&gt;/g, ">").trim();
    out.push({ ext_id: post.toLowerCase(), url: `https://t.me/${post}`, title: text.split("\n")[0]?.slice(0, 200) || null, kind: "post", published_at: time, views });
  }
  return out.filter((i) => i.ext_id.startsWith(channel.toLowerCase() + "/"));
}

async function pullTelegram(env: Env) {
  const chat = String((await postSettings(env)).telegramChat ?? "").trim();
  if (!/^@[A-Za-z][A-Za-z0-9_]{3,31}$/.test(chat)) throw new Error("No Telegram channel @name saved in Admin → Daily posts");
  const base = envOf(env).TELEGRAM_API_BASE || "https://api.telegram.org";
  const today = istDay();
  const r = await getJson(`${base}/bot${env.TELEGRAM_BOT_TOKEN}/getChatMemberCount?chat_id=${encodeURIComponent(chat)}`);
  const daily: [string, string, number | null][] = [[today, "followers", n(r.result)]];
  let items: Item[] = [];
  try {
    const res = await fetch(`${envOf(env).TELEGRAM_PREVIEW_BASE || "https://t.me"}/s/${chat.slice(1)}`, { headers: { "user-agent": "AspiranStats/1.0 (+https://aspiran.in)" } });
    if (res.ok) items = parseTelegramPreview(await res.text(), chat.slice(1));
  } catch (e) { console.log("social telegram preview", String(e)); }
  return { handle: chat, ext_id: chat, daily, items: { telegram: items } };
}

// --- Running a pull ----------------------------------------------------------------------------------------------

export async function pull(env: Env, p: Platform) {
  await ensureSocialSchema(env);
  const gap = missing(env, p);
  const acc = await account(env, p);
  if (gap.length) return { platform: p, skipped: "not set up: " + gap.join(", ") };
  if (PLATFORMS[p].oauth && !acc?.token_enc) return { platform: p, skipped: "not connected" };
  const t = nowIso();
  try {
    const r = p === "youtube" ? await pullYoutube(env, acc) : p === "meta" ? await pullMeta(env, acc) : p === "x" ? await pullX(env) : await pullTelegram(env);
    const days = await putDaily(env, r.daily, p);
    let items = 0, matched = 0;
    for (const [key, list] of Object.entries(r.items)) { items += await putItems(env, key, list); matched += await matchPosts(env, key); }
    await env.DB.prepare(`INSERT INTO social_accounts (platform, handle, ext_id, last_pull_at, last_ok_at, last_error) VALUES (?, ?, ?, ?, ?, NULL)
      ON CONFLICT (platform) DO UPDATE SET handle = COALESCE(excluded.handle, handle), last_pull_at = excluded.last_pull_at, last_ok_at = excluded.last_ok_at, last_error = NULL`)
      .bind(p, r.handle ?? null, r.ext_id ?? null, t, t).run();
    return { platform: p, ok: true, numbers: days, items, matched };
  } catch (e) {
    const msg = String((e as Error)?.message ?? e).slice(0, 300);
    const reconnect = (e as any).code === 190 || /invalid_grant|expired|revoked|Invalid OAuth/i.test(msg);
    await env.DB.prepare(`INSERT INTO social_accounts (platform, last_pull_at, last_error) VALUES (?, ?, ?)
      ON CONFLICT (platform) DO UPDATE SET last_pull_at = excluded.last_pull_at, last_error = excluded.last_error`)
      .bind(p, t, (reconnect ? "Needs connecting again: " : "") + msg).run();
    return { platform: p, ok: false, error: msg };
  }
}

/** The cron's part: the platform whose slot it is (IST "HH:MM"), if any. */
export function dueSocial(hm: string): Platform | null {
  return (Object.entries(PLATFORMS).find(([, v]) => v.slot === hm)?.[0] as Platform) ?? null;
}

// --- Connecting (OAuth) ------------------------------------------------------------------------------------------

export async function connectUrl(env: Env, s: Staff, p: Platform, reqUrl: URL) {
  if (!PLATFORMS[p].oauth) return bad(`${PLATFORMS[p].name} is set up with keys, not a sign-in.`);
  const gap = missing(env, p);
  if (gap.length) return bad(`Set these secrets first: ${gap.join(", ")}.`, 409);
  const e = envOf(env), state = await makeState(env, p, s.id), redirect = redirectUri(env, reqUrl, p);
  const url = p === "youtube"
    ? "https://accounts.google.com/o/oauth2/v2/auth?" + qs({ client_id: e.GOOGLE_OAUTH_CLIENT_ID, redirect_uri: redirect, response_type: "code",
      scope: GOOGLE_SCOPES.join(" "), access_type: "offline", prompt: "consent", include_granted_scopes: "true", state })
    : "https://www.facebook.com/v26.0/dialog/oauth?" + qs({ client_id: e.META_APP_ID, redirect_uri: redirect, response_type: "code", scope: META_SCOPES.join(","), state });
  return json({ url, redirect });
}

const page = (title: string, text: string, ok: boolean) => new Response(
  `<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>${title}</title>
<body style="font:16px system-ui;max-width:560px;margin:60px auto;padding:0 16px;color:#222"><h1 style="font-size:22px">${ok ? "✓ " : ""}${title}</h1><p>${text}</p>
<p><a href="/admin#social">Back to Admin → Social reach</a></p></body>`,
  { status: ok ? 200 : 400, headers: { "content-type": "text/html; charset=utf-8", "cache-control": "no-store", "x-frame-options": "DENY", "referrer-policy": "no-referrer",
    "content-security-policy": "default-src 'none'; style-src 'unsafe-inline'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'" } });
const esc = (s: string) => s.replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);

/** GET /admin/social/callback/<platform>: the platform sends the owner back here with a code; we keep a long-lived token. */
export async function socialCallback(req: Request, env: Env, p: string): Promise<Response> {
  if (!isPlatform(p) || !PLATFORMS[p].oauth) return page("Not found", "No such sign-in.", false);
  await ensureSocialSchema(env);
  const url = new URL(req.url), code = url.searchParams.get("code"), state = url.searchParams.get("state") ?? "";
  if (url.searchParams.get("error")) return page("Not connected", esc(url.searchParams.get("error_description") || url.searchParams.get("error") || "Cancelled") + ". Nothing was saved.", false);
  const staff = await checkState(env, p as Platform, state);
  if (!code || !staff) return page("Link expired", "That sign-in link is old or not from this admin. Press Connect again.", false);
  const e = envOf(env), redirect = redirectUri(env, url, p as Platform), t = nowIso();
  try {
    if (p === "youtube") {
      const tok = await getJson("https://oauth2.googleapis.com/token", { method: "POST", headers: { "content-type": "application/x-www-form-urlencoded" },
        body: qs({ code, client_id: e.GOOGLE_OAUTH_CLIENT_ID, client_secret: e.GOOGLE_OAUTH_CLIENT_SECRET, redirect_uri: redirect, grant_type: "authorization_code" }) });
      if (!tok.refresh_token) return page("Not connected", "Google didn't give a lasting key. Remove Aspiran's access at myaccount.google.com/permissions, then press Connect again.", false);
      const ch = (await getJson("https://www.googleapis.com/youtube/v3/channels?part=snippet&mine=true", { headers: { authorization: "Bearer " + tok.access_token } })).items?.[0];
      if (!ch) return page("No channel", "That Google account has no YouTube channel. Sign in with the account (or brand account) that owns Aspiran's channel.", false);
      await saveAccount(env, "youtube", { handle: ch.snippet?.customUrl || ch.snippet?.title, ext_id: ch.id, token: { refresh: tok.refresh_token }, by: staff, at: t });
      return page("YouTube connected", `Connected to ${esc(ch.snippet?.title ?? "the channel")}. Numbers come in every afternoon; press Pull now in Admin to see them today.`, true);
    }
    // Meta: code → short user token → long-lived user token → the Page's token (lasting, since it comes from a long-lived user token).
    const short = await getJson(`${GRAPH}/oauth/access_token?` + qs({ client_id: e.META_APP_ID, client_secret: e.META_APP_SECRET, redirect_uri: redirect, code }));
    const long = await getJson(`${GRAPH}/oauth/access_token?` + qs({ grant_type: "fb_exchange_token", client_id: e.META_APP_ID, client_secret: e.META_APP_SECRET, fb_exchange_token: short.access_token }));
    const pages = (await getJson(`${GRAPH}/me/accounts?fields=id,name,access_token,instagram_business_account{id,username}&limit=50&access_token=${encodeURIComponent(long.access_token)}`)).data ?? [];
    const pick = pages.find((x: any) => /aspiran/i.test(x.name) && x.instagram_business_account) ?? pages.find((x: any) => /aspiran/i.test(x.name)) ?? pages.find((x: any) => x.instagram_business_account) ?? pages[0];
    if (!pick) return page("No Page", "That Facebook login manages no Page. Sign in as an admin of Aspiran's Facebook Page, and tick the Page (and its Instagram) when asked.", false);
    const ig = pick.instagram_business_account;
    await saveAccount(env, "meta", { handle: pick.name, ext_id: pick.id, sub_id: ig?.id ?? null, sub_handle: ig?.username ?? null, token: { page_token: pick.access_token }, by: staff, at: t });
    return page("Facebook connected", `Connected to the Page ${esc(pick.name)}${ig ? ` and Instagram @${esc(ig.username)}` : ". No Instagram account is linked to this Page yet: link it in the Page's settings (Linked accounts), then press Connect again"}.`, true);
  } catch (err) {
    console.log("social connect", p, String(err));
    return page("Not connected", "The platform said: " + esc(String((err as Error).message).slice(0, 200)), false);
  }
}

async function saveAccount(env: Env, p: Platform, a: { handle: string | null; ext_id: string; sub_id?: string | null; sub_handle?: string | null; token: unknown; by: string; at: string }) {
  await env.DB.prepare(`INSERT INTO social_accounts (platform, handle, ext_id, sub_id, sub_handle, token_enc, connected_by, connected_at, last_error) VALUES (?, ?, ?, ?, ?, ?, ?, ?, NULL)
    ON CONFLICT (platform) DO UPDATE SET handle = excluded.handle, ext_id = excluded.ext_id, sub_id = excluded.sub_id, sub_handle = excluded.sub_handle,
      token_enc = excluded.token_enc, connected_by = excluded.connected_by, connected_at = excluded.connected_at, last_error = NULL`)
    .bind(p, a.handle, a.ext_id, a.sub_id ?? null, a.sub_handle ?? null, await seal(env, a.token), a.by, a.at).run();
}

// --- The admin page's data ---------------------------------------------------------------------------------------

export async function socialReport(env: Env, days: number, reqUrl: URL) {
  await ensureSocialSchema(env);
  const since = istDay(new Date(Date.now() - days * 864e5));
  const accs = (await env.DB.prepare("SELECT platform, handle, ext_id, sub_handle, connected_by, connected_at, last_pull_at, last_ok_at, last_error, token_enc IS NOT NULL AS connected FROM social_accounts").all<any>()).results ?? [];
  const byP = new Map(accs.map((a) => [a.platform, a]));
  const platforms = (Object.keys(PLATFORMS) as Platform[]).map((p) => {
    const a = byP.get(p) ?? {};
    return { id: p, name: PLATFORMS[p].name, slot: PLATFORMS[p].slot, oauth: PLATFORMS[p].oauth, missing: missing(env, p),
      redirect: PLATFORMS[p].oauth ? redirectUri(env, reqUrl, p) : null, connected: PLATFORMS[p].oauth ? !!a.connected : !missing(env, p).length,
      handle: a.handle ?? null, sub_handle: a.sub_handle ?? null, connected_at: a.connected_at ?? null, last_pull_at: a.last_pull_at ?? null,
      last_ok_at: a.last_ok_at ?? null, last_error: a.last_error ?? null };
  });
  const daily = (await env.DB.prepare("SELECT day, platform, metric, value FROM social_daily WHERE day >= ? ORDER BY day").bind(since).all<any>()).results ?? [];
  const items = (await env.DB.prepare(`SELECT i.*, p.title AS post_title, p.campaign AS post_campaign FROM social_items i LEFT JOIN mkt_posts p ON p.id = i.post_id
    WHERE COALESCE(i.published_at, i.fetched_at) >= ? ORDER BY COALESCE(i.published_at, i.fetched_at) DESC LIMIT 400`).bind(since).all<any>()).results ?? [];
  return { days, since, platforms, daily, items };
}

export async function disconnect(env: Env, p: Platform) {
  await ensureSocialSchema(env);
  await env.DB.prepare("UPDATE social_accounts SET token_enc = NULL, last_error = NULL WHERE platform = ?").bind(p).run();
  return json({ ok: true });
}

type Route = (method: string, re: RegExp, perm: string, fn: (ctx: { req: Request; env: Env; s: Staff; body: any; url: URL; m: RegExpMatchArray }) => Promise<Response>) => void;
export function socialRoutes(route: Route) {
  route("GET", /^social$/, "analytics", async ({ env, url, req }) => {
    const days = [7, 30, 90].includes(Number(url.searchParams.get("days"))) ? Number(url.searchParams.get("days")) : 30;
    return json(await socialReport(env, days, new URL(req.url)));
  });
  route("POST", /^social\/(youtube|meta|x|telegram)\/connect$/, "flags", async ({ env, s, m, req }) => { await ensureSocialSchema(env); return connectUrl(env, s, m[1] as Platform, new URL(req.url)); });
  route("POST", /^social\/(youtube|meta|x|telegram)\/pull$/, "campaigns", async ({ env, m }) => json(await pull(env, m[1] as Platform)));
  route("POST", /^social\/(youtube|meta)\/disconnect$/, "flags", async ({ env, m }) => disconnect(env, m[1] as Platform));
}

