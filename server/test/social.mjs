// Social reach (src/social.ts, admin → Marketing → Social reach), against a running local server that talks to this
// suite's stand-in for the platforms on BASE's port + 1 (Telegram's bot API and public preview, and X's API):
//   npx wrangler dev --port 8790 --persist-to .wrangler-test --var EDITOR_TOKEN:<any> --var AUTH_MODE:dev \
//     --var SOCIAL_TOKEN_KEY:local-test --var GOOGLE_OAUTH_CLIENT_ID:local-client --var GOOGLE_OAUTH_CLIENT_SECRET:local-secret \
//     --var TELEGRAM_BOT_TOKEN:local-test-bot --var TELEGRAM_API_BASE:http://127.0.0.1:8791 --var TELEGRAM_PREVIEW_BASE:http://127.0.0.1:8791 \
//     --var X_API_KEY:ck --var X_API_SECRET:cs --var X_ACCESS_TOKEN:at --var X_ACCESS_SECRET:as --var X_API_BASE:http://127.0.0.1:8791
//   EDITOR_TOKEN=<same> BASE=http://127.0.0.1:8790 node test/social.mjs
// Checks: staff key needed; the platform list says what each still needs; Connect gives a Google sign-in link with a
// signed state, and the return page refuses a made-up or tampered state; X is read with a correct OAuth 1.0a signature;
// Telegram's member count and per-post views come in; a Campaigns post whose saved link points at a pulled post gets
// its views filled in; Facebook/Instagram without app keys is skipped, not an error; and who may do what.
import assert from "node:assert/strict";
import { createServer } from "node:http";
import { createHmac } from "node:crypto";

const BASE = process.env.BASE ?? "http://127.0.0.1:8787";
const TOKEN = process.env.EDITOR_TOKEN;
if (!TOKEN) throw new Error("Set EDITOR_TOKEN to the value in your .dev.vars");
const step = (name) => console.log("✓", name);
const tag = crypto.randomUUID().slice(0, 6);
const call = async (path, { method = "GET", body, token } = {}) => {
  const res = await fetch(BASE + path, { method, redirect: "manual", headers: { "content-type": "application/json", ...(token ? { authorization: "Bearer " + token } : {}) }, body: body ? JSON.stringify(body) : undefined });
  const text = await res.text();
  let data; try { data = JSON.parse(text); } catch { data = text; }
  return { status: res.status, data };
};
const admin = (path, body) => call("/admin/api/" + path, { method: body ? "POST" : "GET", body, token: TOKEN });

// --- The stand-in for the platforms -------------------------------------------------------------------------------
const pct = (s) => encodeURIComponent(s).replace(/[!'()*]/g, (c) => "%" + c.charCodeAt(0).toString(16).toUpperCase());
let xSigned = 0, xBad = 0;
function xSignatureOk(req, url) {
  const h = req.headers.authorization ?? "";
  if (!h.startsWith("OAuth ")) return false;
  const o = Object.fromEntries([...h.slice(6).matchAll(/([a-z_]+)="([^"]*)"/g)].map((m) => [decodeURIComponent(m[1]), decodeURIComponent(m[2])]));
  const sig = o.oauth_signature; delete o.oauth_signature;
  if (o.oauth_consumer_key !== "ck" || o.oauth_token !== "at") return false;
  // The base string uses the public address the server signed for, whatever host it really reached.
  const signedUrl = "http://127.0.0.1:" + PORT + url.pathname;
  const params = [...Object.entries(o), ...url.searchParams.entries()].map(([k, v]) => [pct(k), pct(v)]).sort((a, b) => (a[0] === b[0] ? (a[1] < b[1] ? -1 : 1) : a[0] < b[0] ? -1 : 1));
  const base = ["GET", pct(signedUrl), pct(params.map(([k, v]) => `${k}=${v}`).join("&"))].join("&");
  return createHmac("sha1", `${pct("cs")}&${pct("as")}`).update(base).digest("base64") === sig;
}
const channel = "aspirantest";
const preview = `<html><body>
<div class="tgme_widget_message_wrap js-widget_message_wrap"><div class="tgme_widget_message" data-post="${channel}/11"><div class="tgme_widget_message_text js-message_text" dir="auto">Chai, 6 Dec<br/>Second line</div><span class="tgme_widget_message_views">1.2K</span><time datetime="2026-12-06T02:00:00+00:00" class="time">07:30</time></div></div>
<div class="tgme_widget_message_wrap js-widget_message_wrap"><div class="tgme_widget_message" data-post="${channel}/12"><div class="tgme_widget_message_text js-message_text" dir="auto">Chai, 7 Dec &amp; a PYQ</div><span class="tgme_widget_message_views">845</span><time datetime="2026-12-07T02:00:00+00:00" class="time">07:30</time></div></div>
<div class="tgme_widget_message_wrap js-widget_message_wrap"><div class="tgme_widget_message" data-post="someoneelse/5"><span class="tgme_widget_message_views">9M</span></div></div>
</body></html>`;
const PORT = Number(new URL(BASE).port) + 1;
const stand = createServer((req, res) => {
  const url = new URL(req.url, "http://x");
  const send = (code, body, type = "application/json") => { res.writeHead(code, { "content-type": type }); res.end(typeof body === "string" ? body : JSON.stringify(body)); };
  if (url.pathname === "/botlocal-test-bot/getChatMemberCount") return send(200, { ok: true, result: 321 });
  if (url.pathname === `/s/${channel}`) return send(200, preview, "text/html");
  if (url.pathname.startsWith("/2/")) {
    if (!xSignatureOk(req, url)) { xBad++; return send(401, { title: "Unauthorized", detail: "bad signature" }); }
    xSigned++;
    if (url.pathname === "/2/users/me") return send(200, { data: { id: "42", username: "aspiran_in", public_metrics: { followers_count: 77, tweet_count: 9 } } });
    if (url.pathname === "/2/users/42/tweets") {
      if (url.searchParams.get("tweet.fields")?.includes("non_public_metrics")) return send(403, { title: "Forbidden" }); // falls back to public numbers
      return send(200, { data: [{ id: "1990000000000000001", text: "A thread " + tag + "\nmore", created_at: "2026-12-07T05:00:00.000Z",
        public_metrics: { impression_count: 5400, like_count: 31, reply_count: 4, retweet_count: 6, quote_count: 1, bookmark_count: 2 } }] });
    }
  }
  send(404, { error: "no" });
});
await new Promise((ok) => stand.listen(PORT, "127.0.0.1", ok));

try {
  assert.equal((await call("/admin/api/social")).status, 401);
  step("Social reach needs a staff key");

  let r = await admin("social");
  assert.equal(r.status, 200, JSON.stringify(r.data));
  const P = Object.fromEntries(r.data.platforms.map((p) => [p.id, p]));
  assert.deepEqual(Object.keys(P).sort(), ["meta", "telegram", "x", "youtube"]);
  assert.deepEqual(P.meta.missing, ["META_APP_ID", "META_APP_SECRET"]);
  assert.equal(P.youtube.missing.length, 0);
  assert.equal(P.youtube.connected, false);
  assert.ok(P.youtube.redirect.endsWith("/admin/social/callback/youtube"));
  assert.equal(P.x.connected, true);
  step("the platform list says what each one still needs, with the sign-in return address");

  // Connect: Google's sign-in, read-only scopes, offline access, a signed state.
  r = await admin("social/youtube/connect", {});
  assert.equal(r.status, 200, JSON.stringify(r.data));
  const g = new URL(r.data.url);
  assert.equal(g.host, "accounts.google.com");
  assert.equal(g.searchParams.get("access_type"), "offline");
  assert.ok(g.searchParams.get("scope").includes("yt-analytics.readonly") && !/\/youtube( |$)/.test(g.searchParams.get("scope")));
  const state = g.searchParams.get("state");
  assert.equal((await admin("social/meta/connect", {})).status, 409);
  step("Connect gives Google's read-only sign-in; Meta waits for its app keys");

  r = await call("/admin/social/callback/youtube?code=abc&state=" + encodeURIComponent(state.slice(0, -2) + "xx"));
  assert.equal(r.status, 400); assert.ok(String(r.data).includes("Link expired"));
  r = await call("/admin/social/callback/youtube?code=abc&state=youtube.eA.9999999999999.forged");
  assert.equal(r.status, 400);
  r = await call("/admin/social/callback/youtube?error=access_denied&state=" + encodeURIComponent(state));
  assert.equal(r.status, 400); assert.ok(String(r.data).includes("Nothing was saved"));
  step("the return page refuses a tampered or made-up state, and a cancel saves nothing");

  // Telegram: save the channel, put a Campaigns post with a link to message 12, pull.
  assert.equal((await admin("posts/settings", { telegramChat: "@" + channel })).status, 200);
  const cid = "soc-" + tag;
  assert.equal((await admin("campaigns", { id: cid, name: "Social " + tag, target: "https://aspiran.in/pyq/", isNew: true })).status, 200);
  r = await admin("campaigns/posts", { campaign: cid, channel: "telegram", format: "post", title: "Chai " + tag, body: "{link}", due: "2026-12-07" });
  assert.equal(r.status, 200, JSON.stringify(r.data));
  const tgPost = r.data.id ?? r.data.post?.id;
  assert.equal((await admin(`campaigns/posts/${tgPost}/mark`, { status: "posted", post_url: `https://t.me/${channel}/12` })).status, 200);
  r = await admin("social/telegram/pull", {});
  assert.equal(r.status, 200); assert.equal(r.data.ok, true, JSON.stringify(r.data));
  assert.equal(r.data.items, 2); assert.equal(r.data.matched, 1);
  step("Telegram: members and views per channel post (another channel's post left out), one matched to Campaigns");

  // X: a signed read of the account and its posts; non-public numbers refused, so public ones are used.
  r = await admin("campaigns/posts", { campaign: cid, channel: "x", format: "thread", title: "X " + tag, body: "{link}", due: "2026-12-07" });
  const xPost = r.data.id ?? r.data.post?.id;
  assert.equal((await admin(`campaigns/posts/${xPost}/mark`, { status: "posted", post_url: "https://twitter.com/aspiran_in/status/1990000000000000001?s=20" })).status, 200);
  r = await admin("social/x/pull", {});
  assert.equal(r.data.ok, true, JSON.stringify(r.data));
  assert.ok(xSigned >= 2 && xBad === 0, `signed ${xSigned}, refused ${xBad}`);
  assert.equal(r.data.matched, 1);
  step("X: every call carries a correct OAuth 1.0a signature; the post matched from a twitter.com link");

  r = await admin("social/meta/pull", {});
  assert.ok(r.data.skipped?.startsWith("not set up"));
  r = await admin("social/youtube/pull", {});
  assert.equal(r.data.skipped, "not connected");
  step("platforms not set up or not connected are skipped, not failed");

  r = await admin("social?days=30");
  const items = r.data.items;
  const t12 = items.find((i) => i.platform === "telegram" && i.ext_id === `${channel}/12`);
  assert.equal(t12.views, 845); assert.equal(t12.title, "Chai, 7 Dec & a PYQ"); assert.equal(t12.post_id, tgPost);
  assert.equal(items.find((i) => i.ext_id === `${channel}/11`).views, 1200);
  const x1 = items.find((i) => i.platform === "x");
  assert.equal(x1.views, 5400); assert.equal(x1.shares, 7);
  const daily = r.data.daily;
  assert.ok(daily.some((d) => d.platform === "telegram" && d.metric === "followers" && d.value === 321));
  assert.ok(daily.some((d) => d.platform === "x" && d.metric === "followers" && d.value === 77));
  const T = Object.fromEntries(r.data.platforms.map((p) => [p.id, p]));
  assert.ok(T.telegram.last_ok_at && !T.telegram.last_error); assert.equal(T.telegram.handle, "@" + channel);
  step("the page shows followers by day and each post's numbers, with its Campaigns post");

  r = await admin("campaigns/posts?from=2026-12-01&to=2026-12-10&campaign=" + cid);
  const list = r.data.posts ?? r.data;
  assert.equal(list.find((p) => p.id === tgPost).views, 845);
  assert.equal(list.find((p) => p.id === xPost).views, 5400);
  assert.equal(list.find((p) => p.id === xPost).likes, 31);
  step("the Campaigns posts got their views and likes filled in (Results uses them)");

  // Who may do what: a marketer can pull and read, not connect accounts.
  r = await admin("staff", { name: "Mkt " + tag, roles: ["marketer"] });
  const mkey = r.data.key;
  if (mkey) {
    const m = (path, body) => call("/admin/api/" + path, { method: body ? "POST" : "GET", body, token: mkey });
    assert.equal((await m("social")).status, 200);
    assert.equal((await m("social/telegram/pull", {})).status, 200);
    assert.equal((await m("social/youtube/connect", {})).status, 403);
    step("a marketer reads and pulls, but only the owner connects accounts");
  } else console.log("· skipped the role check (no staff key returned)");
} finally {
  stand.close();
}
console.log("social: all good");
