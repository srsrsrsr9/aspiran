// "Try one topic" (#try): one whole syllabus topic, open to visitors with no account. It walks a topic path
// (aspiran/topic-path@1, served by server/src/try.ts) one screen at a time.
//
// Two routes over the same content, picked on the cover: Express (about 15 minutes, the default door, for someone
// deciding whether we're any good) and Whole topic (about 75 minutes in three sittings, for someone learning it).
// Answers are kept by step id, so switching from Express to the whole topic never asks anything twice. Extras
// (videos, news cards, the essay snaps, the GST simulator in Express, the app tour) are "side doors": optional, opened
// from inside a step, never numbered, never required.
//
// What it holds to, and why (the "why we do it" note under each title says the same to the learner):
// - Guess first, then read: being wrong before the answer makes the answer stick (pretesting).
// - Short reads with a check straight after: retrieval beats re-reading.
// - Lookalikes mixed in one sort: telling things apart is what Prelims tests (interleaving).
// - "How sure?" before each PYQ: under negative marking, knowing when you're guessing is a skill (calibration).
// - Plan before you see ours: the skeleton opens only after you try (try before show; expertise reversal).
// - Keep it: cards go into the same FSRS review queue and syllabus map the app uses (spacing).
// - No timers, streaks or public scores; counts are private, on this device. No sound or motion. Every piece ends.
//
// What leaves the device: only the one-tap answers and survey answers the visitor chooses to give (anonymous, with a
// random session id), and a contact only if they type one and tick consent. A "Delete what I sent" button removes all
// of it. Progress itself stays in this browser under try:<id>, so a visitor who later joins keeps their review cards.
//
// Members see it inside the app shell; visitors in the public shell (PUBLIC in app.js). Editors walk a draft with
// #try/<id>?preview and their desk key. The richer steps live in try-parts.js.

import * as F from "./fsrs.js";
import * as MP from "./map.js";
import * as P from "./try-parts.js";
import * as S from "./showcase.js";
import * as SR from "./showreel.js";

let C = null;
/** app.js hands over its helpers once at start. */
export function init(ctx) { C = ctx; injectStyles(); }

const h = (...a) => C.h(...a);
const put = (...a) => C.put(...a);

// --- Language: the member's own, or a visitor's pick on this page --------------------------------------------------

let cur = null; // { id, data, draft, languages }
// The topic list (no topic loaded yet) offers both; a topic offers the languages an editor approved.
const langs = () => cur?.languages ?? ["en", "hi"];
// A link can carry the language: the Hindi website sends ?lang=hi. It becomes the visitor's pick once per page load,
// so a later tap on EN still wins while they stay.
let linkLangRead = false;
function langFromLink() {
  if (linkLangRead || C.profile()) return;
  linkLangRead = true;
  const q = new URLSearchParams(location.search).get("lang");
  if (q === "hi" || q === "en") C.store.set("try:lang", q);
}
/** Funnel counts (our /events and PostHog, which respects the Me → Privacy switch): never answers or text. */
const track = (name, props = {}) => { try { C.track?.(name, { path: cur?.id ?? "list", ...props }); } catch {} };
function lang() {
  const mine = C.profile() ? C.lang() : C.store.get("try:lang", (navigator.language || "").startsWith("hi") ? "hi" : "en");
  return langs().includes(mine) ? mine : "en";
}
/** A { en, hi } text in the reading language. */
const L = (v) => (v && typeof v === "object" ? (v[lang()] || v.en || "") : v ?? "");
/** Text with **bold** lead-ins, as nodes. */
const rich = (t) => String(t).split(/(\*\*[^*]+\*\*)/).filter(Boolean).map((s) => (s.startsWith("**") ? h("strong", s.slice(2, -2)) : s));

const UI = {
  en: {
    tryOne: "Try one topic", joinKeep: (n) => n ? `Join free, keep your ${n} cards` : "Join free, keep your progress",
    keepLine: (n, t) => n ? `Your ${n} ${t} cards are saved in this browser. Join free and they go straight into your Review, timed to come back just before you'd forget them.`
      : `Your answers on ${t} are saved in this browser. Join free and carry on from here.`,
    libLine: "Inside the app: 2,000+ practice questions, 250+ short videos, 20+ hours of recorded notes, 60 interactives and 11 past papers. Most of it in Hindi too.",
    freeLine: "Free stays free: your pod, the daily review, Chai cards, practice and Chotu. Plus adds unlimited answer marking and all mocks.",
    noCard: "Google sign-in. No card, no phone number.", tellHonest: (n) => `Tell us honestly (${n} questions, optional)`, nextTopic: "Try the next topic",
    home: "Home", allTopics: "All topics", startHere: "Start here", fullest: "The fullest one: real past questions, two short videos and two games.",
    pickOne: "Eight Polity topics, free, no account. Each has a 15-minute route and a whole-topic route.",
    preview: "Free preview", joinLine: "Join free for the whole library: 2,000+ practice questions, 250+ short videos, 20+ hours of recorded notes, and a pod of your own.", joinShort: "Join free →",
    flexTitle: "See it and hear it", flexLine: "One of 250+ short videos in the app, and one of its recorded notes (20+ hours in all). Nothing plays until you tap.", watch: "Watch", listen: "Listen", minShort: (m) => `${m} min`, secShort: (x) => `${x} s`,
    whyAsk: "Why we ask:", tourLead: "All of this is in the app today. Join free to use it; no card needed.",
    loading: "Loading the topic…", notOpen: "This topic isn't open yet.", notOpenMore: "In the meantime, the Free Shelf works without an account.",
    shelf: "Open the Free Shelf", back: "Back", next: "Next", resume: "Carry on where you left off", of: (i, n) => `${i}/${n}`,
    restart: "Start again", startOver: "Start this topic again? Your answers on this page are cleared; cards already in your review stay.",
    sure: "Sure", notSure: "Not sure", pickSure: "First: how sure are you?", right: "Right.", notQuite: "Not quite.", answer: "Right answer", yourPick: "your pick",
    readCheck: "Quick check", readMin: (m) => `about ${m} min`, part: (n) => `Part ${n} of 5`,
    sortPick: "Tap a subject, then its list.", sortCheck: "Check", sortLeft: (n) => `${n} left to place`, sortAgain: "Try those again",
    sortYouPut: "you put", sortIts: "it's", sortLook: (n) => n ? `${n} to look at again. Only you see this.` : "All in the right list.",
    recallPlaceholder: "Type what you remember, or say it aloud and just tick below.", recallTick: "Now tick what you got:",
    recallCount: (a, n) => `You recalled ${a} of ${n}. Only you see this.`, recallSaved: "Saved on this device.",
    qOf: (i, n) => `Question ${i} of ${n}`, nextQ: "Next question", seeTally: "How did I do?",
    pyqTally: (r, n) => `${r} of ${n} right.`, sureWrong: (n) => n ? `${n} you were sure of but got wrong: in Prelims those are the expensive ones (no mark, plus a penalty).` : "Nothing you were sure of went wrong. That's good calibration.",
    unsureRight: (n) => n ? `${n} you weren't sure of were right: you know more than you think. Trust yourself a little more.` : "",
    choose: "Choose one question", yourPlan: "Your plan (about two minutes, no clock):", planHolder: "Opening line…\n1.\n2.\n3.\nWay forward…",
    onPaper: "I planned on paper", showOurs: "Show our skeleton", ours: "Our skeleton", intro: "Open", wayForward: "Way forward", mistake: "Common mistake",
    checkYours: "Check your plan against these:", whichBetter: "Which conclusion is better?", directive: "What the question asks", toConclusions: "Next: the conclusion",
    keepBtn: "Add these to my review", kept: "Added to your review.", firstBack: (n, d) => `${n} cards. The first come back on ${d}, just before you'd start forgetting.`,
    keepVisitor: "Saved in this browser. Join free and they go straight into your Review.", keepMember: "They're in Review, with the rest of your queue.",
    mapMet: "Federalism is ticked on your syllabus map: learnt once, review due.", openReview: "Open Review", openMap: "Your syllabus map",
    canDo: "You can now:", join: "Join free, no card needed", another: "Look around the Free Shelf", draft: "Draft · not yet checked by an editor · desk-key preview only",
    whyNote: "Why we do it this way", evidence: "Evidence", band: (b) => `band ${b}`, sideDoor: "Side door", backToPath: "Back to the topic",
    express: "Express", full: "Whole topic", min: (m) => `${m} min`, startGo: (m) => `Start · ${m} minutes →`, resumeGo: "Carry on where you left off →", fullLink: (m) => `or do the whole topic, ${m} min, in three sittings`, inside: "What's inside", switchFull: "Carry on into the whole topic",
    stage: { learn: "Learn", practise: "Practise", write: "Write", keep: "Keep" },
    quickOne: "Quick one (optional)", thanks: "Thanks", privacyOnce: "Your taps are sent anonymously to help us improve. Nothing else is.",
    videoData: "Tap to load. Nothing downloads until you do.", transcript: "Read it instead", yourTurn: "Your turn",
    yes: "Yes", no: "No", all: "All", none: "None", billN: (i, n) => `Bill ${i} of ${n}`, nextBill: "Next bill", done: "Done", again: "Play again",
    tryYours: "Try yours", evaluator: "What an evaluator looks for here", usualSlip: "The usual slip:", nextSnap: (n) => `Next snap: ${n}`,
    snapPhoto: "Snap or pick your page", yourPage: "Your page", staysHere: "Your photo stays on this phone. We don't upload it.",
    cardN: (i, n) => `Card ${i} of ${n}`, staticLink: "Static link:", examCorner: "Exam corner", sources: "Sources:", prevCard: "Previous", nextCard: "Next card",
    offline: "Couldn't send just now. Check your connection and try again.", ofN: (n) => `Shown once at least ${n} people have answered.`,
    filter: "Show", levels: { S: "Structure", C: "Content", E: "Expression" }, asText: "Read the page as text",
    doneReading: "Done reading: test me", showText: "Show the text again", sureHow: "How sure are you?", sure3: ["Sure", "Can rule out one or two", "Pure guess"],
    sureWrongN: (n) => n ? `${n} you were sure of but got wrong. Those cost in Prelims, and they're also the ones you'll now remember best.` : "Nothing you were sure of went wrong. That's good calibration.",
    guessRight: (n, m) => `When you could rule some out, you got ${n} of ${m} right.`, noMoreQs: "No more questions, thanks", noMoreDone: "Got it. No more questions.",
    triedFirst: "Type a few lines first, or tap \"I said it aloud\".", saidAloud: "I said it aloud", secondGo: "Second go: close the list and try just the ones you didn't tick.",
    secondHolder: "The ones you missed, from memory…", secondShow: "Check the missed ones", workedFirst: "New to Mains? See one worked plan first",
    cardOf: (i, n) => `Card ${i} of ${n}`, keepDone: "Done", stop: "Stop here for now", carryOn: "Carry on",
  },
  hi: {
    tryOne: "एक topic आज़माइए", joinKeep: (n) => n ? `मुफ़्त जुड़िए, अपने ${n} cards रखिए` : "मुफ़्त जुड़िए, अपनी प्रगति रखिए",
    keepLine: (n, t) => n ? `${t} के आपके ${n} cards इस browser में सहेजे गए हैं। मुफ़्त जुड़िए, और वे सीधे आपके Review में जाएँगे, ठीक भूलने से पहले लौटने के लिए।`
      : `${t} पर आपके जवाब इस browser में सहेजे गए हैं। मुफ़्त जुड़िए और यहीं से आगे बढ़िए।`,
    libLine: "App के अंदर: 2,000+ अभ्यास सवाल, 250+ छोटे video, 20+ घंटे के रिकॉर्ड किए notes, 60 interactives और 11 पिछले papers। ज़्यादातर हिंदी में भी।",
    freeLine: "मुफ़्त हमेशा मुफ़्त: आपका pod, रोज़ का review, Chai cards, अभ्यास और Chotu। Plus में असीमित उत्तर-जाँच और सारे mock जुड़ते हैं।",
    noCard: "Google से sign-in। न card, न फ़ोन नंबर।", tellHonest: (n) => `हमें सच बताइए (${n} सवाल, वैकल्पिक)`, nextTopic: "अगला topic आज़माइए",
    home: "होम", allTopics: "सभी topics", startHere: "यहाँ से शुरू कीजिए", fullest: "सबसे भरा-पूरा: असली PYQ, दो छोटे video और दो खेल।",
    pickOne: "Polity के आठ topics, मुफ़्त, बिना account। हर एक में 15 मिनट का रास्ता और पूरा topic।",
    preview: "मुफ़्त झलक", joinLine: "पूरी library के लिए मुफ़्त जुड़िए: 2,000+ अभ्यास सवाल, 250+ छोटे video, 20+ घंटे के रिकॉर्ड किए notes, और आपका अपना pod।", joinShort: "मुफ़्त जुड़िए →",
    flexTitle: "देखिए और सुनिए", flexLine: "App के 250+ छोटे video में से एक, और उसके रिकॉर्ड किए notes में से एक (कुल 20+ घंटे)। टैप करने तक कुछ नहीं चलता।", watch: "देखिए", listen: "सुनिए", minShort: (m) => `${m} मिनट`, secShort: (x) => `${x} से.`,
    whyAsk: "हम क्यों पूछते हैं:", tourLead: "यह सब आज app में है। इस्तेमाल के लिए मुफ़्त जुड़िए; कोई card नहीं चाहिए।",
    loading: "Topic खुल रहा है…", notOpen: "यह topic अभी खुला नहीं है।", notOpenMore: "तब तक Free Shelf बिना account के चलता है।",
    shelf: "Free Shelf खोलिए", back: "पीछे", next: "आगे", resume: "जहाँ छोड़ा था, वहीं से", of: (i, n) => `${i}/${n}`,
    restart: "फिर से शुरू", startOver: "यह topic फिर से शुरू करें? इस पेज के आपके जवाब मिट जाएँगे; review में जा चुके cards बने रहेंगे।",
    sure: "पक्का", notSure: "पक्का नहीं", pickSure: "पहले: आप कितने पक्के हैं?", right: "सही।", notQuite: "पूरी तरह नहीं।", answer: "सही उत्तर", yourPick: "आपका चुनाव",
    readCheck: "छोटी जाँच", readMin: (m) => `लगभग ${m} मिनट`, part: (n) => `भाग ${n} / 5`,
    sortPick: "पहले विषय पर टैप कीजिए, फिर उसकी सूची पर।", sortCheck: "जाँचिए", sortLeft: (n) => `${n} बाक़ी`, sortAgain: "इन्हें फिर से कीजिए",
    sortYouPut: "आपने रखा", sortIts: "सही है", sortLook: (n) => n ? `${n} दोबारा देखने लायक। यह केवल आप देखते हैं।` : "सब सही सूची में।",
    recallPlaceholder: "जो याद है, लिखिए, या ज़ोर से बोलिए और बस नीचे टिक कीजिए।", recallTick: "अब जो आया, उस पर टिक कीजिए:",
    recallCount: (a, n) => `आपको ${n} में से ${a} याद आए। यह केवल आप देखते हैं।`, recallSaved: "इसी device पर सहेजा गया।",
    qOf: (i, n) => `सवाल ${i} / ${n}`, nextQ: "अगला सवाल", seeTally: "मेरा कैसा रहा?",
    pyqTally: (r, n) => `${n} में से ${r} सही।`, sureWrong: (n) => n ? `${n} पर आप पक्के थे पर गलत हुए: Prelims में यही महँगे पड़ते हैं (नंबर भी नहीं, ऊपर से कटौती)।` : "जिन पर आप पक्के थे, उनमें कोई गलत नहीं हुआ। अच्छा अंदाज़ा।",
    unsureRight: (n) => n ? `${n} पर आप पक्के नहीं थे पर सही थे: आपको जितना लगता है, उससे ज़्यादा पता है।` : "",
    choose: "एक सवाल चुनिए", yourPlan: "आपका ढाँचा (लगभग दो मिनट, कोई घड़ी नहीं):", planHolder: "शुरुआत…\n1.\n2.\n3.\nआगे का रास्ता…",
    onPaper: "मैंने काग़ज़ पर बनाया", showOurs: "हमारा ढाँचा दिखाइए", ours: "हमारा ढाँचा", intro: "शुरुआत", wayForward: "आगे का रास्ता", mistake: "आम ग़लती",
    checkYours: "अपने ढाँचे को इनसे मिलाइए:", whichBetter: "कौन-सा निष्कर्ष बेहतर है?", directive: "सवाल क्या माँगता है", toConclusions: "आगे: निष्कर्ष",
    keepBtn: "इन्हें मेरे review में जोड़िए", kept: "आपके review में जुड़ गए।", firstBack: (n, d) => `${n} cards। पहले ${d} को लौटेंगे, भूलना शुरू होने से ठीक पहले।`,
    keepVisitor: "इस browser में सहेजा गया। मुफ़्त जुड़िए, और ये सीधे आपके Review में जाएँगे।", keepMember: "ये Review में आपकी बाक़ी सूची के साथ हैं।",
    mapMet: "आपके syllabus map पर संघवाद पर टिक लग गया: एक बार पढ़ा, review बाक़ी।", openReview: "Review खोलिए", openMap: "आपका syllabus map",
    canDo: "अब आप:", join: "मुफ़्त जुड़िए, कोई card नहीं चाहिए", another: "Free Shelf देखिए", draft: "Draft · अभी संपादक ने नहीं जाँचा · केवल desk key से",
    whyNote: "हम ऐसा क्यों करते हैं", evidence: "प्रमाण", band: (b) => `स्तर ${b}`, sideDoor: "साइड डोर", backToPath: "Topic पर लौटिए",
    express: "Express", full: "पूरा topic", min: (m) => `${m} मिनट`, startGo: (m) => `शुरू कीजिए · ${m} मिनट →`, resumeGo: "जहाँ छोड़ा था, वहीं से →", fullLink: (m) => `या पूरा topic कीजिए, ${m} मिनट, तीन बैठकों में`, inside: "अंदर क्या है", switchFull: "पूरे topic में आगे बढ़िए",
    stage: { learn: "सीखिए", practise: "अभ्यास", write: "लिखिए", keep: "याद रखिए" },
    quickOne: "एक छोटा सवाल (ज़रूरी नहीं)", thanks: "शुक्रिया", privacyOnce: "आपके टैप बिना नाम के भेजे जाते हैं, ताकि हम बेहतर बनें। और कुछ नहीं।",
    videoData: "लोड करने के लिए टैप कीजिए। तब तक कुछ डाउनलोड नहीं होता।", transcript: "पढ़कर देखिए", yourTurn: "आपकी बारी",
    yes: "हाँ", no: "ना", all: "सब", none: "कोई नहीं", billN: (i, n) => `विधेयक ${i} / ${n}`, nextBill: "अगला विधेयक", done: "हो गया", again: "फिर से खेलिए",
    tryYours: "अपना आज़माइए", evaluator: "यहाँ परीक्षक क्या देखता है", usualSlip: "आम चूक:", nextSnap: (n) => `अगला snap: ${n}`,
    snapPhoto: "अपने पेज की फ़ोटो लीजिए या चुनिए", yourPage: "आपका पेज", staysHere: "आपकी फ़ोटो इसी phone पर रहती है। हम इसे अपलोड नहीं करते।",
    cardN: (i, n) => `Card ${i} / ${n}`, staticLink: "Static जुड़ाव:", examCorner: "Exam corner", sources: "स्रोत:", prevCard: "पिछला", nextCard: "अगला card",
    offline: "अभी भेजा नहीं जा सका। कनेक्शन देखकर फिर कोशिश कीजिए।", ofN: (n) => `कम से कम ${n} लोगों के जवाब के बाद ही दिखता है।`,
    filter: "दिखाइए", levels: { S: "ढाँचा", C: "सामग्री", E: "अभिव्यक्ति" }, asText: "पेज को पाठ के रूप में पढ़िए",
    doneReading: "पढ़ लिया: अब जाँचिए", showText: "पाठ फिर दिखाइए", sureHow: "आप कितने पक्के हैं?", sure3: ["पक्का", "एक-दो विकल्प हटा सकता हूँ", "पूरा अंदाज़ा"],
    sureWrongN: (n) => n ? `${n} पर आप पक्के थे पर गलत हुए। Prelims में ये महँगे पड़ते हैं, और अब यही आपको सबसे अच्छे से याद रहेंगे।` : "जिन पर आप पक्के थे, उनमें कोई गलत नहीं हुआ। अच्छा अंदाज़ा।",
    guessRight: (n, m) => `जहाँ आप कुछ विकल्प हटा सके, वहाँ ${m} में से ${n} सही रहे।`, noMoreQs: "अब और सवाल नहीं, शुक्रिया", noMoreDone: "ठीक है। अब और सवाल नहीं।",
    triedFirst: "पहले कुछ पंक्तियाँ लिखिए, या \"मैंने बोलकर किया\" दबाइए।", saidAloud: "मैंने बोलकर किया", secondGo: "दूसरी कोशिश: सूची बंद कीजिए और सिर्फ़ वे याद कीजिए जिन पर टिक नहीं लगा।",
    secondHolder: "जो छूटे, याद से…", secondShow: "छूटे हुए जाँचिए", workedFirst: "Mains नया है? पहले एक बना हुआ ढाँचा देखिए",
    cardOf: (i, n) => `Card ${i} / ${n}`, keepDone: "हो गया", stop: "अभी यहीं रुकिए", carryOn: "आगे बढ़िए",
  },
};
const u = (k, ...a) => { const v = (UI[lang()] ?? UI.en)[k] ?? UI.en[k]; return typeof v === "function" ? v(...a) : v; };

// --- Progress on this device ----------------------------------------------------------------------------------------
// { route: "express" | "full" | null, pos: index in the route (-1 = cover), door: side-door step id or null, a: answers }

const key = () => "try:" + cur.id;
const prog = () => { const p = C.store.get(key(), null) ?? { route: null, pos: -1, a: {} }; if (p.a == null) p.a = {}; return p; };
const save = (p) => C.store.set(key(), p);
const setA = (k, v) => { const p = prog(); p.a[k] = v; save(p); };
const getA = (k, d = null) => prog().a[k] ?? d;
const stepById = (id) => cur.data.steps.find((s) => s.id === id);
const route = () => { const r = prog().route ?? "express"; return { id: r, ...cur.data.routes[r] }; };
/** The step as this route shows it: Express may use a shorter version (fewer items, fewer questions). */
const view = (st, r = route().id) => (r === "express" && st.express ? { ...st, ...st.express } : st);
function focusTop() { requestAnimationFrame(() => { document.querySelector(".try h1")?.focus?.(); window.scrollTo(0, 0); }); }
function go(pos, routeId) {
  const p = prog();
  if (routeId) p.route = routeId;
  p.pos = pos; p.door = null;
  let first = false;
  if (pos >= 0) {
    const sid = route().steps?.[pos] ?? pos;
    first = !p.seen?.[sid] || !p.counted?.[p.route + ":" + pos];
    p.last = { ...(p.last ?? {}), [p.route]: pos }; p.seen = { ...(p.seen ?? {}), [sid]: true };
    p.counted = { ...(p.counted ?? {}), [p.route + ":" + pos]: true };
  }
  save(p); draw(); focusTop();
  // Funnel: each step once per route (n counts from 1), and the finish screen.
  if (first) {
    const r = route(), n = pos + 1, of = r.steps.length;
    track("try_step", { route: r.id, n, of });
    if (stepById(r.steps[pos])?.type === "finish") track("try_finish", { route: r.id });
  }
}
function openDoor(id) { const p = prog(); p.door = id; save(p); draw(); focusTop(); send("door:" + id, "opened", null, true); }

// --- Feedback out ---------------------------------------------------------------------------------------------------
// Anonymous: a random session id, the path, the question and the answer. Queued if offline, sent with the next one.

function sessionId() {
  let s = C.store.get("try:session");
  if (!s) { const iid = C.installId?.(); if (iid && /^[a-z0-9]{16,40}$/.test(iid)) { C.store.set("try:session", iid); return iid; } }
  if (!s) { s = Array.from(crypto.getRandomValues(new Uint8Array(12)), (b) => b.toString(16).padStart(2, "0")).join(""); C.store.set("try:session", s); }
  return s;
}
async function post(path, body) {
  try {
    const r = await fetch(path, { method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify({ sessionId: sessionId(), pathId: cur.id, lang: lang(), ...body }) });
    return await r.json().catch(() => ({ ok: r.ok }));
  } catch { return null; }
}
/** One answer. `quiet` ones (side doors opened, route chosen) are usage, not opinions; they go the same way. */
async function send(question, answer, text = null, quiet = false) {
  if (cur.draft && !quiet) { /* previews count too; editors' taps are marked by the draft flag in the question */ }
  const q = (cur.draft ? "draft:" : "") + question;
  const queue = C.store.get("try:outbox", []);
  queue.push({ question: q.slice(0, 48), answer, text });
  C.store.set("try:outbox", queue.slice(-60));
  const left = [];
  for (const item of C.store.get("try:outbox", [])) {
    const r = await post("/try/feedback", item);
    if (!r) left.push(item);
    if (r?.care) showCare();
  }
  C.store.set("try:outbox", left);
}
async function forget() {
  const r = await post("/try/forget", {});
  C.store.set("try:outbox", []);
  const p = prog(); for (const k of Object.keys(p.a)) if (/^(ask:|survey:|contact:)/.test(k)) delete p.a[k]; save(p);
  C.toast?.(r?.ok ? (lang() === "hi" ? "मिटा दिया गया।" : "Deleted.") : u("offline"));
}
function showCare() {
  const box = document.querySelector(".try-care");
  if (box && C.careBox) put(box, C.careBox());
}

// --- Loading -------------------------------------------------------------------------------------------------------

let root = null;
/** The download index.html started for this url, if any (once: a later visit to the same page fetches afresh). */
function takePrefetch(url) {
  const pre = window.__tryPrefetch;
  if (!pre || pre.url !== url) return null;
  window.__tryPrefetch = null;
  return pre.p;
}
async function load(id, preview) {
  const headers = {};
  if (preview) {
    let k = ""; try { k = sessionStorage.getItem("token") || ""; } catch {}
    if (!k) k = prompt("Desk key, to preview a draft:") || "";
    if (k) { headers.authorization = "Bearer " + k; try { sessionStorage.setItem("token", k); } catch {} }
  }
  try {
    if (!id) {
      const r = await fetch("/try");
      const list = r.ok ? (await r.json()).items ?? [] : [];
      if (list.length === 1) { location.replace("#try/" + encodeURIComponent(list[0].id)); return null; }
      return { list };
    }
    // index.html started this download with the page; use it once.
    const pre = !preview ? takePrefetch(`/try/${encodeURIComponent(id)}`) : null;
    const got = pre ? await pre : null;
    if (got?.status === 200) { C.store.set("try:data:" + id, got.d); return got.d; }
    if (got?.status === 404) return { closed: true };
    const r = await fetch(`/try/${encodeURIComponent(id)}${preview ? "?preview=1" : ""}`, { headers });
    if (r.ok) { const d = await r.json(); C.store.set("try:data:" + id + (preview ? ":preview" : ""), d); return d; }
    if (r.status === 404 || r.status === 401) return { closed: true };
  } catch {}
  return C.store.get("try:data:" + id + (preview ? ":preview" : "")) ?? { closed: true }; // offline: the last copy
}

/** #tour/<topic>: the fast sales showreel (showreel.js). */
/** The tour tour-boot.js drew early now uses the app's storage and events (app.js adoptTour). */
export function adoptTour() { SR.init({ store: C.store, track: C.track, profile: C.profile }); }
export function viewTour(arg = "") {
  SR.init({ store: C.store, track: C.track, profile: C.profile });
  return SR.view(arg);
}

let opened = null;
export function viewTry(arg = "") {
  const [path, query] = String(arg).split("?");
  const id = decodeURIComponent(path || "");
  const preview = /(^|&)preview/.test(query ?? "") || /[?&]preview/.test(location.hash);
  langFromLink();
  if (!id) cur = null;
  root = h("div.try.col", h("p.muted", u("loading")));
  // Drawn again for the same topic (the app redraws when its settings arrive): no second download, no "Loading".
  if (id && !preview && cur?.id === id && !cur.draft) { draw(); return root; }
  load(id, preview).then((d) => {
    if (!d || !root.isConnected) return;
    if (d.list) { if (!C.profile() && opened !== "list") { opened = "list"; track("try_open", {}); } return put(root, listView(d.list)); }
    if (d.closed) return put(root, closedView());
    cur = { id: d.id, data: d.data, draft: !!d.draft, languages: d.languages ?? ["en"] };
    if (!C.profile() && opened !== d.id) { opened = d.id; track("try_open", {}); }
    P.init({ h, put, L, u, getA, setA, mcq, lang, send, forget, pathId: () => cur.id, head, joke, rich, joinStrip,
      contact: (contact, consentText, company) => post("/try/contact", { contact, consent: true, consentText, company }) });
    S.init({ h, put, L, lang, getA, setA, prog, save, stepById, view: (st) => view(st, "express"), data: () => cur.data, id: () => cur.id,
      grade, keepCards, cardsHere, joining, day3Box, chart, rich, track, homeHref, langSwitch, store: C.store, today: C.today, profile: C.profile,
      redraw: () => draw(), top: () => focusTop(), goFull: () => { const q = prog(); go(q.last?.full ?? 0, "full"); } });
    draw();
  });
  return root;
}

function closedView() {
  return [h("h1", u("tryOne")), h("p", u("notOpen")), h("p.muted", u("notOpenMore")), h("a.btn.primary", { href: "#shelf" }, u("shelf"))];
}
function listView(list) {
  if (!list.length) return closedView();
  // The suggested topic first, marked: the one with the most in it (a path says so with `featured`).
  const sorted = [...list].sort((a, b) => (b.featured ? 1 : 0) - (a.featured ? 1 : 0));
  return [homeBar(), h("h1", u("tryOne")), h("p.muted", u("pickOne")),
    sorted.map((p) => h("a.card.link" + (p.featured ? ".try-featured" : ""), { href: "#try/" + encodeURIComponent(p.id) },
      p.featured && h("span.tag.try-start", u("startHere")),
      h("div.row.between", h("strong", L(p.title)), h("span", { "aria-hidden": "true" }, "→")),
      p.featured && h("div.small.muted", u("fullest")))),
    joinStrip()];
}
/** Where "Home" goes: the website for a visitor, the app's first screen for a member. */
const homeHref = () => (C.profile() ? "#" : lang() === "hi" ? "https://aspiran.in/hi/" : "https://aspiran.in/");
function homeBar() {
  return h("div.try-bar", h("a", { href: homeHref() }, "⌂ " + u("home")), langSwitch());
}
/** For a visitor only: what joining opens, with one button. Members never see it. */
function joinStrip() {
  if (C.profile()) return null;
  return h("div.try-join", h("div", h("span.tag", u("preview")), " ", h("span.small", u("joinLine"))),
    h("a.btn.primary", { href: "#", onclick: () => joining("strip") }, u("joinShort")));
}
/** Cards this visitor has in their review from this topic (they live in the app's own store, so joining keeps them). */
function cardsHere() {
  if (!cur) return 0;
  return Object.keys(C.store.get("reviews", {}) ?? {}).filter((k) => k.startsWith(cur.id + ":")).length;
}
/** A visitor taps Join: note the topic so the sign-up screen can say what comes with them, and count it. */
function joining(where) {
  if (cur) C.store.set("try:joining", { path: cur.id, title: cur.data.short ?? cur.data.title, n: cardsHere(), lang: lang(), at: Date.now() });
  else C.store.set("try:joining", { path: null, n: 0, lang: lang(), at: Date.now() });
  track("try_join", { where });
  if (cur) send("join", where, null, true);
}
/** One video and one recorded note from the library, on the cover: tap to load, nothing plays by itself. */
function flex() {
  const f = cur.data.flex;
  if (!f?.video && !f?.audio) return null;
  const v = f.video, a = f.audio?.[lang()] ?? f.audio?.en;
  const vbox = h("div");
  const showVideo = () => {
    const el = h("video", { controls: true, playsinline: true, preload: "metadata", poster: v.poster, "aria-label": L(v.title) },
      h("source", { src: v.mp4, type: "video/mp4" }), v.vtt && h("track", { kind: "captions", src: v.vtt, srclang: "en", label: "English", default: true }));
    put(vbox, el);
    el.play?.()?.catch?.(() => {});
  };
  if (v) put(vbox, h("button.try-video-tap", { onclick: () => { send("flex", "video", null, true); showVideo(); } },
    h("img", { src: v.poster, alt: "", loading: "lazy" }),
    h("span", "▶ " + u("watch") + " · " + L(v.title)), h("span.small.muted", u("videoData"))));
  return h("section.card.try-flex", h("h2", { style: { marginTop: 0 } }, u("flexTitle")), h("p.small.muted", u("flexLine")),
    h("div.try-flex-grid",
      v && vbox,
      a && h("div", h("strong", u("listen") + " · " + L(f.audio.title)),
        h("div.small.muted", [u("minShort", Math.max(1, Math.round((a.seconds ?? 0) / 60)))].filter(Boolean).join(" · ")),
        h("audio", { controls: true, preload: "none", src: a.url, style: { width: "100%", marginTop: "8px" }, onplay: () => send("flex", "audio", null, true) }),
        null)));
}

// --- The frame around every screen ------------------------------------------------------------------------------------

const STAGES = ["learn", "practise", "write", "keep"];
function draw() {
  if (!root || !cur) return;
  const p = prog();
  document.documentElement.lang = lang();
  const strip = cur.draft && h("div.try-draft", { role: "status" }, u("draft"));
  // Visitors get the demo stage (showcase.js): the Express route as one cinematic tour. Members, and a visitor who
  // chose the whole topic, keep the classic pages below.
  if (!C.profile() && cur.data.routes?.express && p.route !== "full") return S.draw(root, strip);
  else document.documentElement.classList.remove("sc-on"), root.classList.remove("sc-root");
  if (p.pos < 0 || !p.route) return put(root, strip, cover());
  const r = route();
  if (p.door) {
    const st = stepById(p.door);
    if (st) return put(root, strip, bar(r, null), h("article", { lang: lang() }, renderStep(st)),
      h("div.try-nav", h("button.primary", { onclick: () => { const q = prog(); q.door = null; save(q); draw(); focusTop(); } }, "← " + u("backToPath"))));
  }
  const pos = Math.min(p.pos, r.steps.length - 1), st = view(stepById(r.steps[pos]));
  put(root, strip, bar(r, pos),
    h("article", { lang: lang() }, renderStep(st)),
    st.type !== "finish" && h("div.try-nav",
      h("button", { disabled: pos === 0, onclick: () => go(pos - 1) }, "← " + u("back")),
      h("button.primary", { onclick: () => go(pos + 1) }, u("next") + " →")));
}

/** One slim bar: back to the cover, the stage, where you are, and the language. */
function bar(r, pos) {
  const st = pos == null ? null : stepById(r.steps[pos]);
  const stage = st?.stage;
  return h("div.try-bar",
    h("a", { href: homeHref(), "aria-label": u("home"), title: u("home") }, "⌂"),
    h("a", { href: "#try/" + encodeURIComponent(cur.id), "aria-label": L(cur.data.title), onclick: (e) => { e.preventDefault(); go(-1); } }, "← " + L(cur.data.short ?? cur.data.title)),
    h("ol.try-stages", { "aria-label": "Stages" }, STAGES.map((s) => h("li" + (s === stage ? ".on" : STAGES.indexOf(s) < STAGES.indexOf(stage) ? ".past" : ""), { "aria-current": s === stage ? "step" : null }, u("stage")[s]))),
    pos != null && h("span.small.muted", u("of", pos + 1, r.steps.length)),
    langSwitch());
}

function langSwitch() {
  if (C.profile() || langs().length < 2) return null;
  return h("div.try-lang", [["en", "EN"], ["hi", "हि"]].filter(([c]) => langs().includes(c))
    .map(([c, n]) => h("button.chip", { "aria-pressed": String(lang() === c), "aria-label": c === "en" ? "English" : "हिन्दी", onclick: () => { C.store.set("try:lang", c); draw(); } }, n)));
}

function cover() {
  const d = cur.data, p = prog();
  const last = p.last ?? {};
  const c = d.cover ?? {};
  // One clear Start (Express, the default door); the whole topic is a small link under it, so the first question is one tap away.
  const pick = (id) => () => { send("route", id, null, true); track("try_route", { route: id }); go(last[id] ?? 0, id); };
  const first = d.routes?.express ? "express" : d.routes?.full ? "full" : null;
  const startBtn = first && h("button.primary.try-start-go", { onclick: pick(first) },
    last[first] != null ? u("resumeGo") : u("startGo", d.routes[first].minutes));
  const fullLink = first === "express" && d.routes.full && h("button.try-alt", { onclick: pick("full") }, u("fullLink", d.routes.full.minutes));
  return [
    h("div.try-bar", h("a", { href: homeHref() }, "⌂ " + u("home")), h("a.small", { href: "#try" }, u("allTopics")), langSwitch()),
    // A topic written without its own cover opens on its title and promise, never on a blank screen.
    h("h1.try-headline", { tabindex: "-1" }, L(c.headline ?? d.title)),
    h("p", L(c.pitch ?? d.promise)),
    first && h("div.try-routes", startBtn, fullLink),
    flex(),
    c.honesty && h("p.small.muted", L(c.honesty)),
    c.joke && h("p.small.try-joke", L(c.joke)),
    h("details.try-inside", h("summary", u("inside")),
      h("h3", c.canDoTitle ? L(c.canDoTitle) : u("canDo")), h("ul", (d.canDo ?? []).map((x) => h("li", L(x)))),
      h("p", L(d.why)), h("p.small.muted", L(d.sittings))),
    joinStrip(),
    (last.express != null || last.full != null) && h("button.ghost.small", { onclick: () => { if (confirm(u("startOver"))) { save({ route: null, pos: -1, a: {} }); draw(); } } }, u("restart")),
  ];
}

// --- Shared bits: the "why" note, a joke, a side door, the quick question --------------------------------------------

const head = (st) => h("h1", { tabindex: "-1" }, L(st.title));
const joke = (st) => st.joke && h("p.small.try-joke", L(st.joke));
const pause = (st) => st.pause && h("p.small.pause", L(st.pause));
function whyNote(st) {
  if (!st.why) return null;
  return h("details.try-why-note", { ontoggle: (e) => e.target.open && send("why:" + st.id, "opened", null, true) },
    h("summary.small", "🧠 " + u("whyNote")),
    h("p.small", L(st.why)),
    st.why.cite && h("p.small.muted", `${u("evidence")}: ${st.why.cite}${st.why.band ? ` · ${u("band", st.why.band)}` : ""}`));
}
function doors(st) {
  if (!st.doors?.length) return null;
  const r = route().id;
  const list = st.doors.filter((d) => !(typeof d === "object" && d.only && d.only !== r)).map((d) => (typeof d === "string" ? d : d.id));
  return list.map((id) => {
    const s = stepById(id);
    if (!s) return null;
    return h("button.card.link.try-door", { onclick: () => openDoor(id) },
      h("span.small.muted", `${s.icon ?? "🚪"} ${u("sideDoor")} · ${u("min", s.minutes ?? 2)}`), h("strong", L(s.doorTitle ?? s.title)), h("span", "›"));
  });
}
let privacyShown = false;
function quickAsk(st) {
  if (C.store.get("try:noAsk")) return null;
  if (route().id === "express" && st.ask) {
    const withAsk = route().steps.map((id) => view(stepById(id))).filter((x) => x?.ask && x.type !== "finish");
    if (withAsk.length && withAsk[withAsk.length - 1].id !== st.id) return null;
  }
  const box = P.ask(st);
  if (!box) return null;
  const first = !privacyShown && !getA("privacy:seen");
  if (first) { privacyShown = true; setA("privacy:seen", true); }
  const off = h("button.ghost.small", { onclick: () => { C.store.set("try:noAsk", true); send("no-more-asks", "1", null, true); put(off.parentNode, h("p.small.muted", u("noMoreDone"))); } }, u("noMoreQs"));
  return [box, h("div.row.between", first ? h("p.small.muted", { style: { margin: 0 } }, u("privacyOnce")) : h("span"), off)];
}

function renderStep(st) {
  const body = STEP[st.type]?.(st) ?? [head(st)];
  const arr = Array.isArray(body) ? body : [body];
  // The "why" note sits just under the title; side doors and the quick question after the step's own content.
  // The finish screen places its own side doors (above the survey); a game's quick question waits until it's played.
  const played = st.type !== "sim-governor" || getA(st.id + ":at", 0) >= (st.rounds?.length ?? 0);
  return [arr[0], whyNote(st), arr.slice(1), st.type !== "finish" && doors(st), played && quickAsk(st), st.type !== "finish" && joinStrip(), h("div.try-care")];
}

// --- One multiple-choice question --------------------------------------------------------------------------------
// No buzzer, no colour alone: the right answer and your pick are labelled in words, and the explanation always shows.
// With `sure`, the reader says how sure they are before the options open (calibration under negative marking).

function mcq(q, k, { sure = false, onDone } = {}) {
  // With `sure`: pick first, then say how sure, then see the key (answering first and rating second is the natural order).
  const box = h("div.try-q");
  let pending = null;
  const drawQ = () => {
    const picked = getA(k + ":pick");
    const done = picked != null;
    const askSure = sure && !done && pending != null;
    put(box,
      q.source?.label && h("div.small.muted", L(q.source.label)),
      h("p.try-stem", L(q.q)),
      h("div.try-opts", { role: "group" }, q.options.map((o, i) => h("button.opt" + (done ? (i === q.answer ? ".right" : i === picked ? ".wrong" : ".dim") : ""),
        { disabled: done, "aria-pressed": (done && i === picked) || (!done && pending === i) ? "true" : null,
          onclick: () => { if (sure) { pending = i; drawQ(); return; } setA(k + ":pick", i); drawQ(); onDone?.(i === q.answer); } },
        h("span.try-letter", "abcd"[i] + ") "), L(o),
        done && i === q.answer && h("span.try-flag", ` ✓ ${u("answer")}`), done && i === picked && i !== q.answer && h("span.try-flag", ` · ${u("yourPick")}`)))),
      askSure && h("div.try-sure", h("span.small", u("sureHow")),
        h("div.row", u("sure3").map((label, lvl) => h("button", { onclick: () => { setA(k + ":sure", 2 - lvl); setA(k + ":pick", pending); const ok = pending === q.answer; pending = null; drawQ(); onDone?.(ok); } }, label)))),
      done && h("p.try-why", { role: "status" }, h("strong", (picked === q.answer ? u("right") : u("notQuite")) + " "), L(q.why)),
      done && picked !== q.answer && q.missJoke && h("p.small.try-joke", L(q.missJoke)));
  };
  drawQ();
  return box;
}

// --- The steps -----------------------------------------------------------------------------------------------------

const STEP = {
  warmup: (st) => [head(st), joke(st), h("p.muted", L(st.lead)), st.questions.map((q, n) => h("div.card", mcq(q, `${st.id}:${n}`)))],

  // The text folds away before the check, so the check is remembering, not looking up.
  read(st) {
    const paras = L(st.body).split(/\n\n+/);
    const box = h("div");
    const drawR = () => {
      const tested = getA(st.id + ":tested", false) && (st.check ?? []).length > 0;
      const text = [h("div.reader.try-reader", paras.map((t) => h("p", rich(t)))), st.chart && chart(st.chart), st.remember && h("div.card.soft.try-remember", rich(L(st.remember)))];
      if (!(st.check ?? []).length) return put(box, text);
      if (!tested) return put(box, text, h("button.primary", { onclick: () => { setA(st.id + ":tested", true); drawR(); focusTop(); } }, u("doneReading") + " →"));
      put(box, h("h2", u("readCheck")), (st.check ?? []).map((q, n) => h("div.card", mcq(q, `${st.id}:${n}`))),
        // Jeetu (jeetu.js) at the moment of re-reading instead of answering: shown only once the text is opened again.
        h("details.try-reread", h("summary.small", u("showText")), C.jeetu?.("reread"), text));
    };
    drawR();
    return [
      head(st),
      h("div.small.muted.try-meta", [st.part && u("part", st.part), u("readMin", st.minutes)].filter(Boolean).join(" · ")),
      joke(st),
      box,
    ];
  },

  stop: (st) => [head(st), joke(st), h("p", L(st.body)), h("div.row", h("a.btn", { href: "#try/" + encodeURIComponent(cur.id), onclick: (e) => { e.preventDefault(); go(-1); } }, u("stop")))],

  sort(st) {
    const box = h("div");
    let sel = null;
    const items = (st.only ?? st.items.map((_, i) => i)).map((i) => [i, st.items[i]]);
    const drawS = () => {
      const place = getA(st.id + ":place", {}), checked = getA(st.id + ":checked", false);
      const left = items.filter(([i]) => place[i] == null);
      const wrong = checked ? items.filter(([i, it]) => place[i] !== it.bucket) : [];
      if (checked) {
        put(box,
          h("p", { role: "status" }, u("sortLook", wrong.length)),
          h("ul.try-sorted", items.map(([i, it]) => {
            const ok = place[i] === it.bucket;
            return h("li" + (ok ? ".ok" : ".no"), h("strong", L(it.text)), " · ",
              ok ? h("span", `✓ ${L(st.buckets[it.bucket])}`) : h("span", `${u("sortYouPut")} ${L(st.buckets[place[i]])} · ${u("sortIts")} `, h("strong", L(st.buckets[it.bucket]))),
              h("div.small.muted", L(it.why)));
          })),
          wrong.length > 0 && h("button", { onclick: () => { wrong.forEach(([i]) => delete place[i]); setA(st.id + ":place", place); setA(st.id + ":checked", false); drawS(); } }, u("sortAgain")));
        return;
      }
      put(box,
        h("p.small.muted", left.length ? u("sortPick") + " " + u("sortLeft", left.length) : ""),
        h("div.chips.try-pool", left.map(([i, it]) => h("button.chip", { "aria-pressed": String(sel === i), onclick: () => { sel = sel === i ? null : i; drawS(); } }, L(it.text)))),
        h("div.try-buckets", st.buckets.map((b, bi) => h("div.card.try-bucket",
          h("button.try-bucket-head" + (sel != null ? ".primary" : ""), { disabled: sel == null, onclick: () => { place[sel] = bi; setA(st.id + ":place", place); sel = null; drawS(); } }, L(b)),
          h("ul", items.map(([i, it]) => place[i] === bi && h("li", L(it.text),
            h("button.ghost.small", { "aria-label": "Undo", onclick: () => { delete place[i]; setA(st.id + ":place", place); drawS(); } }, "↺"))))))),
        !left.length && h("button.primary", { onclick: () => { setA(st.id + ":checked", true); drawS(); } }, u("sortCheck")));
    };
    drawS();
    return [head(st), joke(st), h("p.muted", L(st.lead)), box];
  },

  recall(st) {
    const ticks = getA("recall:ticks", {});
    const note = h("textarea", { rows: 8, placeholder: u("recallPlaceholder"), "aria-label": L(st.title), oninput: (e) => setA("recall:note", e.target.value) });
    note.value = getA("recall:note", "");
    const count = h("p.small.muted", { role: "status" });
    const upd = () => { const n = Object.values(getA("recall:ticks", {})).filter(Boolean).length; count.textContent = n ? u("recallCount", n, st.points.length) : ""; };
    const list = h("ul.try-ticks", st.points.map((pt, i) => h("li", h("label",
      h("input", { type: "checkbox", checked: !!ticks[i], onchange: (e) => { const t = getA("recall:ticks", {}); t[i] = e.target.checked; setA("recall:ticks", t); upd(); } }),
      " ", L(pt)))));
    // The checklist opens only after a real try (a few lines typed, or "I said it aloud"), then offers a second go on
    // the points missed: that second retrieval is where most of the gain is.
    const box = h("div");
    const drawC = () => {
      const open = getA("recall:open", false);
      if (!open) {
        put(box, h("p.small.muted", u("triedFirst")),
          h("div.row", h("button.primary", { onclick: () => { if ((getA("recall:note", "") || "").trim().length < 25) { note.focus(); return; } setA("recall:open", true); drawC(); } }, u("recallTick").replace(/:$/, "")),
            h("button", { onclick: () => { setA("recall:open", true); setA("recall:aloud", true); drawC(); } }, u("saidAloud"))));
        return;
      }
      const t = getA("recall:ticks", {}), missed = st.points.map((_, i) => i).filter((i) => !t[i]);
      const second = getA("recall:second");
      put(box, h("p", h("strong", u("recallTick"))), list, count, h("p.small", L(st.after)),
        missed.length > 0 && h("div.card.soft",
          h("p", u("secondGo")),
          second == null ? [h("textarea", { rows: 4, placeholder: u("secondHolder"), oninput: (e) => setA("recall:secondText", e.target.value) }),
            h("button", { onclick: () => { setA("recall:second", true); drawC(); } }, u("secondShow"))]
            : h("ul", missed.map((i) => h("li", L(st.points[i]))))));
    };
    upd(); drawC();
    return [head(st), joke(st), pause(st), h("p", L(st.prompt)), note, h("p.small.muted", u("recallSaved")), box];
  },

  // Real PYQs, one per screen, then a tally that is about calibration, not marks.
  pyq(st) {
    const qs = (st.only ?? st.questions.map((_, i) => i)).map((i) => [i, st.questions[i]]);
    const box = h("div");
    const drawP = () => {
      const at = Math.min(getA(st.id + ":at", 0), qs.length);
      if (at >= qs.length) {
        const res = qs.map(([i, q]) => ({ pick: getA(`${st.id}:${i}:pick`), sure: getA(`${st.id}:${i}:sure`), ans: q.answer })).filter((r) => r.pick != null);
        const right = res.filter((r) => r.pick === r.ans).length;
        // sure: 2 = sure, 1 = could rule some out, 0 = pure guess.
        const sw = res.filter((r) => r.sure === 2 && r.pick !== r.ans).length, ur = res.filter((r) => r.sure === 0 && r.pick === r.ans).length;
        const mid = res.filter((r) => r.sure === 1), midRight = mid.filter((r) => r.pick === r.ans).length;
        put(box, h("div.card.soft", { role: "status" },
          h("h3", { style: { marginTop: 0 } }, u("pyqTally", right, res.length)), h("p", u("sureWrongN", sw)), mid.length > 0 && h("p", u("guessRight", midRight, mid.length)), ur > 0 && h("p", u("unsureRight", ur)), st.tallyNote && h("p.small", L(st.tallyNote))),
          h("button.ghost", { onclick: () => { setA(st.id + ":at", 0); drawP(); } }, "← " + u("qOf", 1, qs.length)));
        return;
      }
      const [i, q] = qs[at];
      const picked = getA(`${st.id}:${i}:pick`);
      put(box,
        h("div.small.muted", u("qOf", at + 1, qs.length)),
        h("div.card", mcq(q, `${st.id}:${i}`, { sure: true, onDone: () => drawP() })),
        h("div.row", at > 0 && h("button.ghost", { onclick: () => { setA(st.id + ":at", at - 1); drawP(); } }, "←"),
          picked != null && h("button.primary", { onclick: () => { setA(st.id + ":at", at + 1); drawP(); focusTop(); } }, at + 1 < qs.length ? u("nextQ") + " →" : u("seeTally"))));
    };
    drawP();
    return [head(st), joke(st), h("p.muted", L(st.lead)), lang() === "hi" && st.hiNote?.hi && h("p.small.muted", st.hiNote.hi), box];
  },

  apply: (st) => [head(st), joke(st), h("p.muted", L(st.lead)), st.questions.map((q, n) => h("div.card", mcq(q, `${st.id}:${n}`)))],

  // Plan → our skeleton and a self-check → the better conclusion, as three screens inside one step.
  mains(st) {
    const box = h("div");
    const drawM = () => {
      const pick = getA("mains:pick");
      if (pick == null) {
        put(box, h("h2", u("choose")), st.questions.map((q) => h("button.card.link.try-pick", { onclick: () => { setA("mains:pick", q.id); drawM(); } },
          h("div.small.muted", `${L(q.source.label)} · ${q.marks} marks · ${q.words} words`), h("span", L(q.q)))));
        return;
      }
      const q = st.questions.find((x) => x.id === pick) ?? st.questions[0];
      const screen = getA("mains:screen:" + q.id, 0);
      const qCard = h("div.card",
        h("div.small.muted", `${L(q.source.label)} · ${q.marks} marks · ${q.words} words`),
        h("p.try-stem", L(q.q)),
        h("p.small", h("strong", u("directive") + ": "), L(q.directive)),
        h("button.ghost.small", { onclick: () => { setA("mains:pick", null); drawM(); } }, "↺ " + u("choose")));
      const to = (n) => { setA("mains:screen:" + q.id, n); drawM(); focusTop(); };
      if (screen === 0) {
        const plan = h("textarea", { rows: 7, placeholder: u("planHolder"), "aria-label": u("yourPlan"), oninput: (e) => { setA("mains:plan:" + q.id, e.target.value); show.disabled = e.target.value.trim().length < 15; } });
        plan.value = getA("mains:plan:" + q.id, "");
        const show = h("button.primary", { disabled: plan.value.trim().length < 15, onclick: () => to(1) }, u("showOurs"));
        const other = st.questions.find((x) => x.id !== q.id);
        put(box, qCard,
          other && h("details.try-worked", h("summary.small", u("workedFirst")),
            h("p.small.muted", L(other.q)), h("p.small", h("strong", u("intro") + ": "), L(other.skeleton.intro)),
            h("ol.small", other.skeleton.points.map((x) => h("li", L(x)))), h("p.small", h("strong", u("wayForward") + ": "), L(other.skeleton.wayForward))),
          h("label.small", u("yourPlan")), plan, h("div.row", show, h("button", { onclick: () => to(1) }, u("onPaper"))));
        return;
      }
      if (screen === 1) {
        const sk = q.skeleton, ticks = getA("mains:check:" + q.id, {});
        const mine = getA("mains:plan:" + q.id, "");
        put(box, qCard,
          mine && h("details", h("summary.small", u("yourPlan")), h("pre.try-mine-plan", mine)),
          h("div.card.soft",
            h("h3", { style: { marginTop: 0 } }, u("ours")),
            h("p", h("strong", u("intro") + ": "), L(sk.intro)),
            h("ol", sk.points.map((x) => h("li", L(x)))),
            h("p", h("strong", u("wayForward") + ": "), L(sk.wayForward)),
            h("p.small", h("strong", u("mistake") + ": "), L(q.commonMistake))),
          h("p", h("strong", u("checkYours"))),
          h("ul.try-ticks", st.selfCheck.map((c, i) => h("li", h("label",
            h("input", { type: "checkbox", checked: !!ticks[i], onchange: (e) => { const t = getA("mains:check:" + q.id, {}); t[i] = e.target.checked; setA("mains:check:" + q.id, t); } }), " ", L(c))))),
          h("button.primary", { onclick: () => to(2) }, u("toConclusions") + " →"));
        return;
      }
      put(box, h("h2", u("whichBetter")), st.conclusions.pairs.map((pr, n) => betterPick(pr, `mains:concl:${n}`)),
        h("button.ghost", { onclick: () => to(1) }, "← " + u("ours")));
    };
    drawM();
    return [head(st), joke(st), pause(st), h("p.muted", L(st.lead)), box];
  },

  // Keep it is a real attempt: the warm-up guesses come back first (closing the pretest loop), then each card cold.
  // A right answer starts the card a few days out; a miss brings it back tomorrow. The schedule follows memory.
  keep(st) {
    const box = h("div");
    const warm = stepById("warmup")?.questions ?? [];
    const cards = st.onlyCards ? st.cards.filter((c) => st.onlyCards.includes(c.id)) : st.cards;
    const items = [...warm.map((q, i) => ({ q, k: `keep:warm:${i}`, warm: true })), ...cards.map((c) => ({ q: c, k: `keep:${c.id}`, card: c }))];
    const drawK = () => {
      const kept = getA("keep:done");
      const at = Math.min(getA("keep:at", 0), items.length);
      if (!kept && at < items.length) {
        const it = items[at], picked = getA(it.k + ":pick");
        put(box,
          h("div.small.muted", it.warm ? L(st.revisit) : u("cardOf", at - warm.length + 1, cards.length)),
          h("div.card", mcq(it.q, it.k, { onDone: (ok) => { if (it.card) grade(it.card, ok); drawK(); } })),
          picked != null && h("button.primary", { onclick: () => { setA("keep:at", at + 1); drawK(); } }, at + 1 < items.length ? u("next") + " →" : u("keepDone")));
        return;
      }
      if (!kept) { setA("keep:done", keepCards(st, cards)); return drawK(); }
      put(box,
        kept && h("div.card.soft", { role: "status" },
          h("p", h("strong", u("kept") + " "), u("firstBack", kept.n, kept.due)),
          h("p", u("mapMet")),
          h("p.small.muted", C.profile() ? u("keepMember") : u("keepVisitor")),
          !C.profile() && h("a.btn.primary", { href: "#", onclick: () => joining("keep") }, u("joinKeep", cardsHere())),
          C.profile() && h("div.row", h("a.btn", { href: "#review" }, u("openReview")), h("a.btn", { href: "#map" }, u("openMap")))),
        kept && day3Box("keep"));
    };
    drawK();
    return [head(st), joke(st), h("p.muted", L(st.lead)), box];
  },

  // The finish screen asks for one thing first. A visitor has just made review cards; the honest hook is not losing
  // them. Then the library in real numbers, once; the whole topic and side doors; the survey last, folded.
  finish(st) {
    const d = cur.data, r = route().id, member = !!C.profile(), n = cardsHere();
    const sv = st.survey && stepById(st.survey);
    return [
      h("h1", { tabindex: "-1" }, L(st.title)),
      pause(st),
      h("div.card", h("h3", { style: { marginTop: 0 } }, u("canDo")), h("ul", d.canDo.filter((x) => r === "full" || !x.fullOnly).map((x) => h("li", L(x))))),
      day3Box("finish"),
      member
        ? h("div.row", h("a.btn.primary", { href: "#review" }, u("openReview")), h("a.btn", { href: "#map" }, u("openMap")), h("a.btn", { href: "#try" }, u("nextTopic")))
        : h("section.card.try-join-end",
          h("p", { style: { marginTop: 0 } }, h("strong", u("keepLine", n, L(d.short ?? d.title)))),
          h("a.btn.primary.try-join-big", { href: "#", onclick: () => joining("finish") }, u("joinKeep", n)),
          h("p.small.muted", u("noCard")),
          h("p.small", u("libLine")),
          h("p.small.muted", { style: { marginBottom: 0 } }, u("freeLine"))),
      r === "express" && h("button.try-route", { onclick: () => { const p = prog(); go(p.last?.full ?? 0, "full"); } }, h("strong", u("switchFull")), h("span.small", L(d.routes.full.note))),
      h("p", L(st.next)),
      doors(st),
      sv && h("details.try-survey-fold", h("summary", u("tellHonest", sv.questions?.length ?? 0)), P.survey(sv, { embedded: true })),
      !member && h("p.small", h("a", { href: "#shelf" }, u("another"))),
      h("div.row", { style: { marginTop: "12px" } }, h("button.ghost", { onclick: () => go(route().steps.length - 2) }, "← " + u("back"))),
    ];
  },

  video: (st) => P.video(st),
  "sim-gst": (st) => P.simGst(st),
  "sim-governor": (st) => P.simGovernor(st),
  essay: (st) => P.essay(st),
  news: (st) => P.news(st),
  tour: (st) => P.tour(st),
  survey: (st) => P.survey(st),
};

/**
 * One series of bars (a number per label): one hue, thin bars from a zero baseline, the value written beside each bar,
 * a tooltip on hover or tap, and the numbers as a list for screen readers. Single series, so no legend: the title names it.
 */
function chart(c) {
  const max = c.max ?? Math.max(...c.bars.map((b) => b.value));
  const tip = h("div.try-tip", { role: "status", "aria-live": "polite" });
  return h("figure.try-chart",
    h("figcaption", h("strong", L(c.title))),
    h("div.try-bars", { "aria-hidden": "true" }, c.bars.map((b) => h("div.try-barrow",
      { tabindex: "0", onmouseenter: () => (tip.textContent = `${L(b.label)}: ${b.value}${c.unit}`), onfocus: () => (tip.textContent = `${L(b.label)}: ${b.value}${c.unit}`), onclick: () => (tip.textContent = `${L(b.label)}: ${b.value}${c.unit}`) },
      h("span.small", L(b.label)),
      h("span.try-track", h("i", { style: { width: `${(100 * b.value) / max}%` } })),
      h("span.small.try-val", `${b.value}${c.unit}`)))),
    h("ul.sr-only", c.bars.map((b) => h("li", `${L(b.label)}: ${b.value}${c.unit}`))),
    tip,
    c.note && h("p.small.muted", L(c.note)));
}

/** "Spot the better conclusion": two answers, pick one, then why. */
function betterPick(pr, k) {
  const box = h("div.card");
  const drawB = () => {
    const pick = getA(k);
    put(box, h("p.small.muted", L(pr.q)),
      ["a", "b"].map((side, i) => h("button.opt" + (pick == null ? "" : i === pr.better ? ".right" : i === pick ? ".wrong" : ""),
        { disabled: pick != null, onclick: () => { setA(k, i); drawB(); } }, h("span.try-letter", side.toUpperCase() + ") "), L(pr[side]),
        pick != null && i === pr.better && h("span.try-flag", ` ✓ ${u("answer")}`))),
      pick != null && h("p.try-why", { role: "status" }, h("strong", (pick === pr.better ? u("right") : u("notQuite")) + " "), L(pr.why)));
  };
  drawB();
  return box;
}

/**
 * Into the app's own review queue (store "reviews", the shape app.js uses) and the syllabus map ("map"). Every card starts
 * as a fresh FSRS card marked Good today, so its first return is a few days out. The map note is the reader's own recall.
 */
const mcqIn = (c, l) => (c.q[l] ? { question: c.q[l], options: c.options.map((o) => o[l] ?? o.en), answerIndex: c.answer, explanation: c.why[l] ?? c.why.en } : null);
/** One card into the app's review queue, graded by the attempt: a miss is Again (back tomorrow), a hit is Good. */
function grade(c, ok) {
  const day = C.today();
  const all = C.store.get("reviews", {}) ?? {};
  const id = `${cur.id}:${c.id}`;
  if (all[id]?.f?.last === day) return; // graded today already
  all[id] = { q: { id, topic: cur.data.title.en, en: mcqIn(c, "en"), hi: langs().includes("hi") ? mcqIn(c, "hi") : null }, f: F.review(all[id]?.f ?? null, ok ? F.GOOD : F.AGAIN, day) };
  C.store.set("reviews", all);
}
function keepCards(st, cards = st.cards) {
  const day = C.today();
  const all = C.store.get("reviews", {}) ?? {};
  let due = null;
  for (const c of cards) {
    const id = `${cur.id}:${c.id}`;
    if (!all[id]) { grade(c, getA(`keep:${c.id}:pick`) === c.answer); }
    const f = (C.store.get("reviews", {}) ?? {})[id]?.f;
    if (f) due = !due || f.due < due ? f.due : due;
  }
  const m = C.store.get("map", {}) ?? {};
  m[cur.data.node] = MP.meet(m[cur.data.node], day, (getA("recall:note", "") || "").slice(0, 2000));
  C.store.set("map", m);
  return { on: day, n: cards.length, due: new Date((due ?? day) + "T12:00:00").toLocaleDateString(lang() === "hi" ? "hi-IN" : "en-IN", { day: "numeric", month: "long" }) };
}

// --- The day-3 email (server/src/try-recall.ts) -----------------------------------------------------------------------
// A visitor who kept cards can ask for one email, three days later, with 5 questions from the topic (their own cards
// first). The email opens #tryback/<code>: the questions, then privately "You kept 4 of 5", then join and keep them.
// The address is used for that one email and deleted when it's sent; cancelling here (or "Delete what I sent") deletes it.
// A second, unticked box signs up for K4's five study emails (server/src/try-series.ts); cancelling stops those too.

const D3 = {
  en: {
    title: (n, wd) => `We'll ask you ${n} of these again on ${wd}.`,
    lead: "Three days is about when new facts start to slip. One email with the questions; answer them in your browser and see how many you kept.",
    label: "Your email", consent: (wd) => `Email me these questions once, on ${wd}.`, button: "Send them to me",
    privacy: "We use your address for this one email and delete it as soon as it's sent. No newsletter, never shared. You can cancel here until then.",
    series: "Also send me 5 short study emails over the next month (this one is the second). Stop any time.",
    seriesPrivacy: "If you tick the study emails, we keep your address until the last one, on day 30, then delete it. Every email has a stop link.",
    seriesSigned: "You'll also get the 5 short study emails. Cancelling stops them all.",
    tick: "Tick the box first, so we know you want the email.", signed: (d) => `Look for an email from Aspiran on ${d}.`,
    signedNote: "One email, then your address is deleted.", cancel: "Cancel it", cancelled: "Cancelled. Your address is deleted.",
    backTitle: "Three days on: what stayed?", backLead: (t, n, d) => `On ${d} you tried ${t}. Here are ${n} of its questions again. No clock, and only you see how it went.`,
    start: "Start", qOf: (i, n) => `Question ${i} of ${n}`, next: "Next", seeKept: "See what you kept",
    kept: (k, n) => `You kept ${k} of ${n} after 3 days.`,
    keptAll: "All of them. Pulling them back today makes them last longer still.",
    keptSome: "That's what a little spacing does. The ones you missed are the ones worth seeing again soon.",
    keptFew: "Three days is when things slip. Missing one now and then seeing the answer is what makes it stick next time.",
    onlyYou: "Only you see this.", keepTitle: "Keep these cards",
    keepLead: (n) => `Join free and these ${n} cards go into your Review, each timed to come back just before you'd forget it. Anything you kept from the topic in this browser comes too.`,
    keepBtn: "Join free, keep your cards", inReview: "They're in your Review now, with the rest of your queue.", openReview: "Open Review",
    carryOn: "Carry on with the topic", expired: "This link has expired, or the questions were deleted.", tryTopic: "Try one topic",
    right: "Right.", notQuite: "Not quite.",
  },
  hi: {
    title: (n, wd) => `${wd} को हम इनमें से ${n} सवाल फिर पूछेंगे।`,
    lead: "तीन दिन में नई बातें अक्सर फिसलने लगती हैं। एक ईमेल, उसमें सवाल; browser में जवाब दीजिए और देखिए कितना याद रहा।",
    label: "आपका ईमेल", consent: (wd) => `${wd} को ये सवाल मुझे एक बार ईमेल कीजिए।`, button: "मुझे भेजिए",
    privacy: "आपका पता सिर्फ़ इसी एक ईमेल के लिए है, भेजते ही मिटा दिया जाएगा। कोई newsletter नहीं, किसी को नहीं दिया जाएगा। तब तक आप यहीं रद्द कर सकते हैं।",
    series: "अगले एक महीने में मुझे 5 छोटे पढ़ाई वाले ईमेल भी भेजिए (यह वाला दूसरा होगा)। जब चाहें बंद करें।",
    seriesPrivacy: "पढ़ाई वाले ईमेल पर tick करें, तो हम आपका पता आख़िरी ईमेल (30वें दिन) तक रखेंगे, फिर मिटा देंगे। हर ईमेल में बंद करने का link है।",
    seriesSigned: "आपको 5 छोटे पढ़ाई वाले ईमेल भी मिलेंगे। रद्द करने से सब बंद हो जाएँगे।",
    tick: "पहले box पर tick कीजिए, ताकि हमें पता हो कि आपको ईमेल चाहिए।", signed: (d) => `${d} को Aspiran का ईमेल देखिए।`,
    signedNote: "एक ईमेल, फिर आपका पता मिटा दिया जाएगा।", cancel: "रद्द कीजिए", cancelled: "रद्द हो गया। आपका पता मिटा दिया गया।",
    backTitle: "तीन दिन बाद: क्या याद रहा?", backLead: (t, n, d) => `${d} को आपने ${t} आज़माया था। उसके ${n} सवाल फिर से। कोई घड़ी नहीं, और नतीजा सिर्फ़ आप देखेंगे।`,
    start: "शुरू कीजिए", qOf: (i, n) => `सवाल ${i} / ${n}`, next: "आगे", seeKept: "देखिए क्या याद रहा",
    kept: (k, n) => `तीन दिन बाद ${n} में से ${k} याद रहे।`,
    keptAll: "सब के सब। आज इन्हें फिर याद करने से ये और लंबे टिकेंगे।",
    keptSome: "थोड़े अंतराल का यही असर है। जो छूटे, वही जल्दी फिर देखने लायक हैं।",
    keptFew: "तीन दिन में बातें फिसलती ही हैं। अभी चूकना और फिर जवाब देखना ही अगली बार याद रखवाता है।",
    onlyYou: "यह सिर्फ़ आप देख रहे हैं।", keepTitle: "ये cards रखिए",
    keepLead: (n) => `मुफ़्त जुड़िए, और ये ${n} cards आपके Review में जाएँगे, हर एक ठीक भूलने से पहले लौटने के लिए। इस browser में topic से रखे cards भी साथ आएँगे।`,
    keepBtn: "मुफ़्त जुड़िए, अपने cards रखिए", inReview: "ये अब आपके Review में हैं।", openReview: "Review खोलिए",
    carryOn: "Topic में आगे बढ़िए", expired: "यह link पुराना हो गया है, या सवाल मिटा दिए गए।", tryTopic: "एक topic आज़माइए",
    right: "सही।", notQuite: "पूरा सही नहीं।",
  },
};
let d3Lang = null; // the return page reads in the email's language
const d3 = (k, ...a) => { const v = (D3[d3Lang ?? lang()] ?? D3.en)[k] ?? D3.en[k]; return typeof v === "function" ? v(...a) : v; };
const plusDays = (day, n) => new Date(Date.parse(day + "T12:00:00Z") + n * 86400e3).toISOString().slice(0, 10);
const dayName = (day, long = false, l = d3Lang ?? lang()) => new Date(day + "T12:00:00+05:30").toLocaleDateString(l === "hi" ? "hi-IN" : "en-IN",
  long ? { weekday: "long", day: "numeric", month: "long" } : { weekday: "long" });
/** The cards this route's Keep step made, by id (the server adds the topic's others up to five). */
const myCardIds = () => route().steps.map(stepById).filter((s) => s?.type === "keep")
  .flatMap((st) => { const v = view(st); return v.onlyCards ? v.cards.filter((c) => v.onlyCards.includes(c.id)) : v.cards; }).map((c) => c.id);
const allCards = () => cur.data.steps.filter((s) => s.type === "keep").flatMap((s) => s.cards ?? []);

/** The offer: shown to visitors only, under the kept cards and on the finish screen. */
function day3Box(where) {
  if (C.profile() || !cur || cur.draft || !allCards().length) return null;
  const box = h("div.card.try-day3");
  if (!getA("day3:offer:" + where)) { setA("day3:offer:" + where, true); track("try_day3_offer", { where }); }
  const n = Math.min(5, allCards().length), due = plusDays(C.today(), 3);
  const drawD = (note = "") => {
    const s = getA("day3:signed");
    if (s) {
      put(box, h("p", { style: { marginTop: 0 } }, h("strong", "✓ " + d3("signed", dayName(s.due, true)))),
        h("p.small.muted", s.series ? d3("seriesSigned") : d3("signedNote"), " ", h("button.ghost.small", { onclick: async () => {
          const r = await post(`/try/recall/${s.code}/stop`, {});
          if (!r?.ok) return C.toast?.(u("offline"));
          setA("day3:signed", null); track("try_day3_cancel"); drawD(d3("cancelled"));
        } }, d3("cancel"))));
      return;
    }
    const input = h("input", { type: "email", inputmode: "email", autocomplete: "email", placeholder: d3("label"), "aria-label": d3("label") });
    const consent = h("input", { type: "checkbox", id: "try-day3-" + where });
    // K4: its own box, never ticked for the visitor; only those who tick it get the five study emails (try-series.ts).
    const series = h("input", { type: "checkbox", id: "try-series-" + where });
    const hp = h("input", { type: "text", name: "company", tabindex: "-1", autocomplete: "off", style: { position: "absolute", left: "-9999px" }, "aria-hidden": "true" });
    const msg = h("p.small", { role: "status" }, note);
    const send3 = async () => {
      if (!input.value.trim()) return input.focus();
      if (!consent.checked) { msg.textContent = d3("tick"); return; }
      const r = await post("/try/recall", { email: input.value.trim(), consent: true, consentText: d3("consent", dayName(due)) + " " + d3("privacy"), cards: myCardIds(), company: hp.value,
        ...(series.checked ? { series: true, seriesText: d3("series") + " " + d3("seriesPrivacy") } : {}) });
      if (r?.ok && r.code) { setA("day3:signed", { code: r.code, due: r.due ?? due, series: !!r.series }); track("try_day3_signup", { where }); drawD(); }
      else msg.textContent = r?.error ?? u("offline");
    };
    put(box, h("h3", { style: { marginTop: 0 } }, d3("title", n, dayName(due))), h("p.small", d3("lead")),
      h("form", { onsubmit: (e) => { e.preventDefault(); send3(); } }, input, hp,
        h("label.small", { for: "try-day3-" + where, style: { display: "block", margin: "8px 0" } }, consent, " ", d3("consent", dayName(due))),
        h("label.small", { for: "try-series-" + where, style: { display: "block", margin: "8px 0" } }, series, " ", d3("series")),
        h("button.primary", { type: "submit" }, d3("button"))),
      msg, h("p.small.muted", { style: { marginBottom: 0 } }, d3("privacy"), " ", d3("seriesPrivacy")));
  };
  drawD();
  return box;
}

/** #tryback/<code>: the day-3 page the email links to. Works with no account, on any device. */
export function viewTryBack(arg = "") {
  const code = String(arg).split("?")[0];
  const box = h("div.try.col", h("p.muted", u("loading")));
  const url = "/try/recall/" + encodeURIComponent(code);
  (takePrefetch(url) ?? fetch(url).then((r) => r.json().then((d) => ({ status: r.status, d }))).catch(() => null)).then((got) => {
    if (!got || got.status !== 200) {
      d3Lang = null;
      return put(box, h("h1", d3("backTitle")), h("p", got ? d3("expired") : u("offline")), h("a.btn.primary", { href: "#try" }, d3("tryTopic")));
    }
    backPage(box, code, got.d);
  });
  return box;
}

function backPage(box, code, d) {
  const l = C.profile() ? C.lang() : d.lang;
  d3Lang = d.languages.includes(l) ? l : "en";
  const T = (v) => (v && typeof v === "object" ? v[d3Lang] || v.en || "" : v ?? "");
  const key = "tryback:" + code;
  const st = () => C.store.get(key, { at: -1, picks: {}, result: d.result });
  const save3 = (s) => C.store.set(key, s);
  if (!C.store.get(key + ":open")) { C.store.set(key + ":open", true); try { C.track?.("try_day3_open", { path: d.pathId }); } catch {} }
  const n = d.cards.length, title = T(d.short) || T(d.title);
  const finishUp = async () => {
    const s = st();
    for (const c of d.cards) gradeBack(d, c, s.picks[c.id] === c.answer);
    const r = await fetch(`/try/recall/${encodeURIComponent(code)}/answers`, { method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify({ picks: s.picks }) })
      .then((x) => x.json()).catch(() => null);
    const kept = d.cards.filter((c) => s.picks[c.id] === c.answer).length;
    s.result = { kept: r?.kept ?? kept, of: r?.of ?? n }; save3(s);
    if (!r?.again) try { C.track?.("try_day3_done", { path: d.pathId, kept: s.result.kept, of: s.result.of }); } catch {}
    drawB();
  };
  const drawB = () => {
    const s = st();
    document.documentElement.lang = d3Lang;
    if (s.result) return put(box, resultView(d, s.result, title));
    if (s.at < 0) return put(box, h("h1", { tabindex: "-1" }, d3("backTitle")),
      h("p", d3("backLead", title, n, dayName(d.madeOn, true))),
      h("button.primary", { onclick: () => { s.at = 0; save3(s); drawB(); } }, d3("start") + " →"));
    const c = d.cards[s.at], pick = s.picks[c.id];
    put(box, h("div.small.muted", d3("qOf", s.at + 1, n)),
      h("div.card", h("p", h("strong", T(c.q))),
        c.options.map((o, i) => h("button.opt" + (pick == null ? "" : i === c.answer ? ".right" : i === pick ? ".wrong" : ""),
          { disabled: pick != null, onclick: () => { s.picks[c.id] = i; save3(s); drawB(); } }, T(o))),
        pick != null && h("p.try-why", { role: "status" }, h("strong", (pick === c.answer ? d3("right") : d3("notQuite")) + " "), T(c.why))),
      pick != null && h("button.primary", { onclick: () => { if (s.at + 1 < n) { s.at++; save3(s); drawB(); } else finishUp(); } },
        s.at + 1 < n ? d3("next") + " →" : d3("seeKept")));
  };
  drawB();
}

function resultView(d, r, title) {
  const member = !!C.profile();
  const line = r.kept >= r.of ? d3("keptAll") : r.kept * 2 >= r.of ? d3("keptSome") : d3("keptFew");
  return [
    h("h1", { tabindex: "-1" }, d3("kept", r.kept, r.of)),
    h("p", line), h("p.small.muted", d3("onlyYou")),
    member
      ? h("div.card", h("p", { style: { marginTop: 0 } }, d3("inReview")), h("a.btn.primary", { href: "#review" }, d3("openReview")))
      : h("section.card.try-join-end",
        h("h2", { style: { marginTop: 0 } }, d3("keepTitle")),
        h("p", d3("keepLead", r.of)),
        h("a.btn.primary.try-join-big", { href: "#", onclick: () => {
          const n = Object.keys(C.store.get("reviews", {}) ?? {}).filter((k) => k.startsWith(d.pathId + ":")).length;
          C.store.set("try:joining", { path: d.pathId, title, n, lang: d3Lang, at: Date.now() });
          try { C.track?.("try_day3_join", { path: d.pathId }); } catch {}
        } }, d3("keepBtn")),
        h("p.small.muted", { style: { marginBottom: 0 } }, u("noCard"))),
    h("p", h("a", { href: "#try/" + encodeURIComponent(d.pathId) }, d3("carryOn") + " →")),
  ];
}

/** Into the app's review queue, as the demo's own Keep step does (same ids), so joining on this device keeps them. */
function gradeBack(d, c, ok) {
  const day = C.today(), all = C.store.get("reviews", {}) ?? {}, id = `${d.pathId}:${c.id}`;
  if (all[id]?.f?.last === day) return;
  const q = (l) => (c.q[l] ? { question: c.q[l], options: c.options.map((o) => o[l] ?? o.en), answerIndex: c.answer, explanation: c.why?.[l] ?? c.why?.en ?? "" } : null);
  all[id] = { q: { id, topic: d.title.en, en: q("en"), hi: d.languages.includes("hi") ? q("hi") : null }, f: F.review(all[id]?.f ?? null, ok ? F.GOOD : F.AGAIN, day) };
  C.store.set("reviews", all);
}

function injectStyles() {
  if (document.getElementById("try-css")) return;
  document.head.append(h("style", { id: "try-css" }, `
.try { max-width: 760px; padding-bottom: 84px; }
.try h1 { margin-top: 6px; }
.try h1:focus { outline: none; }
.try-headline { font-size: clamp(26px, 6vw, 36px); line-height: 1.15; }
.try-draft { font-size: 12px; padding: 4px 10px; border-radius: 8px; background: #fff4e5; color: #7a3e00; margin-bottom: 6px; }
.try-bar { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; min-height: 44px; border-bottom: 1px solid var(--line, #0001); margin-bottom: 8px; }
.try-bar > a { font-size: 14px; margin-right: auto; }
.try-stages { display: flex; gap: 4px; list-style: none; margin: 0; padding: 0; font-size: 12px; }
.try-stages li { padding: 2px 8px; border-radius: 999px; color: var(--muted, #666); }
.try-stages li.past { color: inherit; }
.try-stages li.on { background: var(--brand, #9a4b0b); color: #fff; font-weight: 600; }
.try-lang { display: flex; gap: 4px; }
.try-lang .chip { min-width: 40px; min-height: 36px; }
.try-routes { display: grid; gap: 10px; margin: 16px 0 6px; }
.try-route { display: grid; gap: 2px; text-align: left; padding: 12px 16px; width: 100%; }
.try-start-go { width: 100%; min-height: 52px; font-size: 18px; font-weight: 700; }
.try-alt { justify-self: center; background: none; border: 0; padding: 6px 4px; min-height: 0; color: var(--brand, #C4772A); text-decoration: underline; font-size: 14px; font-weight: 400; cursor: pointer; }
.try-inside { margin-top: 14px; }
.try-meta { margin: -4px 0 10px; }
.try-reader p { line-height: 1.7; margin: 0 0 1em; }
.try :lang(hi) p, .try:lang(hi) p, .try [lang="hi"] p, .try [lang="hi"] li { line-height: 1.85; }
.try-remember { font-size: 15px; }
.try-reread { margin-top: 14px; }
.try-chart { margin: 8px 0 18px; }
.try-bars { display: grid; gap: 6px; margin-top: 8px; }
.try-barrow { display: grid; grid-template-columns: 7.5em 1fr 3em; align-items: center; gap: 8px; padding: 4px 0; cursor: default; }
.try-track { position: relative; height: 10px; border-left: 1px solid var(--muted, #8888); }
.try-track i { position: absolute; left: 0; top: 0; bottom: 0; border-radius: 0 4px 4px 0; background: var(--try-bar); }
.try { --try-bar: #9A4E0E; }
@media (prefers-color-scheme: dark) { :root:not([data-theme="light"]) .try { --try-bar: #C4772A; } }
:root[data-theme="dark"] .try { --try-bar: #C4772A; }
.try-barrow:hover .try-track i, .try-barrow:focus .try-track i { filter: brightness(1.15); }
.try-val { text-align: right; font-variant-numeric: tabular-nums; }
.try-tip { min-height: 1.4em; font-size: 13px; }
.try-sure .row { flex-wrap: wrap; }
.try-stem { white-space: pre-line; font-weight: 600; }
.try-opts { display: grid; gap: 8px; }
.try .opt { text-align: left; width: 100%; }
.try .opt:disabled { opacity: 1; cursor: default; color: inherit; }
.try .opt.right { font-weight: 600; border-width: 2px; }
.try .opt.dim { opacity: .72; }
.try-flag { font-size: 13px; font-weight: 700; white-space: nowrap; }
.try-letter { opacity: .7; }
.try-why { margin-top: 10px; }
.try-sure { margin: 6px 0 10px; }
.try-sure .row { margin-top: 6px; }
.try-pool { min-height: 40px; }
.try-buckets { display: grid; gap: 10px; grid-template-columns: repeat(auto-fit, minmax(190px, 1fr)); margin-top: 10px; }
.try-bucket ul { list-style: none; padding: 0; margin: 8px 0 0; }
.try-bucket li { padding: 6px 0; border-top: 1px solid var(--line, #0001); display: flex; justify-content: space-between; align-items: center; }
.try-bucket-head { width: 100%; font-weight: 700; }
.try-bucket-head:disabled { opacity: 1; background: var(--soft, #f4f1ea); color: inherit; }
.try-sorted { list-style: none; padding: 0; }
.try-sorted li { padding: 8px 0; border-top: 1px solid var(--line, #0001); }
.try-sorted li.no { border-left: 3px solid #b42318; padding-left: 8px; }
.try-ticks { list-style: none; padding: 0; }
.try-ticks li { margin: 8px 0; }
.try-ticks input { margin-right: 6px; }
.try-pick { display: block; width: 100%; text-align: left; margin-bottom: 10px; }
.try-cards li { margin: 6px 0; }
.try-door { display: grid; grid-template-columns: 1fr auto; grid-template-rows: auto auto; gap: 2px 10px; width: 100%; text-align: left; margin: 12px 0 0; }
.try-door > span:last-child { grid-row: 1 / 3; grid-column: 2; align-self: center; font-size: 20px; }
.try-mine-plan { white-space: pre-wrap; font: inherit; font-size: 14px; }
.try-join { display: flex; gap: 12px; align-items: center; justify-content: space-between; flex-wrap: wrap; margin-top: 18px; padding: 12px 14px; border: 1px solid var(--brand, #C4772A); border-radius: 12px; background: var(--soft, #f4f1ea); }
.try-join > div { flex: 1 1 240px; }
.try-featured { border-color: var(--brand, #C4772A); border-width: 2px; }
.try-start { display: inline-block; margin-bottom: 6px; background: var(--brand, #C4772A); color: #fff; border-radius: 999px; padding: 2px 10px; font-size: 12px; font-weight: 700; }
.try-flex-grid { display: grid; gap: 16px; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); align-items: start; }
.try-flex .try-video-tap { display: grid; gap: 6px; text-align: left; width: 100%; }
.try-flex .try-video-tap img, .try-flex video { display: block; width: 100%; max-width: 320px; border-radius: 12px; background: #000; }
@media (max-width: 600px) {
  .try-flex-grid > :last-child { order: -1; }
  .try-flex .try-video-tap img, .try-flex video { max-height: 44vh; width: auto; max-width: 100%; object-fit: cover; }
}
.try-join-end { border: 2px solid var(--brand, #C4772A); }
.try-day3 { border: 1px dashed var(--brand, #C4772A); }
.try-day3 form { margin: 0; }
.try-join-big { display: inline-block; font-size: 17px; padding: 12px 22px; }
.try-survey-fold { margin-top: 18px; }
.try-survey-fold > summary { font-weight: 600; cursor: pointer; padding: 8px 0; }
.try-nav { position: sticky; bottom: 0; display: flex; justify-content: space-between; gap: 10px; padding: 10px 0; margin-top: 18px; background: var(--bg, #f5f3ee); border-top: 1px solid var(--line, #0001); z-index: 2; }
.try-nav button { min-height: 48px; min-width: 110px; }
.try textarea { width: 100%; }
@media print { .try-nav, .try-bar { display: none; } }
${P.CSS}
`));
}
