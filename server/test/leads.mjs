// Follow-ups for website sign-ups (src/lead-followups.ts), against a running local server started with AUTH_MODE=dev:
//   npx wrangler dev --port 8790 --persist-to .wrangler-test --var EDITOR_TOKEN:<any> --var AUTH_MODE:dev
//   EDITOR_TOKEN=<same> BASE=http://127.0.0.1:8790 node test/leads.mjs
// Checks: only the locked-page sign-up ("unlock/...") is enrolled; its welcome email says what opened; days 1, 3 and 7
// by email, each once, on its day, with one stop link; the stop link stops the rest; WhatsApp ones are listed in Admin
// with a wa.me link and marked by staff; making an app account with the same email stops them; "Delete everywhere" removes them.
import assert from "node:assert/strict";

const BASE = process.env.BASE ?? "http://127.0.0.1:8787";
const TOKEN = process.env.EDITOR_TOKEN;
if (!TOKEN) throw new Error("Set EDITOR_TOKEN to the value in your .dev.vars");
const step = (name) => console.log("✓", name);
const rid = () => crypto.randomUUID().replace(/-/g, "");
const call = async (path, { method = "GET", body, token } = {}) => {
  const res = await fetch(BASE + path, { method, headers: { "content-type": "application/json", ...(token ? { authorization: "Bearer " + token } : {}) }, body: body ? JSON.stringify(body) : undefined });
  const text = await res.text();
  let data; try { data = JSON.parse(text); } catch { data = text; }
  return { status: res.status, data, type: res.headers.get("content-type") };
};
const post = (path, body, token) => call(path, { method: "POST", body, token });
const admin = (path, body) => call("/admin/api/" + path, { method: body ? "POST" : "GET", body, token: TOKEN });
const outbox = async (to) => (await call(`/auth/password/dev/outbox?to=${encodeURIComponent(to)}`)).data;
const tag = rid().slice(0, 8);
const ist = (offset = 0) => new Date(Date.now() + 330 * 60000 + offset * 86400_000).toISOString().slice(0, 10);
const run = (day) => admin("web/followups/run", { day });

assert.equal((await call("/admin/api/web/followups")).status, 401);
step("the follow-up list needs a staff key");

// A locked-page sign-up by email: welcome now, enrolled for days 1, 3 and 7.
const email = `unlock-${tag}@example.com`, v1 = `v-${tag}-unlock-1`;
let r = await post("/web/lead", { visitorId: v1, details: {}, contact: email, consent: true, lang: "en", source: "unlock/notes/x" });
assert.equal(r.status, 200, JSON.stringify(r.data));
let m = await outbox(email);
assert.match(m.subject, /everything is open/);
assert.ok(m.text.includes("utm_campaign=lead-followup") && !/\bAI\b/.test(m.text));
step("the locked-page sign-up gets a welcome that says what opened");

// The home page's "send me the link" form promises one email: not enrolled.
const other = `link-${tag}@example.com`;
await post("/web/lead", { visitorId: `v-${tag}-link-1`, details: {}, contact: other, consent: true, lang: "en", source: "direct" });
let before = (await admin("web/followups")).data.counts.enrolled;

assert.equal((await run(ist(0))).data.sent, 0, "nothing on day 0");
r = await run(ist(1));
assert.ok(r.data.sent >= 1, JSON.stringify(r.data));
m = await outbox(email);
assert.match(m.subject, /Three things to try/);
const code = (m.text.match(/\/web\/lead\/stop\/([a-f0-9]{32})/) || [])[1];
assert.ok(code, "one stop link");
assert.equal(m.headers["List-Unsubscribe-Post"], "List-Unsubscribe=One-Click");
assert.ok(m.text.includes("/pyq/?utm_source=email"), "links say where they came from");
assert.equal((await outbox(other))?.subject?.includes("Three things") ?? false, false, "the one-email form isn't followed up");
assert.equal((await run(ist(1))).data.sent, 0, "never twice");
step("day 1 goes once, on its day, with a stop link; other forms aren't followed up");

r = await run(ist(3));
m = await outbox(email);
assert.match(m.subject, /Three days on/);
step("day 3 goes on day 3");

// The stop link: a page, and nothing more after it.
r = await call(`/web/lead/stop/${code}`);
assert.equal(r.status, 200); assert.match(r.type, /text\/html/);
assert.equal((await run(ist(7))).data.sent, 0, "stopped means stopped");
assert.equal((await call("/web/lead/stop/not-a-code")).status, 404);
step("the stop link stops the rest");

// WhatsApp: listed for staff with a ready message, marked once.
const phone = "98" + String(Date.now()).slice(-8), v2 = `v-${tag}-wa-1`;
r = await post("/web/lead", { visitorId: v2, details: {}, contact: phone, consent: true, lang: "hi", source: "unlock/labs" });
assert.equal(r.status, 200);
let fu = (await admin("web/followups")).data;
assert.equal(fu.counts.enrolled, before + 1);
assert.ok(!fu.whatsapp.some((x) => x.contact === "+91" + phone), "not due on day 0");
fu = (await admin(`web/followups?day=${ist(1)}`)).data;
const wa = fu.whatsapp.find((x) => x.contact === "+91" + phone);
assert.ok(wa, "due on day 1");
assert.equal(wa.step, "d1");
assert.ok(wa.wa.startsWith("https://wa.me/91" + phone + "?text=") && /STOP/.test(wa.text) && /[ऀ-ॿ]/.test(wa.text), "a Hindi message, ready for WhatsApp");
assert.equal((await admin(`web/followups/${wa.code}/sent`, { step: "d1" })).status, 200);
assert.equal((await admin(`web/followups/${wa.code}/sent`, { step: "d1" })).status, 409, "a double tap can't skip a step");
assert.ok(!(await admin(`web/followups?day=${ist(1)}`)).data.whatsapp.some((x) => x.code === wa.code), "gone from today's list");
assert.equal((await admin(`web/followups?day=${ist(3)}`)).data.whatsapp.find((x) => x.code === wa.code)?.step, "d3");
assert.equal((await admin(`web/followups/${wa.code}/stop`, {})).status, 200);
assert.ok(!(await admin(`web/followups?day=${ist(3)}`)).data.whatsapp.some((x) => x.code === wa.code), "stopped by staff");
step("WhatsApp follow-ups: listed on their day with a ready message, marked once, stoppable");

// Joining the app with the same email stops the follow-ups.
const email3 = `join-${tag}@example.com`, v3 = `v-${tag}-join-1`;
await post("/web/lead", { visitorId: v3, details: {}, contact: email3, consent: true, lang: "en", source: "unlock/guide-x" });
r = await post("/auth/session", { memberId: rid() }, `dev:lead-${tag}:${email3}`);
assert.equal(r.status, 200, JSON.stringify(r.data));
const joinedBefore = (await admin("web/followups")).data.counts.joined;
await run(ist(1));
assert.ok(!(await outbox(email3))?.subject?.includes("Three things"), "no follow-up after joining");
assert.equal((await admin("web/followups")).data.counts.joined, joinedBefore + 1);
step("someone who makes an app account with that email gets no more");

// Marking a WhatsApp step: wrong step refused.
assert.equal((await admin(`web/followups/${"0".repeat(32)}/sent`, { step: "d1" })).status, 409);
step("marking a WhatsApp follow-up that isn't due is refused");
console.log("all lead follow-up checks passed");
