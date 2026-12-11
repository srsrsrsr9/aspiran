// Campaigns (src/campaigns.ts, admin → Marketing → Campaigns and Results), against a running local server started with AUTH_MODE=dev:
//   npx wrangler dev --port 8790 --persist-to .wrangler-test --var EDITOR_TOKEN:<any> --var AUTH_MODE:dev
//   EDITOR_TOKEN=<same> BASE=http://127.0.0.1:8790 node test/campaigns.mjs
// Checks: loading the plan, making a post, the short link (click counted, previews not, tags kept), a website landing,
// a visit, a lead and a sign-up through the post's tags reaching the post after Count now, marking posted, numbers,
// "same post elsewhere", insights, and who may do what.
import assert from "node:assert/strict";

const BASE = process.env.BASE ?? "http://127.0.0.1:8787";
const TOKEN = process.env.EDITOR_TOKEN;
if (!TOKEN) throw new Error("Set EDITOR_TOKEN to the value in your .dev.vars");
const step = (name) => console.log("✓", name);
const rid = () => crypto.randomUUID().replace(/-/g, "");
const call = async (path, { method = "GET", body, token, headers = {} } = {}) => {
  const res = await fetch(BASE + path, { method, redirect: "manual", headers: { "content-type": "application/json", ...(token ? { authorization: "Bearer " + token } : {}), ...headers }, body: body ? JSON.stringify(body) : undefined });
  const text = await res.text();
  let data; try { data = JSON.parse(text); } catch { data = text; }
  return { status: res.status, data, location: res.headers.get("location") };
};
const post = (path, body, token) => call(path, { method: "POST", body, token });
const admin = (path, body) => call("/admin/api/" + path, { method: body ? "POST" : "GET", body, token: TOKEN });
const tag = rid().slice(0, 6);

assert.equal((await call("/admin/api/campaigns/posts")).status, 401);
step("Campaigns need a staff key");

let r = await admin("campaigns/plan", { from: 1, to: 3 });
assert.equal(r.status, 200, JSON.stringify(r.data));
assert.ok(r.data.planned > 5);
r = await admin("campaigns/plan", { from: 1, to: 3 });
assert.equal(r.data.added, 0);
r = await admin("campaigns/posts?from=2026-12-05&to=2026-12-07");
assert.ok(r.data.posts.some((p) => p.id === "d003-pyq-x" && p.body.includes("{link}") && p.short.endsWith("/go/d003-pyq-x")));
assert.ok(r.data.campaigns.some((c) => c.id === "pyq-monday"));
step("the plan's posts load once, with words, short links and campaigns");
{
  const ps = r.data.posts, byId = (id) => ps.find((p) => p.id === id);
  // WhatsApp Channel, X and Reddit link to the English website; Telegram stays on the Hindi one (Pooja, 7 Dec 2026).
  assert.equal(byId("d001-bio-x").target, "https://aspiran.in/", byId("d001-bio-x").target);
  assert.equal(byId("d001-bio-whatsapp").target, "https://aspiran.in/");
  assert.equal(byId("d001-bio-reddit").target, "https://aspiran.in/");
  assert.equal(byId("d001-bio-telegram").target, "https://aspiran.in/hi/");
  assert.equal(byId("d003-pyq-x").target, "https://aspiran.in/pyq/");
  assert.equal(byId("d003-pyq-x").site, "en");
  assert.equal(byId("d003-pyq-telegram").site, "hi");
}
step("WhatsApp, X and Reddit posts open the English website");

// Telegram gets one post a day; the Dispatch posts point at the ready trailer; Chai posts wait for the day's Chai.
r = await admin("campaigns/plan", { from: 1, to: 14 });
r = await admin("campaigns/posts?from=2026-12-05&to=2026-12-18");
const tgDays = {};
for (const p of r.data.posts.filter((p) => p.channel === "telegram" && p.created_by === "plan")) tgDays[p.due] = (tgDays[p.due] ?? 0) + 1;
assert.ok(Object.keys(tgDays).length >= 10 && Object.values(tgDays).every((n) => n === 1), JSON.stringify(tgDays));
const disp = r.data.posts.filter((p) => p.campaign === "dispatch" && p.notes);
assert.ok(disp.length && disp.every((p) => !/stitch oath/.test(p.notes)) && disp.some((p) => p.notes.includes("/dispatch/video/trailer.mp4")));
const chai = r.data.posts.find((p) => p.campaign === "aaj-ki-chai" && p.channel === "telegram");
assert.ok(chai && ["waiting", "filled"].includes(chai.fill), JSON.stringify(chai));
step("one Telegram post a day, the Dispatch trailer linked, Chai posts fill from the day's Chai");

// Pooja, 9 Dec: YouTube gets videos only, each with its video to download; LinkedIn every day; day 1 is Mon 7 Dec.
const yt = r.data.posts.filter((p) => p.channel === "youtube" && p.created_by === "plan" && p.format !== "bio");
assert.ok(yt.length && yt.every((p) => p.campaign === "on-camera" || /https:\/\/\S+\.mp4/.test(p.notes || "")), JSON.stringify(yt.filter((p) => !/\.mp4/.test(p.notes || "")).map((p) => p.id)));
assert.ok(!r.data.posts.some((p) => p.id === "d004-explainer-youtube" && /Five writs/.test(p.title)), "an explainer that isn't built is still planned");
for (const day of ["2026-12-10", "2026-12-11", "2026-12-12", "2026-12-13", "2026-12-14", "2026-12-15", "2026-12-16", "2026-12-17", "2026-12-18"])
  assert.ok(r.data.posts.some((p) => p.due === day && p.channel === "linkedin"), "no LinkedIn post on " + day);
assert.ok(r.data.posts.some((p) => p.id === "d007-rec-hello-youtube" && /Script:/.test(p.notes)));
assert.ok(r.data.posts.some((p) => p.due === "2026-12-09" && p.title.startsWith("Day 3 · ")));
step("YouTube videos only, with links; LinkedIn daily; videos to record; day 1 is 7 Dec");

// A new campaign and a post in it.
const cid = "test-" + tag;
r = await admin("campaigns", { id: cid, name: "Test " + tag, target: "https://aspiran.in/pyq/", isNew: true });
assert.equal(r.status, 200, JSON.stringify(r.data));
assert.equal((await admin("campaigns", { id: cid, name: "Again", isNew: true })).status, 400);
assert.equal((await admin("campaigns", { id: "Bad Name!", name: "x" })).status, 400);
r = await admin("campaigns/posts", { campaign: cid, channel: "x", format: "thread", title: "A thread " + tag, body: "Hello {link}", due: "2026-12-06" });
assert.equal(r.status, 200, JSON.stringify(r.data));
const pid = r.data.id;
assert.match(pid, /^1206-test-/);
assert.match(r.data.long, /utm_source=x&utm_medium=thread&utm_campaign=test-/);
step("a campaign and a post with its tagged link");

// The short link: a person's click counts, a link preview doesn't; both go to the tagged page.
r = await call("/go/" + pid, { headers: { "user-agent": "Mozilla/5.0 (Linux; Android 14) Chrome/120" } });
assert.equal(r.status, 302);
assert.ok(r.location.startsWith("https://aspiran.in/pyq/?utm_source=x&utm_medium=thread&utm_campaign=" + cid + "&utm_content=" + pid), r.location);
await call("/go/" + pid, { headers: { "user-agent": "WhatsApp/2.23.20.0" } });
r = await call("/go/no-such-post");
assert.equal(r.location, "https://aspiran.in/");
r = await call("/go/" + pid + "/hi", { headers: { "user-agent": "Mozilla/5.0 (Linux; Android 14) Chrome/120" } });
assert.ok(r.location.startsWith("https://aspiran.in/hi/pyq/?utm_source=x&utm_medium=thread&utm_campaign=" + cid + "&utm_content=" + pid), r.location);
r = await call("/go/d003-pyq-telegram/en", { headers: { "user-agent": "curl/8" } });
assert.ok(r.location.startsWith("https://aspiran.in/pyq/?"), r.location);
step("the short link forwards with the tags and counts a click (not a preview)");
step("/go/<post>/hi and /en open the same page in the other language");

// Website landing, then a visit, a lead and a sign-up carrying the post's tags.
assert.equal((await post("/web/land", { campaign: cid, content: pid, source: "x" })).data.counted, true);
assert.equal((await post("/web/land", { campaign: "made-up-" + tag, content: "x" })).data.ok, false);
const email = `cmp-${tag}@example.com`;
r = await post("/web/lead", { visitorId: "v-" + tag + "-cmp-1", details: {}, contact: email, consent: true, lang: "hi", source: "unlock/notes", utm: `x/thread/${cid}/${pid}` });
assert.equal(r.status, 200, JSON.stringify(r.data));
const install = rid(), hint = rid();
r = await post("/events", { installId: install, platform: "web", events: [{ name: "first_open", props: { source: "site:hero", referrer: `utm_source=site&utm_medium=hero&utm_campaign=${cid}&utm_content=${pid}` } }] });
assert.equal(r.data.kept, 1);
r = await post("/auth/session", { memberId: hint }, `dev:cmp-${tag}:${email}`);
assert.equal(r.status, 200, JSON.stringify(r.data));
await post("/events", { installId: install, memberId: r.data.memberId, events: [{ name: "app_open" }] }, `dev:cmp-${tag}:${email}`);
assert.equal((await admin("marketing/refresh", {})).status, 200);
r = await admin("campaigns/posts?from=2026-12-01&to=2026-12-10&campaign=" + cid);
const mine = r.data.posts.find((p) => p.id === pid);
assert.deepEqual({ click: mine.results.click, land: mine.results.land, visit: mine.results.visit, lead: mine.results.lead, signup: mine.results.signup },
  { click: 2, land: 1, visit: 1, lead: 1, signup: 1 }, JSON.stringify(mine.results)); // two clicks: /go/<post> and /go/<post>/hi
step("click, landing, app visit, contact and sign-up all count for the post");

// Posted, numbers, a copy elsewhere, and the results page.
assert.equal((await admin(`campaigns/posts/${pid}/mark`, { status: "posted", post_url: "https://x.com/aspiran/status/1" })).status, 200);
assert.equal((await admin(`campaigns/posts/${pid}/numbers`, { views: 1200, likes: 40, shares: "", comments: 3, followers: 5 })).status, 200);
assert.equal((await admin(`campaigns/posts/${pid}/numbers`, { views: -4 })).status, 400);
assert.equal((await admin("campaigns/posts", { id: pid, campaign: cid, channel: "telegram", format: "thread", title: "x" })).status, 400);
assert.equal((await admin(`campaigns/posts/${pid}/delete`, {})).status, 400);
r = await admin(`campaigns/posts/${pid}/copy`, { channel: "linkedin", format: "post" });
assert.equal(r.status, 200, JSON.stringify(r.data));
assert.match(r.data.id, /linkedin$/);
assert.equal((await admin(`campaigns/posts/${r.data.id}/delete`, {})).status, 200);
r = await admin("campaigns/insights?days=7");
assert.equal(r.status, 200, JSON.stringify(r.data));
const row = r.data.posts.find((p) => p.id === pid);
assert.equal(row.signup, 1); assert.equal(row.views, 1200);
assert.ok(r.data.kpis.posts >= 1 && r.data.kpis.signup >= 1);
assert.ok(r.data.insights.length >= 1 && r.data.insights.every((i) => i.title && i.text));
assert.ok(r.data.timeline.some((t) => t.posted.some((p) => p.id === pid)));
step("posted, numbers, a copy elsewhere, and Results with insights");
console.log("campaigns: all passed");
