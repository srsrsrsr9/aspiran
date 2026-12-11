// Chai: three cards a day, spread across GS papers, from more than one source (14 Nov 2026, the trailer's promise).
// Part 1 needs no server: the pipeline's own rules (feed parsing, the name check, the JSON repair, the GS spread),
// bundled from src/pipeline.ts. Part 2 runs against a local server like the other suites:
//   EDITOR_TOKEN=... node --import ./test/dev-auth.mjs test/chai.mjs
import assert from "node:assert/strict";
import { mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { pathToFileURL } from "node:url";
import { build } from "esbuild";

const step = (name) => console.log("✓", name);

// --- Part 1: the rules, without a server --------------------------------------------------------------------------
const dir = mkdtempSync(join(tmpdir(), "chai-test-"));
const out = join(dir, "pipeline.mjs");
await build({ stdin: { contents: 'export * from "./src/pipeline.ts"; export { SOURCES } from "./src/sources.ts";', resolveDir: process.cwd(), loader: "ts" }, bundle: true, format: "esm", platform: "node", outfile: out, logLevel: "error" });
const P = await import(pathToFileURL(out).href);
rmSync(dir, { recursive: true, force: true });
const { SOURCES } = P;

// Sources: GS1, GS2 and GS3 each have at least one working feed; PIB stays off (403 to an honest bot).
const on = SOURCES.filter((s) => s.enabled !== false);
for (const gs of ["GS1", "GS2", "GS3"]) assert.ok(on.some((s) => s.gs === gs), `a source for ${gs}`);
assert.ok(on.length >= 6, "more than RBI");
assert.equal(SOURCES.find((s) => s.name === "PIB").enabled, false);
for (const s of on) assert.ok(s.gs && s.topic, `${s.name} is tagged with a paper and topic`);
step(`${on.length} sources on, covering GS1, GS2 and GS3`);

// An RSS feed (SEBI, RBI, UN, NASA, UNESCO) and a press page with no feed (PRS, ISRO).
const rss = `<rss><channel><item><title><![CDATA[SEBI board meeting]]></title><link>https://www.sebi.gov.in/media/x.html</link><description>&lt;p&gt;Decisions&lt;/p&gt;</description></item></channel></rss>`;
const sebi = SOURCES.find((s) => s.name === "SEBI");
assert.deepEqual(P.parseRss(rss, sebi).map((i) => [i.title, i.link, i.description]), [["SEBI board meeting", "https://www.sebi.gov.in/media/x.html", "Decisions"]]);
const prs = SOURCES.find((s) => s.name.startsWith("PRS"));
const prsPage = `<nav><a href="/billtrack/category/all">All bills by category, every one of them</a></nav>
  <a href="/billtrack/the-tribunals-reforms-bill-2026">The Tribunals Reforms Bill, 2026</a>
  <a href="/billtrack/the-tribunals-reforms-bill-2026">The Tribunals Reforms Bill, 2026</a>
  <a href="/billtrack/the-kerala-alteration-of-name-bill-2026"><span>The Kerala (Alteration of Name) Bill, 2026</span></a>
  <a href="/about">About PRS Legislative Research and its work</a>`;
const prsItems = P.parseHtmlList(prsPage, prs);
assert.deepEqual(prsItems.map((i) => i.link), ["https://prsindia.org/billtrack/the-tribunals-reforms-bill-2026", "https://prsindia.org/billtrack/the-kerala-alteration-of-name-bill-2026"]);
assert.equal(prsItems[1].title, "The Kerala (Alteration of Name) Bill, 2026");
const isro = SOURCES.find((s) => s.name === "ISRO");
const isroItems = P.parseHtmlList(`<a href="Press.html">Press</a><a href="SSLV_D2_Mission_successful.html">Successful flight of Small Satellite Launch Vehicle (SSLV)</a><a href="https://elsewhere.example/x.html">A link to somewhere else entirely</a>`, isro);
assert.deepEqual(isroItems.map((i) => i.link), ["https://www.isro.gov.in/SSLV_D2_Mission_successful.html"]);
const story = "<p>" + "Body text. ".repeat(40) + "</p>";
assert.equal(P.articleText(`<header>Menu Home About</header><main><h1>Title</h1>${story}</main><footer>Copyright</footer>`), ("Title " + "Body text. ".repeat(40)).trim());
assert.ok(P.articleText(`<form><header>Menu</header><div>${story}</div></form>`).startsWith("Body text."), "a page wrapped in a form (RBI) keeps its story");
assert.ok(P.articleText("<header>Menu Home</header><p>Short.</p>").includes("Short."), "a page with almost nothing left keeps everything");
step("RSS feeds and press pages with no feed both read, menus left out");

// Scoring: the source's paper stands when no syllabus word decides; a strong syllabus word still wins.
assert.equal(P.score({ title: "Earth at night over the Nile", description: "", source: SOURCES.find((s) => s.name === "NASA Earth Observatory") }).gs, "GS1");
assert.equal(P.score({ title: "Monsoon rainfall over the Himalaya", description: "", source: SOURCES.find((s) => s.name === "UN News") }).topic, "Geography");
assert.equal(P.gsOf("GS 2"), "GS2"); assert.equal(P.gsOf("gs-III"), "GS3"); assert.equal(P.gsOf("GS1"), "GS1"); assert.equal(P.gsOf("Polity"), "");
const pool = [["a", "GS3"], ["b", "GS3"], ["c", "GS3"], ["d", "GS2"], ["e", "GS1"], ["f", "GS2"]];
assert.deepEqual(P.spreadPick(pool, 3, (x) => x[1]).map((x) => x[0]), ["a", "d", "e"]);
assert.deepEqual(P.spreadPick(pool, 5, (x) => x[1]).map((x) => x[0]), ["a", "d", "e", "b", "f"]);
step("each draft is tagged with its paper; the day's drafts are spread across GS1, GS2 and GS3");

// GS1: art, culture and society stories are read as GS1 from any source; short words don't match inside longer ones.
const un = { name: "Any source", url: "https://example.org", official: true };
assert.equal(P.score({ title: "UNESCO inscribes manuscripts of the Mahabharata and a Chola inscription", description: "", source: un }).gs, "GS1");
assert.equal(P.score({ title: "Census shows faster urbanisation and migration to cities", description: "", source: un }).topic, "Society");
assert.notEqual(P.score({ title: "New aircraft orders show abundance of effort", description: "", source: un }).gs, "GS1");
assert.equal(P.score({ title: "Tiger population rises in reserves", description: "", source: un }).topic, "Environment", "a tie keeps the earlier row");
// The pick: the best card leads; then GS1 whenever a GS1 card is left, before a second GS3 or GS2.
const day = [["rbi1", "GS3"], ["rbi2", "GS3"], ["prs", "GS2"], ["nasa", "GS1"]];
const pickAll = (items, n, have = new Set()) => { const rest = [...items], out = []; while (out.length < n && rest.length) { const [x] = rest.splice(P.nextPick(rest, have, (t) => t[1]), 1); out.push(x[0]); have.add(x[1]); } return out; };
assert.deepEqual(pickAll(day, 3), ["rbi1", "nasa", "prs"], "best first, then GS1, then GS2");
assert.deepEqual(pickAll(day, 1, new Set(["GS3", "GS2"])), ["nasa"], "two papers there: the open slot is GS1");
assert.deepEqual(pickAll([["rbi1", "GS3"], ["rbi2", "GS3"], ["prs", "GS2"]], 3), ["rbi1", "prs", "rbi2"], "no GS1 left: the best of the rest");
assert.deepEqual(pickAll([["x", ""], ["rbi1", "GS3"], ["nasa", "GS1"]], 2), ["x", "nasa"], "a card with no paper still leaves GS1 missing");
assert.equal(P.nextPick([], new Set(), (t) => t), -1);
// Drafting order: each paper's best first, GS1 leading, so the first slot's few drafts include the GS1 story.
const row = (id, gs) => ({ id, card_json: JSON.stringify({ gsPaper: gs }) });
const waiting = [row("r1", "GS3"), row("r2", "GS3"), row("r3", "GS3"), row("r4", "GS3"), row("p1", "GS2"), row("n1", "GS1"), row("n2", "GS1")];
assert.deepEqual(P.draftOrder(waiting).map((r) => r.id), ["n1", "p1", "r1", "n2", "r2", "r3", "r4"]);
assert.ok(P.draftOrder(waiting).slice(0, P.DRAFTS_PER_RUN).some((r) => r.id === "n1"), "the 05:00 slot drafts the GS1 story");
step("GS1: culture and society words count; the pick and the drafting order give GS1 a place whenever there is one");

// The name check: "The Reserve Bank" is in "Reserve Bank of India" (it fired falsely 58 times).
const src = "The Reserve Bank of India kept the policy repo rate at 5.5 per cent, Governor Sanjay Malhotra said.".toLowerCase();
assert.equal(P.nameInSource("The Reserve Bank", src), true);
assert.equal(P.nameInSource("Reserve Bank", src), true);
assert.equal(P.nameInSource("Sanjay Malhotra", src), true);
assert.equal(P.nameInSource("On Monday", src), false, "a real word after the lead still has to be there");
assert.equal(P.nameInSource("State Bank", src), false);
assert.equal(P.nameInSource("Bank Of", "of the river bank of".toLowerCase()), true);
const flags = P.autoChecks({ summary: "The Reserve Bank kept the repo rate at 5.5 per cent. The Finance Ministry agreed.", headline: "x", tone: "neutral" }, src);
assert.deepEqual(flags, ["Name not in source: The Finance Ministry"]);
step("name check finds a short name inside a longer one, still flags a name that isn't there");

// The draft parser: fences, a line around it, trailing commas, raw line breaks in strings; a cut-off reply is null.
assert.deepEqual(P.firstJson('```json\n{"tone":"neutral","x":[1,2,],}\n```'), { tone: "neutral", x: [1, 2] });
assert.deepEqual(P.firstJson('Here is the card:\n{"summary":"Line one\nline two","n":"a } b"}\nHope that helps.'), { summary: "Line one\nline two", n: "a } b" });
assert.equal(P.firstJson('{"tone":"neutral","hi":{"headline":"आज'), null, "a reply cut off by the token limit");
assert.equal(P.firstJson(""), null);
assert.equal(P.firstJson("[1,2]"), null, "only an object is a card");
step("draft replies are repaired where they can be; a cut-off reply is asked for again, not crashed on");
// 15 Nov 2026: whole cards ran past the token limit in the Hindi half; the English card before it is kept.
const cut = '{"tone":"neutral","headline":"NCDC Bill","summary":"The Bill amends the 1962 Act.","examCorner":{"mcq":null,"keyFacts":["a"]},"chotu":null,"hi":{"headline":"राष्ट्रीय","summary":"विधेयक';
assert.deepEqual(P.englishOnly(cut), { tone: "neutral", headline: "NCDC Bill", summary: "The Bill amends the 1962 Act.", examCorner: { mcq: null, keyFacts: ["a"] }, chotu: null });
assert.equal(P.englishOnly('{"tone":"neutral","headline":"x","summary":"Cut off in the Eng'), null, "no whole English card, nothing kept");
assert.equal(P.englishOnly('{"tone":"neutral","summary":"","hi":{"headline":"x'), null, "an empty summary is not a card");
step("a reply cut off in the Hindi half keeps its English card");

// 15 Nov 2026: the automatic Chai sent nothing. The second check: a different family from the Llama drafter, with room
// to answer (gpt-oss spent its 300 tokens reasoning and sent an empty reply), and a strict reading of its verdict.
assert.ok(P.AUTO_HOPS.length >= 3, "more than one provider can do the second check");
for (const h of P.AUTO_HOPS) {
  assert.ok(!/llama/i.test(h.model), `${h.model} is not the drafter's family`);
  const room = h.extra?.max_completion_tokens ?? h.extra?.max_tokens ?? 0;
  assert.ok(room >= 1500, `${h.model} has room to reason and still answer (${room})`);
}
assert.ok(new Set(P.AUTO_HOPS.map((h) => h.provider)).size >= 2, "a provider down for billing doesn't stop the check");
assert.deepEqual(P.readVerdict('{"verdict": "pass", "reason": "All facts are in the source."}'), { pass: true, reason: "All facts are in the source." });
assert.equal(P.readVerdict('Sure.\n{"verdict":"PASS"}').pass, true);
assert.equal(P.readVerdict('{"verdict": "fail", "reason": "The 7.1% is not yearly growth."}').pass, false);
assert.equal(P.readVerdict("pass").pass, false, "no JSON, no pass");
assert.equal(P.readVerdict("").pass, false);
step("second check: another model family, room to answer, only a clear pass passes");

// Tone: whole words. "warm air" is not war, a deadline is not dead, rapeseed is not rape; a real flood still waits.
assert.equal(P.guessTone("Autumn Mornings Bring Valley Fog. Because cold air is denser than warm air, it flows downslope."), "neutral");
assert.equal(P.guessTone("The deadline for rapeseed procurement was extended towards March."), "neutral");
assert.equal(P.guessTone("Heavy rain flooded rivers; officials issued evacuation orders."), "serious");
assert.equal(P.guessTone("Two people died in the landslide."), "serious");
assert.equal(P.guessTone("The war in the region displaced families."), "serious");
assert.equal(P.guessTone("Terrorist attack condemned."), "serious");
step("tone check: harmless words no longer raise a story to serious; deaths, floods and war still do");

// Relevance: an Indian angle scores up; routine data tables and penalty notices score down.
const nasa = SOURCES.find((s) => s.name === "NASA Earth Observatory"), rbi = SOURCES.find((s) => s.name === "Reserve Bank of India");
const fog = P.score({ title: "Autumn Mornings Bring Valley Fog", description: "", source: nasa }).score;
const ganga = P.score({ title: "Fog Over the Ganga Plains", description: "Winter fog across northern India.", source: nasa }).score;
assert.ok(ganga > fog, "the same picture over India ranks higher");
const bop = P.score({ title: "Developments in India's Balance of Payments for the Month of September 2026", description: "", source: rbi }).score;
const weekly = P.score({ title: "Reserve Bank of India – Bulletin Weekly Statistical Supplement – Extract", description: "", source: rbi }).score;
const penalty = P.score({ title: "Reserve Bank of India imposes monetary penalty on One Mobikwik Systems Limited", description: "", source: rbi }).score;
assert.ok(bop > weekly && bop > penalty, "a real economy story beats a weekly table and a penalty notice");
assert.ok(rbi.indian && !nasa.indian, "Indian sources are marked");
step("relevance: Indian angle up, routine releases down");

// Drafting in small batches: a queued story and a failed one still need a draft; a second failure is left to the editor.
assert.ok(P.DRAFTS_PER_RUN * 5 + 8 <= 45, "a run stays well under Cloudflare's 50 outside calls");
assert.equal(P.needsDraft([P.WAITING]), true);
assert.equal(P.needsDraft(["AI draft unavailable (AiError: 3046: Request timeout)", "No summary yet: write one"]), true);
assert.equal(P.needsDraft(["AI draft unavailable twice (AiError: 3046: Request timeout)"]), false);
assert.equal(P.needsDraft(["Number not in source: 12"]), false);
step(`drafting goes ${P.DRAFTS_PER_RUN} stories a slot; a failed draft is tried once more, then left to the editor`);

// Quiet days (1 Dec 2026): autoPick on a real SQLite database, with a stand-in for the checking model.
const { DatabaseSync } = await import("node:sqlite");
const dir2 = mkdtempSync(join(tmpdir(), "chai-desk-")), out2 = join(dir2, "desk.mjs");
await build({ entryPoints: ["src/desk.ts"], bundle: true, format: "esm", platform: "node", outfile: out2, logLevel: "error", loader: { ".html": "text" },
  plugins: [{ name: "cf", setup(b) { b.onResolve({ filter: /^cloudflare:/ }, (a) => ({ path: a.path, namespace: "cf" })); b.onLoad({ filter: /.*/, namespace: "cf" }, () => ({ contents: "export class DurableObject {}; export class WorkerEntrypoint {}" })); } }] });
const D = await import(pathToFileURL(out2).href);
rmSync(dir2, { recursive: true, force: true });
const TODAY = "2026-11-30", EARLY = new Date("2026-11-30T01:30:00Z"), LATE = new Date("2026-11-30T04:30:00Z"); // 07:00 and 10:00 IST
async function quiet(rows, { now = EARLY, ask = () => '{"verdict":"pass"}' } = {}) {
  const db = new DatabaseSync(":memory:");
  db.exec("CREATE TABLE candidates (id TEXT PRIMARY KEY, day TEXT, source_name TEXT, source_url TEXT, title TEXT, source_text TEXT, score REAL, card_json TEXT, flags TEXT, status TEXT, en_editor TEXT, en_checked_on TEXT, hi_editor TEXT, hi_checked_on TEXT, position INTEGER, created_at TEXT); CREATE TABLE briefs (day TEXT PRIMARY KEY, json TEXT, published_at TEXT)");
  rows.forEach(([id, d, gs, o = {}], i) => db.prepare("INSERT INTO candidates VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)").run(id, d, "S", o.url ?? "https://e.org/" + id, id, "text of " + id, 50 - i,
    JSON.stringify({ id, gsPaper: gs, tone: o.tone ?? "neutral", headline: id, summary: "s", ...(o.nosource ? {} : { sources: [{ name: "S", url: o.url ?? "https://e.org/" + id }] }) }), JSON.stringify(o.flags ?? []), o.status ?? "draft", null, null, null, null, null, ""));
  const stmt = (sql, a = []) => ({ bind: (...b) => stmt(sql, b), all: async () => ({ results: db.prepare(sql).all(...a) }), first: async () => db.prepare(sql).get(...a) ?? null,
    run: async () => ({ meta: { changes: Number(db.prepare(sql).run(...a).changes) } }) });
  const env = { DB: { prepare: (s) => stmt(s) } }, asked = [];
  const go = () => D.autoPick(env, TODAY, now, async (_e, _p, m) => { asked.push(m[0].content); return { text: ask(m[0].content) }; });
  const r = await go();
  return { r, asked, env, go, row: (id) => db.prepare("SELECT * FROM candidates WHERE id = ?").get(id) };
}
const serious = ["t1", TODAY, "GS3", { tone: "tragic" }]; // a today story that never goes out on its own
let t = await quiet([serious, ["a", "2026-11-29", "GS3"], ["b", "2026-11-28", "GS1"], ["c", "2026-11-27", "GS2"], ["d", "2026-11-26", "GS2"]]);
assert.deepEqual(t.r.picked, ["a", "b", "c"], "three days back, spread across the papers");
assert.deepEqual([t.row("a").day, t.row("a").status, t.row("d").day, t.row("t1").status], [TODAY, "auto", "2026-11-26", "draft"], "moved to today; a fourth day back and the tragic story stay put");
assert.ok(t.asked.every((q) => q.includes("It must still read correctly on 2026-11-30")), "the checker is told the story is older");
assert.equal((await D.publish(t.env, TODAY)).cards, 3);
assert.deepEqual((await t.go()).picked, [], "a second run adds nothing");
t = await quiet([serious, ["g", "2026-11-29", "GS3", { tone: "tragic" }], ["f", "2026-11-29", "GS3", { flags: ["Number not in source: 5"] }],
  ["x", "2026-11-29", "GS3", { status: "rejected" }], ["u", "2026-11-28", "GS2", { status: "auto", url: "https://e.org/same" }], ["w", "2026-11-29", "GS2", { url: "https://e.org/same" }]]);
assert.deepEqual([t.r.picked, t.asked.length], [[], 0], "tragic, flagged, rejected and already-used stories are never even considered");
// Serious goes out too (owner, 7 Dec 2026), also when the keyword check raised it; tragic and a real flag still wait.
const TN = "Tone raised to serious by keyword check";
t = await quiet([["s1", TODAY, "GS3", { tone: "serious" }], ["s2", TODAY, "GS2", { tone: "serious", flags: [TN] }], ["tr", TODAY, "GS1", { tone: "tragic" }],
  ["s3", TODAY, "GS1", { tone: "serious", flags: [TN, "Number not in source: 9"] }]]);
assert.deepEqual([...t.r.picked].sort(), ["s1", "s2"], "serious cards pass; tragic and flagged wait");
assert.deepEqual(t.r.why, { "tragic tone": 1, "Number not in source": 1 });
const sent = JSON.parse((await D.publish(t.env, TODAY)) && t.row("s1").card_json);
assert.deepEqual(sent.sources, [{ name: "S", url: "https://e.org/s1" }], "an automatic serious card carries its source");
t = await quiet([["ns", TODAY, "GS3", { tone: "serious", nosource: true }]]);
assert.deepEqual([t.r.picked, t.r.why], [[], { "no source link": 1 }], "no source link, no automatic card");
t = await quiet([["tr", TODAY, "GS1", { tone: "tragic" }], ["o", "2026-11-29", "GS3", { tone: "serious", flags: [TN] }]], { now: LATE });
assert.deepEqual([t.r.picked, t.row("o").day], [["o"], TODAY], "a serious leftover can fill a quiet day");
t = await quiet([serious, ["old", "2026-11-29", "GS3"]], { ask: () => '{"verdict":"fail","reason":"the auction is over"}' });
assert.deepEqual([t.r.picked, t.row("old").status, t.row("old").day], [[], "draft", "2026-11-29"]);
assert.ok(t.row("old").flags.includes("the auction is over"), "a failed leftover is flagged, so it isn't asked about again");
t = await quiet([serious, ["o1", "2026-11-29", "GS3"], ["o2", "2026-11-29", "GS2"]], { ask: () => { throw new Error("down"); } });
assert.deepEqual([t.r.picked, t.r.unchecked, t.asked.length, t.row("o1").day], [[], "down", 1, "2026-11-29"], "no checker, nothing goes out");
t = await quiet(Array.from({ length: 10 }, (_, i) => ["n" + i, "2026-11-29", "GS3"]).concat([serious]), { ask: () => '{"verdict":"fail"}' });
assert.equal(t.asked.length, 6, "at most six leftovers checked in a run");
const busy = [["t1", TODAY, "GS3"], ["t2", TODAY, "GS2"], ["t3", TODAY, "GS1"], ["a", "2026-11-29", "GS3"]];
assert.deepEqual((await quiet(busy)).r.picked, ["t1", "t3", "t2"], "a full day uses no leftovers");
t = await quiet([["t1", TODAY, "GS3"], ["a", "2026-11-29", "GS3"], ["b", "2026-11-29", "GS1"]]);
assert.deepEqual([t.r.picked, t.r.reused], [["t1", "b", "a"], ["b", "a"]], "today's story leads");
const wait = [["t1", TODAY, "GS3", { flags: [P.WAITING] }], ["a", "2026-11-29", "GS3"]];
assert.deepEqual((await quiet(wait)).r.picked, [], "today's stories still being drafted: wait");
assert.deepEqual((await quiet(wait, { now: LATE })).r.picked, ["a"], "from 10:00 it stops waiting");
assert.deepEqual((await quiet([["a", "2026-11-29", "GS3"]])).r.picked, [], "no feed read yet: the morning's retries come first");
assert.deepEqual((await quiet([["a", "2026-11-29", "GS3"]], { now: LATE })).r.picked, ["a"]);
step("quiet days: unused stories of the last three days, through both checks; tragic and flagged ones still wait");

// Why drafts waited (7 Dec 2026: a week of "No Chai today" with no reason anyone could read): counted by kind.
t = await quiet([["s1", TODAY, "GS3", { tone: "tragic" }], ["s2", TODAY, "GS2", { tone: "tragic" }], ["f1", TODAY, "GS1", { flags: ["Number not in source: 12"] }],
  ["f2", TODAY, "GS3", { flags: ["Number not in source: 2026", "Name not in source: Asha Rao"] }], ["v", TODAY, "GS2"]], { ask: () => '{"verdict":"fail","reason":"wrong date"}' });
assert.deepEqual(t.r.why, { "tragic tone": 2, "Number not in source": 2, "Second check": 1 });
assert.equal(D.whyLine(t.r.why), "2 tragic tone, 2 Number not in source, 1 Second check");
assert.equal(D.heldReason("AI draft unavailable (timeout)"), "AI draft unavailable");
assert.equal((await quiet(busy)).r.why, undefined, "nothing held, nothing to explain");
step("the reasons drafts waited are counted, for the log and the owner's email");

// Pooja, 11 Dec 2026: the most important stories first, and the Hindi read once more for spelling.
{
  const rows = [["minor", TODAY, "GS1"], ["big", TODAY, "GS3"], ["mid", TODAY, "GS2"], ["big2", TODAY, "GS2"]];
  const db = new DatabaseSync(":memory:");
  db.exec("CREATE TABLE candidates (id TEXT PRIMARY KEY, day TEXT, source_name TEXT, source_url TEXT, title TEXT, source_text TEXT, score REAL, card_json TEXT, flags TEXT, status TEXT, en_editor TEXT, en_checked_on TEXT, hi_editor TEXT, hi_checked_on TEXT, position INTEGER, created_at TEXT)");
  rows.forEach(([id, d, gs], i) => db.prepare("INSERT INTO candidates VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)").run(id, d, "S", "https://e.org/" + id, id, "text", 50 - i,
    JSON.stringify({ id, gsPaper: gs, tone: "neutral", headline: id, summary: "s", sources: [{ name: "S", url: "https://e.org/" + id }], hi: { headline: "रिजव बैंक ने नियम जारी करदि", summary: "रिजव बैंक ने 5 नियम जारी करदि है।", glossary: [], whyForUpsc: [], keyFacts: [] } }), "[]", "draft", null, null, null, null, null, ""));
  const stmt = (sql, a = []) => ({ bind: (...b) => stmt(sql, b), all: async () => ({ results: db.prepare(sql).all(...a) }), first: async () => db.prepare(sql).get(...a) ?? null,
    run: async () => ({ meta: { changes: Number(db.prepare(sql).run(...a).changes) } }) });
  const env = { DB: { prepare: (s) => stmt(s) } };
  const answer = (q) => q.includes("Rate each story") ? '{"ratings": {"minor": 1, "big": 5, "mid": 3, "big2": 4}}'
    : q.includes("Correct its Hindi") ? JSON.stringify({ headline: "रिज़र्व बैंक ने नियम जारी कर दिए", summary: "रिज़र्व बैंक ने 5 नियम जारी कर दिए हैं।", glossary: [], whyForUpsc: [], keyFacts: [] }) : '{"verdict":"pass"}';
  const ask = async (_e, _p, m) => ({ text: answer(m[0].content) });
  const r = await D.autoPick(env, TODAY, EARLY, ask, ask);
  assert.deepEqual([...r.picked].sort(), ["big", "big2", "mid"], "the minor story loses its place, GS1 or not");
  assert.equal(r.picked[0], "big", "the most important goes first");
  assert.equal(JSON.parse(db.prepare("SELECT card_json FROM candidates WHERE id = 'big'").get().card_json).hi.headline, "रिज़र्व बैंक ने नियम जारी कर दिए");
  const card = { hi: { headline: "क", summary: "5 नियम", glossary: [], whyForUpsc: [], keyFacts: [] } };
  assert.equal(await D.polishHindi(env, card, async () => ({ text: '{"headline":"क","summary":"6 नियम","glossary":[],"whyForUpsc":[],"keyFacts":[]}' })), null, "a changed number keeps the original");
  assert.equal(await D.polishHindi(env, card, async () => { throw new Error("down"); }), null, "no answer keeps the original");
}
step("the most important stories go first; the Hindi is read once more for spelling, never changing a number");

// --- Part 2: the Desk publishes three -----------------------------------------------------------------------------
const BASE = process.env.BASE ?? "http://127.0.0.1:8787";
const TOKEN = process.env.EDITOR_TOKEN;
if (!TOKEN) { console.log("(no EDITOR_TOKEN: skipped the server part)"); process.exit(0); }
const call = async (path, { method = "GET", body, auth = true } = {}) => {
  const res = await fetch(BASE + path, { method, headers: { "content-type": "application/json", ...(auth ? { authorization: "Bearer " + TOKEN } : {}) }, body: body ? JSON.stringify(body) : undefined });
  const text = await res.text();
  let data; try { data = JSON.parse(text); } catch { data = text; }
  return { status: res.status, data };
};
const run = Math.random().toString(36).slice(2, 8);
// Five approved cards: two RBI (GS3), PRS (GS2), NASA Earth Observatory (GS1), ISRO (GS3).
const stories = [
  ["Reserve Bank of India", "RBI keeps repo rate unchanged", "The Reserve Bank of India kept the repo rate at 5.5 per cent."],
  ["Reserve Bank of India", "RBI issues directions on gold loans", "The Reserve Bank of India issued directions on gold loans by banks."],
  ["PRS Legislative Research", "The Tribunals Reforms Bill, 2026", "The Tribunals Reforms Bill, 2026 was introduced in Lok Sabha."],
  ["NASA Earth Observatory", "Sediment plumes at the mouth of the Ganges", "Satellite images show sediment plumes where the Ganges meets the Bay of Bengal."],
  ["ISRO", "ISRO tests an improved first stage of SSLV", "ISRO tested an improved version of the first stage of the Small Satellite Launch Vehicle."],
];
const ids = [];
for (const [sourceName, title, text] of stories) {
  const r = await call("/desk/api/stories", { method: "POST", body: { title, sourceName, sourceUrl: `https://example.gov.in/${run}/${ids.length}`, text } });
  assert.ok(r.data.id, "story queued");
  ids.push(r.data.id);
}
const queue = (await call("/desk/api/queue")).data.candidates;
const paper = (id) => queue.find((c) => c.id === id).card.gsPaper;
assert.deepEqual(ids.map(paper), ["GS3", "GS3", "GS2", "GS1", "GS3"], "each card carries its source's paper");
for (const [k, id] of ids.entries()) {
  const c = queue.find((x) => x.id === id).card;
  await call(`/desk/api/cards/${id}`, { method: "POST", body: { card: { ...c, tone: "neutral", summary: stories[k][2] } } });
  await call(`/desk/api/cards/${id}/approve`, { method: "POST", body: { lang: "en", editor: "Chai test" } });
}
const rbiNote = (await call("/desk/api/queue")).data.candidates.find((c) => c.id === ids[0]);
assert.ok(!rbiNote.flags.some((f) => f.startsWith("Name not in source")), "no false name flag on an RBI card");

let pub = (await call("/desk/api/publish", { method: "POST" })).data;
assert.equal(pub.cards, 3, "five approved, three go out");
let brief = (await call("/brief/latest", { auth: false })).data;
assert.equal(brief.items.length, 3);
assert.deepEqual(new Set(brief.items.map((i) => i.gsPaper)), new Set(["GS1", "GS2", "GS3"]), "one card from each paper");
step("five approved cards, three published: GS1, GS2 and GS3");

// An editor's order wins: the two RBI cards first, in that order; the third slot still goes to a new paper.
await call(`/desk/api/cards/${ids[1]}/position`, { method: "POST", body: { position: 1 } });
await call(`/desk/api/cards/${ids[0]}/position`, { method: "POST", body: { position: 2 } });
pub = (await call("/desk/api/publish", { method: "POST" })).data;
brief = (await call("/brief/latest", { auth: false })).data;
assert.equal(brief.items.length, 3);
assert.deepEqual(brief.items.slice(0, 2).map((i) => i.id), [ids[1], ids[0]]);
assert.notEqual(brief.items[2].gsPaper, "GS3", "the open slot goes to a paper the brief doesn't have");
step("an editor's chosen order still wins; the open slot goes to another paper");

// A draft that fails (no AI on a local server) is tried once more by the next drafting run, then left for the editor.
const lone = (await call("/desk/api/stories", { method: "POST", body: { title: "The Waiting Story Bill, 2026", sourceName: "PRS Legislative Research", sourceUrl: `https://example.gov.in/${run}/wait`, text: "The Waiting Story Bill, 2026 was introduced in Lok Sabha." } })).data.id;
const flagsOf = async (id) => (await call("/desk/api/queue")).data.candidates.find((c) => c.id === id).flags;
assert.ok((await flagsOf(lone)).some((f) => f.startsWith("AI draft unavailable (")), "first try failed");
let log = (await call("/desk/api/pipeline", { method: "POST", body: { fetch: false } })).data.log;
assert.ok(log.some((l) => /^drafted \d+ of [1-9]/.test(l)), "the next run picks it up: " + log.join(" | "));
assert.ok((await flagsOf(lone)).some((f) => f.startsWith("AI draft unavailable twice")), "second try recorded");
log = (await call("/desk/api/pipeline", { method: "POST", body: { fetch: false } })).data.log;
assert.ok(!(await flagsOf(lone)).some((f) => f.startsWith("AI draft unavailable (")), "not tried a third time");
step("a failed draft is tried once more on the next run, then left for the editor");
