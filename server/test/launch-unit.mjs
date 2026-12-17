// Launch checks that need the live settings (AUTH_MODE=firebase), Google's answers or the cron, which a local server
// can't give. The real server code, bundled, on an in-memory database. Run by payments.mjs, or: node test/launch-unit.mjs
import assert from "node:assert/strict";
import { createHash, generateKeyPairSync } from "node:crypto";
import { readFileSync, readdirSync } from "node:fs";
import { DatabaseSync } from "node:sqlite";
import { build } from "esbuild";
const step = (n) => console.log("✓", n);
const out = await build({ stdin: { contents: `export * as play from "./src/play"; export * as alerts from "./src/alerts"; export * as plus from "./src/plus"; export * as usage from "./src/usage-watch";
  export * as shared from "./src/shared"; export * as staff from "./src/staff"; export { default as worker } from "./src/index";`, resolveDir: new URL("..", import.meta.url).pathname, loader: "ts" },
  bundle: true, format: "esm", write: false, logLevel: "silent", loader: { ".html": "text", ".txt": "text", ".md": "text" },
  plugins: [{ name: "cf", setup(b) {
    b.onResolve({ filter: /^cloudflare:/ }, () => ({ path: "cf", namespace: "cf" }));
    b.onLoad({ filter: /.*/, namespace: "cf" }, () => ({ contents: "export class DurableObject { constructor(ctx, env) { this.ctx = ctx; this.env = env; } }" }));
  } }] });
const { play, alerts, plus, usage, shared, staff, worker } = await import("data:text/javascript;base64," + Buffer.from(out.outputFiles[0].contents).toString("base64"));

const sql = new DatabaseSync(":memory:");
const stmt = (q, binds = []) => ({
  bind: (...b) => stmt(q, b.map((x) => (x === undefined ? null : typeof x === "boolean" ? +x : x))),
  run: async () => { const r = sql.prepare(q).run(...binds); return { meta: { changes: Number(r.changes) }, results: [] }; },
  first: async (col) => { const r = sql.prepare(q).get(...binds); return r ? (col ? r[col] : r) : null; },
  all: async () => ({ results: sql.prepare(q).all(...binds), meta: {} }),
});
const DB = { prepare: (q) => stmt(q), batch: async (list) => {
  sql.exec("BEGIN");
  try { const r = []; for (const s of list) r.push(await s.run()); sql.exec("COMMIT"); return r; } catch (e) { sql.exec("ROLLBACK"); throw e; }
} };
const key = generateKeyPairSync("rsa", { modulusLength: 2048 }).privateKey.export({ type: "pkcs8", format: "pem" });
const env = { DB, AUTH_MODE: "firebase", PLAY_SERVICE_ACCOUNT_JSON: JSON.stringify({ client_email: "test@example.test", private_key: key }),
  RESEND_API_KEY: "test", MAIL_FROM: "Aspiran <x@example.test>", SUPPORT_CONTACT: "owner@example.test" };
sql.exec(readFileSync(new URL("../schema.sql", import.meta.url), "utf8"));
for (const f of readdirSync(new URL("../migrations", import.meta.url)).filter((x) => x.endsWith(".sql")).sort()) try { sql.exec(readFileSync(new URL("../migrations/" + f, import.meta.url), "utf8")); } catch {}
await staff.ensureSchema(env);
await staff.setSetting(env, "flags", { ...staff.DEFAULT_FLAGS, plus: true, play_billing: true }, "test");

const realFetch = globalThis.fetch;
let google = {}, voided = [], mails = [], mailOk = true, cf = { r: 0, w: 0 }, cfAuth = "";
globalThis.fetch = async (u, o) => {
  const url = String(u), ok = (b, status = 200) => new Response(JSON.stringify(b), { status });
  if (url.includes("oauth2")) return ok({ access_token: "t", expires_in: 3600 });
  if (url.includes("voidedpurchases")) return ok({ voidedPurchases: voided });
  if (url.includes("/purchases/products/")) return ok(google);
  if (url.includes("/graphql")) { if (cf === "fail") return ok({ errors: [{ message: "unknown field" }] }); cfAuth = o.headers.authorization;
    return ok({ data: { viewer: { accounts: [{ d1: [{ sum: { rowsRead: cf.r, rowsWritten: 10 } }], w: [{ sum: { requests: cf.w } }, { sum: { requests: 1 } }], o: [] }] } } }); }
  if (url.includes("resend.com")) { if (mailOk) mails.push(JSON.parse(o.body)); return ok({}, mailOk ? 200 : 500); }
  throw new Error("unexpected call " + url);
};
try {
  const id = (n) => "member-" + String(n).padStart(12, "0"), token = (n) => "token-" + String(n).padStart(24, "0");
  const verify = async (m, t) => { const r = await play.playRoute(new Request("http://x/plus/play/verify", { method: "POST", body: JSON.stringify({ memberId: m, purchaseToken: t, productId: "plus_yearly" }) }), env, "/plus/play/verify"); return { ...(await r.json()), status: r.status }; };
  const days = async (m) => { const e = await plus.endsAt(env, m); return e ? (Date.parse(e) - Date.now()) / 86400_000 : 0; };
  const near = (a, b) => Math.abs(a - b) < 0.05;

  google = { purchaseState: 0, purchaseType: 0 };
  assert.equal((await verify(id(1), token(1))).status, 200);
  assert.ok(near(await days(id(1)), 1), "a license tester's purchase gives one day on the live server");
  google = { purchaseState: 2 }; await verify(id(2), token(2)); assert.equal(await days(id(2)), 0, "pending grants nothing");
  google = { purchaseState: 1 }; assert.equal((await verify(id(2), token(2))).status, 409);
  google = { purchaseState: 0, obfuscatedExternalAccountId: createHash("sha256").update(id(9)).digest("hex") };
  assert.equal((await verify(id(2), token(2))).status, 409, "bought for another account");
  google = { purchaseState: 0 };
  await verify(id(2), token(2)); await verify(id(2), token(2));
  assert.ok(near(await days(id(2)), 365), "a token grants its year once");
  assert.equal((await verify(id(3), token(2))).status, 409, "and to one member only");
  await verify(id(2), token(3));
  assert.ok(near(await days(id(2)), 730));
  const evs = (m) => sql.prepare("SELECT name FROM events WHERE member_id = ? AND name IN ('paid', 'paid_test') ORDER BY id").all(m).map((r) => r.name);
  assert.deepEqual(evs(id(1)), ["paid_test"], "a license tester's purchase is never counted as a sale");
  assert.deepEqual(evs(id(2)), ["paid", "paid"], "real purchases are");
  step("Play: tester purchase is one day on live; pending, cancelled and borrowed purchases give nothing; one token, one year; tests aren't sales");

  // The database fails half way: neither the purchase record nor Plus is kept, and the app's retry gets the year.
  const real = DB.batch; DB.batch = async (l) => real([...l, stmt("INSERT INTO no_such_table VALUES (1)")]);
  await assert.rejects(verify(id(4), token(4)));
  DB.batch = real;
  assert.equal(await days(id(4)), 0);
  await verify(id(4), token(4));
  assert.ok(near(await days(id(4)), 365), "the retry grants it");
  step("a payment that failed half way is granted in full on the next try");

  voided = [{ purchaseToken: token(2) }];
  assert.equal((await play.playVoided(env)).ended, 1); await play.playVoided(env);
  assert.ok(near(await days(id(2)), 365), "only the refunded year goes");
  assert.equal((await verify(id(2), token(2))).status, 409, "a refunded purchase is never granted again");
  step("a Play refund takes back its own year, once");

  const pr = async (path, body) => (await plus.plusRoute(new Request("http://x" + path, { method: "POST", body: JSON.stringify(body) }), env, path, new URL("http://x" + path))).status;
  assert.equal(await pr("/plus/purchase", { memberId: id(5), testMode: true, plan: "yearly" }), 503);
  assert.equal(await pr("/plus/gift", { memberId: id(5), testMode: true, plan: "yearly" }), 400);
  assert.equal(await days(id(5)), 0);
  step("on the live server a missing payment key never means free Plus or free gifts");

  // Mail to the owner: counts only, when something new is waiting, and again next time if it couldn't be sent.
  const report = (kind) => sql.prepare("INSERT INTO reports (kind, pod_id, message_id, author, member_id, text, reason, created_at) VALUES (?, 'p', 'm', 'Asha', 'member-secret', 'private words', 'r', ?)").run(kind, new Date().toISOString());
  report("distress"); await alerts.opsAlerts(env); assert.equal(mails.length, 0, "old alerts don't go out on the first run");
  report("distress"); mailOk = false; await alerts.opsAlerts(env); mailOk = true;
  await alerts.opsAlerts(env); await alerts.opsAlerts(env);
  assert.equal(mails.length, 1, "a failed mail is tried again, then not repeated");
  assert.match(mails[0].subject, /care alert/);
  assert.ok(!/Asha|member-secret|private words/.test(JSON.stringify(mails)), "never a name, an id or a word anyone wrote");
  report("report"); await alerts.opsAlerts(env); assert.equal(mails.length, 2);
  await staff.setSetting(env, "llm", { ...staff.DEFAULT_LLM, dailyCallCap: 0 }, "test");
  await alerts.opsAlerts(env); await alerts.opsAlerts(env); assert.equal(mails.length, 3, "the model cap is mailed once a day");
  assert.deepEqual(await alerts.opsAlerts({ ...env, RESEND_API_KEY: "" }), [], "no mail set up: nothing");
  step("operations mail: new care alerts, reports and the used-up cap, without a word of content");

  // Cloudflare free-plan watch: once at 60% and once at 85% of a limit each day; a broken read is mailed once a day.
  const D = "2026-12-02", U = (r, w = 0) => ({ workers: w, d1Read: r, d1Write: 0, rooms: 0 });
  let s0 = usage.usageLines(U(0), usage.USAGE_START, D);
  assert.match(s0.lines[0], /usage check is working/); assert.equal(usage.usageLines(U(0), s0.next, D).lines.length, 0, "said once");
  let s1 = usage.usageLines(U(3_100_000), s0.next, D);
  assert.match(s1.lines[0], /database rows read: 3.1 million of 5 million today \(62%\).*Workers Paid/);
  assert.equal(usage.usageLines(U(3_500_000), s1.next, D).lines.length, 0, "60% only once a day");
  const s2 = usage.usageLines(U(4_300_000, 90_000), s1.next, D);
  assert.equal(s2.lines.length, 1); assert.match(s2.lines[0], /app and website requests: 90,000 of 1,00,000 today \(90%\).*rows read: 4.3 million.*86%/);
  assert.equal(usage.usageLines(U(3_100_000), s2.next, "2026-12-03").lines.length, 1, "a new day starts again");
  const e1 = usage.usageLines("Cloudflare answered 200: unknown field", s0.next, D);
  assert.match(e1.lines[0], /couldn't read/); assert.equal(usage.usageLines("x", e1.next, D).lines.length, 0);
  const at = new Date(D + "T10:00:00Z");
  assert.equal(await usage.readUsage({}, at), "CF_ACCOUNT_ID is missing");
  const cenv = { CF_ACCOUNT_ID: "a".repeat(32), CF_ANALYTICS_TOKEN: "tok" };
  cf = { r: 123, w: 5 }; assert.deepEqual(await usage.readUsage(cenv, at), { workers: 6, d1Read: 123, d1Write: 10, rooms: 0 }); assert.equal(cfAuth, "Bearer tok");
  cf = "fail"; assert.match(await usage.readUsage(cenv, at), /unknown field/);
  // Through the operations mail: nothing without the token or once on the paid plan; the 60% mail goes once.
  const n0 = mails.length; cf = { r: 0, w: 0 };
  await alerts.opsAlerts({ ...env, ...cenv, WORKERS_PLAN: "paid" }); assert.equal(mails.length, n0, "paid plan: no check");
  await alerts.opsAlerts({ ...env, ...cenv }); assert.match(mails.at(-1).text, /usage check is working/);
  cf = { r: 3_200_000, w: 0 }; await alerts.opsAlerts({ ...env, ...cenv }); await alerts.opsAlerts({ ...env, ...cenv });
  assert.equal(mails.length, n0 + 2); assert.match(mails.at(-1).text, /64%/);
  step("free-plan watch: one mail at 60% and at 85% of a Cloudflare limit, a broken read said once a day, quiet on the paid plan");

  // Anything unexpected still answers in JSON the apps can read.
  const boom = await worker.fetch(new Request("http://x/rooms/leaderboard"), { ...env, POD: { idFromName: () => { throw new Error("secret detail"); } } }, { waitUntil() {}, passThroughOnException() {} });
  const bt = await boom.text();
  assert.equal(boom.status, 500); assert.equal(JSON.parse(bt).code, "server_error"); assert.ok(!bt.includes("secret detail"));
  assert.equal(boom.headers.get("access-control-allow-origin"), "*");
  step("an unexpected error answers politely, with nothing internal in it");

  for (const t of ["I feel suicidal", "i don’t want to live", "killing  myself", "main mar jana chahta hoon", "मर जाना चाहती हूँ"]) assert.ok(shared.distress(t), t);
  for (const t of ["this syllabus is killing me", "I want to live in Delhi", "the deadline is better off later", "jaan-pehchaan"]) assert.ok(!shared.distress(t), t);
  step("distress: more plain wordings are caught, and everyday talk is not");
} finally { globalThis.fetch = realFetch; sql.close(); }
