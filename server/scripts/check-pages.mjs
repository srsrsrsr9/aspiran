// Syntax-checks the inline scripts of the staff pages (Admin, News desk, coaching-centre console and the shared kit),
// which `tsc` and the web-app check don't see. Part of `npm run check`.
import { readFileSync, writeFileSync, mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { execFileSync } from "node:child_process";

const pages = ["admin", "desk", "institute", "console-kit"];
const dir = mkdtempSync(join(tmpdir(), "pages-"));
let bad = 0;
try {
  for (const p of pages) {
    const html = readFileSync(new URL(`../src/${p}.html`, import.meta.url), "utf8");
    if (p === "admin" || p === "institute") if (!html.includes("<!--KIT-->")) { console.error(`${p}.html: the <!--KIT--> marker is missing`); bad++; }
    [...html.matchAll(/<script[^>]*>([\s\S]*?)<\/script>/g)].forEach((m, i) => {
      const f = join(dir, `${p}-${i}.mjs`);
      writeFileSync(f, m[1]);
      try { execFileSync(process.execPath, ["--check", f], { stdio: "pipe" }); }
      catch (e) { console.error(`${p}.html script ${i + 1}:\n${String(e.stderr)}`); bad++; }
    });
  }
} finally { rmSync(dir, { recursive: true, force: true }); }
if (bad) process.exit(1);
console.log("staff pages: scripts parse");

// The syllabus list must have no holes (a stray ",," once broke Today): every paper has an id and a topics list.
{
  const { PAPERS } = await import("../public/app/syllabus.js");
  const bad = PAPERS.map((p, i) => (p && p.id && Array.isArray(p.topics) ? null : i)).filter((i) => i !== null);
  if (bad.length || Object.keys(PAPERS).length !== PAPERS.length) { console.error(`syllabus.js: empty or broken paper at ${bad.join(", ")}`); process.exit(1); }
  console.log(`syllabus: ${PAPERS.length} papers, no holes`);
}

// An event's currentTarget is null once its handler has awaited: read it first (`const btn = e.currentTarget`).
// A stray `e.currentTarget` after an await broke the coaching console's invite dialog (Dec 2026).
{
  const late = [];
  for (const p of ["admin", "desk", "institute"]) {
    const src = readFileSync(new URL(`../src/${p}.html`, import.meta.url), "utf8");
    for (const m of src.matchAll(/async \(e\) => \{/g)) {
      // The handler's body, by matching braces from its opening one.
      let depth = 0, end = m.index + m[0].length - 1;
      for (; end < src.length; end++) { if (src[end] === "{") depth++; else if (src[end] === "}" && --depth === 0) break; }
      const body = src.slice(m.index + m[0].length, end);
      const firstAwait = body.search(/\bawait\b/);
      const lateUse = firstAwait < 0 ? -1 : body.slice(firstAwait).search(/\be\.currentTarget\b/);
      if (lateUse >= 0) late.push(`${p}.html:${src.slice(0, m.index + m[0].length + firstAwait + lateUse).split("\n").length}`);
    }
  }
  if (late.length) { console.error(`e.currentTarget read after an await (it is null by then): ${late.join(", ")}`); process.exit(1); }
  console.log("staff pages: no late e.currentTarget");
}
