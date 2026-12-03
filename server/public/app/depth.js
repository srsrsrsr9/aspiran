// How deep the syllabus goes, from the approved library this browser already has: per topic, the past UPSC questions
// under it (kind "pyq", each question names its syllabus nodes) and the pieces that teach it (every playable piece and
// long read). Feeds the setup reveal, the Syllabus tab's opening line, Chotu's daily pointer and a topic's own page.
//
// Placing pieces mirrors Android (PrepHome.kt paperDepths, Prep.kt subjectOf) and server/src/coverage.ts: a piece's
// syllabus nodes if it names any, else its subject (the id's first part, or a few words in the title) and, where a topic
// has them, the topic's words. Keep the subjects and words in step with coverage.ts.

import * as SY from "./syllabus.js";

const t = (subjects, words) => ({ subjects, words: words ? new RegExp(words, "i") : null });
/** Per common paper, in syllabus.js order: the subjects each topic draws on, and its words (coverage.ts SYLLABUS). */
const PLACE = {
  prelims: [t(["ir", "eco", "env", "sci", "more"]), t(["his", "anc", "art"]), t(["geo"]), t(["pol"]), t(["eco", "soc"]), t(["env"]), t(["sci"])],
  csat: [t(["csat"], "comprehen|passage|read"), t(["csat"], "logic|reason|syllog|puzzle|series"), t(["csat"], "decision|problem"),
    t(["csat"], "mental|pattern|direction|blood|calendar|clock"), t(["csat"], "number|numer|data|percent|ratio|average|graph|table"), t(["csat"], "communicat|interpersonal")],
  gs1: [t(["art", "anc"]), t(["his"], "british|company|1857|colonial|reform|modern|plassey|governor"),
    t(["his"], "freedom|congress|gandhi|swadeshi|movement|quit|nehru|bose|satyagraha"), t(["his"], "partition|integration|states reorgan|independence|1947|princely"),
    t(["his"], "world|revolution|war|french|russian|industrial"), t(["soc"]), t(["geo"], "plate|ocean|current|atmos|climate|earth|wind|monsoon|nino"),
    t(["geo"], "resource|mineral|industr|agri|crop|energy"), t(["geo"], "earthquake|tsunami|cyclone|volcan|flood|landslide")],
  gs2: [t(["pol"], "constitution|preamble|amendment|basic structure|right|article|duty|directive"), t(["pol"], "federal|state|governor|centre|finance commission|schedule"),
    t(["pol"], "parliament|lok sabha|rajya|bill|session|legislat|speaker|committee|defection"), t(["pol"], "president|prime minister|cabinet|court|judic|judge|pil|executive"),
    t(["pol"], "election|vote|electoral|eci|representation"), t(["pol"], "commission|cag|upsc|niti|lokpal|nhrc|cic|tribunal|body"),
    t(["pol", "soc"], "governance|rti|transparen|citizen|civil service|accountab"), t(["soc", "eco"], "scheme|welfare|health|education|poverty|hunger|nutrition|shg|ngo"),
    t(["ir"], "neighbour|pakistan|china|nepal|bangladesh|sri lanka|bhutan|myanmar|maldives|afghan"),
    t(["ir"], "\\bun\\b|wto|imf|brics|quad|sco|g20|asean|saarc|agreement|treaty|summit"), t(["ir"], "diaspora|us |usa|russia|europe|gulf|policy")],
  gs3: [t(["eco"], "growth|gdp|plan|employ|inclus|inflation|monetary|rbi|bank"), t(["eco"], "budget|tax|gst|fiscal|deficit"),
    t(["eco", "geo"], "agri|crop|farm|irrigat|msp|pds|food|land reform"), t(["eco"], "industr|liberal|infra|road|rail|port|invest|ppp"), t(["sci"]), t(["env"]),
    t(["env", "geo"], "disaster|flood|cyclone|drought|earthquake|ndma"), t(["ir", "sci"], "security|terror|extrem|border|cyber|naxal|insurg|laundering")],
  gs4: [t(["eth"], "ethic|moral|value|human"), t(["eth"], "attitude|aptitude|integrity|impartial|empathy|tolerance|compassion"), t(["eth"], "emotion"),
    t(["eth"], "thinker|gandhi|kant|aristotle|buddha|ambedkar|philosoph"), t(["eth"], "probity|public service|accountab|corruption|code of conduct|governance"), t(["eth"], "case|dilemma")],
  essay: [t(["ess"]), t(["mains"])],
};
const SUBJECTS = ["pol", "his", "anc", "art", "geo", "env", "eco", "sci", "ir", "soc", "eth", "mains", "ess", "csat"];
const PAPER_OF_KEY = { pre: "prelims", prelims: "prelims", "prelims-gs": "prelims", gs: "prelims", csat: "csat", "prelims-csat": "csat", gs1: "gs1", "mains-gs1": "gs1",
  gs2: "gs2", "mains-gs2": "gs2", gs3: "gs3", "mains-gs3": "gs3", gs4: "gs4", "mains-gs4": "gs4", ethics: "gs4", essay: "essay", "mains-essay": "essay" };

const text = (v) => (typeof v === "string" ? v : typeof v?.en === "string" ? v.en : "");
function subjectByWords(s) {
  s = s.toLowerCase();
  if (/constitution|article|parliament|preamble|governor|president|court|amendment|citizenship|election|schedule|federal|defection|bill/.test(s)) return "pol";
  if (/monsoon|river|cyclone|lake|strait|map|geograph|soil|climate|nino/.test(s)) return "geo";
  if (/mughal|harappa|vedic|maurya|gupta|ancient|medieval/.test(s)) return "anc";
  if (/ethic|dilemma|integrity|virtue/.test(s)) return "eth";
  if (/answer|directive|essay|mains/.test(s)) return "mains";
  if (/scheme|gdp|inflation|bank|tax|economy|budget/.test(s)) return "eco";
  if (/forest|tiger|wildlife|biodiversity|pollution|stubble|environment/.test(s)) return "env";
  if (/1857|congress|gandhi|freedom|reform|british|colonial/.test(s)) return "his";
  return "more";
}
function subjectOf(it) {
  const id = String(it.data?.id ?? it.id ?? "").replace(/^[^:]*:/, "");
  const p = id.split("-")[0];
  return SUBJECTS.includes(p) ? p : subjectByWords(`${text(it.data?.title)} ${id}`);
}

/** A node id as the web app writes it ("gs2-2", "pre-4"), from any form a content file uses ("mains-gs2-2", "pre-pol"). */
export function canonNode(id) {
  const s = String(id ?? "").toLowerCase();
  const m = s.match(/^([a-z]+(?:-gs[1-4]?|-csat|-essay)?)-(.+)$/) ?? s.match(/^([a-z0-9]+)-(.+)$/);
  if (!m) return null;
  const paperId = PAPER_OF_KEY[m[1]] ?? (SY.PAPERS.some((p) => p.id === m[1]) ? m[1] : null);
  const paper = SY.PAPERS.find((p) => p.id === paperId);
  if (!paper) return null;
  const n = Number(m[2]);
  if (Number.isInteger(n) && n >= 1 && n <= paper.topics.length) return SY.nodeId(paper, n - 1);
  const w = m[2].replace(/-/g, " ");
  let i = paper.topics.findIndex((x) => x.toLowerCase().includes(w));
  if (i < 0) i = (PLACE[paper.id] ?? []).findIndex((x) => x.subjects.some((sub) => w.startsWith(sub)));
  return i < 0 ? null : SY.nodeId(paper, i);
}

/** Every syllabus node named anywhere in an item. */
function nodesIn(data) {
  const out = new Set();
  const walk = (v, key = "") => {
    if (Array.isArray(v)) { if (key === "nodes" || key === "syllabusNodes") v.forEach((x) => typeof x === "string" && out.add(x)); else v.forEach((x) => walk(x)); }
    else if (v && typeof v === "object") for (const [k, x] of Object.entries(v)) walk(x, k);
    else if (key === "node" && typeof v === "string") out.add(v);
  };
  walk(data);
  return [...out].map(canonNode).filter(Boolean);
}

/** The topics a piece teaches. */
function placePiece(it) {
  const named = nodesIn(it.data);
  if (named.length) return [...new Set(named)];
  const subject = subjectOf(it), words = `${text(it.data?.title)} ${String(it.data?.id ?? it.id ?? "").replace(/-/g, " ")}`;
  const out = [];
  for (const p of SY.PAPERS) (PLACE[p.id] ?? []).forEach((tp, i) => { if (tp.subjects.includes(subject) && (!tp.words || tp.words.test(words))) out.push(SY.nodeId(p, i)); });
  return out;
}

const EXAM = { prelims: "Prelims", mains: "Mains" };
let memo = { items: null, v: null };
/**
 * From the library: pyqs (node → questions, newest first), pieces (node → count), and per question its paper. Built once
 * per library. A question under two topics counts once in a paper's total and once under each topic.
 */
export function index(items) {
  if (memo.items === items && memo.v) return memo.v;
  const pyqs = new Map(), pieces = new Map(), paperQs = new Map();
  const papers = (items ?? []).filter((i) => i.kind === "pyq" && !i.data?.sample && i.data?.questions?.length)
    .sort((a, b) => (b.data.year ?? 0) - (a.data.year ?? 0));
  for (const { data: p } of papers) {
    const short = SY.PAPERS.find((x) => x.id === p.paper)?.short ?? String(p.paper ?? "").toUpperCase();
    for (const q of p.questions) {
      const nodes = [...new Set((q.nodes ?? []).map(canonNode).filter(Boolean))];
      if (!nodes.length) continue;
      const id = `${p.id}#${q.n}`;
      const row = { id, q, year: p.year, exam: p.exam, label: `${EXAM[p.exam] ?? p.exam} ${p.year} · ${short} Q${q.n}` };
      for (const n of nodes) {
        (pyqs.get(n) ?? pyqs.set(n, []).get(n)).push(row);
        const pid = n.split("-")[0];
        (paperQs.get(pid) ?? paperQs.set(pid, new Set()).get(pid)).add(id);
      }
    }
  }
  for (const it of items ?? []) {
    if (!(it.data?.play?.engine || it.kind === "read")) continue;
    for (const n of placePiece(it)) pieces.set(n, (pieces.get(n) ?? 0) + 1);
  }
  const piecesOfPaper = new Map();
  for (const it of items ?? []) {
    if (!(it.data?.play?.engine || it.kind === "read")) continue;
    for (const pid of new Set(placePiece(it).map((n) => n.split("-")[0]))) piecesOfPaper.set(pid, (piecesOfPaper.get(pid) ?? 0) + 1);
  }
  memo = { items, v: { pyqs, pieces, paperQs, piecesOfPaper } };
  return memo.v;
}

const prefix = (paper) => SY.nodeId(paper, 0).split("-")[0];
/** One paper's depth: { paper, topics, pyqs, pieces }. */
export function paperDepth(items, paper) {
  const ix = index(items), k = prefix(paper);
  return { paper, topics: paper.topics.length, pyqs: ix.paperQs.get(k)?.size ?? 0, pieces: ix.piecesOfPaper.get(k) ?? 0 };
}
/** Every paper the member sits, with its depth. */
export const depths = (items, papers) => papers.map((p) => paperDepth(items, p));
/** Totals over all of them; past questions counted once each. */
export function totals(items, papers) {
  const ix = index(items), qs = new Set();
  for (const p of papers) for (const id of ix.paperQs.get(prefix(p)) ?? []) qs.add(id);
  const d = depths(items, papers);
  return { papers: papers.length, topics: d.reduce((n, x) => n + x.topics, 0), pyqs: qs.size, pieces: d.reduce((n, x) => n + x.pieces, 0) };
}
/** The past questions under one topic, newest first. */
export const pyqsOf = (items, node) => index(items).pyqs.get(node) ?? [];
export const piecesOf = (items, node) => index(items).pieces.get(node) ?? 0;
/** A paper's topics as { node, name, pyqs }, most past questions first. */
export function topicsByPyqs(items, paper) {
  const ix = index(items);
  return paper.topics.map((name, i) => ({ node: SY.nodeId(paper, i), name, pyqs: ix.pyqs.get(SY.nodeId(paper, i))?.length ?? 0 }))
    .sort((a, b) => b.pyqs - a.pyqs);
}
/** A topic's name, short enough for a speech bubble: "Constitution: making, features…" → "Constitution". */
export const shortName = (name) => String(name).split(/[:,]/)[0].trim();
