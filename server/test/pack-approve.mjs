// Pack import publishes by itself (owner, 13 Dec 2026), against a running local server: the real syllabus pack (which
// carries the six "Prelims traps" sets) imports through scripts/import-pack.mjs and what it added is approved in English,
// and in Hindi where the item has Hindi; a second import changes nothing; `npm run unapprove` takes the pack back to
// drafts and `npm run approve` publishes it again; a broken item stays a draft; older drafts the import didn't touch
// stay drafts; `--draft` imports without approving.
//   EDITOR_TOKEN=... node --import ./test/dev-auth.mjs test/pack-approve.mjs   (BASE defaults to http://127.0.0.1:8787)
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { createHash } from "node:crypto";
import { mkdtempSync, readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

const BASE = process.env.BASE ?? "http://127.0.0.1:8787";
const TOKEN = process.env.EDITOR_TOKEN;
if (!TOKEN) throw new Error("Set EDITOR_TOKEN to the value in your .dev.vars");
const step = (name) => console.log("✓", name);
const run = (script, ...args) => execFileSync(process.execPath, [join(import.meta.dirname, "..", "scripts", script), ...args], { env: { ...process.env, BASE, EDITOR_TOKEN: TOKEN }, encoding: "utf8" });
const library = async (pack) => (await (await fetch(BASE + "/desk/api/library", { headers: { authorization: "Bearer " + TOKEN } })).json()).filter((r) => r.pack === pack);
const sha = (b) => createHash("sha256").update(b).digest("hex");

// A small pack of our own: one draft imported earlier and left alone, then the real syllabus pack's trap sets.
const dir = mkdtempSync(join(tmpdir(), "pack-approve-"));
execFileSync(process.execPath, [join(import.meta.dirname, "..", "scripts", "syllabus.mjs"), "pack", dir], { encoding: "utf8" });
const manifest = JSON.parse(readFileSync(join(dir, "manifest.json"), "utf8"));
const pack = "test-approve-" + Date.now();
manifest.packId = pack;
const traps = manifest.entry.mocks.filter((p) => /trap-/.test(p));
assert.equal(traps.length, 6, "six trap sets in the syllabus pack");
const first = manifest.entry.mocks.find((p) => !/trap-/.test(p));
const save = (entry) => writeFileSync(join(dir, "manifest.json"), JSON.stringify({ ...manifest, entry }));

// 1. An earlier import as drafts (--draft): one full mock, left unapproved on purpose.
save({ mocks: [first] });
assert.match(run("import-pack.mjs", dir, "--draft"), /Imported as drafts/);
assert.equal((await library(pack)).filter((r) => r.status === "draft").length, 1);
step("--draft imports without approving");

// 2. Now the traps, plus one broken quiz (answer out of range): the import approves the traps only.
mkdirSync(join(dir, "quizzes"), { recursive: true });
const broken = Buffer.from(JSON.stringify({
  schema: "upsc-pods/quiz-pack@1", id: "broken-quiz", title: { en: "Broken", hi: "टूटा" },
  questions: [{ en: { q: "Two plus two?", options: ["3", "4"], answerIndex: 7 }, hi: { q: "दो और दो?", options: ["3", "4"], answerIndex: 7 } }],
}));
writeFileSync(join(dir, "quizzes", "broken-quiz.json"), broken);
manifest.files.push({ path: "quizzes/broken-quiz.json", sha256: sha(broken) });
save({ mocks: [first, ...traps], quizzes: ["quizzes/broken-quiz.json"] });
const out = run("import-pack.mjs", dir);
assert.match(out, /Published 6 items/, out);
assert.match(out, /held as a draft: quiz:broken-quiz: .*out of range/, out);
let rows = await library(pack);
const trapRows = rows.filter((r) => r.status === "approved");
assert.equal(trapRows.length, 6, "six trap sets approved");
for (const r of trapRows) assert.ok(r.en_editor && r.en_checked_on, r.id + " has an English approval");
assert.ok(trapRows.every((r) => !!r.hi_editor === JSON.stringify(r.data).includes('"hi"')), "Hindi approved exactly where there is Hindi");
assert.equal(rows.filter((r) => r.status === "draft").length, 2, "the older draft and the broken quiz stay drafts");
step("import publishes what it added (English, Hindi where present); broken and older drafts stay drafts");

// 3. Again: nothing changed, nothing to approve.
assert.match(run("import-pack.mjs", dir), /Nothing new or changed/);
step("a second import changes nothing");

// 4. Undo, then approve the whole pack.
assert.match(run("pack-approve.mjs", "--undo", pack), /Took back 6 items/);
rows = await library(pack);
assert.equal(rows.filter((r) => r.status === "approved").length, 0, "all drafts again");
assert.ok(rows.every((r) => !r.en_editor && !r.hi_editor));
const again = run("pack-approve.mjs", pack);
assert.match(again, /Published 7 items/, again);
assert.match(again, /held as a draft: quiz:broken-quiz/);
assert.equal((await library(pack)).filter((r) => r.status === "approved").length, 7);
step("unapprove takes the pack back; approve publishes every draft but the broken one");
