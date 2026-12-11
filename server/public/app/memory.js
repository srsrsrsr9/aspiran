// Memory tricks (owner, 11 Dec 2026: "we haven't done enough on the exam prep methods... mnemonics is an interesting way
// to memorize things. Let's look at adding it as an instrument and also come up with many more").
//
// Nine tricks, each a one-to-two-minute drill that teaches the method as well as the fact, so a learner can use it on
// their own notes. The first four hold lists and numbers; the last five build the understanding Mains needs:
//   hook     A phrase you can say from the first letters (MBBS PAIN), then unpack each letter, then rebuild from blank.
//   peg      A number and a picture (Article 32: 32 teeth), then match and recall.
//   palace   Walk a route through your home; each stop holds one item. Then walk it again.
//   story    A short, silly story with the items in order. Then fill the story's gaps.
//   apart    Two look-alikes (CRR or SLR?), the line that splits them, then fast sorting.
//   why      A fact, then "why?" two or three times. Ends with the whole chain in one line.
//   blank    Blank page: write or say all you remember, then tick the key points you got.
//   explain  Explain it to a Class 8 cousin in three lines; check the must-have ideas and any jargon.
//   frame    A Mains question: tap the dimensions a strong answer covers, with the frame's own hook (PESTLE).
// Plus: Make your own hook (saved on this device, drilled like ours), Pick a trick, and a methods guide.
//
// Hindi tricks are written in Hindi (content/memory/*.txt, checked by content/memory/build.py): a Hindi hook is a Hindi
// phrase, never English initials. The page follows the app's language; visitors can switch on the hub.
//
// Same rules and timing as Bites (bites.js): no timers, streaks or public scores; sounds only on a tap, switchable; reduced
// motion turns off animation. A trick comes back tomorrow if anything slipped, else in a week, then two, then four. On a
// return visit the learn card is skipped: it's a real test, with a peek if you need it. A trick on a syllabus topic
// lights its leaf in the garden the same honest way. Content: public/app/memory/tricks.json.

import * as SY from "./syllabus.js";
import * as MP from "./map.js";
import * as F from "./fsrs.js";
import { track } from "./metrics.js";

let C = null;
/** app.js hands over: h, put, store, lang, today, addDays, nodes, putNode, render, member. */
export function init(ctx) { C = ctx; css(); }

const h = (...a) => C.h(...a);
const lg = () => C.store.get("memory:lang", null) ?? (C.lang() === "hi" ? "hi" : "en");
const hi = () => lg() === "hi";
const L = (en, hiText) => (hi() ? hiText : en);
const reduced = () => matchMedia("(prefers-reduced-motion: reduce)").matches;
const URL_ = "/app/memory/tricks.json";

// --- Loading ---------------------------------------------------------------------------------------------------------

let DATA = null, loading = null;
/** { tricks: [{ id, k, n, en, hi, calm? }] }. Loads once; re-renders when ready. */
export function data() {
  if (DATA) return DATA;
  if (!loading) loading = fetch(URL_).then((r) => (r.ok ? r.json() : null)).then((j) => { DATA = j; if (j) C.render(); }).catch(() => { loading = null; });
  return null;
}
const mine = () => C.store.get("memory:mine", []);
const all = () => [...(DATA?.tricks ?? []), ...mine()];
const byId = (id) => all().find((t) => t.id === id) ?? null;
/** One language's side of a trick. */
const T = (t) => (t ? t[lg()] ?? t.en : null);

// --- The nine tricks: names and the 30-second how-to --------------------------------------------------------------------

const KINDS = ["hook", "peg", "palace", "story", "apart", "why", "blank", "explain", "frame"];
const GUIDE = {
  hook: {
    name: ["Hook", "हुक"], short: ["A phrase from the first letters", "पहले अक्षरों से बना वाक्य"],
    what: ["Take the first letter (or syllable) of each item and turn them into a word or sentence you can say out loud.", "हर चीज़ का पहला अक्षर लेकर ऐसा शब्द या वाक्य बनाइए जिसे आप बोल सकें।"],
    when: ["A list of 4 to 10 things: members, writs, gases, dynasties.", "4 से 10 चीज़ों की सूची: सदस्य देश, रिट, गैसें, वंश।"],
    example: ["SAARC, 8 members: MBBS PAIN.", "सार्क के 8 सदस्य: भाभी ने पाँच अमरूद बाँटे, श्री मामा भूखे।"],
    mistake: ["Learning the hook but not the names. Always unpack it: turn each letter back into the full name.", "हुक रट लेना पर नाम नहीं। हर अक्षर से पूरा नाम वापस बोलकर देखिए।"],
  },
  peg: {
    name: ["Number hook", "नंबर हुक"], short: ["A number and a picture", "एक नंबर, एक तस्वीर"],
    what: ["Tie a number to a picture that explains it, so the number calls up the fact.", "नंबर को ऐसी तस्वीर से जोड़िए जो उसे समझाए, ताकि नंबर देखते ही बात याद आए।"],
    when: ["Article numbers, years, counts.", "अनुच्छेद, साल, संख्याएँ।"],
    example: ["Article 32: 32 teeth, the Constitution's bite.", "अनुच्छेद 32: बत्तीस दाँत, संविधान का काटना।"],
    mistake: ["A picture with no link to the meaning. The picture must say what the number is about.", "ऐसी तस्वीर जिसका मतलब से कोई रिश्ता न हो। तस्वीर को बात बतानी चाहिए।"],
  },
  palace: {
    name: ["Memory palace", "स्मृति महल"], short: ["Walk a route; each stop holds one item", "एक रास्ता; हर पड़ाव पर एक चीज़"],
    what: ["Pick a route you know by heart, like your home from the gate in. Leave one item at each stop as a vivid picture. To recall, walk it again.", "ऐसा रास्ता चुनिए जो आपको रटा हुआ है, जैसे दरवाज़े से घर के अंदर। हर पड़ाव पर एक चीज़ तस्वीर बनाकर रखिए। याद करने के लिए फिर उसी रास्ते चलिए।"],
    when: ["Ordered lists of 6 to 12: Schedules, Fundamental Duties, plans.", "6 से 12 चीज़ों की क्रमवार सूची: अनुसूचियाँ, मौलिक कर्तव्य, योजनाएँ।"],
    example: ["The six Fundamental Rights: the gate's two equal pillars are Equality.", "छह मौलिक अधिकार: दरवाज़े के दो बराबर खंभे = समानता।"],
    mistake: ["A new route every time. Use the same few routes again and again.", "हर बार नया रास्ता। वही कुछ रास्ते बार-बार इस्तेमाल कीजिए।"],
  },
  story: {
    name: ["Story chain", "कहानी की कड़ी"], short: ["A silly story, items in order", "एक मज़ेदार कहानी, चीज़ें क्रम से"],
    what: ["Link the items into a short story where each one leads to the next. The sillier, the better it sticks.", "चीज़ों को एक छोटी कहानी में पिरोइए जहाँ हर एक अगली तक ले जाए। जितनी अजीब, उतनी याद।"],
    when: ["Sequences: dynasties, movements, events in order.", "क्रम: वंश, आंदोलन, घटनाएँ।"],
    example: ["A slave cooked khichdi, someone gave it a tug, a sayyid scolded him, he fled to a lodge: Mamluk, Khalji, Tughlaq, Sayyid, Lodi.", "ग़ुलाम खिचड़ी लाया, तुग़लक़ ने तौली, सैयद ने सूँघी, लोदी ले उड़ा।"],
    mistake: ["A story too long to retell. Three lines at most.", "इतनी लंबी कहानी कि दोहराई न जाए। ज़्यादा से ज़्यादा तीन पंक्तियाँ।"],
  },
  apart: {
    name: ["Tell them apart", "फ़र्क़ पहचानिए"], short: ["Two look-alikes, one splitting line", "दो मिलती-जुलती चीज़ें, एक फ़र्क़"],
    what: ["Find the one line that splits two look-alikes, then sort facts into one or the other until it's automatic.", "दो मिलती-जुलती चीज़ों का एक साफ़ फ़र्क़ पकड़िए, फिर बातों को इधर-उधर छाँटिए जब तक आदत न हो जाए।"],
    when: ["Pairs Prelims loves to swap: CRR and SLR, Article 32 and 226.", "जोड़े जिन्हें प्रीलिम्स अदल-बदल कर पूछता है: CRR-SLR, अनुच्छेद 32-226।"],
    example: ["CRR is cash with the RBI. SLR stays in the bank's own safe.", "CRR: नक़द, RBI के पास। SLR: बैंक की अपनी तिजोरी में।"],
    mistake: ["Learning each one alone. Learn them side by side.", "दोनों को अलग-अलग पढ़ना। साथ-साथ पढ़िए।"],
  },
  why: {
    name: ["Why chain", "क्यों की कड़ी"], short: ["Ask why, three times", "तीन बार पूछिए, क्यों?"],
    what: ["Take a fact and ask why it's true. Then ask why again. A fact with its reasons attached is hard to forget.", "किसी बात पर पूछिए, ऐसा क्यों? फिर दोबारा पूछिए। कारणों से जुड़ी बात भूलना मुश्किल है।"],
    when: ["Geography, economy, anything with causes.", "भूगोल, अर्थव्यवस्था, जहाँ भी कारण हों।"],
    example: ["Why no delta at the Narmada? Fast flow. Why fast? Rift valley. Why a rift? Faulting.", "नर्मदा का डेल्टा क्यों नहीं? तेज़ बहाव। तेज़ क्यों? भ्रंश घाटी। भ्रंश क्यों? ज़मीन धँसी।"],
    mistake: ["Stopping at the first why. The second and third make it stick.", "पहले क्यों पर रुक जाना। दूसरा और तीसरा क्यों पक्का करते हैं।"],
  },
  blank: {
    name: ["Blank page", "कोरा पन्ना"], short: ["All you remember, then check", "जो याद है, लिखिए, फिर जाँचिए"],
    what: ["Before rereading, write or say everything you remember about a topic. Then check against the key points. What you missed is what to revise.", "दोबारा पढ़ने से पहले, विषय के बारे में जो याद है, सब लिखिए या बोलिए। फिर मुख्य बिंदुओं से मिलाइए। जो छूटा, वही दोहराना है।"],
    when: ["A whole topic, before a test or a revision round.", "पूरा विषय, टेस्ट या रिवीज़न से पहले।"],
    example: ["Basic structure: Kesavananda 1973, 13 judges, 7 to 6...", "मूल ढाँचा: केशवानंद 1973, 13 जज, 7-6..."],
    mistake: ["Peeking at notes first. Recall first, then check.", "पहले नोट्स देख लेना। पहले याद कीजिए, फिर जाँचिए।"],
  },
  explain: {
    name: ["Explain it simply", "आसान शब्दों में समझाइए"], short: ["Teach it to a Class 8 cousin", "कक्षा 8 के बच्चे को समझाइए"],
    what: ["Explain the idea in three plain lines, as if to a 13-year-old. Where you need jargon, you haven't understood it yet.", "बात को तीन सीधी पंक्तियों में समझाइए, जैसे किसी 13 साल के बच्चे को। जहाँ भारी शब्द चाहिए, वहाँ समझ अधूरी है।"],
    when: ["Concepts that feel clear but aren't: repo rate, fiscal deficit.", "जो बातें समझ में आई लगती हैं पर आई नहीं: रेपो दर, राजकोषीय घाटा।"],
    example: ["Repo rate: the rent banks pay the RBI for borrowed money.", "रेपो दर: उधार पैसे का वह किराया जो बैंक RBI को देते हैं।"],
    mistake: ["Copying the textbook line. Use your own everyday words.", "किताब की लाइन उतार देना। अपने रोज़ के शब्द इस्तेमाल कीजिए।"],
  },
  frame: {
    name: ["Answer frame", "उत्तर का ढाँचा"], short: ["What a Mains answer should cover", "मेन्स उत्तर में क्या-क्या हो"],
    what: ["Keep a short hook for the dimensions of an answer. For each question, pick the dimensions that matter, then write.", "उत्तर के पहलुओं के लिए एक छोटा हुक रखिए। हर सवाल पर ज़रूरी पहलू चुनिए, फिर लिखिए।"],
    when: ["Any Mains question that asks for causes, impact or a way forward.", "मेन्स का कोई भी सवाल जो कारण, असर या आगे का रास्ता पूछे।"],
    example: ["PESTLE: Political, Economic, Social, Technological, Legal, Environmental.", "आसरा का पता: आर्थिक, सामाजिक, राजनीतिक, क़ानूनी, पर्यावरण, तकनीकी।"],
    mistake: ["Using every dimension every time. Pick the three or four that fit.", "हर बार सारे पहलू ठूँस देना। जो तीन-चार फ़िट हों, वही चुनिए।"],
  },
};
const G = (k, f) => { const v = GUIDE[k]?.[f]; return v ? L(v[0], v[1]) : ""; };

// --- What's been done (this device) ----------------------------------------------------------------------------------

/** { [trickId]: { last, due, right, of, n } } */
const log = () => C.store.get("memory:log", {});
const setLog = (id, v) => { const l = log(); l[id] = v; C.store.set("memory:log", l); };
const isDue = (id) => { const x = log()[id]; return !!x && x.due <= C.today(); };
const doneToday = () => Object.values(log()).filter((x) => x.last === C.today()).length;

/** The next trick to offer: one due back, then a new one (rotating through the kinds), else null. */
export function nextTrick(skip = new Set()) {
  if (!DATA) return null;
  const l = log(), list = all().filter((t) => !skip.has(t.id));
  const due = list.filter((t) => isDue(t.id)).sort((a, b) => l[a.id].due.localeCompare(l[b.id].due));
  if (due.length) return { t: due[0], why: "due" };
  const fresh = list.filter((t) => !l[t.id] && !t.own);
  if (!fresh.length) return null;
  const day = Number(C.today().replace(/-/g, ""));
  const kind = KINDS[(day + doneToday()) % KINDS.length];
  const ofKind = fresh.filter((t) => t.k === kind);
  const pool = ofKind.length ? ofKind : fresh;
  return { t: pool[day % pool.length], why: "new" };
}
/** A trick on this syllabus topic: not done, or due back. */
export function forNode(node) {
  if (!data() || !node) return null;
  const l = log(), list = all().filter((t) => t.n === node);
  return list.find((t) => !l[t.id]) ?? list.find((t) => isDue(t.id)) ?? list[0] ?? null;
}

// --- Sound: the same tiny tones as Bites, only on a tap ----------------------------------------------------------------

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
  wrong: () => { tone([233, 196], { dur: 0.12, gap: 0.09, vol: 0.05 }); buzz([18, 40, 18]); },
  pop: () => tone([880, 1320], { type: "triangle", dur: 0.05, gap: 0.04, vol: 0.045 }),
  flip: () => tone([520, 780], { dur: 0.05, gap: 0.03, vol: 0.03 }),
  done: () => { tone([523, 659, 784, 1047], { type: "triangle", dur: 0.12, gap: 0.08, vol: 0.06 }); buzz([12, 30, 12, 30, 24]); },
};

// --- Small helpers ------------------------------------------------------------------------------------------------------

const seedOf = (s) => { let x = 7; for (const ch of String(s)) x = (x * 31 + ch.charCodeAt(0)) & 0x7fffffff; return x || 1; };
const shuffle = (arr, seed) => { const a = [...arr]; let x = seed || 7; for (let i = a.length - 1; i > 0; i--) { x = (x * 48271) % 2147483647; const j = x % (i + 1); [a[i], a[j]] = [a[j], a[i]]; } return a; };
const shake = (el) => { el.classList.add("shake"); setTimeout(() => el.classList.remove("shake"), 400); };
/** The hook with its cues coloured; `now` marks one cue, `hide` blanks the cues not yet found. */
function hookLine(x, { now = -1, hide = null } = {}) {
  const s = x.hook, spans = x.spans;
  if (!spans || spans.some((sp) => !sp)) return h("p.mem-hook", s);
  const out = []; let at = 0;
  spans.forEach(([a, b], i) => {
    if (a > at) out.push(s.slice(at, a));
    const txt = s.slice(a, b);
    out.push(h("b.mem-cue" + (i === now ? ".now" : "") + (hide && !hide.has(i) ? ".hid" : ""), { style: `--c:${(i * 47) % 360}` }, hide && !hide.has(i) ? "•".repeat(Math.min(3, txt.length)) : txt));
    at = b;
  });
  out.push(s.slice(at));
  return h("p.mem-hook", out);
}
const items = (x) => x.cues?.map(([, it]) => it) ?? [];

// --- The player ------------------------------------------------------------------------------------------------------
//
// A trick becomes a list of steps. A learn step shows something and has Continue; a graded step calls settle(right, ...)
// once. Return visits skip learn steps marked `again: false`.

let P = null; // { t, x, steps, i, results, stage, startedAt, again }

function start(id) {
  const t = byId(id);
  if (!t) return null;
  const again = !!log()[id];
  const x = T(t);
  const steps = STEPS[t.k](t, x, again).filter(Boolean);
  P = { t, x, steps, i: 0, results: [], stage: h("div.mem-stage"), startedAt: Date.now(), again };
  track("trick_start", { id: t.own ? "own" : t.id, k: t.k, again: again ? 1 : 0 });
  draw();
  return P;
}
const graded = () => P.steps.filter((s) => s.graded);
const gIndex = () => P.steps.slice(0, P.i).filter((s) => s.graded).length;

function settle(right, box, extra) {
  const g = gIndex();
  if (P.results[g] != null) return;
  P.results[g] = right;
  (right ? SFX.right : SFX.wrong)();
  C.put(box, h("div.bite-fb" + (right ? ".ok" : ".no"), { role: "status" },
    h("strong", right ? L(["Yes!", "Got it.", "Sharp.", "Exactly."][(P.i + P.t.id.length) % 4], ["हाँ!", "पकड़ लिया।", "तेज़!", "बिलकुल।"][(P.i + P.t.id.length) % 4]) : L("Not quite. Look again below.", "ज़रा चूके। नीचे फिर देखिए।")),
    extra ?? null,
    nextBtn()));
  box.querySelector(".bite-next")?.focus({ preventScroll: true });
  box.scrollIntoView?.({ block: "nearest", behavior: reduced() ? "auto" : "smooth" });
}
const nextBtn = (label) => h("button.primary.bite-next", { onclick: () => { SFX.tap(); P.i++; draw(); } }, label ?? (P.i + 1 < P.steps.length ? L("Next", "अगला") : L("Finish", "पूरा")));

function head() {
  const n = graded().length, g = gIndex();
  return h("div.bite-head",
    h("div.row.between", { style: { alignItems: "center" } },
      h("a.small", { href: "#memory/t/" + P.t.k }, "← " + G(P.t.k, "name")),
      h("button.bite-sfx", { "aria-label": sfxOn() ? L("Sound on. Tap to mute.", "आवाज़ चालू। बंद करें।") : L("Sound off. Tap for sound.", "आवाज़ बंद। चालू करें।"),
        onclick: (e) => { C.store.set("bites:sfx", !sfxOn()); e.currentTarget.textContent = sfxOn() ? "🔊" : "🔈"; if (sfxOn()) SFX.tap(); } }, sfxOn() ? "🔊" : "🔈")),
    h("div.bite-dots", { "aria-label": L(`Check ${Math.min(g + 1, n)} of ${n}`, `${n} में से ${Math.min(g + 1, n)}`) },
      Array.from({ length: n }, (_, i) => h("i" + (i < g ? (P.results[i] ? ".ok" : ".no") : i === g && P.steps[P.i]?.graded ? ".now" : "")))),
    h("div.bite-title", P.x.title));
}

function draw() {
  if (P.i >= P.steps.length) return drawEnd();
  const s = P.steps[P.i], fb = h("div.bite-fbwrap");
  const body = s.draw(fb);
  C.put(P.stage, head(), h("div.bite-card" + (reduced() ? "" : ".enter"), h("div.bite-kind", s.label ?? ""), body), fb);
}

// A learn card: content, then Continue.
const learn = (label, ...content) => ({ graded: false, label, draw: () => h("div", ...content, h("button.primary.bite-next", { onclick: () => { SFX.tap(); P.i++; draw(); } }, L("Got it. Test me →", "समझ गया। अब जाँचिए →"))) });

// Tap the right one for each prompt in turn (unpack, recall walk, which number...). prompts: [{ show: Element, right, options }]
function tapEach(label, intro, prompts, { keep } = {}) {
  return { graded: true, label, draw: (fb) => {
    let j = 0, misses = 0;
    const box = h("div"), found = h("div.chips.mem-found");
    const one = () => {
      if (j >= prompts.length) return settle(misses <= (prompts.length >= 5 ? 1 : 0), fb, misses ? h("p.small", L(`${misses} slip${misses > 1 ? "s" : ""} on the way.`, `रास्ते में ${misses} चूक।`)) : null);
      const p = prompts[j];
      const btns = p.options.map((o) => h("button.opt", { onclick: (e) => {
        if (o === p.right) { SFX.pop(); found.append(h("span.chip.small.right", (p.tag ? p.tag + ": " : "") + o)); j++; one(); }
        else { misses++; SFX.wrong(); e.currentTarget.disabled = true; e.currentTarget.classList.add("wrong"); shake(e.currentTarget); }
      } }, o));
      C.put(box, h("div.small.muted", `${j + 1} / ${prompts.length}`), p.show, h("div.col", { style: { gap: "8px" } }, btns));
    };
    one();
    return h("div", intro, box, found, keep ?? null);
  } };
}
/** Three options: the right one and two others from the pool, the same every time for this prompt. */
const three = (right, pool, seed) => shuffle([right, ...shuffle(pool.filter((p) => p !== right), seed).slice(0, 2)], seed + 1);

// Tap items in order (rebuild a hook, order a story). Decoys may be mixed in.
function tapOrder(label, intro, order, decoys, { peek } = {}) {
  return { graded: true, label, draw: (fb) => {
    let next = 0, misses = 0, peeked = false;
    const pool = shuffle([...order, ...decoys], seedOf(order.join()) + 5);
    const btns = pool.map((it) => h("button.bite-tile.order", { onclick: (e) => {
      const el = e.currentTarget;
      if (el.disabled || next >= order.length) return;
      if (it === order[next]) {
        SFX.pop(); el.disabled = true; el.classList.add("locked"); el.prepend(h("b.bite-num", String(next + 1))); next++;
        if (next === order.length) settle(misses <= 1 && !peeked, fb, peeked ? h("p.small", L("You peeked, so it comes back tomorrow. That's how it sticks.", "आपने झाँका, तो यह कल लौटेगा। ऐसे ही पक्का होता है।"))
          : misses ? h("p.small", L("Right order: ", "सही क्रम: ") + order.join(" → ")) : null);
      } else { misses++; SFX.wrong(); shake(el); }
    } }, h("span", it)));
    const peekBox = h("div");
    return h("div", intro,
      peek && h("button.btn.small.mem-peek", { onclick: (e) => { peeked = true; e.currentTarget.remove(); C.put(peekBox, peek()); } }, L("Peek at the hook", "हुक देख लें")), peekBox,
      h("div.col", { style: { gap: "8px", marginTop: "8px" } }, btns));
  } };
}

// Think, flip, then say if you knew it.
const flip = (label, front, back) => ({ graded: true, label, draw: (fb) => {
  const card = h("div.bite-flip", h("div.face.front", front, h("span.small.muted", L("Think, then tap to flip", "सोचिए, फिर पलटिए"))), h("div.face.back", back));
  const rate = h("div.bite-two", { hidden: true },
    h("button.bite-big.f", { onclick: () => { rate.hidden = true; settle(false, fb); } }, L("Not yet", "अभी नहीं")),
    h("button.bite-big.t", { onclick: () => { rate.hidden = true; settle(true, fb); } }, L("Knew it", "पता था")));
  card.onclick = () => { if (card.classList.contains("on")) return; SFX.flip(); card.classList.add("on"); rate.hidden = false; };
  card.tabIndex = 0; card.onkeydown = (e) => { if (e.key === "Enter" || e.key === " ") { e.preventDefault(); card.onclick(); } };
  return h("div", card, rate);
} });
const factsFlip = (x) => x.facts?.length ? flip(L("Think, then flip", "सोचिए, फिर पलटिए"),
  h("p.bite-q", L(`What else goes with "${x.title}"?`, `"${x.title}" के साथ और क्या याद रखना है?`)), h("ul.mem-facts", x.facts.map((f) => h("li", f)))) : null;

// Write (or just think), then tick the points you got.
function recall(label, x, { jargon, model } = {}) {
  return { graded: true, label, draw: (fb) => {
    const ta = h("textarea.mem-write", { rows: 5, placeholder: L("Type here, or just say it in your head. Nothing you type leaves this device.", "यहाँ लिखिए, या मन में बोलिए। जो लिखेंगे, इसी डिवाइस पर रहेगा।") });
    const box = h("div");
    const reveal = h("button.primary", { onclick: () => {
      SFX.tap(); reveal.remove(); ta.readOnly = true;
      const text = ta.value.toLowerCase();
      const used = (jargon ?? []).filter((w) => w && text.includes(w.toLowerCase()));
      const ticks = x.points.map((p) => h("input", { type: "checkbox" }));
      C.put(box,
        h("p.small", h("strong", L("Tick what you got, even in other words.", "जो आया, उस पर निशान लगाइए, अपने शब्दों में आया हो तो भी।"))),
        h("div.col.mem-ticks", x.points.map((p, i) => h("label.mem-tick", ticks[i], h("span", p)))),
        jargon && h("p.small.muted", used.length ? L(`Jargon you used: ${used.join(", ")}. Could you say it without them?`, `भारी शब्द जो आए: ${used.join(", ")}। क्या इनके बिना कह सकते हैं?`)
          : L(`Words to keep out: ${jargon.join(", ")}.`, `इन शब्दों से बचिए: ${jargon.join(", ")}।`)),
        h("button.primary", { onclick: (e) => {
          e.currentTarget.remove(); ticks.forEach((t) => (t.disabled = true));
          const got = ticks.filter((t) => t.checked).length, of = ticks.length;
          const missed = x.points.filter((_, i) => !ticks[i].checked);
          settle(got / of >= 0.7, fb, h("div", h("p.small", L(`${got} of ${of} key points.`, `${of} में से ${got} मुख्य बिंदु।`)),
            missed.length > 0 && h("ul.small", missed.map((m) => h("li", m))),
            model && h("p.small", h("strong", L("A simple way to say it: ", "आसान तरीक़े से: ")), model)));
        } }, L("Done", "हो गया")));
    } }, L("Show the key points", "मुख्य बिंदु दिखाइए"));
    return h("div", h("p.bite-q", x.ask), ta, reveal, box);
  } };
}

// Each trick's steps. `again`: this device has done it before, so skip the learn card where the test stands alone.
const STEPS = {
  hook(t, x, again) {
    const its = items(x);
    const others = all().filter((o) => o.k === "hook" && o.id !== t.id).flatMap((o) => items(T(o)));
    const decoys = shuffle(others.filter((o) => !its.includes(o)), seedOf(t.id)).slice(0, 2);
    return [
      !again && learn(L("Learn the hook", "हुक सीखिए"),
        h("p.small.muted", x.ask),
        hookLine(x),
        h("ol.mem-list", x.cues.map(([c, it], i) => h("li", h("b.mem-cue", { style: `--c:${(i * 47) % 360}` }, c), " → ", it))),
        x.picture && h("p.mem-picture", "🖼 ", x.picture)),
      tapEach(L("Unpack it", "हुक खोलिए"), h("p.small", L("For each coloured part, tap what it stands for.", "हर रंगीन हिस्से के लिए बताइए, वह किसका है।")),
        x.cues.map(([c, it], i) => ({ show: h("div", hookLine(x, { now: i }), h("p.mem-ask", h("b.mem-cue.now", { style: `--c:${(i * 47) % 360}` }, c), " = ?")), right: it, tag: c, options: three(it, its, seedOf(t.id + i)) }))),
      tapOrder(L("Rebuild from blank", "बिना देखे दोबारा बनाइए"),
        h("p.bite-q", L(`${x.ask} Tap them in your hook's order. ${its.length} in all.`, `${x.ask} अपने हुक के क्रम में टैप कीजिए। कुल ${its.length}।`)),
        its, decoys, { peek: () => hookLine(x) }),
      factsFlip(x),
    ];
  },
  peg(t, x, again) {
    const nums = x.pegs.map(([n]) => n);
    return [
      !again && learn(L("Number hooks", "नंबर हुक"), h("p.small.muted", x.ask),
        h("div.col", { style: { gap: "8px" } }, x.pegs.map(([n, fact, pic]) => h("div.mem-peg", h("b.mem-num", n), h("div", h("strong", fact), h("div.small", "🖼 " + pic)))))),
      tapEach(L("Which number?", "कौन-सा नंबर?"), h("p.small", L("Tap the number for each.", "हर बात का नंबर टैप कीजिए।")),
        shuffle(x.pegs, seedOf(t.id)).map(([n, fact]) => ({ show: h("p.bite-q", fact), right: n, options: three(n, nums, seedOf(t.id + n)) }))),
      tapEach(L("From the picture", "तस्वीर से"), h("p.small", L("The picture is the hook. What's the fact?", "तस्वीर ही हुक है। बात क्या है?")),
        shuffle(x.pegs, seedOf(t.id) + 9).map(([n, fact, pic]) => ({ show: h("p.bite-q", h("b.mem-num.small", n), " ", pic), right: fact, options: three(fact, x.pegs.map((p) => p[1]), seedOf(fact)) }))),
      factsFlip(x),
    ];
  },
  palace(t, x, again) {
    const its = x.stops.map(([, it]) => it);
    let k = 0;
    const walk = { graded: false, label: L("Walk the route", "रास्ते पर चलिए"), draw: () => {
      const box = h("div");
      const one = () => {
        const [stop, it, pic] = x.stops[k];
        C.put(box, h("div.small.muted", `${x.place} · ${L("stop", "पड़ाव")} ${k + 1} / ${x.stops.length}`),
          h("div.mem-stop", h("div.mem-stopname", "📍 " + stop), h("p.mem-picture", "🖼 " + pic), h("p", h("strong", it))),
          h("button.primary.bite-next", { onclick: () => { SFX.tap(); if (++k < x.stops.length) one(); else { P.i++; draw(); } } },
            k + 1 < x.stops.length ? L("Next stop →", "अगला पड़ाव →") : L("Walk done. Test me →", "रास्ता पूरा। अब जाँचिए →")));
      };
      one();
      return h("div", h("p.small.muted", x.ask), box);
    } };
    return [
      !again && walk,
      tapEach(L("Walk it again", "फिर से चलिए"), h("p.small", L("At each stop, what's there?", "हर पड़ाव पर क्या रखा है?")),
        x.stops.map(([stop, it], i) => ({ show: h("div.mem-stopname", "📍 " + stop), right: it, options: three(it, its, seedOf(t.id + i)) }))),
      tapOrder(L("In route order", "रास्ते के क्रम में"), h("p.bite-q", L("Now without the stops: tap them in order.", "अब बिना पड़ावों के: क्रम से टैप कीजिए।")), its, []),
      factsFlip(x),
    ];
  },
  story(t, x, again) {
    const marks = x.story.filter((p) => Array.isArray(p));
    const its = marks.map(([, it]) => it);
    const storyEl = (fill) => h("p.mem-story", x.story.map((p, i) => {
      if (!Array.isArray(p)) return p;
      const j = marks.indexOf(p);
      return fill == null ? h("span", h("b", p[0]), h("span.mem-item", ` (${p[1]})`)) : h("span", h("b", p[0]), j < fill ? h("span.mem-item.ok", ` (${p[1]})`) : j === fill ? h("span.mem-slot", " (?)") : h("span.mem-item", " (…)"));
    }));
    return [
      !again && learn(L("Read the story", "कहानी पढ़िए"), h("p.small.muted", x.ask), storyEl(null)),
      { graded: true, label: L("Fill the story", "कहानी भरिए"), draw: (fb) => {
        let j = 0, misses = 0;
        const box = h("div");
        const opts = shuffle(its, seedOf(t.id));
        const one = () => {
          if (j >= its.length) { C.put(box, storyEl(its.length)); return settle(misses <= 1, fb, misses ? h("p.small", L("In order: ", "क्रम से: ") + its.join(" → ")) : null); }
          C.put(box, storyEl(j), h("div.col", { style: { gap: "8px" } }, opts.map((o) => h("button.opt", { disabled: its.indexOf(o) < j, onclick: (e) => {
            if (o === its[j]) { SFX.pop(); j++; one(); } else { misses++; SFX.wrong(); shake(e.currentTarget); }
          } }, o))));
        };
        one();
        return h("div", h("p.small", L("Tap what each bold word stands for, in order.", "हर मोटे शब्द का मतलब क्रम से टैप कीजिए।")), box);
      } },
      factsFlip(x),
    ];
  },
  apart(t, x, again) {
    const keyCard = h("div.mem-apart", h("div.mem-side.a", h("strong", x.a)), h("div.mem-vs", "vs"), h("div.mem-side.b", h("strong", x.b)));
    return [
      !again && learn(L("The splitting line", "फ़र्क़ की एक लाइन"), keyCard, h("p.mem-key", x.key)),
      { graded: true, label: L("Sort them", "छाँटिए"), draw: (fb) => {
        const list = shuffle(x.items, seedOf(t.id)); let at = 0, misses = 0;
        const card = h("div.bite-sortcard"), tray = h("div.bite-tray");
        const show = () => C.put(card, at < list.length ? h("span", list[at][0]) : h("span.muted", "✓"));
        const drop = (b) => {
          if (at >= list.length) return;
          const [txt, side] = list[at], ok = side === b;
          if (ok) SFX.pop(); else { misses++; SFX.wrong(); }
          tray.append(h("span.chip.small" + (ok ? ".right" : ".wrong"), txt + " → " + (side ? x.b : x.a)));
          at++; show();
          if (at >= list.length) settle(misses <= 1, fb, h("p.mem-key", x.key));
        };
        show();
        return h("div", card, h("div.bite-two", h("button.bite-big.bucket", { onclick: () => drop(0) }, "← " + x.a), h("button.bite-big.bucket", { onclick: () => drop(1) }, x.b + " →")), tray);
      } },
    ];
  },
  why(t, x) {
    return x.steps.map((s, i) => ({ graded: true, label: L(`Why? ${i + 1} of ${x.steps.length}`, `क्यों? ${x.steps.length} में से ${i + 1}`), draw: (fb) => {
      const order = shuffle(s.o.map((_, k) => k), seedOf(s.q));
      const btns = order.map((k) => h("button.opt", { onclick: () => {
        if (btns.some((b) => b.disabled)) return;
        btns.forEach((b, j) => { b.disabled = true; if (order[j] === s.a) b.classList.add("right"); });
        if (k !== s.a) btns[order.indexOf(k)].classList.add("wrong");
        settle(k === s.a, fb, k === s.a ? null : h("p.small", L("Because: ", "क्योंकि: ") + s.o[s.a]));
      } }, s.o[k]));
      return h("div", i === 0 && h("p.mem-fact", x.fact), i > 0 && h("p.small.muted", x.steps.slice(0, i).map((p) => p.o[p.a]).join(" ← ")), h("p.bite-q", s.q), h("div.col", { style: { gap: "8px" } }, btns));
    } }));
  },
  blank(t, x) { return [recall(L("Blank page", "कोरा पन्ना"), x)]; },
  explain(t, x) { return [recall(L("Explain it simply", "आसान शब्दों में"), x, { jargon: x.jargon, model: x.model })]; },
  frame(t, x, again) {
    return [
      !again && learn(L("The frame's hook", "ढाँचे का हुक"), hookLine(x), h("ol.mem-list", x.cues.map(([c, d], i) => h("li", h("b.mem-cue", { style: `--c:${(i * 47) % 360}` }, c), " → ", d))),
        h("p.small.muted", G("frame", "mistake"))),
      { graded: true, label: L("What would you cover?", "आप क्या-क्या लिखेंगे?"), draw: (fb) => {
        const dims = shuffle(x.dims, seedOf(t.id)), on = new Set();
        const tiles = dims.map((d, i) => h("button.bite-tile.mem-dim", { "aria-pressed": "false", onclick: (e) => {
          if (done) return; SFX.tap(); on.has(i) ? on.delete(i) : on.add(i); e.currentTarget.setAttribute("aria-pressed", String(on.has(i)));
        } }, d[0]));
        let done = false;
        const check = h("button.primary", { onclick: () => {
          done = true; check.remove();
          let missed = 0, wrong = 0;
          dims.forEach((d, i) => {
            const el = tiles[i];
            if (d[2] && on.has(i)) el.classList.add("locked");
            else if (d[2]) { missed++; el.classList.add("mem-missed"); }
            else if (on.has(i)) { wrong++; el.classList.add("wrong"); }
            if (d[2] && d[1]) el.append(h("div.small", d[1]));
          });
          settle(missed <= 1 && wrong === 0, fb, h("p.small", wrong ? L("The crossed ones don't fit this question.", "कटे हुए पहलू इस सवाल में फ़िट नहीं।") : missed ? L("The dashed ones were worth a line too.", "डैश वाले पहलू पर भी एक लाइन बनती थी।") : L("That's a well-covered answer.", "यह अच्छे से ढका उत्तर है।")));
        } }, L("Check", "जाँचिए"));
        return h("div", h("p.bite-q", x.question), hookLine(x), h("p.small", L("Tap the dimensions a strong answer covers.", "अच्छा उत्तर जिन पहलुओं को छुएगा, उन्हें टैप कीजिए।")), h("div.mem-dims", tiles), check);
      } },
    ];
  },
};

// What to keep: one line per trick, shown at the end when anything slipped (and always for a why chain).
const keepOf = (t, x) => ({
  hook: () => `${x.hook}: ${x.cues.map(([c, it]) => `${c} = ${it}`).join(", ")}.`,
  peg: () => x.pegs.map(([n, f]) => `${n}: ${f}`).join(" · "),
  palace: () => x.stops.map(([s, it]) => `${s}: ${it}`).join(" · "),
  story: () => x.story.filter(Array.isArray).map(([, it]) => it).join(" → "),
  apart: () => x.key,
  why: () => x.chain,
  blank: () => x.points.join(" · "),
  explain: () => x.model,
  frame: () => `${x.hook}: ${x.cues.map(([c, d]) => `${c} = ${d}`).join(", ")}. ${L("For this question: ", "इस सवाल के लिए: ")}${x.dims.filter((d) => d[2]).map((d) => d[0]).join(", ")}.`,
})[t.k]?.();

function drawEnd() {
  const t = P.t, x = P.x, right = P.results.filter(Boolean).length, of = Math.max(1, P.results.length), ratio = right / of;
  const day = C.today(), prev = log()[t.id];
  const gap = ratio < 1 ? 1 : Math.min(28, prev && prev.right === prev.of ? Math.max(7, F.daysBetween(prev.last, day) * 2) : 7);
  setLog(t.id, { last: day, due: C.addDays(day, gap), right, of, n: (prev?.n ?? 0) + 1 });
  track("trick_done", { id: t.own ? "own" : t.id, k: t.k, right, of, secs: Math.round((Date.now() - P.startedAt) / 1000), again: prev ? 1 : 0 });
  const calm = !!t.calm;
  if (!calm) SFX.done();
  let leaf = null;
  const nd = t.n && SY.nodeById(t.n);
  if (nd) {
    const n = C.nodes()[t.n], before = MP.stateOf(n, day);
    if (!n?.met && ratio >= 0.6) C.putNode(t.n, MP.meet(null, day));
    else if (n?.met && MP.isDue(n, day)) C.putNode(t.n, MP.check(n, ratio >= 0.8 ? F.GOOD : F.AGAIN, day));
    const after = MP.stateOf(C.nodes()[t.n], day);
    if (after !== before) leaf = after === MP.MET ? L(`${nd.paper.short} · ${nd.name}: lit in your garden.`, `${nd.paper.short} · ${nd.name}: आपके बगीचे में जल गया।`)
      : L(`${nd.paper.short} · ${nd.name}: recalled after a gap, now deep green.`, `${nd.paper.short} · ${nd.name}: अंतराल के बाद याद, अब गहरा हरा।`);
  }
  const keep = ratio < 1 || t.k === "why" || t.k === "explain" ? keepOf(t, x) : null;
  const nx = nextTrick(new Set([t.id]));
  const burst = reduced() || calm ? null : h("div.bite-burst", { "aria-hidden": "true" }, Array.from({ length: 14 }, (_, i) => h("i", { style: `--a:${(i * 360) / 14}deg;--d:${46 + (i % 3) * 14}px` })));
  C.put(P.stage,
    h("div.bite-end",
      burst,
      !calm && h("div.bite-medal", ratio === 1 ? "★" : ratio >= 0.6 ? "✓" : "↻"),
      h("h2", ratio === 1 && !calm ? L("It's in.", "पक्का हो गया।") : ratio >= 0.6 ? L("Trick done.", "तरकीब पूरी।") : L("Done. It comes back tomorrow.", "हो गया। कल फिर आएगी।")),
      h("p.bite-score", L(`${right} of ${of} first time`, `${of} में से ${right} पहली बार में`)),
      h("div.bite-dots.big", P.results.map((ok) => h("i" + (ok ? ".ok" : ".no")))),
      leaf && h("p.bite-leaf", "🌿 " + leaf),
      h("p.small.muted", ratio < 1 ? L("It comes back tomorrow, straight to the test. That's when it sticks.", "यह कल लौटेगी, सीधे जाँच के साथ। तभी पक्की होती है।")
        : L(`Back in ${gap} days, straight to the test, just before you'd forget.`, `${gap} दिन बाद सीधी जाँच, भूलने से ठीक पहले।`)),
      keep && h("div.bite-keep", h("strong", L("Keep this", "यह याद रखिए")), h("p", keep)),
      t.k === "frame" && C.member?.() && h("a.btn.primary", { href: "#mains", style: { marginTop: "10px" } }, L("Write it in Answer Studio →", "Answer Studio में लिखिए →")),
      h("p.small.muted.mem-try", "💡 ", L(`Use it on your own notes: ${G(t.k, "when")}`, `अपने नोट्स पर आज़माइए: ${G(t.k, "when")}`), " ", t.k === "hook" && h("a", { href: "#memory/make" }, L("Make your own hook", "अपना हुक बनाइए"))),
      !C.member?.() && h("a.btn.primary.bite-join", { href: "#", onclick: (e) => { e.preventDefault(); track("try_join", { path: "memory", where: "trick_end" }); location.hash = ""; C.render(); } },
        L("Join free: your tricks come back just before you'd forget", "मुफ़्त जुड़िए: आपकी तरकीबें भूलने से ठीक पहले लौटेंगी")),
      h("div.row", { style: { marginTop: "14px", flexWrap: "wrap", justifyContent: "center" } },
        nx && h("a.btn.primary", { href: "#memory/" + nx.t.id, onclick: () => SFX.tap() }, L("Next trick →", "अगली तरकीब →")),
        h("a.btn", { href: "#memory" }, L("All memory tricks", "सारी तरकीबें")),
        h("a.btn", { href: "#today" }, L("Today", "आज")))));
}

// --- Make your own hook -----------------------------------------------------------------------------------------------

/** The first letter (English) or first akshara (Hindi and other Indic scripts) of an item. */
export function initialOf(s) {
  const w = String(s).trim();
  if (!w) return "";
  if (/^[A-Za-z]/.test(w)) return w[0].toUpperCase();
  try { const seg = new Intl.Segmenter("hi", { granularity: "grapheme" }); return [...seg.segment(w)][0]?.segment ?? w[0]; } catch { return w[0]; }
}

function viewMake() {
  let list = C.store.get("memory:draft", { items: [], hook: "", picture: "", title: "" });
  const save = () => C.store.set("memory:draft", list);
  const root = h("div.col");
  const redraw = () => {
    const ini = list.items.map(initialOf);
    C.put(root,
      h("a.small", { href: "#memory" }, "← " + L("Memory tricks", "याद की तरकीबें")),
      h("h1", L("Make your own hook", "अपना हुक बनाइए")),
      h("p.muted", L("Hooks you make yourself stick better than ones you're given. Saved on this device, and they come back like ours.", "जो हुक आप ख़ुद बनाते हैं, वे दिए गए हुक से बेहतर याद रहते हैं। इसी डिवाइस पर सहेजे जाते हैं, और हमारे हुक की तरह लौटते हैं।")),
      h("label.small", h("strong", L("What is it a list of?", "यह किसकी सूची है?"))),
      h("input", { type: "text", value: list.title, placeholder: L("e.g. BRICS members", "जैसे ब्रिक्स के सदस्य"), oninput: (e) => { list.title = e.target.value; save(); } }),
      h("label.small", h("strong", L("The items, one per line (3 to 12)", "चीज़ें, हर लाइन में एक (3 से 12)"))),
      h("textarea.mem-write", { rows: 5, value: list.items.join("\n"), placeholder: L("Brazil\nRussia\nIndia\nChina\nSouth Africa", "ब्राज़ील\nरूस\nभारत\nचीन\nदक्षिण अफ़्रीका"),
        onchange: (e) => { list.items = e.target.value.split("\n").map((s) => s.trim()).filter(Boolean).slice(0, 12); save(); redraw(); } }),
      list.items.length > 0 && h("div.card",
        h("div.small.muted", L("Reorder until the first letters make something you can say. Order matters only if the list has one.", "क्रम बदलिए जब तक पहले अक्षर कुछ बोलने लायक़ न बन जाएँ। क्रम तभी ज़रूरी जब सूची में क्रम हो।")),
        h("p.mem-hook", ini.map((c, i) => h("b.mem-cue", { style: `--c:${(i * 47) % 360}` }, c))),
        h("div.col", { style: { gap: "6px" } }, list.items.map((it, i) => h("div.row.between.mem-reorder", h("span", h("b.mem-cue", { style: `--c:${(i * 47) % 360}` }, ini[i]), " ", it),
          h("span", h("button.chip", { disabled: i === 0, "aria-label": L("Move up", "ऊपर"), onclick: () => { [list.items[i - 1], list.items[i]] = [list.items[i], list.items[i - 1]]; save(); redraw(); } }, "↑"),
            h("button.chip", { disabled: i === list.items.length - 1, "aria-label": L("Move down", "नीचे"), onclick: () => { [list.items[i + 1], list.items[i]] = [list.items[i], list.items[i + 1]]; save(); redraw(); } }, "↓")))))),
      h("label.small", h("strong", L("Your hook: a word or sentence from those letters", "आपका हुक: उन अक्षरों से एक शब्द या वाक्य"))),
      h("input", { type: "text", value: list.hook, placeholder: L("e.g. Big Rats In China Sing", "जैसे ब्रज रानी भारत चली दक्षिण"), oninput: (e) => { list.hook = e.target.value; save(); } }),
      h("label.small", h("strong", L("Your picture (optional): one line that makes it vivid", "आपकी तस्वीर (चाहें तो): एक लाइन जो इसे जीवंत बनाए"))),
      h("input", { type: "text", value: list.picture, oninput: (e) => { list.picture = e.target.value; save(); } }),
      h("p.small.muted", L("Tip: use words that mean something to you. Silly is fine; never mock a person or a community.", "सुझाव: ऐसे शब्द लीजिए जिनका आपके लिए मतलब हो। मज़ेदार चलेगा; किसी व्यक्ति या समुदाय का मज़ाक़ नहीं।")),
      h("button.primary", { onclick: () => {
        if (list.items.length < 3 || !list.hook.trim()) { C.put(msg, L("Add at least 3 items and your hook.", "कम से कम 3 चीज़ें और अपना हुक जोड़िए।")); return; }
        const hook = list.hook.trim(), cues = list.items.map((it) => [initialOf(it), it]);
        let at = 0; const spans = cues.map(([c]) => { const i = hook.toLowerCase().indexOf(c.toLowerCase(), at); if (i < 0) return null; at = i + c.length; return [i, i + c.length]; });
        const side = { title: list.title.trim() || hook, ask: L(`Name the ${cues.length}: ${list.title.trim() || hook}.`, `${cues.length} नाम बताइए: ${list.title.trim() || hook}।`), cues, hook, spans: spans.every(Boolean) ? spans : null, picture: list.picture.trim() };
        const t = { id: "mine-" + Date.now().toString(36), k: "hook", n: null, own: true, en: side, hi: side };
        C.store.set("memory:mine", [...mine(), t].slice(-60));
        C.store.del("memory:draft");
        track("trick_make", { n: cues.length });
        location.hash = "#memory/" + t.id;
      } }, L("Save and test me →", "सहेजिए और जाँचिए →")),
      msg);
  };
  const msg = h("p.small", { role: "status" });
  redraw();
  return root;
}

// --- Pick a trick and the methods guide --------------------------------------------------------------------------------

const PICK = [
  ["hook", "A list of names", "नामों की सूची"], ["peg", "A number, an Article or a year", "कोई संख्या, अनुच्छेद या साल"],
  ["palace", "A long list in a fixed order", "क्रम वाली लंबी सूची"], ["story", "Events in a sequence", "घटनाओं का क्रम"],
  ["apart", "Two things I keep mixing up", "दो चीज़ें जो मैं मिला देता हूँ"], ["why", "Something with causes", "कोई बात जिसके कारण हों"],
  ["blank", "A whole topic before a test", "टेस्ट से पहले पूरा विषय"], ["explain", "A concept I only half get", "आधी समझी हुई बात"],
  ["frame", "What to write in a Mains answer", "मेन्स उत्तर में क्या लिखूँ"],
];
function guideCard(k, { open = true } = {}) {
  const n = all().filter((t) => t.k === k && !t.own).length;
  return h("div.card.mem-guide",
    h("div.row.between", h("strong", G(k, "name")), h("span.small.muted", `${n} ${L("to try", "आज़माने को")}`)),
    h("p", G(k, "what")),
    open && [h("p.small", h("strong", L("When: ", "कब: ")), G(k, "when")), h("p.small", h("strong", L("Example: ", "उदाहरण: ")), G(k, "example")), h("p.small", h("strong", L("Common mistake: ", "आम ग़लती: ")), G(k, "mistake"))]);
}
function viewPick(arg) {
  if (arg && GUIDE[arg]) {
    const first = all().find((t) => t.k === arg && !t.own && !log()[t.id]) ?? all().find((t) => t.k === arg);
    return h("div.col", h("a.small", { href: "#memory/pick" }, "← " + L("Pick a trick", "तरकीब चुनिए")), h("h1", G(arg, "name")), guideCard(arg),
      first && h("a.btn.primary", { href: "#memory/" + first.id, style: { alignSelf: "flex-start" } }, "▶ " + L("Try one", "एक आज़माइए")),
      arg === "hook" && h("a.btn", { href: "#memory/make", style: { alignSelf: "flex-start" } }, L("Make your own hook", "अपना हुक बनाइए")));
  }
  return h("div.col", h("a.small", { href: "#memory" }, "← " + L("Memory tricks", "याद की तरकीबें")),
    h("h1", L("What are you trying to remember?", "आप क्या याद करना चाहते हैं?")),
    h("div.col", { style: { gap: "8px" } }, PICK.map(([k, en, hiT]) => h("a.card.link", { href: "#memory/pick/" + k, onclick: () => track("trick_pick", { k }) },
      h("div.row.between", h("div", h("strong", L(en, hiT)), h("div.small.muted", "→ " + G(k, "name"))), h("span", "→"))))));
}
function viewHow() {
  return h("div.col", h("a.small", { href: "#memory" }, "← " + L("Memory tricks", "याद की तरकीबें")),
    h("h1", L("How each trick works", "हर तरकीब कैसे काम करती है")),
    h("p.muted", L("Testing yourself and spacing it out are the two habits that work best. Every trick here is a self-test that comes back on a schedule. The first four hold lists and numbers; the last five build understanding.",
      "ख़ुद को जाँचना और अंतराल पर दोहराना, ये दो आदतें सबसे कारगर हैं। यहाँ हर तरकीब एक ख़ुद की जाँच है जो तय समय पर लौटती है। पहली चार सूचियाँ और नंबर पकड़ती हैं; आख़िरी पाँच समझ बनाती हैं।")),
    KINDS.map((k) => h("div", guideCard(k), h("a.small", { href: "#memory/t/" + k }, L("Try these →", "आज़माइए →")))));
}

// --- Views ---------------------------------------------------------------------------------------------------------------

const langSwitch = () => h("div.chips", { style: { marginLeft: "auto" } }, [["en", "English"], ["hi", "हिन्दी"]].map(([code, name]) =>
  h("button.chip", { lang: code, "aria-pressed": String(lg() === code), onclick: () => { C.store.set("memory:lang", code); C.render(); } }, name)));

/** #memory (hub), #memory/t/<kind>, #memory/pick[/<kind>], #memory/how, #memory/make, #memory/<id> (play). */
export function viewMemory(arg) {
  const d = data();
  const [a, b] = String(arg ?? "").split("/");
  if (a === "make") return viewMake();
  if (!d) return h("div.col", h("h1", L("Memory tricks", "याद की तरकीबें")), h("p.muted", L("Loading…", "लोड हो रहा है…")));
  if (a === "pick") return viewPick(b);
  if (a === "how") return viewHow();
  if (a === "t" && b) return viewKind(b);
  if (a) {
    if (P?.t.id === a && P.lang === lg() && P.i < P.steps.length) return h("div.col.bite-page", P.stage);
    const p = start(a);
    if (!p) return h("div.col", h("p.muted", L("That trick isn't here any more. ", "यह तरकीब अब नहीं है। "), h("a", { href: "#memory" }, L("All tricks", "सारी तरकीबें"))));
    p.lang = lg();
    return h("div.col.bite-page", p.stage);
  }
  return viewHub();
}

function viewHub() {
  const l = log(), nx = nextTrick(), own = mine();
  const due = all().filter((t) => isDue(t.id));
  return h("div.col",
    h("div.row", { style: { alignItems: "center", gap: "8px", flexWrap: "wrap" } }, h("h1", { style: { margin: 0 } }, L("Memory tricks", "याद की तरकीबें")), langSwitch()),
    h("p.muted", L("Nine ways to make facts stick, each a one-minute drill that teaches the method too. Hooks, number hooks, a memory palace, stories, and the tricks that build understanding for Mains.",
      "बातें पक्की करने के नौ तरीक़े, हर एक मिनट भर की ड्रिल जो तरीक़ा भी सिखाती है। हुक, नंबर हुक, स्मृति महल, कहानियाँ, और मेन्स के लिए समझ बनाने वाली तरकीबें।")),
    nx && h("a.card.link.bite-cta", { href: "#memory/" + nx.t.id },
      h("div.small.muted", nx.why === "due" ? L(`Back for a check${due.length > 1 ? ` · ${due.length} due` : ""}`, `जाँच के लिए लौटी${due.length > 1 ? ` · ${due.length} बाक़ी` : ""}`) : L("Start here · about a minute", "यहाँ से शुरू · लगभग एक मिनट")),
      h("div.row.between", h("strong", T(nx.t).title), h("span.bite-play", "▶")), h("div.small.muted", G(nx.t.k, "name"))),
    h("div.row", { style: { gap: "8px", flexWrap: "wrap" } },
      h("a.btn", { href: "#memory/pick" }, L("Pick a trick for what you're learning", "जो पढ़ रहे हैं, उसके लिए तरकीब चुनिए")),
      h("a.btn", { href: "#memory/how" }, L("How each trick works", "हर तरकीब कैसे काम करती है"))),
    h("h2", L("Hold lists and numbers", "सूचियाँ और नंबर पकड़िए")),
    h("div.bite-grid", KINDS.slice(0, 4).map(kindCard)),
    h("h2", L("Understand it for Mains", "मेन्स के लिए समझिए")),
    h("div.bite-grid", KINDS.slice(4).map(kindCard)),
    h("h2", L("Your own hooks", "आपके अपने हुक")),
    h("a.card.link.bite-today", { href: "#memory/make" }, h("div.row.between", h("div", h("strong", L("Make your own hook", "अपना हुक बनाइए")), h("div.small.muted", L("From your own notes. It comes back like ours.", "अपने नोट्स से। हमारे हुक की तरह लौटता है।"))), h("span.bite-play", "+"))),
    own.map((t) => h("div.card.row.between", h("a", { href: "#memory/" + t.id }, h("strong", t.en.title), h("div.small.muted", t.en.hook + (l[t.id] ? (isDue(t.id) ? L(" · due", " · बाक़ी") : ` · ✓ ${l[t.id].right}/${l[t.id].of}`) : ""))),
      h("button.chip", { onclick: (e) => { if (e.currentTarget.dataset.sure) { C.store.set("memory:mine", mine().filter((x) => x.id !== t.id)); C.render(); } else { e.currentTarget.dataset.sure = "1"; e.currentTarget.textContent = L("Tap again to delete", "हटाने के लिए फिर टैप"); } } }, L("Delete", "हटाइए")))));
}
function kindCard(k) {
  const list = all().filter((t) => t.k === k && !t.own), l = log();
  const done = list.filter((t) => l[t.id]).length, due = list.filter((t) => isDue(t.id)).length;
  return h("a.card.link.bite-subj", { href: "#memory/t/" + k },
    h("div.row.between", h("strong", G(k, "name")), h("span.small.muted", done ? `${done}/${list.length}` : String(list.length))),
    h("div.small.muted", G(k, "short")),
    done > 0 && h("div.bar", h("i", { style: { width: Math.max(2, (done / Math.max(1, list.length)) * 100) + "%" } })),
    due > 0 && h("div.small", { style: { color: "var(--accent, #c77a1a)", marginTop: "4px" } }, L(`${due} back for a check`, `${due} जाँच के लिए लौटीं`)));
}
function viewKind(k) {
  if (!GUIDE[k]) return h("div.col", h("a", { href: "#memory" }, "← " + L("Memory tricks", "याद की तरकीबें")));
  const list = all().filter((t) => t.k === k && !t.own), l = log();
  const first = list.find((t) => !l[t.id]) ?? list.find((t) => isDue(t.id)) ?? list[0];
  return h("div.col",
    h("a.small", { href: "#memory" }, "← " + L("Memory tricks", "याद की तरकीबें")),
    h("h1", G(k, "name")),
    guideCard(k),
    first && h("a.btn.primary", { href: "#memory/" + first.id, style: { alignSelf: "flex-start" } }, "▶ " + L("Start", "शुरू")),
    k === "hook" && h("a.btn", { href: "#memory/make", style: { alignSelf: "flex-start" } }, L("Make your own hook", "अपना हुक बनाइए")),
    list.map((t) => {
      const st = l[t.id], x = T(t);
      return h("a.card.link.bite-row", { href: "#memory/" + t.id },
        h("div.row.between", h("strong", x.title), h("span.small" + (st ? "" : ".muted"), st ? (isDue(t.id) ? L("due", "बाक़ी") : `✓ ${st.right}/${st.of}`) : "")),
        (x.hook || x.place) && h("div.small.muted", x.hook ?? x.place));
    }));
}

// --- Cards elsewhere in the app -----------------------------------------------------------------------------------------

/** Today: a trick when one is due back, or on alternate days a new one. Otherwise null, and the bite card shows. */
export function todayCard() {
  if (!data()) return null;
  const nx = nextTrick();
  if (!nx) return null;
  const day = Number(C.today().replace(/-/g, ""));
  if (nx.why !== "due" && day % 2) return null;
  const x = T(nx.t);
  return h("a.card.link.bite-today", { href: "#memory/" + nx.t.id },
    h("div.row.between", h("span.win-k", nx.why === "due" ? L("Memory trick · back for a check", "याद की तरकीब · जाँच के लिए लौटी") : L("A memory trick · 1 minute", "एक याद की तरकीब · 1 मिनट")), h("span.bite-play", "▶")),
    h("strong", x.title),
    h("div.small.muted", `${G(nx.t.k, "name")} · ${G(nx.t.k, "short")}`));
}
/** A syllabus topic's page: "Remember this with a trick". */
export function nodeCard(node) {
  const t = forNode(node);
  return t ? h("a.card.link.bite-today", { href: "#memory/" + t.id },
    h("div.row.between", h("div", h("span.win-k", L("Remember this with a trick", "इसे तरकीब से याद रखिए")), h("div", h("strong", T(t).title)), h("div.small.muted", G(t.k, "name"))), h("span.bite-play", "▶"))) : null;
}
/** The door from Practice and the Free Shelf. */
export function doorCard() {
  return h("a.card.link.bite-today", { href: "#memory" },
    h("div.row.between", h("div", h("strong", L("Memory tricks", "याद की तरकीबें")), h("div.small.muted", L("Hooks like MBBS PAIN, a memory palace, number hooks, why chains, answer frames. Make your own.", "हुक, स्मृति महल, नंबर हुक, क्यों की कड़ी, उत्तर का ढाँचा। अपना हुक भी बनाइए।"))), h("span.bite-play", "▶")));
}

function css() {
  if (document.getElementById("memory-css")) return;
  const s = document.createElement("style");
  s.id = "memory-css";
  // Shares the bite-* styles from bites.js (loaded first) and adds its own.
  s.textContent = `
  .mem-stage { display: flex; flex-direction: column; gap: 12px; }
  .mem-hook { font-family: var(--head-font, serif); font-size: 22px; line-height: 1.5; margin: 8px 0; letter-spacing: .01em; }
  .mem-cue { color: color-mix(in srgb, hsl(var(--c, 30) 75% 48%) 72%, currentColor); background: hsl(var(--c, 30) 70% 50% / .14); border-radius: 6px; padding: 0 3px; }
  .mem-cue.now { outline: 3px solid var(--accent, #c77a1a); background: hsl(var(--c, 30) 70% 50% / .28); }
  .mem-cue.hid { color: transparent; text-shadow: 0 0 0 color-mix(in srgb, currentColor 30%, transparent); }
  .mem-list { margin: 6px 0; padding-left: 20px; line-height: 1.8; }
  .mem-picture { padding: 10px 12px; border-radius: 12px; background: color-mix(in srgb, #f2a93b 14%, transparent); }
  .mem-ask { font-size: 18px; margin: 6px 0 10px; }
  .mem-found { margin-top: 10px; }
  .mem-facts { margin: 0; padding-left: 18px; text-align: left; }
  .mem-peg { display: flex; gap: 12px; align-items: center; padding: 10px; border-radius: 12px; background: color-mix(in srgb, currentColor 5%, transparent); }
  .mem-num { display: inline-grid; place-items: center; min-width: 56px; height: 56px; padding: 0 6px; border-radius: 14px; font-size: 22px; background: color-mix(in srgb, var(--accent, #c77a1a) 18%, transparent); }
  .mem-num.small { min-width: 40px; height: 34px; font-size: 16px; border-radius: 10px; }
  .mem-stop { padding: 14px; border-radius: 14px; background: color-mix(in srgb, currentColor 5%, transparent); }
  .mem-stopname { font-size: 18px; font-weight: 700; margin-bottom: 6px; }
  .mem-story { font-family: var(--head-font, serif); font-size: 18px; line-height: 1.7; }
  .mem-item { font-size: 14px; opacity: .7; } .mem-item.ok { color: #2f8f4e; opacity: 1; }
  .mem-slot { font-weight: 700; color: var(--accent, #c77a1a); }
  .mem-apart { display: grid; grid-template-columns: 1fr auto 1fr; gap: 8px; align-items: center; text-align: center; }
  .mem-side { padding: 14px 8px; border-radius: 14px; } .mem-side.a { background: color-mix(in srgb, #5a8fd6 16%, transparent); } .mem-side.b { background: color-mix(in srgb, #d98a6a 16%, transparent); }
  .mem-vs { font-weight: 700; opacity: .6; }
  .mem-key { font-size: 17px; padding: 10px 12px; border-left: 4px solid var(--accent, #c77a1a); background: color-mix(in srgb, currentColor 4%, transparent); border-radius: 6px; }
  .mem-fact { font-size: 17px; font-weight: 600; }
  .mem-write { width: 100%; box-sizing: border-box; font: inherit; padding: 10px; border-radius: 12px; margin: 8px 0; }
  .mem-ticks { gap: 6px; margin: 8px 0; } .mem-tick { display: flex; gap: 10px; align-items: flex-start; padding: 8px; border-radius: 10px; background: color-mix(in srgb, currentColor 4%, transparent); cursor: pointer; }
  .mem-tick input { margin-top: 3px; width: 18px; height: 18px; flex: none; }
  .mem-dims { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; margin: 8px 0 12px; }
  .mem-dim[aria-pressed="true"] { outline: 3px solid var(--accent, #c77a1a); background: color-mix(in srgb, var(--accent, #c77a1a) 12%, transparent); }
  .mem-dim.wrong { text-decoration: line-through; background: color-mix(in srgb, #d9734e 16%, transparent); }
  .mem-missed { border: 2px dashed #3fa45b; }
  .mem-peek { align-self: flex-start; margin-top: 4px; }
  .mem-reorder { padding: 6px 8px; border-radius: 10px; background: color-mix(in srgb, currentColor 4%, transparent); }
  .mem-guide p { margin: 6px 0; }
  .mem-try { margin-top: 10px; }
  @media (prefers-reduced-motion: reduce) { .shake { animation: none !important; } }`;
  document.head.append(s);
}
