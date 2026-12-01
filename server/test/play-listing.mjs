// The public Play listing (src/play-listing.ts, public/app/get-android.js): the server keeps it all off until told, the
// file Android reads is right, and Play installs say so in their source. Needs a local server (test-all.sh) for the
// off side and the install; everything else runs the code itself.
//   EDITOR_TOKEN=... BASE=http://127.0.0.1:8790 node test/play-listing.mjs
import assert from "node:assert/strict";
import { assetLinks, fingerprints, playConfig, playSource } from "../src/play-listing.ts";
import { androidBrowser, inviteLine, init, meCard, playLink } from "../public/app/get-android.js";

const BASE = process.env.BASE ?? "http://127.0.0.1:8787";
const step = (n) => console.log("✓", n);
const A = Array(32).fill("AB").join(":"), B = Array(32).fill("0F").join(":");
const req = (host = "app.aspiran.in") => new Request(`https://${host}/.well-known/assetlinks.json`);

// Off on the running server (no vars set): a 404 and no Play link.
assert.equal((await fetch(BASE + "/.well-known/assetlinks.json")).status, 404);
assert.equal((await (await fetch(BASE + "/config")).json()).play, null);
step("off by default: assetlinks.json is a 404 and /config has no Play link");

for (const bad of [undefined, "", "abc", A.slice(0, -3), A + "," + "nope", A.replaceAll(":", "")]) {
  assert.equal(fingerprints(bad), null);
  assert.equal(assetLinks({ PLAY_SIGNING_SHA256: bad }, req()).status, 404);
}
assert.equal(assetLinks({ PLAY_SIGNING_SHA256: A }, req("admin.aspiran.in")).status, 404);
step("a missing or malformed fingerprint, or the staff address, is a 404");

const res = assetLinks({ PLAY_SIGNING_SHA256: ` ${A.toLowerCase()}, ${B} ` }, req());
assert.equal(res.status, 200);
assert.match(res.headers.get("content-type"), /^application\/json/);
assert.deepEqual(await res.json(), [{ relation: ["delegate_permission/common.handle_all_urls"],
  target: { namespace: "android_app", package_name: "in.aspiran.app", sha256_cert_fingerprints: [A, B] } }]);
step("with fingerprints: the file Android expects, for in.aspiran.app");

assert.equal(playConfig({}), null);
assert.equal(playConfig({ PLAY_LISTING: "off" }), null);
assert.deepEqual(playConfig({ PLAY_LISTING: "on" }), { url: "https://play.google.com/store/apps/details?id=in.aspiran.app" });
step("PLAY_LISTING on gives the web app the Play link");

const UA = {
  chrome: "Mozilla/5.0 (Linux; Android 14; Pixel 7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Mobile Safari/537.36",
  webview: "Mozilla/5.0 (Linux; Android 14; Pixel 7 Build/UQ1A; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/130.0.0.0 Mobile Safari/537.36",
  oldWebview: "Mozilla/5.0 (Linux; Android 4.4; Nexus 5) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/30.0.0.0 Mobile Safari/537.36",
  iphone: "Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1",
  mac: "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Safari/537.36",
};
assert.deepEqual(Object.values(UA).map(androidBrowser), [true, false, false, false, false]);
step("only a browser on Android: not a WebView, an iPhone or a computer");

// The cards themselves, with a tiny stand-in for the app's h().
const h = (tag, ...kids) => ({ tag, kids: kids.flat(), append(...k) { this.kids.push(...k); }, remove() { this.gone = true; } });
const text = (n) => (n == null || typeof n !== "object" ? String(n ?? "") : "kids" in n ? n.kids.map(text).join("") : "");
const links = (n) => (n && n.kids ? [...(n.tag.startsWith("a") ? [n.kids[0].href] : []), ...n.kids.flatMap(links)] : []);
const saved = {}, ctx = { play: null };
init({ h, config: () => ctx, store: { get: (k) => saved[k], set: (k, v) => { saved[k] = v; } } });
const ua = (s) => Object.defineProperty(globalThis, "navigator", { value: { userAgent: s }, configurable: true });
const student = async () => ({ role: "student" });
ua(UA.chrome); assert.equal(meCard(false), null); assert.equal(inviteLine("KXR7M2PD", false, student), null);
ctx.play = playConfig({ PLAY_LISTING: "on" });
for (const k of ["webview", "oldWebview", "iphone", "mac"]) { ua(UA[k]); assert.equal(meCard(false), null); assert.equal(inviteLine("KXR7M2PD", false, student), null); }
step("no card or invite line while off, in a WebView, on an iPhone or on a computer");

ua(UA.chrome);
for (const hi of [false, true]) {
  const line = inviteLine("KXR7M2PD", hi, student); await 0; await 0;
  assert.ok(text(line).includes("KXR7-M2PD"), "the code is written out");
  assert.equal(links(line).length, 1);
  assert.ok(!decodeURIComponent(links(line)[0]).includes("KXR7"), "the code never rides in the Play link");
  const staff = inviteLine("KXR7M2PD", hi, async () => ({ role: "teacher" })); await 0; await 0;
  assert.equal(text(staff), "");
}
const card = meCard(false);
assert.equal(links(card).length, 1);
assert.equal(new URLSearchParams(new URL(playLink(ctx.play.url, "me")).searchParams.get("referrer")).get("utm_medium"), "me");
const later = card.kids.at(-1).kids.find((k) => k?.tag === "button.ghost");
later.kids[0].onclick();
assert.ok(card.gone); assert.equal(meCard(false), null);
step("Me has one card that can be put away for good; an invite keeps its code on the page");

// Sources: what Play hands the app, as Android sends it.
assert.deepEqual(["google-play/organic/", "aspiran/hero/play-link", "telegram//", "//", "a/b:c/"].map(playSource),
  ["play:organic", "play:aspiran-hero", "play:telegram", "play:other", "play:a-b-c"]);
assert.equal(playSource("x".repeat(40) + "/" + "y".repeat(40) + "/").length, 40);
if (process.env.EDITOR_TOKEN) {
  const id = () => crypto.randomUUID().replace(/-/g, "");
  const open = (platform, referrer, source) => fetch(BASE + "/events", { method: "POST", headers: { "content-type": "application/json" },
    body: JSON.stringify({ installId: id(), platform, events: [{ name: "first_open", props: { referrer, source } }] }) });
  const tag = "t" + id().slice(0, 6);
  await open("android", new URL(playLink(ctx.play.url, tag)).searchParams.get("referrer"));
  await open("android", "utm_source=google-play&utm_medium=organic");
  await open("web", `utm_source=site&utm_medium=${tag}`, `site:${tag}`);
  const g = await (await fetch(BASE + "/admin/api/growth?fresh=1", { headers: { authorization: "Bearer " + process.env.EDITOR_TOKEN } })).json();
  const has = (source, platform) => g.installsBySource?.some((r) => r.source === source && r.platform === platform);
  assert.ok(has(`play:webapp-${tag}`, "android") && has("play:organic", "android") && has(`site:${tag}`, "web"), JSON.stringify(g).slice(0, 300));
}
step("Play installs carry a play: source; web ones are unchanged");
console.log("play-listing: all good");
