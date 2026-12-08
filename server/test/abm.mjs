// Centre marketing (src/abm.ts, admin → Marketing → Centre marketing), against a running local server started with AUTH_MODE=dev
// on a database that has the migrations applied (migration 0024 loads the researched centres):
//   npx wrangler dev --port 8790 --persist-to .wrangler-test --var EDITOR_TOKEN:<any> --var AUTH_MODE:dev
//   EDITOR_TOKEN=<same> BASE=http://127.0.0.1:8790 node test/abm.mjs
// Checks: the researched list loads with next steps; a centre opens with its own links and scripts; inline edits (an owner's
// name moves it to "owner found"; a bad number is refused); logging touches moves the stage and the follow-up; a click on
// the centre's link and a demo booked on the website come back to the centre; import, campaigns, bulk move, funnel; the
// centre links stay off the Campaigns list; and who may do what.
import assert from "node:assert/strict";

const BASE = process.env.BASE ?? "http://127.0.0.1:8787";
const TOKEN = process.env.EDITOR_TOKEN;
if (!TOKEN) throw new Error("Set EDITOR_TOKEN to the value in your .dev.vars");
const step = (name) => console.log("✓", name);
const tag = crypto.randomUUID().slice(0, 6);
const call = async (path, { method = "GET", body, token, headers = {} } = {}) => {
  const res = await fetch(BASE + path, { method, redirect: "manual", headers: { "content-type": "application/json", ...(token ? { authorization: "Bearer " + token } : {}), ...headers }, body: body ? JSON.stringify(body) : undefined });
  const text = await res.text();
  let data; try { data = JSON.parse(text); } catch { data = text; }
  return { status: res.status, data, location: res.headers.get("location") };
};
const admin = (path, body) => call("/admin/api/" + path, { method: body ? "POST" : "GET", body, token: TOKEN });

assert.equal((await call("/admin/api/abm")).status, 401);
step("Centre marketing needs a staff key");

let r = await admin("abm");
assert.equal(r.status, 200, JSON.stringify(r.data));
assert.ok(r.data.centres.length >= 300, "the researched list is loaded: " + r.data.centres.length);
assert.ok(r.data.campaigns.some((c) => c.id === "abm-pilot"));
const seeded = r.data.centres;
assert.ok(seeded.every((c) => c.next && c.next.title && Array.isArray(c.missing)));
assert.ok(seeded.every((c) => c.source_url), "every researched centre says where it came from");
assert.ok(seeded.filter((c) => !c.owner_name).every((c) => c.next.research), "no owner yet: the next step is to find them");
step(`${seeded.length} researched centres, each with a source, what's missing and a next step`);

// A new centre, then inline edits.
r = await admin("abm/centres", { name: "Test Academy " + tag, city: "Patna", state: "Bihar", phone: "0612 2500 961" });
assert.equal(r.status, 200, JSON.stringify(r.data));
const id = r.data.id;
assert.match(id, /^c\d{4,5}$/);
assert.equal((await admin("abm/centres", { name: "Test Academy " + tag, city: "patna" })).status, 400, "same name and city twice");
assert.equal((await admin("abm/centres", { id, owner_phone: "12345" })).status, 400, "a bad number is refused");
r = await admin("abm/centres", { id, owner_name: "Ravi Kumar", owner_phone: "98765 43210" });
assert.equal(r.status, 200, JSON.stringify(r.data));
assert.equal(r.data.centre.owner_phone, "+919876543210");
assert.equal(r.data.centre.tier, 2);
step("a centre is added (Patna is tier 2), an inline edit saves one field, bad numbers are refused");

r = await admin(`abm/centres/${id}?lang=hi`);
assert.equal(r.status, 200, JSON.stringify(r.data));
assert.equal(r.data.centre.stage, "owner_found", "an owner's name moves it to owner found");
assert.ok(r.data.links.wa.endsWith(`/go/abm-pilot-${id}-wa`), r.data.links.wa);
assert.ok(r.data.longs.wa.includes("utm_source=whatsapp") && r.data.longs.wa.includes(`utm_content=abm-pilot-${id}-wa`) && r.data.longs.wa.startsWith("https://aspiran.in/for-coaching/"));
const wa = r.data.scripts.find((s) => s.id === "owner_wa");
assert.ok(wa.text.includes("Ravi Kumar ji") && wa.text.includes(r.data.links.wa), wa.text);
assert.equal(r.data.next.scripts[0], "owner_wa", "owner known with a number: WhatsApp them directly");
const en = (await admin(`abm/centres/${id}?lang=en`)).data.scripts.find((s) => s.id === "owner_email");
assert.ok(en.subject && en.text.includes("Dear Ravi Kumar ji"));
step("a centre opens with its own tagged links, Hinglish and English scripts, and WhatsApp-the-owner as the next step");

// The centre links stay off the Campaigns week list.
r = await admin("campaigns/posts?from=2026-01-01&to=2030-01-01");
assert.ok(!r.data.posts.some((p) => p.campaign.startsWith("abm-")));
step("centre links don't show on the Campaigns list");

// Touches move the stage forward and set the follow-up.
r = await admin(`abm/centres/${id}/touch`, { channel: "whatsapp", person: "owner", outcome: "sent", note: "Sent the first message " + tag });
assert.equal(r.status, 200, JSON.stringify(r.data));
assert.equal(r.data.stage, "contacted");
assert.ok(r.data.follow_up, "a follow-up date is set from the outcome");
r = await admin(`abm/centres/${id}/touch`, { channel: "call", person: "front_desk", outcome: "gatekept", note: "Said he is busy" });
assert.equal(r.data.stage, "contacted", "never backwards");
assert.equal((await admin(`abm/centres/${id}/touch`, { channel: "call", outcome: "made-up" })).status, 400);
r = await admin(`abm/centres/${id}/touch`, { channel: "call", person: "owner", outcome: "interested", follow_up: "2027-01-05" });
assert.equal(r.data.stage, "replied");
assert.equal(r.data.follow_up, "2027-01-05");
r = await admin(`abm/centres/${id}`);
assert.equal(r.data.touches.length, 3);
assert.equal(r.data.centre.touches, 3);
assert.equal(r.data.next.title, "Book the demo");
step("touches are logged with feedback; the stage moves forward, never back; the follow-up comes from the outcome or the date given");

// A click on the centre's link, then a demo booked on the website with the link's tags.
r = await call(`/go/abm-pilot-${id}-wa`, { headers: { "user-agent": "Mozilla/5.0 (Linux; Android 14) Chrome/120" } });
assert.equal(r.status, 302);
assert.ok(r.location.includes(`utm_content=abm-pilot-${id}-wa`));
r = await call("/web/lead", { method: "POST", body: { visitorId: "v-" + tag + "-abm-1", details: { centre: "Test Academy " + tag, city: "Patna", name: "Ravi" }, contact: "+91 98765 43210", consent: true, lang: "hi", source: "coaching:demo:tomorrow-morning", utm: `whatsapp/message/abm-pilot/abm-pilot-${id}-wa` } });
assert.equal(r.status, 200, JSON.stringify(r.data));
r = await admin(`abm/centres/${id}`);
assert.equal(r.data.signals.click, 1);
assert.equal(r.data.signals.leads, 1);
assert.equal(r.data.signals.demo, true);
assert.equal(r.data.leads[0].centre, "Test Academy " + tag);
assert.equal(r.data.next.title, "They booked a demo on the website");
step("a click on the centre's link and a demo booked on aspiran.in come back to the centre");

// Stage by hand, lost with a reason; delete only without touches.
assert.equal((await admin(`abm/centres/${id}/stage`, { stage: "demo_booked" })).status, 200);
assert.equal((await admin(`abm/centres/${id}/delete`, {})).status, 400);
step("stage set by hand; a centre with touches can't be removed");

// Import: updates by id fill only given cells; new rows are added; bad rows are reported.
const other = seeded.find((c) => !c.email && !c.owner_name);
r = await admin("abm/import", { data: [
  { id: other.id, email: "office@example.com", owner_name: "" },
  { name: "Imported IAS " + tag, city: "Gaya", state: "Bihar", whatsapp: "9123456789" },
  { name: "No city " + tag },
] });
assert.equal(r.status, 200, JSON.stringify(r.data));
assert.equal(r.data.changed, 1);
assert.equal(r.data.added, 1);
assert.equal(r.data.problems.length, 1);
r = await admin("abm");
const upd = r.data.centres.find((c) => c.id === other.id);
assert.equal(upd.email, "office@example.com");
assert.equal(upd.name, other.name, "empty cells never wipe");
const imp = r.data.centres.find((c) => c.name === "Imported IAS " + tag);
assert.equal(imp.whatsapp, "+919123456789");
step("CSV import updates by id (empty cells never wipe) and adds new centres");

// A campaign, a bulk move, links in the new campaign, and the funnel.
r = await admin("abm/campaigns", { id: "gaya-" + tag, name: "Gaya test " + tag, isNew: true });
assert.equal(r.status, 200, JSON.stringify(r.data));
const camp = r.data.id;
assert.ok(camp.startsWith("abm-"));
assert.equal((await admin("abm/campaigns", { id: camp, name: "again", isNew: true })).status, 400);
r = await admin("abm/bulk", { ids: [imp.id], set: { campaign: camp } });
assert.equal(r.data.changed, 1);
r = await admin(`abm/centres/${imp.id}`);
assert.equal(r.data.campaign, camp);
assert.ok(r.data.links.wa.endsWith(`/go/${camp}-${imp.id}-wa`));
r = await admin("abm/funnel?days=30");
assert.equal(r.status, 200, JSON.stringify(r.data));
assert.ok(r.data.total.centres >= seeded.length);
assert.ok(r.data.total.replied >= 1);
assert.ok(r.data.cities.some((c) => c.id === "Patna" && c.contacted >= 1));
assert.ok(r.data.channels.some((c) => c.id === "call" && c.gatekept >= 1));
assert.ok(r.data.campaigns.some((c) => c.id === "abm-pilot" && c.links.click >= 1));
step("centre campaigns, moving centres between them, and the funnel by campaign, city, tier and channel");

console.log("\nCentre marketing: all checks passed.");
