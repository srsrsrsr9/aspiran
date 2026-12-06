// Public topic pages, for search engines and for people who haven't signed in: one page per syllabus topic at
// /learn/<node id>-<slug>, an index at /learn, and /learn/sitemap.xml.
//
// What a topic page shows is a taste, never the library: UPSC's own syllabus lines for the topic, how often UPSC has
// asked it and in which papers, its past questions, and for each approved long read its title, its one-line promise,
// its opening lines and its outline. The rest of every read, the practice and the review stay in the app, behind
// sign-in (isContentRoute in auth.ts).
// UPSC's own papers are public in full (sales build order, step 2): /learn/papers lists them by year, each paper has a
// page (/learn/papers/<paper id>) and each question its own (/learn/papers/<paper id>/<n>), with UPSC's official answer
// where UPSC published a key, and never an answer of ours. Approved content only, the same rule as /library.
// Cached for an hour.

import { libraryRev } from "./content";
import { type Env } from "./shared";
import { flags } from "./staff";
import { NODES, PAPERS } from "../public/app/syllabus.js";
import { LINES } from "../public/app/syllabus-lines.js";

type Item = { id: string; kind: string; data: any };
type Node = { id: string; name: string; paper: { id: string; short: string; name: string; lead: string } };

const esc = (s: unknown) => String(s ?? "").replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]!));
const slug = (s: string) => s.toLowerCase().normalize("NFKD").replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "").slice(0, 70);
export const learnPath = (n: { id: string; name: string }) => `/learn/${n.id}-${slug(n.name)}`;
const en = (v: any): string => (typeof v === "string" ? v : v?.en ?? "");
/** The opening of a read: about `n` words, cut at a sentence end where there is one. */
function opening(text: string, n = 90): string {
  const words = String(text ?? "").replace(/\s+/g, " ").trim().split(" ");
  if (words.length <= n) return words.join(" ");
  const cut = words.slice(0, n).join(" ");
  const stop = cut.lastIndexOf(". ");
  return (stop > cut.length * 0.5 ? cut.slice(0, stop + 1) : cut + " …");
}
const clip = (s: string, n: number) => { const x = s.replace(/\s+/g, " ").trim(); return x.length <= n ? x : x.slice(0, x.lastIndexOf(" ", n - 1) > n * 0.6 ? x.lastIndexOf(" ", n - 1) : n - 1) + " …"; };
const nodesOf = (d: any): string[] => [...new Set([d?.node, ...(Array.isArray(d?.nodes) ? d.nodes : [])].filter((x) => typeof x === "string"))];

const KIND_WORDS: Record<string, [string, string]> = {
  read: ["long read", "long reads"], mock: ["mock paper", "mock papers"], flashcards: ["flashcard deck", "flashcard decks"],
  "mains-skeleton": ["Mains answer frame", "Mains answer frames"], "topic-path": ["start-to-finish topic", "start-to-finish topics"],
  "gs4-case": ["ethics case", "ethics cases"], essay: ["essay", "essays"], printable: ["printable sheet", "printable sheets"],
  "audio-lecture": ["audio talk", "audio talks"], terms: ["term list", "term lists"],
};

interface Asked { paper: PaperMeta; n: string; i: number; text: string }
interface Topic { node: Node; reads: Item[]; pyqTotal: number; byYear: Record<string, number>; asked: Asked[]; counts: Record<string, number>; hasPath: boolean }
interface Q { n: string; nodes: string[]; marks?: number; words?: number; en: { q: string; options?: string[] }; answer?: number | null; explain?: Explain; passage?: { id: string; text: string } }
/** Why UPSC's keyed answer is right, written for Aspiran. Shown only beside an official key, never instead of one. */
interface Explain { why: string; wrong: { option: number; text: string }[]; trap: string }
interface Paper { id: string; exam: "prelims" | "mains"; year: number; paper: string; title: string; sourceUrl: string; key: { status: string; url?: string; dropped?: string[]; provisional?: boolean }; questions: Q[] }

const PAPER_NAME: Record<string, string> = { prelims: "GS Paper I", csat: "CSAT (GS Paper II)", gs1: "GS Paper I", gs2: "GS Paper II", gs3: "GS Paper III", gs4: "GS Paper IV", essay: "Essay" };
const paperName = (p: { exam: string; year: number; paper: string }) => `UPSC ${p.exam === "mains" ? "Mains" : "Prelims"} ${p.year} · ${PAPER_NAME[p.paper] ?? p.paper}`;
const paperPath = (p: { id: string }) => `/learn/papers/${p.id}`;
const qPath = (p: { id: string }, q: { n: string }) => `/learn/papers/${p.id}/${encodeURIComponent(q.n)}`;
// The same papers are on aspiran.in/pyq (the website, since 22 Nov 2026), richer and in Hindi too: search engines are
// pointed there, and these pages leave the /learn sitemap. Slugs match the website's paperSlug (src/lib/content.ts).
const SITE_PYQ = "https://aspiran.in/pyq/";
const sitePaper = (p: { exam: string; year: number; paper: string }) => `${SITE_PYQ}${p.exam}-${p.year}-${p.paper === "prelims" ? "gs1" : p.paper}/`;
const siteQ = (p: { exam: string; year: number; paper: string }, q: { n: string | number }) => `${sitePaper(p)}q${q.n}/`;
const LETTER = "abcd";
/** Papers in reading order: newest year first, Prelims before Mains, then GS1, CSAT, GS2 … Essay. */
const ORDER = ["prelims", "csat", "gs1", "gs2", "gs3", "gs4", "essay"];
const byPaper = (a: PaperMeta | Paper, b: PaperMeta | Paper) => b.year - a.year || (a.exam === b.exam ? 0 : a.exam === "prelims" ? -1 : 1) || ORDER.indexOf(a.paper) - ORDER.indexOf(b.paper);
const nodeById = new Map((NODES as Node[]).map((n) => [n.id, n]));

function toExplain(x: any): Explain | undefined {
  const why = en(x?.why);
  if (!why) return undefined;
  const wrong = (Array.isArray(x.wrong) ? x.wrong : []).filter((w: any) => Number.isInteger(w?.option) && en(w)).map((w: any) => ({ option: w.option, text: en(w) }));
  return { why, wrong, trap: en(x.trap) };
}

function toPaper(d: any): Paper | null {
  if (!d || typeof d.id !== "string" || !/^cs[pm]-\d{4}-[a-z0-9]+$/.test(d.id) || d.sample || !Array.isArray(d.questions)) return null;
  // CSAT comprehension: the paper carries each passage once, and a question names the passage it reads from.
  const passages = new Map<string, string>((Array.isArray(d.passages) ? d.passages : []).filter((x: any) => typeof x?.id === "string" && en(x.en?.text)).map((x: any) => [x.id, en(x.en.text)]));
  const questions: Q[] = d.questions.filter((q: any) => q && typeof q.n === "string" && en(q.en?.q ?? q.q))
    .map((q: any) => ({ n: q.n, nodes: Array.isArray(q.nodes) ? q.nodes : [], marks: q.marks, words: q.words, en: { q: en(q.en?.q ?? q.q), options: Array.isArray(q.en?.options) ? q.en.options : undefined }, answer: q.answer, explain: toExplain(q.explain),
      passage: passages.has(q.passage) ? { id: q.passage, text: passages.get(q.passage)! } : undefined }));
  return { id: d.id, exam: d.exam === "mains" ? "mains" : "prelims", year: Number(d.year), paper: d.paper, title: en(d.title), sourceUrl: d.source?.url ?? "", key: d.answerKey ?? { status: "none" }, questions };
}

// --- What the pages are built from -----------------------------------------------------------------------------
// These pages are what search crawlers hit, thousands of different addresses a day, so each one is a cache miss.
// They used to read the whole library (about 12 MB of JSON) for every page, 100-400 ms of CPU, and Workers Free
// stopped them at its CPU limit (6 Dec 2026). Now D1 does the sifting: a small index (which papers, which
// questions and items sit under which topic) is built by SQL once per library change, kept in R2 and in this
// Worker, and a page then reads only the rows it shows (one paper, or a topic's long reads).

/** A paper without its questions: enough for lists, links and counts. */
interface PaperMeta { id: string; exam: "prelims" | "mains"; year: number; paper: string; nq: number; key: { status: string } }
interface LearnIndex {
  papers: PaperMeta[];                                   // reading order (byPaper)
  q: Record<string, [string, string][]>;                 // paper id → its questions in order: [n, opening of the text]
  pq: Record<string, [string, number][]>;                // topic id → the questions that test it: [paper id, index in q]
  items: Record<string, { c: Record<string, number>; r: string[] }>; // topic id → item counts by kind, newest reads' row ids
}
const LIVE = "en_editor IS NOT NULL AND status = 'approved'";
const PYQ_ROWS = `kind = 'pyq' AND ${LIVE} AND json_valid(json) AND coalesce(json_extract(json, '$.sample'), 0) = 0 AND json_type(json, '$.questions') = 'array'`;
const PAPER_ID = /^cs[pm]-\d{4}-[a-z0-9]+$/;
const LEARN_CACHE = "_cache/learn-index.json"; // serveMedia refuses _cache/, so it is never served
let learnMemo: { mark: string; index: LearnIndex } | null = null;
const EMPTY: LearnIndex = { papers: [], q: {}, pq: {}, items: {} };

async function buildIndex(env: Env): Promise<LearnIndex> {
  // A question's text: { en: { q } } or { q }, each a string or { en }.
  const qText = `CASE json_type(q.value, '$.en.q') WHEN 'text' THEN json_extract(q.value, '$.en.q') WHEN 'object' THEN json_extract(q.value, '$.en.q.en')
    ELSE CASE json_type(q.value, '$.q') WHEN 'text' THEN json_extract(q.value, '$.q') WHEN 'object' THEN json_extract(q.value, '$.q.en') END END`;
  const [papersQ, questionsQ, itemsQ] = await env.DB.batch([
    env.DB.prepare(`SELECT json_extract(json, '$.id') id, json_extract(json, '$.exam') exam, json_extract(json, '$.year') year, json_extract(json, '$.paper') paper,
      coalesce(json_extract(json, '$.answerKey.status'), 'none') ks FROM library WHERE ${PYQ_ROWS} ORDER BY updated_at DESC`),
    env.DB.prepare(`SELECT json_extract(l.json, '$.id') id, l.updated_at u, CAST(q.key AS INTEGER) k, json_extract(q.value, '$.n') n, substr(${qText}, 1, 200) t,
      CASE json_type(q.value, '$.nodes') WHEN 'array' THEN json_extract(q.value, '$.nodes') ELSE '[]' END nodes
      FROM library l, json_each(l.json, '$.questions') q WHERE ${PYQ_ROWS.replace(/\b(kind|en_editor|status|json)\b/g, "l.$1")} ORDER BY l.updated_at DESC, k`),
    // Every other approved item, once per topic it names (node, or nodes[]).
    env.DB.prepare(`SELECT id, kind, node FROM (
        SELECT id, kind, updated_at, json_extract(json, '$.node') node FROM library WHERE kind != 'pyq' AND ${LIVE} AND json_valid(json) AND json_type(json, '$.node') = 'text'
        UNION
        SELECT l.id, l.kind, l.updated_at, n.value FROM library l, json_each(l.json, '$.nodes') n
          WHERE l.kind != 'pyq' AND l.en_editor IS NOT NULL AND l.status = 'approved' AND json_valid(l.json) AND json_type(l.json, '$.nodes') = 'array' AND n.type = 'text'
      ) ORDER BY kind, updated_at DESC`),
  ]);
  const papers: PaperMeta[] = [], seen = new Set<string>();
  for (const r of papersQ.results as any[]) {
    if (typeof r.id !== "string" || !PAPER_ID.test(r.id) || seen.has(r.id)) continue;
    seen.add(r.id);
    papers.push({ id: r.id, exam: r.exam === "mains" ? "mains" : "prelims", year: Number(r.year), paper: String(r.paper), nq: 0, key: { status: String(r.ks) } });
  }
  const byId = new Map(papers.map((p) => [p.id, p]));
  // The newest row of each paper id is the one shown (the same as the library's order).
  const owner = new Map<string, string>();
  const q: LearnIndex["q"] = {}, pq: LearnIndex["pq"] = {};
  for (const r of questionsQ.results as any[]) {
    const p = byId.get(r.id);
    if (!p || (owner.get(r.id) ?? r.u) !== r.u) continue;
    owner.set(r.id, r.u);
    if (typeof r.n !== "string" || typeof r.t !== "string" || !r.t) continue;
    const list = (q[p.id] ??= []), i = list.length;
    list.push([r.n, clip(r.t, 150)]);
    let nodes: unknown[] = [];
    try { nodes = JSON.parse(r.nodes); } catch { /* none */ }
    for (const id of new Set(nodes.filter((x): x is string => typeof x === "string" && nodeById.has(x)))) (pq[id] ??= []).push([p.id, i]);
  }
  for (const p of papers) p.nq = q[p.id]?.length ?? 0;
  papers.sort(byPaper);
  const items: LearnIndex["items"] = {};
  for (const r of itemsQ.results as any[]) {
    if (!nodeById.has(r.node)) continue;
    const t = (items[r.node] ??= { c: {}, r: [] });
    t.c[r.kind] = (t.c[r.kind] ?? 0) + 1;
    if (r.kind === "read" && t.r.length < 12) t.r.push(r.id);
  }
  return { papers, q, pq, items };
}

/** The index, from this Worker's memory, else R2, else built (and kept) for this library version. */
async function learnIndex(env: Env, ctx: ExecutionContext): Promise<LearnIndex> {
  if (!(await flags(env)).library) return EMPTY;
  const rev = await libraryRev(env);
  const mark = `learn1|${rev ?? "h" + Math.floor(Date.now() / 3_600_000)}`;
  if (learnMemo?.mark === mark) return learnMemo.index;
  let index: LearnIndex | null = null;
  const hit = await env.MEDIA?.get(LEARN_CACHE).catch(() => null);
  if (hit && hit.customMetadata?.mark === mark) index = await hit.json<LearnIndex>().catch(() => null);
  else await hit?.body.cancel();
  if (!index) {
    // If the library can't be read, the pages still stand on the syllabus alone.
    index = await buildIndex(env).catch((e) => { console.error("learn index", e); return null; });
    if (!index) return EMPTY;
    if (env.MEDIA) ctx.waitUntil(env.MEDIA.put(LEARN_CACHE, JSON.stringify(index), { httpMetadata: { contentType: "application/json" }, customMetadata: { mark } }).then(() => {}, () => {}));
  }
  learnMemo = { mark, index };
  return index;
}

const pyqCount = (ix: LearnIndex, id: string) => ix.pq[id]?.length ?? 0;

/** One topic: counts from the index, and its long reads (at most 12 rows) from D1. */
async function topicOf(env: Env, ix: LearnIndex, node: Node): Promise<Topic> {
  const meta = new Map(ix.papers.map((p) => [p.id, p]));
  const asked: Asked[] = [];
  for (const [pid, i] of ix.pq[node.id] ?? []) {
    const p = meta.get(pid), x = ix.q[pid]?.[i];
    if (p && x) asked.push({ paper: p, n: x[0], i, text: x[1] });
  }
  asked.sort((a, b) => byPaper(a.paper, b.paper) || a.i - b.i);
  const byYear: Record<string, number> = {};
  for (const a of asked) byYear[a.paper.year] = (byYear[a.paper.year] ?? 0) + 1;
  const it = ix.items[node.id] ?? { c: {}, r: [] };
  let reads: Item[] = [];
  if (it.r.length) {
    const { results } = await env.DB.prepare(`SELECT id, kind, json, en_editor FROM library WHERE id IN (${it.r.map(() => "?").join(",")}) AND ${LIVE}`).bind(...it.r).all<{ id: string; kind: string; json: string; en_editor: string }>();
    const rows = new Map(results.map((r) => [r.id, r]));
    reads = it.r.map((id) => rows.get(id)).filter((r): r is NonNullable<typeof r> => !!r).flatMap((r) => {
      try { const data = JSON.parse(r.json); data.review = { en: { checkedBy: r.en_editor } }; return [{ id: r.id, kind: r.kind, data }]; } catch { return []; }
    });
  }
  return { node, reads, pyqTotal: asked.length, byYear, asked, counts: it.c, hasPath: (it.c["topic-path"] ?? 0) > 0 };
}

/** One whole paper, read by its id. */
async function paperOf(env: Env, id: string): Promise<Paper | null> {
  const { results } = await env.DB.prepare(`SELECT json FROM library WHERE ${PYQ_ROWS} AND json_extract(json, '$.id') = ? ORDER BY updated_at DESC LIMIT 1`).bind(id).all<{ json: string }>();
  try { return results[0] ? toPaper(JSON.parse(results[0].json)) : null; } catch { return null; }
}

const indexable = (t: Topic) => t.reads.length > 0 || t.pyqTotal > 0;

const CSS = `:root{--bg:#0b0d1a;--card:#141830;--ink:#eef0ff;--mute:#a9b0d6;--chai:#f0b46a;--line:#262b4d}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--ink);font:17px/1.6 system-ui,-apple-system,"Segoe UI",Roboto,"Noto Sans",sans-serif}
main{max-width:760px;margin:0 auto;padding:20px 16px 64px}a{color:var(--chai)}h1{font:800 clamp(28px,6vw,40px)/1.15 Georgia,serif;margin:14px 0 8px}
h2{font:700 22px/1.25 Georgia,serif;margin:36px 0 10px}h3{font-size:18px;margin:0 0 6px}.crumb,.small{font-size:14px;color:var(--mute)}
.card{background:var(--card);border:1px solid var(--line);border-radius:14px;padding:16px;margin:12px 0}
.btn{display:inline-block;background:var(--chai);color:#1b1205;font-weight:700;padding:12px 18px;border-radius:999px;text-decoration:none;margin:6px 8px 6px 0}
.btn.ghost{background:none;color:var(--ink);border:1px solid var(--line)}ul{padding-left:20px}li{margin:4px 0}
.lock{color:var(--mute)}.lock li::marker{content:"🔒 "}.top{display:flex;justify-content:space-between;align-items:center}
.brand{font:800 20px Georgia,serif;color:var(--ink);text-decoration:none}.q{border-left:3px solid var(--chai);padding-left:12px;margin:14px 0}
table{border-collapse:collapse}td,th{padding:4px 12px 4px 0;text-align:left;font-size:15px}footer{margin-top:48px;font-size:13px;color:var(--mute)}`;

function shell(env: Env, o: { title: string; desc: string; path: string; body: string; noindex?: boolean; ld?: unknown; canonical?: string }): Response {
  const base = (env.PUBLIC_BASE_URL || "https://app.aspiran.in").replace(/\/$/, "");
  const ph = /^phc_\w{20,80}$/.test(env.POSTHOG_KEY ?? "") ? `<script>!function(t,e){var o,n,p,r;e.__SV||(window.posthog=e,e._i=[],e.init=function(i,s,a){function g(t,e){var o=e.split(".");2==o.length&&(t=t[o[0]],e=o[1]),t[e]=function(){t.push([e].concat(Array.prototype.slice.call(arguments,0)))}}(p=t.createElement("script")).type="text/javascript",p.crossOrigin="anonymous",p.async=!0,p.src=s.api_host.replace(".i.posthog.com","-assets.i.posthog.com")+"/static/array.js",(r=t.getElementsByTagName("script")[0]).parentNode.insertBefore(p,r);var u=e;for(void 0!==a?u=e[a]=[]:a="posthog",u.people=u.people||[],u.toString=function(t){var e="posthog";return"posthog"!==a&&(e+="."+a),t||(e+=" (stub)"),e},u.people.toString=function(){return u.toString(1)+".people (stub)"},o="init capture register register_once unregister opt_out_capturing has_opted_out_capturing opt_in_capturing reset isFeatureEnabled getFeatureFlag onFeatureFlags".split(" "),n=0;n<o.length;n++)g(u,o[n]);e._i.push([i,s,a])},e.__SV=1)}(document,window.posthog||[]);posthog.init(${JSON.stringify(env.POSTHOG_KEY)},{api_host:${JSON.stringify(env.POSTHOG_HOST || "https://eu.i.posthog.com")},persistence:"memory",person_profiles:"identified_only"})</script>` : "";
  const html = `<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>${esc(o.title)}</title><meta name="description" content="${esc(o.desc)}">
<link rel="canonical" href="${o.canonical ?? base + o.path}">${o.noindex ? '<meta name="robots" content="noindex">' : ""}
<meta property="og:title" content="${esc(o.title)}"><meta property="og:description" content="${esc(o.desc)}"><meta property="og:type" content="article"><meta property="og:url" content="${o.canonical ?? base + o.path}"><meta property="og:image" content="https://aspiran.in/og-2026-11.png">
<link rel="icon" href="/app/icon.svg" type="image/svg+xml"><meta name="theme-color" content="#0b0d1a"><style>${CSS}</style>
${o.ld ? `<script type="application/ld+json">${JSON.stringify(o.ld).replace(/</g, "\\u003c")}</script>` : ""}${ph}</head>
<body><main><div class="top"><a class="brand" href="https://aspiran.in/">Aspiran</a><a class="small" href="/learn">All UPSC topics</a></div>
${o.body}
<footer>Aspiran is a study app for UPSC Civil Services aspirants, in English and Hindi. Not affiliated with UPSC. Past questions are from UPSC's published papers.
<br><a href="https://aspiran.in/privacy">Privacy</a> · <a href="https://aspiran.in/terms">Terms</a></footer></main></body></html>`;
  return new Response(html, { headers: { "content-type": "text/html; charset=utf-8", "cache-control": "public, max-age=3600", "x-frame-options": "DENY", "referrer-policy": "strict-origin-when-cross-origin" } });
}

const CTA = (label = "Try one whole topic free, no sign-up") =>
  `<p><a class="btn" href="/app/#try" data-ph-capture-attribute-cta="try">${esc(label)}</a><a class="btn ghost" href="/app/" data-ph-capture-attribute-cta="app">Open Aspiran</a></p>`;

function topicPage(env: Env, t: Topic): Response {
  const n = t.node;
  const lines: string[] = (LINES as Record<string, string[]>)[n.id] ?? [];
  const years = Object.keys(t.byYear).sort();
  const inApp = Object.entries(t.counts).filter(([k]) => KIND_WORDS[k]).map(([k, c]) => `${c} ${KIND_WORDS[k][c === 1 ? 0 : 1]}`);
  if (t.pyqTotal) inApp.push(`${t.pyqTotal} past question${t.pyqTotal === 1 ? "" : "s"} with answers and review`);
  const reads = t.reads.map((r) => {
    // Two shapes are live: the library's ({ sections: { en: [{ heading, body }] }, recall: { en } }) and the pack's ({ en: { sections: [{ head, body }], dek } }).
    const d = r.data;
    const secs: { head: string; body: string }[] = ((Array.isArray(d.sections) ? d.sections : d.sections?.en) ?? d.en?.sections ?? []).map((x: any) => ({ head: x.heading ?? x.head ?? "", body: x.body ?? "" }));
    const dek = en(d.dek) || d.en?.dek || en(d.summary) || "";
    const recall = (d.recall?.en ?? d.en?.selfCheck ?? []).length;
    return `<div class="card"><h3>${esc(en(d.title))}</h3><p class="small">${d.minutes ? `${esc(d.minutes)} min read · ` : ""}Checked by ${esc(d.review?.en?.checkedBy ?? "our editors")}</p>
${dek ? `<p><em>${esc(dek)}</em></p>` : ""}${secs[0] ? `<p>${secs[0].head ? `<strong>${esc(secs[0].head)}.</strong> ` : ""}${esc(opening(secs[0].body))}</p>` : ""}
${secs.length > 1 ? `<p class="small">The rest of this read, in the app:</p><ul class="lock">${secs.slice(1).filter((x) => x.head).map((x) => `<li>${esc(x.head)}</li>`).join("")}${recall ? `<li>${recall} recall questions that come back before you forget</li>` : ""}</ul>` : ""}</div>`;
  }).join("");
  const body = `<p class="crumb"><a href="/learn">UPSC syllabus</a> › ${esc(n.paper.name)}</p>
<h1>${esc(n.name)}</h1>
<p>${esc(n.paper.short)} · ${esc(n.paper.lead)}</p>
${CTA()}
${lines.length ? `<h2>What UPSC's syllabus says</h2><ul>${lines.map((l) => `<li>${esc(l)}</li>`).join("")}</ul>` : ""}
${t.pyqTotal ? `<h2>Asked ${t.pyqTotal} time${t.pyqTotal === 1 ? "" : "s"} by UPSC</h2>
<table><tr><th>Year</th><th>Questions</th><th>Papers</th></tr>${years.slice().reverse().map((y) => {
    const ps = [...new Map(t.asked.filter((a) => String(a.paper.year) === y).map((a) => [a.paper.id, a.paper])).values()];
    return `<tr><td>${esc(y)}</td><td>${t.byYear[y]}</td><td>${ps.map((p) => `<a href="${paperPath(p)}">${esc(p.exam === "mains" ? "Mains" : "Prelims")} ${esc(PAPER_NAME[p.paper] ?? p.paper)}</a>`).join(", ")}</td></tr>`;
  }).join("")}</table>
<p class="small">Counted from the UPSC papers on Aspiran so far (<a href="/learn/papers">see which</a>), not every year UPSC has held.</p>
<h2>Every past question on this topic</h2><ul>${t.asked.slice(0, 80).map((a) => `<li><a href="${qPath(a.paper, a)}">${esc(a.paper.exam === "mains" ? "Mains" : "Prelims")} ${esc(a.paper.year)}${a.paper.paper === "csat" ? " CSAT" : a.paper.exam === "mains" ? ` ${esc(PAPER_NAME[a.paper.paper] ?? "")}` : ""}, Q${esc(a.n)}</a>: ${esc(a.text)}</li>`).join("")}</ul>${t.asked.length > 80 ? `<p class="small">And ${t.asked.length - 80} more in the papers.</p>` : ""}` : ""}
${reads ? `<h2>Start reading</h2>${reads}` : ""}
${inApp.length ? `<h2>In the app for this topic</h2><ul>${inApp.map((x) => `<li>${esc(x)}</li>`).join("")}</ul>` : ""}
<h2>Remember it, don't just read it</h2>
<p>Most of what you read today is gone in a month unless something brings it back. Aspiran asks you first, then shows you, and brings each idea back just before you'd forget it. No streaks, no ranks.</p>
${CTA(t.hasPath ? "Do this topic start to finish, free" : undefined)}`;
  const desc = `${n.name} for UPSC ${n.paper.short}: the syllabus lines${t.pyqTotal ? `, ${t.pyqTotal} past questions` : ""}${t.reads.length ? ` and ${t.reads.length} short reads to start with` : ""}. Free to try, in English and Hindi.`;
  return shell(env, {
    title: `${n.name}: UPSC ${n.paper.short} syllabus, past questions and notes | Aspiran`, desc: desc.slice(0, 300), path: learnPath(n), body, noindex: !indexable(t),
    ld: { "@context": "https://schema.org", "@type": "LearningResource", name: `${n.name} (UPSC ${n.paper.short})`, description: desc, inLanguage: "en", educationalLevel: "UPSC Civil Services Examination", provider: { "@type": "Organization", name: "Aspiran", url: "https://aspiran.in" }, isAccessibleForFree: true },
  });
}

function keyNote(p: Paper): string {
  if (p.exam === "mains") return "Mains papers have no answer key: UPSC marks written answers.";
  if (p.key.status === "official") return `Answers are from <a href="${esc(p.key.url ?? "")}" rel="nofollow">UPSC's ${p.key.provisional ? "provisional" : "official"} answer key</a>${p.key.dropped?.length ? `. UPSC dropped question${p.key.dropped.length === 1 ? "" : "s"} ${esc(p.key.dropped.join(", "))}` : ""}.`;
  return "UPSC hasn't published an answer key for this paper that we hold, so no answers are shown. We never guess one.";
}
const answerLine = (p: Paper, q: Q) => p.exam !== "prelims" ? "" : (p.key.dropped ?? []).includes(q.n) ? `<p class="small">UPSC dropped this question in its key.</p>`
  : p.key.status === "official" && typeof q.answer === "number" ? `<p><strong>UPSC's answer: (${LETTER[q.answer]})</strong>${p.key.provisional ? ` <span class="small">(provisional key)</span>` : ""}</p>` : "";
/** The explanation, only when UPSC's key gives this question an answer (never for a dropped question or a paper with no key). */
const explainBlock = (p: Paper, q: Q) => !q.explain || p.key.status !== "official" || typeof q.answer !== "number" ? "" : `<h2>Why (${LETTER[q.answer]})</h2><p>${esc(q.explain.why)}</p>${q.explain.wrong.length ? `<ul>${q.explain.wrong.map((w) => `<li><strong>(${LETTER[w.option] ?? "?"})</strong> ${esc(w.text)}</li>`).join("")}</ul>` : ""}${q.explain.trap ? `<p><strong>The trap:</strong> ${esc(q.explain.trap)}</p>` : ""}`;
const qText = (s: string) => s.split("\n").map((l) => esc(l)).join("<br>");
const options = (q: Q) => q.en.options?.length ? `<ol type="a">${q.en.options.map((o) => `<li>${esc(o)}</li>`).join("")}</ol>` : "";
const topicLinks = (q: Q) => q.nodes.map((id) => nodeById.get(id)).filter(Boolean).map((n) => `<a href="${learnPath(n!)}">${esc(n!.name)}</a>`).join(", ");
/** A CSAT passage, printed once above the first question that reads from it. */
const passageBlock = (q: Q) => q.passage ? `<div class="card passage"><p class="small">Passage</p><p>${qText(q.passage.text)}</p></div>` : "";
const firstOfPassage = (p: Paper, q: Q) => !!q.passage && p.questions[p.questions.indexOf(q) - 1]?.passage?.id !== q.passage.id;
const marksLine = (q: Q) => q.marks ? `<span class="small">${q.marks} marks${q.words ? ` · ${q.words} words` : ""}</span>` : "";

function papersIndex(env: Env, papers: PaperMeta[]): Response {
  const years = [...new Set(papers.map((p) => p.year))].sort((a, b) => b - a);
  const total = papers.reduce((s, p) => s + p.nq, 0);
  const body = `<p class="crumb"><a href="/learn">UPSC syllabus</a> › Past papers</p>
<h1>UPSC Civil Services past papers, by year</h1>
<p>${papers.length} papers and ${total} questions, word for word from UPSC's own question papers. Prelims answers come only from UPSC's official answer keys. Every question links to the syllabus topic it tests.</p>${CTA("Practise these with spaced review, free")}
${years.map((y) => `<h2>${y}</h2><ul>${papers.filter((p) => p.year === y).map((p) => `<li><a href="${paperPath(p)}">${esc(paperName(p))}</a> <span class="small">· ${p.nq} questions${p.exam === "prelims" ? (p.key.status === "official" ? " · UPSC key" : " · no key yet") : ""}</span></li>`).join("")}</ul>`).join("")}`;
  return shell(env, { title: "UPSC Civil Services past papers by year: Prelims, CSAT and Mains | Aspiran", desc: `${papers.length} UPSC Civil Services papers (Prelims GS, CSAT, Mains GS and Essay), word for word from UPSC, with UPSC's official answer keys and the syllabus topic of every question.`, path: "/learn/papers", body, noindex: !papers.length, canonical: SITE_PYQ });
}

function paperPage(env: Env, p: Paper): Response {
  const body = `<p class="crumb"><a href="/learn">UPSC syllabus</a> › <a href="/learn/papers">Past papers</a> › ${p.year}</p>
<h1>${esc(paperName(p))}</h1>
<p>${p.questions.length} questions, word for word from <a href="${esc(p.sourceUrl)}" rel="nofollow">UPSC's question paper</a>. ${keyNote(p)}</p>${CTA()}
${p.questions.map((q) => `${firstOfPassage(p, q) ? passageBlock(q) : ""}<div class="card" id="q${esc(q.n)}"><h3><a href="${qPath(p, q)}">Question ${esc(q.n)}</a> ${marksLine(q)}</h3><p>${qText(q.en.q)}</p>${options(q)}${answerLine(p, q)}${q.nodes.length ? `<p class="small">Syllabus: ${topicLinks(q)}</p>` : ""}</div>`).join("")}
${CTA("Answer these in the app, with review that brings them back")}`;
  return shell(env, { title: `${paperName(p)}: all ${p.questions.length} questions${p.key.status === "official" ? " with UPSC's answer key" : ""} | Aspiran`, desc: `${paperName(p)}, word for word from UPSC: ${p.questions.length} questions${p.exam === "prelims" && p.key.status === "official" ? ", with UPSC's official answers" : ""}, each linked to its syllabus topic.`, path: paperPath(p), canonical: sitePaper(p), body,
    ld: { "@context": "https://schema.org", "@type": "LearningResource", name: paperName(p), learningResourceType: "Past exam paper", educationalLevel: "UPSC Civil Services Examination", inLanguage: "en", isAccessibleForFree: true, provider: { "@type": "Organization", name: "Aspiran", url: "https://aspiran.in" } } });
}

function questionPage(env: Env, p: Paper, q: Q, ix: LearnIndex): Response {
  const i = p.questions.indexOf(q), prev = p.questions[i - 1], next = p.questions[i + 1];
  const asked = [...new Set(q.nodes)].map((id) => nodeById.get(id)).filter((n): n is Node => !!n && pyqCount(ix, n.id) > 0)
    .map((n) => { const c = pyqCount(ix, n.id); return `<li><a href="${learnPath(n)}">${esc(n.name)}</a>: asked ${c} time${c === 1 ? "" : "s"} in the papers on Aspiran</li>`; }).join("");
  const body = `<p class="crumb"><a href="/learn/papers">Past papers</a> › <a href="${paperPath(p)}">${esc(paperName(p))}</a></p>
<h1>${esc(paperName(p))}, question ${esc(q.n)}</h1>
${passageBlock(q)}<div class="q"><p>${qText(q.en.q)}</p>${options(q)}<p>${marksLine(q)}</p></div>
${answerLine(p, q)}${explainBlock(p, q)}<p class="small">${p.exam === "prelims" ? keyNote(p) : "Word for word from UPSC's question paper."} <a href="${esc(p.sourceUrl)}" rel="nofollow">The paper on upsc.gov.in</a>.</p>
${asked ? `<h2>The syllabus topic it tests</h2><ul>${asked}</ul>` : ""}
${CTA(p.exam === "mains" ? "Write this answer in the app and mark it, free" : "Try questions like this with spaced review, free")}
<p>${prev ? `<a href="${qPath(p, prev)}">← Question ${esc(prev.n)}</a>` : ""}${prev && next ? " · " : ""}${next ? `<a href="${qPath(p, next)}">Question ${esc(next.n)} →</a>` : ""}</p>`;
  const lead = clip(q.en.q, 110);
  return shell(env, { title: `${lead} | ${paperName(p)} Q${q.n} | Aspiran`.slice(0, 180), desc: `${paperName(p)}, question ${q.n}: ${clip(q.en.q, 200)}${p.exam === "prelims" && typeof q.answer === "number" && p.key.status === "official" ? " With UPSC's official answer." : ""}`, path: qPath(p, q), canonical: siteQ(p, q), body,
    ld: { "@context": "https://schema.org", "@type": "Quiz", name: `${paperName(p)}, question ${q.n}`, educationalLevel: "UPSC Civil Services Examination", inLanguage: "en", isAccessibleForFree: true, provider: { "@type": "Organization", name: "Aspiran", url: "https://aspiran.in" } } });
}

function indexPage(env: Env, ix: LearnIndex): Response {
  const papers = ix.papers;
  const body = `<h1>The UPSC syllabus, topic by topic</h1>
<p>Every topic of the Civil Services exam: what the syllabus says, what UPSC has asked, and where to start. Pick one.</p>${CTA()}
${papers.length ? `<p><a href="/learn/papers">All ${papers.length} UPSC past papers, by year</a>: ${papers.reduce((s, p) => s + p.nq, 0)} questions with UPSC's own answer keys.</p>` : ""}
${(PAPERS as any[]).map((p) => `<h2>${esc(p.name)}</h2><p class="small">${esc(p.lead)}</p><ul>${p.topics.map((name: string, i: number) => {
    const id = `${p.id === "prelims" ? "pre" : p.id}-${i + 1}`, c = pyqCount(ix, id);
    return `<li><a href="${learnPath({ id, name })}">${esc(name)}</a>${c ? ` <span class="small">· asked ${c} time${c === 1 ? "" : "s"}</span>` : ""}</li>`;
  }).join("")}</ul>`).join("")}`;
  return shell(env, { title: "UPSC syllabus, topic by topic: past questions and notes | Aspiran", desc: "Every topic of the UPSC Civil Services syllabus, with UPSC's own wording, real past questions and short reads to start with. Free to try, in English and Hindi.", path: "/learn", body });
}

export async function learnRoute(req: Request, env: Env, path: string, ctx: ExecutionContext): Promise<Response | null> {
  if (path === "/robots.txt") {
    const base = (env.PUBLIC_BASE_URL || new URL(req.url).origin).replace(/\/$/, "");
    return new Response(`User-agent: *\nAllow: /learn\nAllow: /app/\nDisallow: /admin\nDisallow: /desk\nDisallow: /media/\n\nSitemap: ${base}/learn/sitemap.xml\n`, { headers: { "content-type": "text/plain; charset=utf-8", "cache-control": "public, max-age=86400" } });
  }
  if (path !== "/learn" && !path.startsWith("/learn/")) return null;
  if (req.method !== "GET" && req.method !== "HEAD") return null;
  const cache = (globalThis as any).caches?.default as Cache | undefined;
  const key = new Request(new URL(path, req.url).toString());
  const hit = await cache?.match(key);
  if (hit) return hit;

  const ix = await learnIndex(env, ctx);
  let res: Response;
  if (path === "/learn") res = indexPage(env, ix);
  else if (path === "/learn/sitemap.xml") {
    const base = (env.PUBLIC_BASE_URL || new URL(req.url).origin).replace(/\/$/, "");
    const urls = ["/learn", ...(NODES as Node[]).filter((n) => (ix.items[n.id]?.c.read ?? 0) > 0 || pyqCount(ix, n.id) > 0).map((n) => learnPath(n))];
    res = new Response(`<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n${urls.map((u) => `<url><loc>${base}${u}</loc></url>`).join("\n")}\n</urlset>\n`, { headers: { "content-type": "application/xml; charset=utf-8", "cache-control": "public, max-age=3600" } });
  } else if (path === "/learn/papers" || path === "/learn/papers/") {
    res = papersIndex(env, ix.papers);
  } else if (path.startsWith("/learn/papers/")) {
    const m = path.match(/^\/learn\/papers\/(cs[pm]-\d{4}-[a-z0-9]+)(?:\/([0-9a-z]+))?\/?$/);
    const p = m && ix.papers.some((x) => x.id === m[1]) ? await paperOf(env, m[1]) : null;
    if (!p) return new Response("Not found", { status: 404 });
    if (m![2]) {
      const q = p.questions.find((x) => x.n === m![2]);
      if (!q) return new Response("Not found", { status: 404 });
      res = questionPage(env, p, q, ix);
    } else res = paperPage(env, p);
  } else {
    const id = path.match(/^\/learn\/([a-z0-9]+-\d+)(?:-[a-z0-9-]*)?$/)?.[1];
    const n = id ? nodeById.get(id) : undefined;
    if (!n) return new Response("Not found", { status: 404 });
    if (path !== learnPath(n)) return Response.redirect(new URL(learnPath(n), req.url).toString(), 301);
    res = topicPage(env, await topicOf(env, ix, n));
  }
  if (cache && res.status === 200) ctx.waitUntil(cache.put(key, res.clone()));
  return res;
}
