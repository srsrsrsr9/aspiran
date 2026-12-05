// The 60-second win (owner, 4-5 Dec 2026: "make it a kick-ass experience people invest in and come back to").
// Today opens on one real UPSC Prelims question, tied to its syllabus topic. One tap, and that topic's leaves light up in
// the garden straight away. The loop, after a psychology review:
//
// - Trigger: last night's guess (Close the Day), the topic picked for today, or a topic that's due a recall check.
// - Action: one tap on one past UPSC question. Three a day at most, then it ends.
// - Reward: the leaf blooms (0.6 s, off under reduced motion, one short buzz where the phone allows) and a reveal that
//   changes each time, always an exam fact: when UPSC asked it, the trap, why, the same topic in another year, or how
//   far into the paper you are. What varies is what you learn, never what you earn.
// - Investment: the leaf states are honest. A new topic answered becomes Met (light green), right or wrong, and comes
//   back for a recall check: a pass a week or more later turns it deep green. Then you pick tomorrow's topic.
//
// No streaks, timers, scores or "AI". Nothing at night beyond what's asked. The Android copy is ui/QuickWin.kt.

import * as SY from "./syllabus.js";
import * as D from "./depth.js";
import * as MP from "./map.js";
import * as F from "./fsrs.js";
import { track } from "./metrics.js";

let C = null;
/** app.js hands over its helpers: h, put, store, lang, today, addDays, nodes, putNode, addMiss, gotRight, library, render, weakPaper. */
export function init(ctx) { C = ctx; css(); }

const h = (...a) => C.h(...a);
const hi = () => C.lang() === "hi";
const L = (en, hiText) => (hi() ? hiText : en);
const items = () => C.library()?.items ?? [];
const reduced = () => matchMedia("(prefers-reduced-motion: reduce)").matches;
export const PER_DAY = 3;

// --- Picking questions ---------------------------------------------------------------------------------------------

/** A past Prelims question that works as a one-tap win: four options, an official answer, short enough for a phone. */
const usable = (r) => r.exam === "prelims" && Number.isInteger(r.q.answer) && r.q.answer >= 0 && r.q.answer < 4
  && r.q.en?.options?.length === 4 && !r.q.passage && (r.q.en.q ?? "").length <= 420;
const seen = () => new Set(C.store.get("win:seen", []));
function rowsOf(node) { return D.pyqsOf(items(), node).filter(usable); }
function freshRow(node, skip) { const s = seen(); return rowsOf(node).find((r) => !s.has(r.id) && !skip.has(r.id)) ?? null; }
const stateOf = (node) => MP.stateOf(C.nodes()[node], C.today());

/** The common papers in a sensible order, the member's weak one first. */
function papers() {
  const w = C.weakPaper?.();
  const ps = SY.PAPERS.filter((p) => ["prelims", "gs1", "gs2", "gs3"].includes(p.id));
  return w && ps.includes(w) ? [w, ...ps.filter((p) => p !== w)] : ps;
}
/** Topics not yet met, with questions to ask, most-asked first: one per paper, for "Which topic tomorrow?". */
export function nextTopics(n = 3) {
  // Round the papers, one topic from each in turn, so the choice spans subjects where the questions allow.
  const lists = papers().map((p) => D.topicsByPyqs(items(), p).filter((x) => rowsOf(x.node).length && stateOf(x.node) === MP.NONE).map((x) => ({ ...x, paper: p })));
  const out = [];
  for (let i = 0; out.length < n && lists.some((l) => l.length > i); i++) for (const l of lists) if (l[i] && out.length < n) out.push(l[i]);
  return out;
}

/** The next win: a topic due a recall check, then the topic picked last night, then the most-asked new topic. */
function pickNext(day, taken) {
  const skip = new Set(taken.map((w) => w.id));
  const guess = C.store.get("win:guess");
  if (guess?.for === day && !skip.has(guess.id)) {
    const r = rowsOf(guess.node).find((x) => x.id === guess.id);
    if (r) return { id: r.id, node: guess.node, why: "guess", guessed: guess.pick };
  }
  const m = C.nodes();
  const due = Object.entries(m).filter(([id, n]) => MP.isDue(n, day) && SY.nodeById(id) && !taken.some((w) => w.node === id))
    .sort((a, b) => a[1].f.due.localeCompare(b[1].f.due));
  for (const [node] of due) { const r = freshRow(node, skip); if (r) return { id: r.id, node, why: "due" }; }
  const picked = C.store.get("win:next");
  if (picked?.for <= day && picked.node && !taken.some((w) => w.node === picked.node)) {
    const r = freshRow(picked.node, skip); if (r) return { id: r.id, node: picked.node, why: "picked" };
  }
  for (const t of nextTopics(4)) { if (taken.some((w) => w.node === t.node)) continue; const r = freshRow(t.node, skip); if (r) return { id: r.id, node: t.node, why: "new" }; }
  return null;
}

/** Today's wins so far: { list: [{ id, node, why, pick?, right?, kind?, before? }] }. Grows one at a time, up to 3. */
function dayWins(day = C.today()) {
  const k = "win:" + day;
  const d = C.store.get(k, { list: [] });
  const last = d.list[d.list.length - 1];
  // A new question only when asked for ("One more"), so the reveal stays on screen after an answer.
  if ((!last || (last.pick != null && d.go)) && d.list.length < PER_DAY) {
    const nx = pickNext(day, d.list);
    if (nx) d.list.push(nx);
    d.go = false; C.store.set(k, d);
  }
  return d;
}
const findRow = (w) => rowsOf(w.node).find((r) => r.id === w.id) ?? D.pyqsOf(items(), w.node).find((r) => r.id === w.id) ?? null;
/** Whether Today should show the card at all: signed in, with past questions in the library. */
export const available = () => items().some((i) => i.kind === "pyq");
/** Whether today's win card is still asking for something (so Today shows one next action, not two). */
export function running() { if (!available()) return false; const d = C.store.get("win:" + C.today(), { list: [] }); return !d.finished && d.list.length > 0; }

// --- Answering ---------------------------------------------------------------------------------------------------

const leafWord = (st) => ({ none: L("not started", "शुरू नहीं"), met: "Met", recall: "Can recall", use: "Can use" })[st] ?? st;
function answer(w, i) {
  const day = C.today(), r = findRow(w);
  if (!r || w.pick != null) return;
  const right = i === r.q.answer, before = stateOf(w.node);
  const n = C.nodes()[w.node];
  // Honest leaves: a new topic becomes Met either way (you've now met it); a wrong answer brings it back tomorrow.
  // A topic already met gets a real recall check, which can turn it deep green.
  const next = !n?.met ? { ...MP.meet(null, day), f: F.review(null, right ? F.GOOD : F.AGAIN, day) } : MP.check(n, right ? F.GOOD : F.AGAIN, day);
  C.putNode(w.node, next);
  const q = { id: "pyq-" + r.id, topic: SY.nodeById(w.node)?.paper?.short ?? "Prelims",
    en: { question: r.q.en.q, options: r.q.en.options, answerIndex: r.q.answer, explanation: r.q.explain?.why ?? "" } };
  if (right) C.gotRight(q); else C.addMiss(q);
  const d = C.store.get("win:" + day, { list: [] }), x = d.list.find((y) => y.id === w.id);
  Object.assign(x, { pick: i, right, before, after: stateOf(w.node), kind: rewardKind(w, r, d.list, d.list.indexOf(x)) });
  C.store.set("win:" + day, d);
  C.store.set("win:seen", [...seen(), r.id].slice(-600));
  try { if (!reduced()) navigator.vibrate?.(12); } catch {}
  track("quick_win", { node: w.node, right: right ? 1 : 0, kind: x.kind, why: w.why });
  C.render();
}

// --- The reveal: a different kind each time, always an exam fact ------------------------------------------------------

function rewardKind(w, r, list, at) {
  const used = list.slice(0, at).map((x) => x.kind).filter(Boolean);
  const kinds = ["asked", r.q.explain?.trap && "trap", r.q.explain?.why && "why", D.pyqsOf(items(), w.node).some((x) => x.year !== r.year) && "again", "progress"]
    .filter(Boolean).filter((k) => k !== used[used.length - 1]);
  const day = Number(C.today().replace(/-/g, ""));
  return kinds[(day + at * 7 + r.id.length) % kinds.length];
}
function reveal(w, r) {
  const nd = SY.nodeById(w.node), all = D.pyqsOf(items(), w.node), short = D.shortName(nd?.name ?? "");
  switch (w.kind) {
    case "trap": return [L("The trap", "जाल"), r.q.explain.trap];
    case "why": return [L("Why", "क्यों"), r.q.explain.why];
    case "again": {
      const o = all.find((x) => x.year !== r.year && x.id !== r.id);
      return [L(`UPSC came back to ${short} in ${o.year}`, `UPSC ${o.year} में फिर ${short} पर लौटा`), `“${(o.q.en?.q ?? "").split("\n")[0].slice(0, 180)}”`];
    }
    case "progress": {
      const p = nd.paper, lit = p.topics.filter((_, i) => stateOf(SY.nodeId(p, i)) !== MP.NONE).length;
      return [L(`${p.short}: ${lit} of ${p.topics.length} topics lit`, `${p.short}: ${p.topics.length} में से ${lit} topic जले`),
        lit === p.topics.length ? L("The whole paper is lit. Now make it deep green.", "पूरा पेपर जल गया। अब इसे गहरा हरा कीजिए।")
          : L(`${p.topics.length - lit} to go. Every one has questions waiting.`, `${p.topics.length - lit} बाक़ी। हर एक पर सवाल इंतज़ार में हैं।`)];
    }
    default: return [L("Asked by UPSC", "UPSC ने पूछा"),
      L(`${r.label}. ${all.length > 1 ? `${short} has had ${all.length} questions in the papers we hold.` : ""}`,
        `${r.label}. ${all.length > 1 ? `हमारे पास के पेपरों में ${short} पर ${all.length} सवाल।` : ""}`)];
  }
}

function leafIcon(state, fresh) {
  const fill = { none: "transparent", met: "#8fd19e", recall: "#2f8f4e", use: "#2f8f4e" }[state] ?? "transparent";
  const NS = "http://www.w3.org/2000/svg", s = document.createElementNS(NS, "svg");
  s.setAttribute("viewBox", "0 0 28 20"); s.setAttribute("class", "win-leaf" + (fresh && !reduced() ? " bloom" : "")); s.setAttribute("aria-hidden", "true");
  s.innerHTML = `<path d="M2 10Q14 -2 26 10Q14 22 2 10Z" fill="${fill}" stroke="#5c9a6a" stroke-width="1.5"/><path d="M5 10L22 10" stroke="#3d6b48" stroke-width="1"/>` +
    (state === "use" ? `<circle cx="25" cy="4" r="3.2" fill="#f2a93b"/>` : "");
  return s;
}

/** The line under the answer: what happened to the leaf, in plain words. */
function leafLine(w, r) {
  const short = D.shortName(SY.nodeById(w.node)?.name ?? "");
  const due = C.nodes()[w.node]?.f?.due, gap = due ? F.daysBetween(C.today(), due) : 1;
  const when = gap <= 1 ? L("tomorrow", "कल") : L(`in ${gap} days`, `${gap} दिन बाद`);
  if (w.before === MP.NONE) return w.right
    ? L(`Right. ${short} is lit: Met. It comes back ${when} for a recall check.`, `सही। ${short} जल गया: Met। ${when} recall के लिए लौटेगा।`)
    : L(`It's (${"abcd"[r.q.answer]}). You've met ${short} now, so it's lit light green. It comes back ${when}.`, `सही उत्तर (${"abcd"[r.q.answer]})। अब आप ${short} से मिल चुके, तो यह हल्का हरा है। ${when} लौटेगा।`);
  if (w.after !== w.before && (w.after === MP.RECALL || w.after === MP.USE)) return L(`Recalled after a gap. ${short} just turned deep green: that's real memory.`, `अंतराल के बाद याद रहा। ${short} गहरा हरा हो गया: यही असली याद है।`);
  return w.right ? L(`Right. ${short} stays ${leafWord(w.after)}; next check ${when}.`, `सही। ${short} ${leafWord(w.after)} रहा; अगली जाँच ${when}।`)
    : L(`It's (${"abcd"[r.q.answer]}). ${short} comes back ${when}. Getting it then counts more than getting it now.`, `सही उत्तर (${"abcd"[r.q.answer]})। ${short} ${when} लौटेगा। तब सही करना अभी से ज़्यादा मायने रखता है।`);
}

// --- The card on Today -----------------------------------------------------------------------------------------------

export function card() {
  if (!available()) return null;
  const day = C.today(), d = dayWins(day), w = d.list[d.list.length - 1];
  if (!w) return null;
  const done = d.list.filter((x) => x.pick != null).length;
  if (d.finished) return doneCard(d);
  const more = w.pick != null && done < PER_DAY && !!pickNext(day, d.list);
  const step = (patch) => { const x = C.store.get("win:" + day, { list: [] }); C.store.set("win:" + day, { ...x, ...patch }); C.render(); };
  const r = findRow(w);
  if (!r) return null;
  const nd = SY.nodeById(w.node);
  const head = w.why === "due" ? L("Back for a recall check", "recall जाँच के लिए लौटा")
    : w.why === "guess" ? L("Last night's guess", "कल रात का अनुमान")
    : d.list.indexOf(w) === 0 ? L("Your 60-second win", "आपकी 60 सेकंड की जीत") : L("One more, about 40 seconds", "एक और, लगभग 40 सेकंड");
  const opts = r.q.en.options.map((o, i) => h("button.opt" + (w.pick == null ? "" : i === r.q.answer ? ".right" : i === w.pick ? ".wrong" : ""),
    { disabled: w.pick != null, onclick: () => answer(w, i) }, `(${"abcd"[i]}) ${o}`));
  const [rk, rv] = w.pick != null ? reveal(w, r) : [];
  return h("div.card.win-card",
    h("div.row.between", h("span.win-k", head), h("span.small.muted", `${Math.min(done + (w.pick == null ? 1 : 0), PER_DAY)} / ${PER_DAY}`)),
    h("div.small.muted", `${nd?.paper?.short} · ${D.shortName(nd?.name ?? "")}`),
    w.why === "guess" && w.guessed != null && w.pick == null && h("p.small", L(`Last night you guessed (${"abcd"[w.guessed]}). Now answer it for real.`, `कल रात आपका अनुमान (${"abcd"[w.guessed]}) था। अब असल में जवाब दीजिए।`)),
    h("p.win-q", r.q.en.q),
    h("div.col", { style: { gap: "8px" } }, opts),
    w.pick != null && h("div.win-reward", { role: "status" },
      h("div.row", { style: { gap: "10px", alignItems: "center" } }, leafIcon(w.after, true), h("strong", leafLine(w, r))),
      h("p", { style: { margin: "8px 0 0" } }, h("span.win-k", rk + ": "), rv),
      h("div.row", { style: { marginTop: "10px", flexWrap: "wrap" } },
        more ? h("button.primary", { onclick: () => step({ go: true }) }, done === PER_DAY - 1 ? L("Last one", "आख़िरी") : L("One more", "एक और"))
          : h("button.primary", { onclick: () => step({ finished: true }) }, L("See today's garden", "आज का बगीचा देखें")),
        (() => { const b = C.biteFor?.(w.node); return b ? h("a.btn", { href: "#bites/" + b.id }, L("Same topic in a minute ▶", "यही topic एक मिनट में ▶")) : h("a.btn", { href: "#map/" + w.node }, L("Open the topic", "topic खोलें")); })())));
}

function doneCard(d) {
  const lit = d.list.filter((x) => x.pick != null);
  const deeper = lit.filter((x) => x.after !== x.before).length;
  const picked = C.store.get("win:next");
  const tomorrow = C.addDays(C.today(), 1);
  const choices = nextTopics(3);
  return h("div.card.win-card",
    h("div.row", { style: { gap: "4px" } }, lit.map((x) => leafIcon(x.after, false))),
    h("h2", { style: { margin: "6px 0 2px" } }, L("Today's three are done.", "आज के तीन हो गए।")),
    h("p.small.muted", { style: { marginTop: 0 } }, deeper
      ? L(`${deeper} topic${deeper === 1 ? "" : "s"} grew a shade in the garden today. They stay lit.`, `आज बगीचे में ${deeper} topic एक रंग गहरे हुए। वे जले रहेंगे।`)
      : L("Every one of them comes back just before you'd forget it.", "हर एक ठीक भूलने से पहले लौटेगा।")),
    (() => { const b = C.nextBite?.(); return b ? h("a.card.link", { href: "#bites/" + b.id, style: { margin: "10px 0 0" } },
      h("div.small.muted", L("Keep going: a one-minute bite", "जारी रखें: एक मिनट की बाइट")), h("div.row.between", h("strong", b.t), h("span", "▶"))) : null; })(),
    choices.length > 0 && h("div",
      h("p", { style: { margin: "10px 0 6px" } }, h("strong", L("Which topic should tomorrow grow?", "कल कौन सा topic बढ़े?"))),
      h("div.chips", choices.map((t) => h("button.chip", { "aria-pressed": String(picked?.node === t.node && picked?.for === tomorrow),
        onclick: () => { C.store.set("win:next", { node: t.node, for: tomorrow }); track("quick_win_pick", { node: t.node }); C.render(); } },
        `${t.paper.short} · ${D.shortName(t.name)}`))),
      picked?.for === tomorrow && h("p.small.muted", { style: { margin: "6px 0 0" } },
        L(`Tomorrow opens with ${D.shortName(SY.nodeById(picked.node)?.name ?? "")}. Close the Day tonight for a guess at it.`,
          `कल की शुरुआत ${D.shortName(SY.nodeById(picked.node)?.name ?? "")} से। आज रात Close the Day में इसका अनुमान लगाइए।`))));
}

// --- Close the Day: guess tonight, learn tomorrow (pretesting) ------------------------------------------------------------

/** One optional guess at tomorrow's first question. No answer tonight; tomorrow's first win is this one. */
export function guessBlock() {
  if (!available()) return null;
  const tomorrow = C.addDays(C.today(), 1), g = C.store.get("win:guess");
  const node = C.store.get("win:next")?.for === tomorrow ? C.store.get("win:next").node : nextTopics(1)[0]?.node;
  if (!node) return null;
  const r = g?.for === tomorrow ? rowsOf(g.node).find((x) => x.id === g.id) : freshRow(node, new Set());
  if (!r) return null;
  const box = h("div");
  const draw = (pick) => C.put(box,
    h("h3", L("A guess for tomorrow (optional)", "कल के लिए एक अनुमान (वैकल्पिक)")),
    h("p.small.muted", { style: { marginTop: 0 } }, L("Guess now, find out in the morning. A guess before you learn makes the answer stick better.",
      "अभी अनुमान, सुबह जवाब। सीखने से पहले लगाया अनुमान जवाब को बेहतर याद रखवाता है।")),
    h("p.win-q", r.q.en.q),
    h("div.chips", r.q.en.options.map((o, i) => h("button.chip", { "aria-pressed": String(pick === i),
      onclick: () => { C.store.set("win:guess", { for: tomorrow, node: g?.for === tomorrow ? g.node : node, id: r.id, pick: i }); draw(i); } }, `(${"abcd"[i]}) ${o}`))),
    pick != null && h("p.small.muted", L("Saved. The answer's in tomorrow's first win.", "सहेज लिया। जवाब कल की पहली जीत में।")));
  draw(g?.for === tomorrow ? g.pick : null);
  return box;
}

function css() {
  if (document.getElementById("win-css")) return;
  const s = document.createElement("style");
  s.id = "win-css";
  s.textContent = `
  .win-card { border: 1px solid color-mix(in srgb, var(--accent, #c77a1a) 35%, transparent); }
  .win-k { font-size: 13px; font-weight: 700; color: var(--accent, #c77a1a); }
  .win-q { font-family: var(--head-font, serif); font-size: 17px; line-height: 1.45; white-space: pre-line; margin: 8px 0 12px; }
  .win-reward { margin-top: 12px; padding: 12px; border-radius: 12px; background: color-mix(in srgb, #8fd19e 14%, transparent); }
  .win-leaf { width: 30px; height: 22px; flex: none; }
  .win-leaf.bloom { animation: win-bloom .6s ease-out; transform-origin: center; }
  @keyframes win-bloom { 0% { transform: scale(.3); opacity: .2; } 60% { transform: scale(1.35); opacity: 1; } 100% { transform: scale(1); } }
  @media (prefers-reduced-motion: reduce) { .win-leaf.bloom { animation: none; } }`;
  document.head.append(s);
}
