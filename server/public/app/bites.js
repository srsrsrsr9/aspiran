// Bites (owner, 5 Dec 2026: "quick bites of content consumed on the go, a lot of revision without the heaviness,
// instant gratification"). Each bite is 4 to 6 quick rounds, about a minute, no voice, small tap sounds.
//
// Eight round kinds, all played by this one engine (Storyline/H5P/Learnosity-style, built for a thumb):
//   tf      Swipe or tap: true or false, with the why.
//   mcq     One tap from three or four.
//   match   Tap a left tile, then its partner; pairs pop away.
//   sort    Items come one at a time; tap (or swipe) the bucket each belongs in.
//   order   Tap the items in the right order; each right tap locks with its number.
//   fill    A sentence with a gap; tap the word that fits.
//   spot    One word in the sentence is wrong; tap it to see the fix.
//   flip    A card: think, flip, then say if you knew it.
//
// Every answer gets an instant response (colour, a short sound, a tiny buzz), the why, and the bite ends with what to
// keep. A bite tied to a syllabus topic lights its leaf in the garden the honest way win.js does (new topic: Met;
// a met topic that's due: a recall check). Missed bites come back the next day; all bites come back after a week.
//
// No timers, streaks, ranks or public scores. Sounds play only on a tap, never by themselves, and can be switched off
// (the speaker button). Reduced motion turns off every animation. Content: public/app/bites/<subject>.json, built from
// content/bites/*.txt by content/bites/build.py.

import * as SY from "./syllabus.js";
import * as MP from "./map.js";
import * as F from "./fsrs.js";
import { track } from "./metrics.js";

let C = null;
/** app.js hands over: h, put, store, lang, today, addDays, nodes, putNode, render, optional (the member's optional slug). */
export function init(ctx) { C = ctx; css(); }

const h = (...a) => C.h(...a);
const hi = () => C.lang() === "hi";
const L = (en, hiText) => (hi() ? hiText : en);
const reduced = () => matchMedia("(prefers-reduced-motion: reduce)").matches;
const BASE = "/app/bites/";

// --- Loading ---------------------------------------------------------------------------------------------------------

let INDEX = null, loading = null;
const packs = new Map();
/** The index: { subjects: [{ id, name, group }], bites: [{ id, s, n, t, r, k }] }. Loads once; re-renders when ready. */
export function index() {
  if (INDEX) return INDEX;
  if (!loading) loading = fetch(BASE + "index.json").then((r) => (r.ok ? r.json() : null)).then((j) => { INDEX = j; if (j) C.render(); }).catch(() => { loading = null; });
  return null;
}
async function pack(s) {
  if (packs.has(s)) return packs.get(s);
  const p = fetch(BASE + s + ".json").then((r) => (r.ok ? r.json() : { bites: [] })).catch(() => ({ bites: [] }));
  packs.set(s, p);
  const j = await p;
  if (!j.bites.length) packs.delete(s);
  return j;
}
const subjectOf = (id) => INDEX?.subjects.find((s) => s.id === id) ?? null;
const metaOf = (id) => INDEX?.bites.find((b) => b.id === id) ?? null;

// --- What's been done (this device) ----------------------------------------------------------------------------------

/** { [biteId]: { last: day, due: day, right, of } } */
const log = () => C.store.get("bites:log", {});
const setLog = (id, v) => { const l = log(); l[id] = v; C.store.set("bites:log", l); };
const doneToday = () => Object.values(log()).filter((x) => x.last === C.today()).length;
const isDue = (id) => { const x = log()[id]; return !!x && x.due <= C.today(); };

/** The member's optional, as a bites subject id ("opt-psir"), if there are bites for it. */
function myOptional() {
  const raw = String(C.optional?.() ?? "").toLowerCase().trim();
  if (!raw || raw === "none" || raw === "other") return null;
  const slug = raw === "political science and ir" || raw === "psir" ? "psir" : raw.replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "");
  const hit = INDEX?.subjects.find((s) => s.id === "opt-" + slug || s.id === "opt-lit-" + slug || (s.group === "optional" && s.name.toLowerCase() === raw));
  return hit?.id ?? null;
}

/** A bite on this syllabus topic, not done or due again, for the win card's "Same topic in a minute". */
export function forNode(node) {
  if (!INDEX || !node) return null;
  const l = log(), list = INDEX.bites.filter((b) => b.n === node);
  return list.find((b) => !l[b.id]) ?? list.find((b) => isDue(b.id)) ?? null;
}

/** The next bite to offer: one due again, then one from the weak paper or the optional not yet done, then any new one. */
export function nextBite(skip = new Set()) {
  if (!INDEX) return null;
  const l = log(), all = INDEX.bites.filter((b) => !skip.has(b.id));
  const due = all.filter((b) => isDue(b.id)).sort((a, b) => l[a.id].due.localeCompare(l[b.id].due));
  if (due.length) return { ...due[0], why: "due" };
  const fresh = all.filter((b) => !l[b.id]);
  const weak = C.weakPaper?.()?.id, opt = myOptional();
  const day = Number(C.today().replace(/-/g, ""));
  const prefer = [opt, weak].filter(Boolean);
  for (const s of prefer) { const f = fresh.filter((b) => b.s === s); if (f.length) return { ...f[day % f.length], why: s === opt ? "optional" : "weak" }; }
  // Otherwise rotate through the common papers so a week of bites spans the syllabus.
  const common = fresh.filter((b) => !b.s.startsWith("opt-"));
  const pool = common.length ? common : fresh;
  return pool.length ? { ...pool[(day + doneToday() * 13) % pool.length], why: "new" } : null;
}

// --- Sound: tiny tones made on the spot, only ever on a tap ----------------------------------------------------------

let ac = null;
const sfxOn = () => C.store.get("bites:sfx", true);
function tone(freqs, { type = "sine", dur = 0.07, gap = 0.06, vol = 0.05 } = {}) {
  if (!sfxOn()) return;
  try {
    ac ??= new (window.AudioContext || window.webkitAudioContext)();
    if (ac.state === "suspended") ac.resume();
    const t0 = ac.currentTime;
    freqs.forEach((f, i) => {
      const o = ac.createOscillator(), g = ac.createGain(), t = t0 + i * gap;
      o.type = type; o.frequency.setValueAtTime(f, t);
      g.gain.setValueAtTime(0.0001, t); g.gain.exponentialRampToValueAtTime(vol, t + 0.008); g.gain.exponentialRampToValueAtTime(0.0001, t + dur);
      o.connect(g).connect(ac.destination); o.start(t); o.stop(t + dur + 0.02);
    });
  } catch { /* no sound is fine */ }
}
const buzz = (ms) => { try { if (!reduced()) navigator.vibrate?.(ms); } catch {} };
const SFX = {
  tap: () => tone([1250], { dur: 0.03, vol: 0.025 }),
  right: () => { tone([660, 990], { type: "triangle", dur: 0.09, gap: 0.07, vol: 0.06 }); buzz(10); },
  wrong: () => { tone([233, 196], { type: "sine", dur: 0.12, gap: 0.09, vol: 0.05 }); buzz([18, 40, 18]); },
  pop: () => tone([880, 1320], { type: "triangle", dur: 0.05, gap: 0.04, vol: 0.045 }),
  flip: () => tone([520, 780], { dur: 0.05, gap: 0.03, vol: 0.03 }),
  done: () => { tone([523, 659, 784, 1047], { type: "triangle", dur: 0.12, gap: 0.08, vol: 0.06 }); buzz([12, 30, 12, 30, 24]); },
};

// --- The player ------------------------------------------------------------------------------------------------------

let P = null; // { bite, i, results: [true|false|null], stage: Element, startedAt }

const shuffleSeeded = (arr, seed) => { const a = [...arr]; let x = seed || 7; for (let i = a.length - 1; i > 0; i--) { x = (x * 48271) % 2147483647; const j = x % (i + 1); [a[i], a[j]] = [a[j], a[i]]; } return a; };
const seedOf = (s) => { let x = 7; for (const ch of String(s)) x = (x * 31 + ch.charCodeAt(0)) & 0x7fffffff; return x || 1; };

async function start(id) {
  const meta = metaOf(id);
  if (!meta) return null;
  const j = await pack(meta.s);
  const bite = j.bites.find((b) => b.id === id);
  if (!bite) return null;
  P = { bite, i: 0, results: [], stage: h("div.bite-stage"), startedAt: Date.now(), firstTry: true };
  track("bite_start", { id: bite.id, s: bite.s, why: C.store.get("bites:why")?.[bite.id] ?? "pick" });
  drawRound();
  return P;
}

/** Record the first answer of a round, show feedback and the why, then Next. */
function settle(right, box, extra) {
  if (P.results[P.i] != null) return;
  P.results[P.i] = right;
  (right ? SFX.right : SFX.wrong)();
  const r = P.bite.rounds[P.i];
  C.put(box, h("div.bite-fb" + (right ? ".ok" : ".no"), { role: "status" },
    h("strong", right ? pickPraise() : L("Not quite.", "ज़रा चूके।")),
    extra ?? null,
    r.w && h("p", r.w),
    h("button.primary.bite-next", { onclick: () => { SFX.tap(); P.i++; drawRound(); } },
      P.i + 1 < P.bite.rounds.length ? L("Next", "अगला") : L("Finish", "पूरा"))));
  box.querySelector(".bite-next")?.focus({ preventScroll: true });
  box.scrollIntoView?.({ block: "nearest", behavior: reduced() ? "auto" : "smooth" });
}
const PRAISE = [["Yes!", "हाँ!"], ["Nailed it.", "बिलकुल सही।"], ["Right.", "सही।"], ["Sharp.", "तेज़!"], ["Exactly.", "बिलकुल।"], ["Got it.", "पकड़ लिया।"]];
const pickPraise = () => { const p = PRAISE[(P.i + P.bite.id.length) % PRAISE.length]; return L(p[0], p[1]); };

function head() {
  const n = P.bite.rounds.length, s = subjectOf(P.bite.s);
  return h("div.bite-head",
    h("div.row.between", { style: { alignItems: "center" } },
      h("a.small", { href: "#bites/s/" + P.bite.s }, "← " + (s?.name ?? L("Bites", "बाइट्स"))),
      h("button.bite-sfx", { "aria-label": sfxOn() ? L("Sound on. Tap to mute.", "आवाज़ चालू। बंद करें।") : L("Sound off. Tap for sound.", "आवाज़ बंद। चालू करें।"),
        onclick: (e) => { C.store.set("bites:sfx", !sfxOn()); e.currentTarget.textContent = sfxOn() ? "🔊" : "🔈"; if (sfxOn()) SFX.tap(); } }, sfxOn() ? "🔊" : "🔈")),
    h("div.bite-dots", { "aria-label": L(`Round ${Math.min(P.i + 1, n)} of ${n}`, `${n} में से ${Math.min(P.i + 1, n)}`) },
      P.bite.rounds.map((_, i) => h("i" + (i < P.i ? (P.results[i] ? ".ok" : ".no") : i === P.i ? ".now" : "")))),
    h("div.bite-title", P.bite.t));
}

function drawRound() {
  if (P.i >= P.bite.rounds.length) return drawEnd();
  const r = P.bite.rounds[P.i], fb = h("div.bite-fbwrap");
  const body = (KINDS[r.k] ?? KINDS.mcq)(r, fb);
  C.put(P.stage, head(), h("div.bite-card" + (reduced() ? "" : ".enter"), { key: P.i }, h("div.bite-kind", KIND_NAME[r.k]?.() ?? ""), body), fb);
}
const KIND_NAME = {
  tf: () => L("True or false? Swipe or tap", "सही या ग़लत? स्वाइप या टैप"), mcq: () => L("One tap", "एक टैप"), match: () => L("Match the pairs", "जोड़ी मिलाइए"),
  sort: () => L("Sort it", "छाँटिए"), order: () => L("Tap in order", "क्रम से टैप करें"), fill: () => L("Fill the gap", "ख़ाली जगह भरिए"),
  spot: () => L("Spot the wrong word", "ग़लत शब्द पकड़िए"), flip: () => L("Think, then flip", "सोचिए, फिर पलटिए"),
};

// Each kind draws its body and calls settle(right, fb) once, on the first full answer.
const KINDS = {
  tf(r, fb) {
    const card = h("div.bite-tf", { tabindex: "0" }, h("p.bite-q", r.q), h("div.small.muted.bite-hint", L("← false · true →", "← ग़लत · सही →")));
    const answer = (v) => { if (P.results[P.i] != null) return; SFX.tap(); card.classList.add(v === r.a ? "ok" : "no", v ? "go-r" : "go-l"); btns.forEach((b) => (b.disabled = true)); settle(v === r.a, fb, h("p.small", L(`It's ${r.a ? "true" : "false"}.`, `यह ${r.a ? "सही" : "ग़लत"} है।`))); };
    let x0 = null;
    card.addEventListener("pointerdown", (e) => { x0 = e.clientX; });
    card.addEventListener("pointermove", (e) => { if (x0 != null && !reduced()) card.style.transform = `translateX(${(e.clientX - x0) * 0.6}px) rotate(${(e.clientX - x0) * 0.04}deg)`; });
    const up = (e) => { if (x0 == null) return; const dx = e.clientX - x0; x0 = null; card.style.transform = ""; if (Math.abs(dx) > 60) answer(dx > 0); };
    card.addEventListener("pointerup", up); card.addEventListener("pointercancel", () => { x0 = null; card.style.transform = ""; });
    card.addEventListener("keydown", (e) => { if (e.key === "ArrowRight") answer(true); if (e.key === "ArrowLeft") answer(false); });
    const btns = [h("button.bite-big.f", { onclick: () => answer(false) }, "✕ " + L("False", "ग़लत")), h("button.bite-big.t", { onclick: () => answer(true) }, "✓ " + L("True", "सही"))];
    return h("div", card, h("div.bite-two", btns));
  },
  mcq(r, fb) {
    const order = shuffleSeeded(r.o.map((_, i) => i), seedOf(r.q));
    const btns = order.map((i) => h("button.opt", { onclick: () => {
      if (P.results[P.i] != null) return;
      btns.forEach((b, j) => { b.disabled = true; if (order[j] === r.a) b.classList.add("right"); });
      if (i !== r.a) btns[order.indexOf(i)].classList.add("wrong");
      settle(i === r.a, fb, i === r.a ? null : h("p.small", L("Answer: ", "उत्तर: ") + r.o[r.a]));
    } }, r.o[i]));
    return h("div", h("p.bite-q", r.q), h("div.col", { style: { gap: "8px" } }, btns));
  },
  fill(r, fb) {
    const [a, b] = r.q.split("___");
    const gap = h("span.bite-gap", "  ?  ");
    const order = shuffleSeeded(r.o.map((_, i) => i), seedOf(r.q));
    const chips = order.map((i) => h("button.chip", { onclick: () => {
      if (P.results[P.i] != null) return;
      gap.textContent = r.o[r.a]; gap.classList.add(i === r.a ? "ok" : "no");
      chips.forEach((c, j) => { c.disabled = true; if (order[j] === r.a) c.classList.add("right"); else if (order[j] === i) c.classList.add("wrong"); });
      settle(i === r.a, fb);
    } }, r.o[i]));
    return h("div", h("p.bite-q", a, gap, b ?? ""), h("div.chips", chips));
  },
  spot(r, fb) {
    // r.s: [[word, fix?], ...]; exactly one has a fix.
    const words = r.s.map(([w, fix], i) => h("button.bite-word", { onclick: () => {
      if (P.results[P.i] != null) return;
      words.forEach((x) => (x.disabled = true));
      const bad = r.s.findIndex(([, f]) => f);
      words[bad].classList.add("fixed"); words[bad].textContent = r.s[bad][1];
      if (i !== bad) words[i].classList.add("miss");
      settle(i === bad, fb, h("p.small", h("s", r.s[bad][0]), " → ", h("strong", r.s[bad][1])));
    } }, w));
    return h("div", r.q && h("p.small.muted", r.q), h("p.bite-q.bite-words", words.flatMap((w, i) => (i ? [" ", w] : [w]))));
  },
  flip(r, fb) {
    const card = h("div.bite-flip", h("div.face.front", h("p.bite-q", r.q), h("span.small.muted", L("Tap to flip", "पलटने के लिए टैप"))), h("div.face.back", h("p.bite-q", r.a)));
    const rate = h("div.bite-two", { hidden: true },
      h("button.bite-big.f", { onclick: () => { rate.hidden = true; settle(false, fb); } }, L("Not yet", "अभी नहीं")),
      h("button.bite-big.t", { onclick: () => { rate.hidden = true; settle(true, fb); } }, L("Knew it", "पता था")));
    card.onclick = () => { if (card.classList.contains("on")) return; SFX.flip(); card.classList.add("on"); rate.hidden = false; };
    card.tabIndex = 0; card.onkeydown = (e) => { if (e.key === "Enter" || e.key === " ") { e.preventDefault(); card.onclick(); } };
    return h("div", card, rate);
  },
  match(r, fb) {
    const n = r.p.length, rights = shuffleSeeded(r.p.map((_, i) => i), seedOf(r.q) + 3);
    let pick = null, misses = 0, left = n;
    const L1 = r.p.map(([a], i) => h("button.bite-tile", { onclick: () => { if (L1[i].disabled) return; SFX.tap(); L1.forEach((x) => x.classList.remove("sel")); L1[i].classList.add("sel"); pick = i; } }, a));
    const R1 = rights.map((i) => h("button.bite-tile", { onclick: () => {
      const el = R1[rights.indexOf(i)];
      if (pick == null || el.disabled) { SFX.tap(); return; }
      if (pick === i) {
        SFX.pop(); for (const x of [L1[i], el]) { x.disabled = true; x.classList.remove("sel"); x.classList.add("gone"); }
        pick = null; left--;
        if (!left) settle(misses <= 1, fb, misses ? h("p.small", L(`${misses} slip${misses > 1 ? "s" : ""} on the way.`, `रास्ते में ${misses} चूक।`)) : null);
      } else { misses++; SFX.wrong(); el.classList.add("shake"); setTimeout(() => el.classList.remove("shake"), 400); }
    } }, r.p[i][1]));
    return h("div", r.q && h("p.bite-q", r.q), h("div.bite-match", h("div.col", L1), h("div.col", R1)));
  },
  sort(r, fb) {
    const items = shuffleSeeded(r.i, seedOf(r.q)); let at = 0, misses = 0;
    const tray = h("div.bite-tray"), card = h("div.bite-sortcard"), counts = [h("span.bite-n", "0"), h("span.bite-n", "0")];
    const show = () => C.put(card, at < items.length ? h("span", items[at][0]) : h("span.muted", "✓"));
    const drop = (b) => {
      if (at >= items.length) return;
      const [txt, bucket] = items[at], ok = bucket === b;
      if (ok) SFX.pop(); else { misses++; SFX.wrong(); }
      tray.append(h("span.chip.small" + (ok ? ".right" : ".wrong"), txt + " → " + r.b[bucket]));
      counts[bucket].textContent = String(Number(counts[bucket].textContent) + 1);
      at++; show();
      if (at >= items.length) settle(misses === 0 || (items.length >= 5 && misses === 1), fb, misses ? h("p.small", L(`${items.length - misses} of ${items.length} first time.`, `${items.length} में से ${items.length - misses} पहली बार में।`)) : null);
    };
    let x0 = null;
    card.addEventListener("pointerdown", (e) => { x0 = e.clientX; });
    card.addEventListener("pointerup", (e) => { if (x0 == null) return; const dx = e.clientX - x0; x0 = null; if (Math.abs(dx) > 60) drop(dx > 0 ? 1 : 0); });
    show();
    return h("div", r.q && h("p.bite-q", r.q), card,
      h("div.bite-two", r.b.map((name, b) => h("button.bite-big.bucket", { onclick: () => drop(b) }, (b ? "" : "← ") + name + (b ? " →" : ""), counts[b]))), tray);
  },
  order(r, fb) {
    const shown = shuffleSeeded(r.i.map((_, i) => i), seedOf(r.q) + 1); let next = 0, misses = 0;
    const btns = shown.map((i) => h("button.bite-tile.order", { onclick: () => {
      const el = btns[shown.indexOf(i)];
      if (el.disabled || next >= r.i.length) return;
      if (i === next) {
        SFX.pop(); el.disabled = true; el.classList.add("locked"); el.prepend(h("b.bite-num", String(next + 1))); next++;
        if (next === r.i.length) settle(misses <= 1, fb, misses ? h("p.small", L("Right order: ", "सही क्रम: ") + r.i.join(" → ")) : null);
      } else { misses++; SFX.wrong(); el.classList.add("shake"); setTimeout(() => el.classList.remove("shake"), 400); }
    } }, h("span", r.i[i])));
    return h("div", h("p.bite-q", r.q), h("div.col", { style: { gap: "8px" } }, btns));
  },
};

function drawEnd() {
  const b = P.bite, right = P.results.filter(Boolean).length, of = b.rounds.length, ratio = right / of;
  const day = C.today(), prev = log()[b.id];
  // Comes back tomorrow if anything slipped, otherwise in a week (then two, then four).
  const gap = ratio < 1 ? 1 : Math.min(28, prev && prev.right === prev.of ? Math.max(7, F.daysBetween(prev.last, day) * 2) : 7);
  setLog(b.id, { last: day, due: C.addDays(day, gap), right, of, n: (prev?.n ?? 0) + 1 });
  const misses = P.results.map((ok, i) => (ok ? null : b.rounds[i].k)).filter(Boolean);
  track("bite_done", { id: b.id, s: b.s, right, of, secs: Math.round((Date.now() - P.startedAt) / 1000), miss: misses.slice(0, 6).join(".") || null, again: prev ? 1 : 0 });
  const calm = !!P.bite.calm;
  if (!calm) SFX.done();
  // The garden: a bite on a syllabus topic counts like a quick win.
  let leaf = null;
  const nd = b.n && SY.nodeById(b.n);
  if (nd) {
    const n = C.nodes()[b.n], before = MP.stateOf(n, day);
    if (!n?.met && ratio >= 0.6) C.putNode(b.n, MP.meet(null, day));
    else if (n?.met && MP.isDue(n, day)) C.putNode(b.n, MP.check(n, ratio >= 0.8 ? F.GOOD : F.AGAIN, day));
    const after = MP.stateOf(C.nodes()[b.n], day);
    if (after !== before) leaf = after === MP.MET ? L(`${nd.paper.short} · ${nd.name}: lit in your garden.`, `${nd.paper.short} · ${nd.name}: आपके बगीचे में जल गया।`)
      : L(`${nd.paper.short} · ${nd.name}: recalled after a gap, now deep green.`, `${nd.paper.short} · ${nd.name}: अंतराल के बाद याद, अब गहरा हरा।`);
  }
  const tail = (r) => (r.w ? " " + r.w : "");
  const keepOf = (r) => ({
    order: () => r.i.join(" → ") + "." + tail(r),
    flip: () => `${r.q} ${r.a}`,
    match: () => r.p.map(([x, y]) => `${x}: ${y}`).join(" · ") + "." + tail(r),
    fill: () => r.q.replace("___", r.o[r.a]) + tail(r),
    mcq: () => `${r.q} ${r.o[r.a]}.` + tail(r),
    tf: () => (r.a ? r.q : `Not true: ${r.q}`) + tail(r),
    spot: () => r.s.map(([w, fix]) => fix ?? w).join(" ") + "." + tail(r),
    sort: () => r.b.map((name, k) => `${name}: ${r.i.filter(([, b]) => b === k).map(([t]) => t).join(", ")}`).join(" · ") + "." + tail(r),
  })[r.k]?.() ?? r.w ?? null;
  const keep = P.results.map((ok, i) => (ok ? null : keepOf(b.rounds[i]))).filter(Boolean);
  const nx = nextBite(new Set([b.id]));
  const burst = reduced() || calm ? null : h("div.bite-burst", { "aria-hidden": "true" }, Array.from({ length: 14 }, (_, i) => h("i", { style: `--a:${(i * 360) / 14}deg;--d:${46 + (i % 3) * 14}px` })));
  C.put(P.stage,
    h("div.bite-end",
      burst,
      !calm && h("div.bite-medal", ratio === 1 ? "★" : ratio >= 0.6 ? "✓" : "↻"),
      h("h2", ratio === 1 && !calm ? L("Clean sweep.", "सब सही।") : ratio >= 0.6 ? L("Bite done.", "बाइट पूरी।") : L("Done. It'll come back tomorrow.", "हो गया। कल फिर आएगी।")),
      h("p.bite-score", L(`${right} of ${of} first time`, `${of} में से ${right} पहली बार में`)),
      h("div.bite-dots.big", P.results.map((ok) => h("i" + (ok ? ".ok" : ".no")))),
      leaf && h("p.bite-leaf", "🌿 " + leaf),
      // A list or order round slipped and a memory trick covers the topic (memory.js): offer it.
      misses.some((k) => k === "order" || k === "match" || k === "sort") && b.n && C.trickFor?.(b.n) && h("a.card.link.bite-today", { href: "#memory/" + C.trickFor(b.n).id, style: { textAlign: "left" } },
        h("span.win-k", "Make it stick with a memory trick"), h("div.small.muted", "A hook, a story or a number picture for this topic, in a minute.")),
      h("p.small.muted", ratio < 1 ? L("The ones that slipped come back tomorrow, when they'll stick better.", "जो छूटे, वे कल लौटेंगे, तब बेहतर याद रहेंगे।")
        : L(`Back in ${gap} days for a quick check, just before you'd forget.`, `${gap} दिन बाद एक छोटी जाँच, भूलने से ठीक पहले।`)),
      keep.length > 0 && h("div.bite-keep", h("strong", L("Keep these", "ये याद रखिए")), h("ul", keep.map((k) => h("li", k)))),
      !C.member?.() && h("a.btn.primary.bite-join", { href: "#", onclick: (e) => { e.preventDefault(); track("try_join", { path: "bites", where: "bite_end" }); location.hash = ""; C.render(); } },
        L("Join free: these come back tomorrow, just before you'd forget", "मुफ़्त जुड़िए: ये कल लौटेंगी, भूलने से ठीक पहले")),
      h("div.row", { style: { marginTop: "14px", flexWrap: "wrap", justifyContent: "center" } },
        nx && h("a.btn.primary", { href: "#bites/" + nx.id, onclick: () => { SFX.tap(); markWhy(nx); } }, L("Next bite →", "अगली बाइट →")),
        h("a.btn", { href: "#bites/s/" + b.s }, L("More ", "और ") + (subjectOf(b.s)?.name ?? "")),
        h("a.btn", { href: "#today" }, L("Today", "आज")))));
}
const markWhy = (b) => { const w = C.store.get("bites:why", {}); w[b.id] = b.why ?? "pick"; C.store.set("bites:why", Object.fromEntries(Object.entries(w).slice(-50))); };

// --- Views -------------------------------------------------------------------------------------------------------------

/** #bites (hub), #bites/s/<subject>, #bites/<id> (play). */
export function viewBites(arg) {
  const ix = index();
  if (!ix) return h("div.col", h("h1", L("Bites", "बाइट्स")), h("p.muted", L("Loading…", "लोड हो रहा है…")));
  const [a, b] = String(arg ?? "").split("/");
  if (a === "s" && b) return viewSubject(b);
  if (a === "mix") { const nx = nextBite(); if (nx) { markWhy(nx); location.replace("#bites/" + nx.id); } return h("div.col", h("p.muted", L("No bites left for now.", "अभी कोई बाइट नहीं बची।"))); }
  if (a) {
    if (P?.bite.id === a) return h("div.col.bite-page", P.stage);
    const holder = h("div.col.bite-page", h("p.muted", L("Opening…", "खुल रहा है…")));
    start(a).then((p) => C.put(holder, p ? p.stage : h("p.muted", L("That bite isn't here any more. ", "यह बाइट अब नहीं है। "), h("a", { href: "#bites" }, L("All bites", "सारी बाइट्स")))));
    return holder;
  }
  return viewHub();
}

function subjectCard(s) {
  const list = INDEX.bites.filter((x) => x.s === s.id), l = log();
  const done = list.filter((x) => l[x.id]).length, due = list.filter((x) => isDue(x.id)).length;
  return h("a.card.link.bite-subj", { href: "#bites/s/" + s.id },
    h("div.row.between", h("strong", s.name), h("span.small.muted", done ? `${done}/${list.length}` : `${list.length} ${L(list.length === 1 ? "bite" : "bites", "बाइट्स")}`)),
    done > 0 && h("div.bar", h("i", { style: { width: Math.max(2, (done / Math.max(1, list.length)) * 100) + "%" } })),
    due > 0 && h("div.small", { style: { color: "var(--accent, #c77a1a)", marginTop: "4px" } }, L(`${due} back for a quick check`, `${due} जाँच के लिए लौटीं`)));
}

function viewHub() {
  const groups = [["gs", L("General Studies, CSAT and Essay", "सामान्य अध्ययन, CSAT और निबंध")], ["optional", L("Optionals", "वैकल्पिक विषय")], ["literature", L("Literature optionals", "साहित्य वैकल्पिक")]];
  const mine = myOptional(), nx = nextBite();
  return h("div.col",
    h("h1", L("Bites", "बाइट्स")),
    h("p.muted", L(`${INDEX.bites.length} one-minute revision bites. Swipe, match, sort, spot the error. No timer, nothing to lose.`,
      `${INDEX.bites.length} एक-मिनट की रिवीज़न बाइट्स। स्वाइप, मिलान, छँटाई, ग़लती पकड़िए। कोई टाइमर नहीं, कुछ खोना नहीं।`)),
    nx && h("a.card.link.bite-cta", { href: "#bites/" + nx.id, onclick: () => markWhy(nx) },
      h("div.small.muted", nx.why === "due" ? L("Back for a quick check", "जाँच के लिए लौटी") : L("Start here · about a minute", "यहाँ से शुरू · लगभग एक मिनट")),
      h("div.row.between", h("strong", nx.t), h("span.bite-play", "▶")), h("div.small.muted", subjectOf(nx.s)?.name ?? "")),
    mine && [h("h2", L("Your optional", "आपका optional")), subjectCard(subjectOf(mine))],
    groups.map(([g, title]) => {
      const ss = INDEX.subjects.filter((s) => s.group === g && s.id !== mine);
      return ss.length ? [h("h2", title), h("div.bite-grid", ss.map(subjectCard))] : null;
    }));
}

function viewSubject(sid) {
  const s = subjectOf(sid);
  if (!s) return h("div.col", h("a", { href: "#bites" }, "← " + L("Bites", "बाइट्स")), h("p.muted", L("No such subject.", "ऐसा विषय नहीं।")));
  const list = INDEX.bites.filter((x) => x.s === sid), l = log();
  const firstNew = list.find((x) => !l[x.id]) ?? list.find((x) => isDue(x.id)) ?? list[0];
  return h("div.col",
    h("a.small", { href: "#bites" }, "← " + L("All bites", "सारी बाइट्स")),
    h("h1", s.name),
    s.lead && h("p.muted", s.lead),
    firstNew && h("a.btn.primary", { href: "#bites/" + firstNew.id, style: { alignSelf: "flex-start" } }, "▶ " + L("Start", "शुरू")),
    list.map((x) => {
      const st = l[x.id];
      return h("a.card.link.bite-row", { href: "#bites/" + x.id },
        h("div.row.between", h("strong", x.t), h("span.small" + (st ? "" : ".muted"), st ? (isDue(x.id) ? L("due", "बाक़ी") : `✓ ${st.right}/${st.of}`) : `${x.r} ${L("taps", "टैप")}`)),
        h("div.small.muted", [...new Set(x.k)].map((k) => KIND_SHORT[k] ?? k).join(" · ")));
    }));
}
const KIND_SHORT = { tf: "swipe", mcq: "tap", match: "match", sort: "sort", order: "order", fill: "fill", spot: "spot", flip: "flip" };

/** "Revise this in a minute": on a syllabus topic page, when a bite covers it. */
export function nodeCard(node) {
  if (!index() || !node) return null;
  const b = forNode(node) ?? INDEX.bites.find((x) => x.n === node);
  return b ? h("a.card.link.bite-today", { href: "#bites/" + b.id }, h("div.row.between", h("div", h("span.win-k", L("Revise this in a minute", "इसे एक मिनट में दोहराइए")), h("div", h("strong", b.t))), h("span.bite-play", "▶"))) : null;
}
/** On an optional's page: its bites. With no subject, the door to every optional's bites. */
export function optionalCard(sid) {
  if (!index()) return null;
  const s = sid ? subjectOf(sid) : null;
  if (sid && !s) return null;
  const n = sid ? INDEX.bites.filter((b) => b.s === sid).length : INDEX.subjects.filter((x) => x.group !== "gs").length;
  return h("a.card.link.bite-today", { href: sid ? "#bites/s/" + sid : "#bites" },
    h("div.row.between", h("div", h("span.win-k", sid ? L("Revise it in a minute", "एक मिनट में दोहराइए") : L("Every optional, in one-minute bites", "हर optional, एक-मिनट की बाइट्स में")),
      h("div.small.muted", sid ? L(`${n} ${n === 1 ? "bite" : "bites"}: swipe, match, spot the error`, `${n} बाइट्स: स्वाइप, मिलान, ग़लती पकड़िए`) : L(`${n} optionals, literature included`, `${n} optionals, साहित्य सहित`))),
      h("span.bite-play", "▶")));
}

/** The card on Today: one bite, a tap away. Signed-in or not. */
export function todayCard() {
  if (!index()) return null;
  const nx = nextBite();
  if (!nx) return null;
  const n = doneToday();
  return h("a.card.link.bite-today", { href: "#bites/" + nx.id, onclick: () => { markWhy(nx); } },
    h("div.row.between", h("span.win-k", n ? L("Another one-minute bite", "एक और मिनट की बाइट") : L("A one-minute bite", "एक मिनट की बाइट")), h("span.bite-play", "▶")),
    h("strong", nx.t),
    h("div.small.muted", `${subjectOf(nx.s)?.name ?? ""} · ${WHY[nx.why]?.() ?? `${nx.r} ${L("quick rounds", "छोटे राउंड")}`}`));
}
const WHY = {
  due: () => L("back for a quick check", "जाँच के लिए लौटी"), optional: () => L("for your optional", "आपके optional के लिए"),
  weak: () => L("for your weakest paper", "आपके सबसे कमज़ोर पेपर के लिए"),
}

function css() {
  if (document.getElementById("bites-css")) return;
  const s = document.createElement("style");
  s.id = "bites-css";
  s.textContent = `
  .bite-page { max-width: 560px; margin: 0 auto; }
  .bite-stage { display: flex; flex-direction: column; gap: 12px; }
  .bite-sfx { border: 0; background: none; font-size: 20px; padding: 4px 8px; cursor: pointer; }
  .bite-dots { display: flex; gap: 6px; margin: 6px 0 2px; }
  .bite-dots i { flex: 1; height: 6px; border-radius: 3px; background: color-mix(in srgb, currentColor 14%, transparent); transition: background .25s; }
  .bite-dots i.now { background: var(--accent, #c77a1a); }
  .bite-dots i.ok { background: #3fa45b; } .bite-dots i.no { background: #d98a6a; }
  .bite-dots.big { max-width: 240px; margin: 10px auto; } .bite-dots.big i { height: 10px; border-radius: 5px; }
  .bite-title { font-size: 13px; font-weight: 700; opacity: .75; }
  .bite-kind { font-size: 12px; font-weight: 700; letter-spacing: .04em; text-transform: uppercase; color: var(--accent, #c77a1a); margin-bottom: 6px; }
  .bite-card { padding: 16px; border-radius: 18px; background: var(--card, #fff); box-shadow: 0 2px 14px rgba(0,0,0,.08); }
  .bite-card.enter { animation: bite-in .28s ease-out; }
  @keyframes bite-in { from { opacity: 0; transform: translateY(10px) scale(.98); } to { opacity: 1; transform: none; } }
  .bite-q { font-family: var(--head-font, serif); font-size: 18px; line-height: 1.45; margin: 4px 0 12px; }
  .bite-tf { padding: 18px 14px; border-radius: 16px; border: 2px dashed color-mix(in srgb, currentColor 18%, transparent); touch-action: pan-y; user-select: none; transition: transform .2s, border-color .2s, background .2s; cursor: grab; }
  .bite-tf.ok { border: 2px solid #3fa45b; background: color-mix(in srgb, #3fa45b 10%, transparent); }
  .bite-tf.no { border: 2px solid #d9734e; background: color-mix(in srgb, #d9734e 10%, transparent); }
  .bite-hint { text-align: center; }
  .bite-two { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; margin-top: 12px; }
  .bite-big { padding: 14px 10px; font-size: 16px; font-weight: 700; border-radius: 14px; }
  .bite-big.t { background: color-mix(in srgb, #3fa45b 16%, transparent); } .bite-big.f { background: color-mix(in srgb, #d9734e 14%, transparent); }
  .bite-big.bucket { display: flex; flex-direction: column; align-items: center; gap: 4px; background: color-mix(in srgb, var(--accent, #c77a1a) 12%, transparent); }
  .bite-n { font-size: 12px; opacity: .6; }
  .bite-sortcard { margin: 6px auto; padding: 18px; min-height: 64px; display: grid; place-items: center; text-align: center; font-size: 17px; font-weight: 600; border-radius: 16px; background: color-mix(in srgb, currentColor 6%, transparent); touch-action: pan-y; user-select: none; }
  .bite-tray { display: flex; flex-wrap: wrap; gap: 6px; margin-top: 10px; }
  .bite-match { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; }
  .bite-tile { text-align: left; padding: 10px 12px; border-radius: 12px; min-height: 48px; font-size: 14px; line-height: 1.3; transition: opacity .25s, transform .25s, background .2s; }
  .bite-tile.sel { outline: 3px solid var(--accent, #c77a1a); background: color-mix(in srgb, var(--accent, #c77a1a) 12%, transparent); }
  .bite-tile.gone { opacity: .25; transform: scale(.94); background: color-mix(in srgb, #3fa45b 18%, transparent); }
  .bite-tile.locked { background: color-mix(in srgb, #3fa45b 16%, transparent); }
  .bite-tile.order { display: flex; gap: 10px; align-items: center; }
  .bite-num { display: inline-grid; place-items: center; width: 24px; height: 24px; border-radius: 50%; background: #3fa45b; color: #fff; font-size: 13px; flex: none; }
  .shake { animation: bite-shake .35s; }
  @keyframes bite-shake { 25% { transform: translateX(-6px); } 50% { transform: translateX(5px); } 75% { transform: translateX(-3px); } }
  .bite-gap { display: inline-block; min-width: 64px; padding: 0 8px; border-bottom: 3px solid var(--accent, #c77a1a); text-align: center; font-weight: 700; }
  .bite-gap.ok { color: #2f8f4e; border-color: #3fa45b; } .bite-gap.no { color: #b85b3a; }
  .bite-words { line-height: 2.1; }
  .bite-word { display: inline; padding: 2px 4px; margin: 0; border: 0; border-radius: 6px; background: color-mix(in srgb, currentColor 6%, transparent); font: inherit; cursor: pointer; }
  .bite-word.fixed { background: color-mix(in srgb, #3fa45b 22%, transparent); font-weight: 700; }
  .bite-word.miss { background: color-mix(in srgb, #d9734e 22%, transparent); }
  .bite-flip { position: relative; min-height: 150px; perspective: 900px; cursor: pointer; }
  .bite-flip .face { position: absolute; inset: 0; display: flex; flex-direction: column; justify-content: center; align-items: center; text-align: center; padding: 14px; border-radius: 16px; backface-visibility: hidden; transition: transform .45s; background: color-mix(in srgb, currentColor 6%, transparent); }
  .bite-flip .back { transform: rotateY(180deg); background: color-mix(in srgb, #3fa45b 12%, transparent); }
  .bite-flip.on .front { transform: rotateY(180deg); } .bite-flip.on .back { transform: rotateY(360deg); }
  .bite-fb { padding: 12px 14px; border-radius: 14px; animation: bite-in .2s ease-out; }
  .bite-fb.ok { background: color-mix(in srgb, #3fa45b 15%, transparent); } .bite-fb.no { background: color-mix(in srgb, #d9734e 14%, transparent); }
  .bite-fb p { margin: 6px 0 0; }
  .bite-next { margin-top: 10px; width: 100%; padding: 12px; font-size: 16px; }
  .bite-end { position: relative; text-align: center; padding: 18px 8px; }
  .bite-medal { width: 72px; height: 72px; margin: 6px auto; display: grid; place-items: center; font-size: 34px; border-radius: 50%; background: color-mix(in srgb, #f2a93b 28%, transparent); animation: bite-pop .5s ease-out; }
  @keyframes bite-pop { 0% { transform: scale(.3); } 60% { transform: scale(1.2); } 100% { transform: scale(1); } }
  .bite-score { font-size: 18px; font-weight: 700; margin: 4px 0; }
  .bite-leaf { padding: 8px 12px; border-radius: 12px; background: color-mix(in srgb, #8fd19e 22%, transparent); display: inline-block; }
  .bite-keep { text-align: left; margin-top: 12px; padding: 12px; border-radius: 12px; background: color-mix(in srgb, currentColor 5%, transparent); }
  .bite-keep ul { margin: 6px 0 0; padding-left: 18px; }
  .bite-burst { position: absolute; left: 50%; top: 44px; width: 0; height: 0; pointer-events: none; }
  .bite-burst i { position: absolute; width: 7px; height: 7px; border-radius: 2px; background: hsl(var(--a), 70%, 55%); animation: bite-fly .8s ease-out forwards; }
  @keyframes bite-fly { from { transform: rotate(var(--a)) translateX(0); opacity: 1; } to { transform: rotate(var(--a)) translateX(var(--d)); opacity: 0; } }
  .bite-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(160px, 1fr)); gap: 10px; }
  .bite-subj .bar { margin-top: 6px; }
  .bite-play { display: inline-grid; place-items: center; width: 34px; height: 34px; border-radius: 50%; background: var(--accent, #c77a1a); color: #fff; font-size: 14px; }
  .bite-today { border: 1px solid color-mix(in srgb, var(--accent, #c77a1a) 35%, transparent); }
  @media (prefers-reduced-motion: reduce) { .bite-card.enter, .bite-fb, .bite-medal, .bite-burst i, .shake { animation: none !important; } .bite-tf, .bite-tile, .bite-flip .face { transition: none !important; } }`;
  document.head.append(s);
}
