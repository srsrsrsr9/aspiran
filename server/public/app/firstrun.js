// The first run after sign-up, and the study value on show every day (owner, 4 Dec 2026: "the value in prep is being
// hidden away"). Mirrors what Android builds in parallel.
//
// - #setup: Chotu asks four tap-only questions in chat bubbles (target year, stage, optional, weakest paper). Each can be
//   skipped. Stage is the pod-matching key and syncs; the rest stay in this browser.
// - #reveal: the syllabus, paper by paper, with real counts (topics, past UPSC questions, pieces to learn from), then one
//   "Start here" topic. No countdowns, timers, streaks or scores.
// - The floating Chotu button on Today, Syllabus and Practice, and once a day a one-line pointer beside it: one topic and
//   how many past UPSC questions sit under it. Never 23:30 to 07:00 IST, never in result-day mode or a pause.
//
// Chotu never speaks about feelings, ranks or results here. Strings are English and Hindi side by side.

import * as SY from "./syllabus.js";
import * as D from "./depth.js";
import * as MP from "./map.js";
import { kulhad, toneNow } from "./kulhad.js";
import { quietNow } from "./jeetu.js";
import { track } from "./metrics.js";

let C = null;
/** app.js hands over its helpers once at start. */
export function init(ctx) { C = ctx; css(); }

const h = (...a) => C.h(...a);
const hi = () => C.lang() === "hi";
const L = (en, hiText) => (hi() ? hiText : en);
const items = () => C.library()?.items ?? [];
const fmt = (n) => Number(n).toLocaleString("en-IN");
const reduced = () => matchMedia("(prefers-reduced-motion: reduce)").matches;

// --- The weak paper ------------------------------------------------------------------------------------------------

const PAPER_IDS = ["prelims", "csat", "gs1", "gs2", "gs3", "gs4", "essay"];
/** Older guesses (Practice's topic log) name a subject, not a paper. */
const SUBJECT_PAPER = { polity: "gs2", governance: "gs2", "international relations": "gs2", ir: "gs2", economy: "gs3", environment: "gs3", science: "gs3",
  "science and tech": "gs3", security: "gs3", history: "gs1", "modern history": "gs1", geography: "gs1", society: "gs1", culture: "gs1", "art and culture": "gs1",
  ethics: "gs4", csat: "csat", essay: "essay" };
export function weakPaper() {
  const v = String(C.P.value("weak_subject") ?? "").toLowerCase();
  const id = PAPER_IDS.includes(v) ? v : SUBJECT_PAPER[v] ?? null;
  return SY.PAPERS.find((p) => p.id === id) ?? null;
}
/** Where to start when the weak paper isn't known: Prelims for a Prelims-stage member, else GS2 (polity runs through it all). */
function startPaper() {
  const w = weakPaper();
  if (w) return w;
  const stage = C.P.value("stage");
  return SY.PAPERS.find((p) => p.id === (stage === "mains" || stage === "interview" ? "gs2" : stage === "prelims" ? "prelims" : "gs2"));
}
const stateOf = (node) => MP.stateOf(C.nodes()[node], C.today());

// --- Setup chat --------------------------------------------------------------------------------------------------------

const year = new Date().getFullYear();
const QUESTIONS = [
  { key: "year", field: "target_year",
    q: { en: "Which year's Prelims are you aiming for?", hi: "किस साल का Prelims आपका लक्ष्य है?" },
    opts: [[String(year + 1), String(year + 1)], [String(year + 2), String(year + 2)], [String(year + 3), String(year + 3)], ["unsure", { en: "Not sure yet", hi: "अभी तय नहीं" }]] },
  { key: "stage", field: "stage",
    q: { en: "Where are you right now?", hi: "आप अभी कहाँ हैं?" },
    opts: [["starting", { en: "Just starting", hi: "अभी शुरुआत" }], ["prelims", { en: "Preparing for Prelims", hi: "Prelims की तैयारी" }],
      ["mains", { en: "Cleared Prelims, on Mains", hi: "Prelims पास, Mains पर" }], ["interview", { en: "Interview stage", hi: "इंटरव्यू की तैयारी" }],
      ["repeat", { en: "Taking another attempt", hi: "फिर से प्रयास" }]] },
  { key: "optional", field: "optional_subject",
    q: { en: "Your Mains optional?", hi: "Mains में आपका optional?" },
    opts: [["PSIR", "PSIR"], ["Sociology", { en: "Sociology", hi: "समाजशास्त्र" }], ["Geography", { en: "Geography", hi: "भूगोल" }], ["Anthropology", { en: "Anthropology", hi: "मानवशास्त्र" }],
      ["History", { en: "History", hi: "इतिहास" }], ["Public Administration", { en: "Public Administration", hi: "लोक प्रशासन" }], ["other", { en: "Another one", hi: "कोई और" }], ["none", { en: "Not yet", hi: "अभी नहीं" }]] },
  { key: "weak", field: "weak_subject",
    q: { en: "Which paper feels weakest?", hi: "कौन-सा पेपर सबसे कमज़ोर लगता है?" },
    opts: [["prelims", "Prelims"], ["csat", "CSAT"], ["gs1", "GS1"], ["gs2", "GS2"], ["gs3", "GS3"], ["gs4", "GS4"], ["essay", { en: "Essay", hi: "निबंध" }], ["unsure", { en: "Not sure", hi: "पता नहीं" }]] },
];
const word = (v) => (v && typeof v === "object" ? (hi() ? v.hi : v.en) : v);
const setupState = () => C.store.get("setup:state", { step: 0, a: {} });
export const setupDone = () => !!C.store.get("setupDone");
/** Where the member came from into setup: the demo, a centre's invite, sign-up, or Today's card later. */
const setupFrom = () => C.store.get("setup:from")?.via ?? "signup";

function answer(q, value) {
  const s = setupState();
  s.a[q.key] = value;
  s.step++;
  C.store.set("setup:state", s);
  if (value == null) C.P.skipField(q.field);
  else if (q.key === "optional" && value === "none") C.P.skipField(q.field);
  else {
    C.P.setField(q.field, value, "asked");
    if (q.key === "stage") C.syncProfile();
  }
  if (s.step >= QUESTIONS.length) return finishSetup();
  C.render();
}

function finishSetup() {
  const a = setupState().a;
  C.store.set("setupDone", C.today());
  C.store.del("setup:state");
  track("setup_done", { stage: a.stage ?? "skip", weak: a.weak ?? "skip", year: a.year ?? "skip", optional: a.optional ?? "skip", from: setupFrom() });
  location.hash = "#reveal";
}

function bubble(who, ...kids) {
  return h(`div.fr-msg.${who}`, who === "chotu" && h("span.fr-av", kulhad(quietNow() ? "night" : toneNow(), 30)), h("div.fr-bub", ...kids));
}

// Chotu's answer to "Your Mains optional?" (13 Dec 2026, owner: say loudly that all 48 optionals are here). Counts come
// from the library, so the line never claims notes the app doesn't have.
const OPT_KEY = { PSIR: "psir", Sociology: "sociology", Geography: "geography", Anthropology: "anthropology", History: "history", "Public Administration": "public-administration" };
function optionalLine(v) {
  const key = OPT_KEY[v];
  const n = key ? items().filter((i) => i.kind === "optional-node" && i.data?.optional === key).length : 0;
  if (n) return L(`Good news: ${n} ${v} topics are already written in the app, in Hindi and English. No separate optional course to buy. Find them in Practice → Optional subject.`,
    `अच्छी ख़बर: ${v} के ${n} topics ऐप में पहले से लिखे हैं, हिंदी और English में। Optional का अलग course ख़रीदने की ज़रूरत नहीं। Practice → Optional subject में मिलेंगे।`);
  if (v === "none") return L("No problem. When you pick one, all 48 optionals are here, the 23 literatures too.", "कोई बात नहीं। जब चुनें, सारे 48 optionals यहीं हैं, 23 literature भी।");
  if (v == null) return L("Whenever you want it: all 48 optionals are in Practice → Optional subject.", "जब चाहिए: सारे 48 optionals Practice → Optional subject में हैं।");
  return L("All 48 optionals are in Aspiran, the 23 literatures too: both papers, where to start, books and questions. Practice → Optional subject.",
    "Aspiran में सारे 48 optionals हैं, 23 literature भी: दोनों papers, कहाँ से शुरू करें, किताबें और सवाल। Practice → Optional subject में।");
}

export function viewSetup() {
  if (setupDone() && !setupState().step) { setTimeout(() => (location.hash = "#reveal"), 0); return h("div"); }
  const s = setupState(), name = C.profile()?.name;
  const night = quietNow();
  const log = [];
  // At night Chotu is resting: the same four taps, without him talking.
  log.push(night
    ? h("p.muted", L("Chotu rests from 11:30 at night to 7 in the morning, so these are just four taps. Skip any of them.",
      "Chotu रात 11:30 से सुबह 7 बजे तक आराम करता है, इसलिए बस चार टैप। कोई भी छोड़ सकते हैं।"))
    : bubble("chotu", h("p", L(`Hi${name && name !== "Aspirant" ? " " + name : ""}! Four quick taps so Today fits you. Skip any of them.`,
      `नमस्ते${name && name !== "Aspirant" ? " " + name : ""}! चार छोटे टैप, ताकि 'आज' आपके हिसाब से बने। कोई भी छोड़ सकते हैं।`))));
  QUESTIONS.forEach((q, i) => {
    if (i > s.step) return;
    const ask = h("p", { style: { margin: 0 } }, h("strong", word(q.q)));
    log.push(night ? h("div.card", { style: { margin: "4px 0" } }, ask) : bubble("chotu", ask));
    if (i < s.step) {
      const v = s.a[q.key];
      const picked = q.opts.find(([k]) => k === v);
      log.push(bubble("me", h("p", picked ? word(picked[1]) : L("Skipped", "छोड़ दिया"))));
      if (q.key === "optional" && !night) log.push(bubble("chotu", h("p", optionalLine(v))));
      return;
    }
    log.push(h("div.chips.fr-opts", { role: "group", "aria-label": word(q.q) },
      q.opts.map(([k, label]) => h("button.chip", { onclick: () => answer(q, k) }, word(label))),
      h("button.chip.ghost", { onclick: () => answer(q, null) }, L("Skip", "छोड़ें"))));
  });
  return h("div.col.fr-setup",
    h("div.row", { style: { gap: "10px", alignItems: "center" } }, C.chotuLabel(night ? "night" : null, 32),
      h("span.small.muted", L(`${Math.min(s.step + 1, 4)} of 4`, `4 में से ${Math.min(s.step + 1, 4)}`))),
    h("div.fr-chat", { "aria-live": "polite" }, log),
    h("p.small.muted", L("Stage helps match you with a pod; it goes to the server for that only. The rest stays in this browser. Change any of it in Me → Profile.",
      "आपका पड़ाव पॉड मिलाने में मदद करता है; सिर्फ़ इसी के लिए सर्वर तक जाता है। बाकी इसी browser में रहता है। Me → Profile में कभी भी बदलें।")),
    h("p.small", h("button.ghost.small", { onclick: () => { while (setupState().step < QUESTIONS.length) { const st = setupState(); if (st.a[QUESTIONS[st.step].key] === undefined) C.P.skipField(QUESTIONS[st.step].field); st.step++; C.store.set("setup:state", st); } finishSetup(); } },
      L("Skip the rest", "बाकी छोड़ें"))));
}

/** The card on Today for a member who left setup halfway or came in another way (a centre's invite). */
export function setupCard() {
  if (setupDone() || C.resultMode() || C.paused()) return null;
  return h("a.card.link.fr-setupcard", { href: "#setup" },
    h("div.row", { style: { gap: "12px", alignItems: "center" } }, kulhad(quietNow() ? "night" : toneNow(), 40),
      h("div.grow", h("strong", L("Four taps so Today fits you", "चार टैप, ताकि 'आज' आपके हिसाब से बने")),
        h("div.small.muted", L("Your target year, stage, optional and weakest paper. Each one skippable.", "लक्ष्य साल, पड़ाव, optional और सबसे कमज़ोर पेपर। हर एक छोड़ सकते हैं।"))),
      h("span", "→")));
}

// --- The reveal -----------------------------------------------------------------------------------------------------

/** Each paper as a line: "11 topics · 285 past UPSC questions · 64 pieces to learn from". */
const depthText = (d) => [L(`${d.topics} topics`, `${d.topics} टॉपिक`),
  d.pyqs > 0 && L(`${fmt(d.pyqs)} past UPSC questions`, `${fmt(d.pyqs)} पिछले UPSC सवाल`),
  d.pieces > 0 && L(`${fmt(d.pieces)} pieces to learn from`, `${fmt(d.pieces)} चीज़ें सीखने को`)].filter(Boolean).join(" · ");

/** The Syllabus tab's opening line: the whole depth in one sentence. */
export function depthLine() {
  const papers = SY.papersFor(C.P.value("optional_subject"));
  const t = D.totals(items(), papers);
  if (!t.pyqs && !t.pieces) return null;
  return h("p.fr-depth", L(`${t.papers} papers · ${t.topics} topics · ${fmt(t.pyqs)} past UPSC questions · ${fmt(t.pieces)} pieces to learn from`,
    `${t.papers} पेपर · ${t.topics} टॉपिक · ${fmt(t.pyqs)} पिछले UPSC सवाल · ${fmt(t.pieces)} चीज़ें सीखने को`));
}

/** The topic to start on, and why. A member from the open demo starts on the next topic of the demo's paper. */
function startHere() {
  const from = C.store.get("setup:from");
  const demoNode = from?.node && SY.nodeById(from.node);
  if (demoNode) {
    const p = demoNode.paper, i = p.topics.indexOf(demoNode.name);
    const next = p.topics.map((name, k) => ({ node: SY.nodeId(p, k), name })).slice(i + 1).find((x) => stateOf(x.node) === MP.NONE)
      ?? D.topicsByPyqs(items(), p).find((x) => x.node !== demoNode.id && stateOf(x.node) === MP.NONE);
    if (next) return { ...next, pyqs: D.pyqsOf(items(), next.node).length, paper: p, demo: { name: from.title ?? D.shortName(demoNode.name), n: from.n ?? 0 } };
  }
  const p = startPaper();
  const pick = D.topicsByPyqs(items(), p).find((x) => stateOf(x.node) === MP.NONE) ?? D.topicsByPyqs(items(), p)[0];
  return { ...pick, paper: p, weak: !!weakPaper() };
}

export function viewReveal() {
  const papers = SY.papersFor(C.P.value("optional_subject"));
  const ds = D.depths(items(), papers), tot = D.totals(items(), papers);
  const s = startHere();
  const want = C.joinWant?.();
  const counted = tot.pyqs > 0 || tot.pieces > 0;
  const rows = h("ol.fr-papers", ds.map((d, i) => h("li", { style: { animationDelay: reduced() ? "0s" : `${0.25 + i * 0.32}s` } },
    h("div.row.between", h("strong", d.paper.short), h("span.small.muted", d.paper.name.replace(/^Optional: /, ""))),
    h("div.small", counted ? depthText(d) : L(`${d.topics} topics`, `${d.topics} टॉपिक`)))));
  const after = reduced() ? "0s" : `${0.35 + ds.length * 0.32}s`;
  const why = s.demo
    ? L(`Your ${s.demo.n ? s.demo.n + " " : ""}${s.demo.name} cards are in your Review, timed to come back just before you'd forget. Next in ${s.paper.short}:`,
      `${s.demo.name} के आपके ${s.demo.n ? s.demo.n + " " : ""}cards आपके Review में हैं, ठीक भूलने से पहले लौटेंगे। ${s.paper.short} में अगला:`)
    : s.weak
      ? L(`You said ${s.paper.short} feels weakest. This is the topic UPSC asks most about in it:`, `आपने कहा ${s.paper.short} सबसे कमज़ोर लगता है। इसमें UPSC इसी topic पर सबसे ज़्यादा पूछता है:`)
      : L(`A good first topic in ${s.paper.short}, the one UPSC asks most about:`, `${s.paper.short} में अच्छा पहला topic, जिस पर UPSC सबसे ज़्यादा पूछता है:`);
  return h("div.col.fr-reveal",
    h("h1", { style: { marginBottom: 0 } }, L("Everything you're preparing for, in here", "आपकी पूरी तैयारी, यहीं")),
    h("p.muted", L("Every paper and every topic from UPSC's own syllabus, with the past questions under each.", "UPSC के अपने syllabus का हर पेपर और हर topic, हर एक के नीचे पिछले सवालों के साथ।")),
    rows,
    counted && h("p.fr-total", { style: { animationDelay: after } }, L(`${fmt(tot.pyqs)} past UPSC questions, each under its topic.`, `${fmt(tot.pyqs)} पिछले UPSC सवाल, हर एक अपने topic के नीचे।`)),
    // What they came from the website for (app.js joinWant): that first, one tap away.
    want && h("div.card.fr-start", { style: { animationDelay: after } },
      h("div.small.muted", L("What you came for", "जिसके लिए आप आए")),
      h("h2", { style: { margin: "4px 0 6px" } }, L(...want.h1)),
      h("a.btn.primary", { href: want.href, onclick: () => { track("start_want", { want: want.id }); C.store.del("join:want"); } }, L(...want.go))),
    s && h("div.card.fr-start", { style: { animationDelay: after } },
      h("div.small.muted", L("Start here", "यहाँ से शुरू कीजिए")),
      h("p", { style: { margin: "4px 0 6px" } }, why),
      h("h2", { style: { margin: "0 0 4px" } }, s.name),
      h("p.small.muted", { style: { marginTop: 0 } }, [s.pyqs ? L(`${s.pyqs} past UPSC questions`, `${s.pyqs} पिछले UPSC सवाल`) : null,
        D.piecesOf(items(), s.node) ? L(`${D.piecesOf(items(), s.node)} pieces to learn from`, `${D.piecesOf(items(), s.node)} चीज़ें सीखने को`) : null].filter(Boolean).join(" · ")),
      h("div.row", { style: { flexWrap: "wrap" } },
        h("a.btn.primary", { href: "#map/" + s.node, onclick: () => track("start_topic", { node: s.node, from: "reveal" }) }, L(`Start with ${D.shortName(s.name)}`, `${D.shortName(s.name)} से शुरू करें`)),
        h("a.btn", { href: "#chai" }, L("Today's Chai first", "पहले आज की चाय")))),
    h("p.small.fr-total", { style: { animationDelay: after } }, h("a", { href: "#today" }, L("Or go to Today →", "या 'आज' पर चलें →"))));
}

// --- A topic's past questions (on its Syllabus page) -------------------------------------------------------------

export function pyqCard(node) {
  const all = D.pyqsOf(items(), node), pieces = D.piecesOf(items(), node);
  if (!all.length && !pieces) return null;
  const list = h("ol.fr-pyqs");
  const qText = (q) => (hi() && q.hi?.q) || q.en?.q || "";
  const show = (n) => C.put(list, all.slice(0, n).map((r) => h("li", h("div.small.muted", r.label), h("p", { style: { margin: "2px 0 0" } }, qText(r.q)))));
  show(3);
  const more = all.length > 3 && h("button.ghost.small", { onclick: (e) => { show(all.length); e.currentTarget.remove(); } }, L(`Show all ${all.length}`, `सभी ${all.length} दिखाएँ`));
  return h("div.card",
    h("h3", { style: { marginTop: 0 } }, all.length ? L(`${all.length} past UPSC question${all.length === 1 ? "" : "s"} on this topic`, `इस topic पर ${all.length} पिछले UPSC सवाल`) : L("Pieces to learn from", "सीखने की चीज़ें")),
    all.length > 0 && h("p.small.muted", L(all.length > 3 ? "The newest 3 first. Read them before you study: they show what UPSC wants from it." : "Read them before you study: they show what UPSC wants from it.",
      all.length > 3 ? "पहले सबसे नए 3। पढ़ने से पहले इन्हें देखिए: इनसे पता चलता है UPSC इससे क्या चाहता है।" : "पढ़ने से पहले इन्हें देखिए: इनसे पता चलता है UPSC इससे क्या चाहता है।")),
    all.length > 0 && list, more,
    pieces > 0 && h("p.small", { style: { marginBottom: 0 } }, h("a", { href: "#learn" }, L(`${pieces} pieces to learn from in Learn and play →`, `Learn and play में ${pieces} चीज़ें सीखने को →`))));
}

// --- Floating Chotu and the daily pointer --------------------------------------------------------------------------

/** One topic for today: in the weak paper, with past questions, not yet met; a different one each day. */
function hintTopic() {
  const p = weakPaper() ?? startPaper();
  const ts = D.topicsByPyqs(items(), p).filter((x) => x.pyqs > 0);
  if (!ts.length) return null;
  const fresh = ts.filter((x) => stateOf(x.node) === MP.NONE);
  const pool = (fresh.length ? fresh : ts).slice(0, 6);
  const day = Math.floor(Date.parse(C.today()) / 86400000);
  return pool[day % pool.length];
}

function hintLine(tp) {
  const n = tp.pyqs, s = D.shortName(tp.name);
  return n >= 3
    ? L(`${s}: ${n} past UPSC questions. Want the newest 3?`, `${s}: ${n} पिछले UPSC सवाल। सबसे नए 3 देखें?`)
    : L(`${s}: ${n} past UPSC question${n === 1 ? "" : "s"}. Want to see ${n === 1 ? "it" : "them"}?`, `${s}: ${n} पिछले UPSC सवाल। देखें?`);
}

/** The pointer for today, or null: once a day, quiet at night, in result-day mode, in a pause and after it's closed. */
function todaysHint() {
  if (quietNow() || C.resultMode() || C.paused() || C.careRecently()) return null;
  const day = C.today(), st = C.store.get("chotuHint");
  // Not on the sign-up day (the reveal's "Start here" is the pointer that day), and not over a topic's own page.
  if (C.store.get("setupDone") === day || /^#map\/./.test(location.hash)) return null;
  if (st?.day === day && st.closed) return null;
  const tp = st?.day === day ? { node: st.node, name: SY.nodeById(st.node)?.name ?? "", pyqs: D.pyqsOf(items(), st.node).length } : hintTopic();
  if (!tp || !tp.pyqs) return null;
  if (st?.day !== day) { C.store.set("chotuHint", { day, node: tp.node }); track("chotu_hint", { node: tp.node, act: "shown" }); }
  return tp;
}

/** The floating Chotu button, with today's pointer beside it when there is one. */
export function fab() {
  const tp = todaysHint();
  const close = () => { C.store.set("chotuHint", { ...C.store.get("chotuHint"), closed: true }); wrap.querySelector(".fr-hint")?.remove(); };
  const wrap = h("div.fr-fab",
    tp && h("div.fr-hint", { role: "status" },
      h("a", { href: "#map/" + tp.node, onclick: () => { track("chotu_hint", { node: tp.node, act: "tap" }); C.store.set("chotuHint", { ...C.store.get("chotuHint"), closed: true }); } }, hintLine(tp)),
      h("button.ghost.small", { "aria-label": L("Close", "बंद करें"), onclick: close }, "✕")),
    h("a.fr-cup", { href: "#chotu", "aria-label": L("Ask Chotu", "Chotu से पूछें") }, kulhad(C.resultMode() ? "quiet" : toneNow(), 40)));
  return wrap;
}

function css() {
  if (document.getElementById("fr-css")) return;
  const s = document.createElement("style");
  s.id = "fr-css";
  s.textContent = `
  .fr-chat { display: flex; flex-direction: column; gap: 10px; }
  .fr-msg { display: flex; gap: 8px; align-items: flex-end; max-width: 92%; }
  .fr-msg.me { align-self: flex-end; flex-direction: row-reverse; }
  .fr-msg .fr-bub { background: var(--card); border: 1px solid var(--line); border-radius: 16px 16px 16px 4px; padding: 8px 12px; }
  .fr-msg.me .fr-bub { background: var(--soft); border-radius: 16px 16px 4px 16px; }
  .fr-msg .fr-bub p { margin: 0; }
  .fr-av { flex: none; }
  .fr-opts { margin: 2px 0 6px 38px; }
  .fr-papers { list-style: none; padding: 0; margin: 8px 0; display: flex; flex-direction: column; gap: 8px; }
  .fr-papers li { background: var(--card); border: 1px solid var(--line); border-radius: 12px; padding: 10px 12px; animation: fr-in .45s ease both; }
  .fr-total, .fr-start { animation: fr-in .45s ease both; }
  .fr-total { font-weight: 600; }
  .fr-depth { font-weight: 700; color: var(--brand); margin: 4px 0 8px; }
  .fr-pyqs { padding-left: 20px; margin: 8px 0; } .fr-pyqs li { margin-bottom: 10px; }
  @keyframes fr-in { from { opacity: 0; transform: translateY(6px); } to { opacity: 1; transform: none; } }
  @media (prefers-reduced-motion: reduce) { .fr-papers li, .fr-total, .fr-start { animation: none; } }
  .fr-fab { position: fixed; right: 16px; bottom: 24px; z-index: 9; display: flex; align-items: flex-end; gap: 8px; max-width: calc(100vw - 32px); pointer-events: none; }
  .fr-fab > * { pointer-events: auto; }
  .fr-cup { flex: none; display: grid; place-items: center; width: 56px; height: 56px; border-radius: 50%; background: var(--card); border: 1px solid var(--line); box-shadow: 0 4px 14px rgba(0,0,0,.18); text-decoration: none; }
  .fr-hint { display: flex; gap: 4px; align-items: flex-start; background: var(--card); color: var(--ink); border: 1px solid var(--line); border-radius: 14px 14px 4px 14px; padding: 8px 6px 8px 12px; box-shadow: 0 4px 14px rgba(0,0,0,.14); font-size: 14px; max-width: 280px; margin-bottom: 6px; }
  .fr-hint a { color: var(--ink); text-decoration: none; }
  .fr-hint a:hover { text-decoration: underline; }
  .fr-hint button { padding: 0 6px; }
  @media (max-width: 760px) { .fr-fab { bottom: calc(72px + env(safe-area-inset-bottom)); } }
  .focus-shell .fr-fab { display: none; }
  main.has-fab { padding-bottom: 96px; }
  `;
  document.head.append(s);
}
