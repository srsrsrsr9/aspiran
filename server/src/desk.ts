import { authorApi } from "./author";
import { contentApi } from "./content";
import { coverage } from "./coverage";
import { caDeskApi } from "./ca";
import { addNote, listNotes } from "./library";
import { AUTO_HOPS, addCandidate, autoChecks, gsOf, nextPick, readVerdict, waitingDrafts } from "./pipeline";
import { type Env, bad, istDay, json } from "./shared";
import { callChat } from "./ai";
import { business } from "./payments";
import { mailOn, sendMail } from "./mail";

import { type Staff, approverName, audit, auditDetail, can, label, recordVersion, requireStaff } from "./staff";
import seedNotes from "../seed/notes.json";

/**
 * The news desk: an editor approves every card before it reaches a pod. English and Hindi are
 * approved separately, by their own editors. Also holds the moderator queue and the notes library.
 */

/**
 * The product rule: three cards a day ("Three cards a day. Not three hundred pages."). The Desk may approve more;
 * only three go out. Briefs published before 14 Nov 2026 kept their 4 to 7 cards and are left as they are.
 */
export const CHAI_CARDS = 3;

interface CandidateRow {
  id: string;
  day: string;
  source_name: string;
  source_url: string;
  title: string;
  source_text: string;
  score: number;
  card_json: string;
  flags: string;
  status: string;
  en_editor: string | null;
  en_checked_on: string | null;
  hi_editor: string | null;
  hi_checked_on: string | null;
  position: number | null;
}

// --- Publishing and rituals -----------------------------------------------------

const paperOf = (r: CandidateRow) => { try { return gsOf(JSON.parse(r.card_json).gsPaper); } catch { return ""; } };

/**
 * The day's three. Cards an editor put in order (a position) come first, in that order. The rest are filled from the
 * approved cards (an editor's approval before the automatic check's), best first, taking a paper the brief doesn't
 * have yet whenever there is one (GS1 first, see pipeline.ts nextPick), so a usual day reads GS3, GS1, GS2 rather than
 * three RBI notices.
 */
export function chooseThree(rows: CandidateRow[], n = CHAI_CARDS): CandidateRow[] {
  const placed = rows.filter((r) => r.position != null).sort((a, b) => (a.position ?? 0) - (b.position ?? 0)).slice(0, n);
  const rest = rows.filter((r) => r.position == null)
    .sort((a, b) => Number(a.status === "auto") - Number(b.status === "auto") || b.score - a.score);
  const out = [...placed];
  const papers = new Set(out.map(paperOf));
  while (out.length < n && rest.length) {
    const [r] = rest.splice(nextPick(rest, papers, paperOf), 1);
    out.push(r);
    papers.add(paperOf(r));
  }
  return out;
}

/** Builds the day's brief from approved cards. A card needs English approval; Hindi ships only if approved. */
export async function publish(env: Env, day = istDay()) {
  const { results: all } = await env.DB.prepare(
    `SELECT * FROM candidates WHERE day = ? AND ((status = 'approved' AND en_editor IS NOT NULL) OR status = 'auto')`,
  ).bind(day).all<CandidateRow>();
  const results = chooseThree(all);
  if (!results.length) return { published: false, reason: "No approved cards for " + day };
  const items = results.map((r) => {
    const card = JSON.parse(r.card_json);
    if (r.status === "auto") {
      // Sent out by the automatic check (autoPick): no editor's name goes on it, so the apps show
      // "Not yet checked by an editor" on the card, in English and in Hindi.
      card.auto = true;
      delete card.checkedBy; delete card.checkedOn;
      if (card.hi) { delete card.hi.checkedBy; delete card.hi.checkedOn; }
    } else {
      card.checkedBy = r.en_editor;
      card.checkedOn = r.en_checked_on;
      if (card.hi && r.hi_editor) {
        card.hi.checkedBy = r.hi_editor;
        card.hi.checkedOn = r.hi_checked_on;
      } else {
        delete card.hi;
      }
    }
    if (card.tone !== "light") delete card.chotu;
    return card;
  });
  const brief = { date: day, sample: false, items };
  await env.DB.prepare("INSERT OR REPLACE INTO briefs (day, json, published_at) VALUES (?, ?, ?)")
    .bind(day, JSON.stringify(brief), new Date().toISOString()).run();
  return { published: true, cards: items.length };
}

/** How many cards the automatic Chai sends out on a day when no editor has been in: the day's three. */
const AUTO_CARDS = CHAI_CARDS;

/** On a quiet day the automatic Chai may use unused drafts this many days old, and asks the checker about at most this many. */
const LEFTOVER_DAYS = 3, LEFTOVER_CHECKS = 6;
const daysBefore = (day: string, n: number) => new Date(Date.parse(day + "T00:00:00Z") - n * 864e5).toISOString().slice(0, 10);

const AUTO_CHECK = (card: any, source: string, older?: { from: string; today: string }) => `You are a strict fact checker for a study app for India's UPSC exam.
Below is a news SOURCE and a short CARD written from it. Decide whether the card may be sent to students with no human check.

Say "pass" only if ALL of these hold:
- Every fact, number, date, name and claim in the card is stated in the source. Nothing is added or guessed.
- The card is neutral: no opinion, no praise or blame of a party, leader, religion, caste, community or region.
- The story is not about deaths, disasters, violence, crime against a person, a court case about an individual, or anything a reader could find upsetting.
- The quiz question (if any) has exactly one correct option, and the source supports it.
${older ? `- The story was collected on ${older.from} and would be sent out on ${older.today}. It must still read correctly on ${older.today}: fail it if it announces an event, auction, deadline or notice whose date has passed, or uses words like "today" or "tomorrow" that are no longer true.
` : ""}
Reply with JSON only: {"verdict": "pass" | "fail", "reason": "one short sentence"}

SOURCE:
${source.slice(0, 6000)}

CARD:
${JSON.stringify({ headline: card.headline, summary: card.summary, whyForUpsc: card.whyForUpsc, examCorner: card.examCorner }).slice(0, 4000)}`;

/**
 * The automatic Chai (flag chai_auto, off unless the owner switches it on): at 07:00 IST, if fewer than AUTO_CARDS
 * cards have an editor's approval for the day, the best remaining drafts go out on their own: the best draft, then a
 * paper the day doesn't have yet (GS1 first, then GS2, GS3; pipeline.ts nextPick), then the best of the rest. If a GS1
 * draft fails a check the next GS1 draft is tried before the slot goes to another paper. A draft qualifies only
 * if the pipeline's own checks raised no flag, its tone is light, neutral or serious (tragic always waits for a person;
 * the owner let serious stories go out on their own on 7 Dec 2026, and a serious card never carries a joke), and a second model from a different family reads the card against its source and passes it. These rows get
 * status 'auto', never an editor's name, so every app shows them as "Not yet checked by an editor". An editor can
 * still approve or reject any of them in the Desk afterwards and publish again.
 */
/** Tones the automatic Chai may send (owner, 7 Dec 2026: serious too; tragic always waits for a person). */
export const AUTO_TONES = ["light", "neutral", "serious"];
/** The keyword check's note that it raised a card to serious: only a tone note, so it no longer holds a draft back. */
const TONE_NOTE = "Tone raised to serious by keyword check";
const TONE_NOTE_FLAGS = JSON.stringify([TONE_NOTE]);

export async function autoPick(env: Env, day = istDay(), now = new Date(), ask: typeof callChat = callChat, polish: typeof callChat | null = ask === callChat ? callChat : null) {
  const { results } = await env.DB.prepare("SELECT * FROM candidates WHERE day = ? AND status IN ('draft', 'approved', 'auto') ORDER BY score DESC").bind(day).all<CandidateRow>();
  const ready = results.filter((r) => (r.status === "approved" && r.en_editor) || r.status === "auto");
  let have = ready.length;
  const papers = new Set(ready.map(paperOf));
  let queue = results.filter((r) => r.status === "draft" && r.card_json);
  // The most important stories first (Pooja, 11 Dec 2026: "pick the most important and latest ones"): a model rates
  // the day's drafts; the paper spread then works only among the best-rated, so a minor GS1 story no longer takes a
  // place from a big one. Without an answer the order stays as it was (keyword score).
  if (polish && have < AUTO_CARDS && queue.length > AUTO_CARDS - have) queue = await byImportance(env, queue, polish);
  const picked: string[] = [], held: string[] = [], reused: string[] = [];
  let unchecked = "";
  // Why each of today's drafts waited, counted, for the log and the owner's email ("3 serious tone, 2 Number not in source").
  const why: Record<string, number> = {};
  const hold = (k: string) => { why[k] = (why[k] ?? 0) + 1; };
  while (have < AUTO_CARDS && queue.length) {
    const [r] = queue.splice(pickImportant(queue, papers), 1);
    let card: any; let flagged: unknown[] = [];
    try { card = JSON.parse(r.card_json); flagged = JSON.parse(r.flags || "[]").filter((f: unknown) => f !== TONE_NOTE); } catch { continue; }
    // A draft the second check already turned down stays down (it isn't asked about again each hour).
    // Every card that goes out on its own names and links its source, shown under it in every app (owner, 7 Dec 2026).
    if (flagged.length || !card.summary || !card.headline || !AUTO_TONES.includes(card.tone) || !hasSource(card)) {
      held.push(r.title);
      hold(flagged.length ? heldReason(flagged[0]) : !card.summary || !card.headline ? "no summary" : !hasSource(card) ? "no source link" : `${card.tone} tone`);
      continue;
    }
    let verdict: { pass: boolean; reason: string };
    try {
      const out = await ask(env, "guard", [{ role: "user", content: AUTO_CHECK(card, r.source_text) }], AUTO_HOPS);
      verdict = readVerdict(out.text);
    } catch (e) {
      // No checker answered: no auto card, and no point asking again for the rest of the queue in this run.
      held.push(r.title, ...queue.map((q) => q.title));
      hold("second check could not run");
      unchecked = String(e instanceof Error ? e.message : e).slice(0, 120);
      break;
    }
    if (!verdict.pass) {
      held.push(r.title);
      hold("Second check");
      await env.DB.prepare("UPDATE candidates SET flags = ? WHERE id = ? AND status = 'draft'")
        .bind(JSON.stringify([`Second check: ${verdict.reason || "did not pass"}`.slice(0, 200)]), r.id).run();
      continue;
    }
    // Hindi spelling and grammar read once more by a stronger model (Pooja, 11 Dec 2026: "रिजव", "करदि" in posts).
    const fixed = polish ? await polishHindi(env, card, polish) : null;
    if (fixed) await env.DB.prepare("UPDATE candidates SET status = 'auto', card_json = ? WHERE id = ? AND status = 'draft'").bind(JSON.stringify(fixed), r.id).run();
    else await env.DB.prepare("UPDATE candidates SET status = 'auto' WHERE id = ? AND status = 'draft'").bind(r.id).run();
    picked.push(card.headline); have++;
    papers.add(paperOf(r));
  }
  // A quiet day: the feeds had too little. Unused drafts of the last LEFTOVER_DAYS days fill the gap, through the same
  // two checks (no flag, not tragic, a pass from the second model) plus "does it still read right today". A
  // tragic or flagged draft is never taken: it keeps waiting for a person. Today's own stories come first, so this
  // waits while they're still being drafted, or the feeds may yet be read, until 10:00 IST.
  const late = new Date(now.getTime() + 5.5 * 3600e3).getUTCHours() >= 10;
  const settled = async () => results.length > 0 && !(await waitingDrafts(env, day)).length;
  if (have < AUTO_CARDS && !unchecked && (late || (await settled()))) {
    const old = await env.DB.prepare(
      `SELECT * FROM candidates c WHERE day >= ? AND day < ? AND status = 'draft' AND flags IN ('[]', ?) AND source_text != ''
         AND json_extract(card_json, '$.tone') IN ('light', 'neutral', 'serious')
         AND NOT EXISTS (SELECT 1 FROM candidates u WHERE u.id != c.id AND u.status IN ('auto', 'approved', 'rejected') AND (u.source_url = c.source_url OR u.title = c.title))
       ORDER BY day DESC, score DESC`,
    ).bind(daysBefore(day, LEFTOVER_DAYS), day, TONE_NOTE_FLAGS).all<CandidateRow>();
    const rest = old.results;
    for (let checks = 0; have < AUTO_CARDS && rest.length && checks < LEFTOVER_CHECKS;) {
      const [r] = rest.splice(nextPick(rest, papers, paperOf), 1);
      let card: any;
      try { card = JSON.parse(r.card_json); } catch { continue; }
      if (!card.summary || !card.headline || !hasSource(card)) continue;
      let verdict: { pass: boolean; reason: string };
      checks++;
      try {
        verdict = readVerdict((await ask(env, "guard", [{ role: "user", content: AUTO_CHECK(card, r.source_text, { from: r.day, today: day }) }], AUTO_HOPS)).text);
      } catch (e) {
        unchecked = String(e instanceof Error ? e.message : e).slice(0, 120);
        break;
      }
      if (!verdict.pass) {
        await env.DB.prepare("UPDATE candidates SET flags = ? WHERE id = ? AND status = 'draft'")
          .bind(JSON.stringify([`Second check: ${verdict.reason || "did not pass"}`.slice(0, 200)]), r.id).run();
        continue;
      }
      // It moves to today, so it can't go out twice. An editor who touched it meanwhile keeps it.
      const moved = await env.DB.prepare("UPDATE candidates SET status = 'auto', day = ?, position = NULL WHERE id = ? AND status = 'draft' AND flags IN ('[]', ?) AND day = ? AND card_json = ?")
        .bind(day, r.id, TONE_NOTE_FLAGS, r.day, r.card_json).run();
      if (!moved.meta.changes) continue;
      picked.push(card.headline); reused.push(card.headline); have++;
      papers.add(paperOf(r));
    }
  }
  return { picked, held: held.length, ...(Object.keys(why).length ? { why } : {}), ...(reused.length ? { reused } : {}), ...(unchecked ? { unchecked } : {}) };
}

/** Ratings 1-5 from byImportance, by candidate id; stories with none count as 3. */
const importance = new WeakMap<object, number>();
/** The next draft to try: the paper spread (nextPick), but only among the best-rated stories still in the queue. */
function pickImportant(queue: CandidateRow[], papers: Set<string>): number {
  const rate = (r: CandidateRow) => importance.get(r) ?? 3;
  const top = Math.max(...queue.map(rate));
  const pool = queue.filter((r) => rate(r) >= Math.max(top - 1, Math.min(top, 3)));
  return queue.indexOf(pool[nextPick(pool, papers, paperOf)]);
}

const RANK = (rows: { id: string; headline: string; summary: string }[]) => `You pick the day's current-affairs stories for students preparing for India's UPSC civil services exam.
Rate each story from 1 to 5 for how much an aspirant needs to know it today.
5: a major national decision, law, Supreme Court or constitutional matter, RBI or economy-wide move, India's foreign relations, a big international event, a flagship scheme or report that exams ask about.
3: useful background on a syllabus topic.
1: minor, routine or local news, one company's business, a picture or curiosity, or old news.
Prefer new developments over follow-ups. Reply with JSON only: {"ratings": {"<id>": <1-5>, ...}}

STORIES:
${rows.map((r) => `${r.id}: ${r.headline}. ${String(r.summary).slice(0, 220)}`).join("\n")}`;

export async function byImportance(env: Env, queue: CandidateRow[], ask: typeof callChat): Promise<CandidateRow[]> {
  const rows = queue.slice(0, 15).map((r) => { try { const c = JSON.parse(r.card_json); return { id: r.id, headline: String(c.headline ?? r.title), summary: String(c.summary ?? "") }; } catch { return { id: r.id, headline: r.title, summary: "" }; } });
  try {
    const out = await ask(env, "guard", [{ role: "user", content: RANK(rows) }], AUTO_HOPS);
    const m = out.text.match(/\{[\s\S]*\}/);
    const got = m ? JSON.parse(m[0]).ratings : null;
    if (!got || typeof got !== "object") return queue;
    for (const r of queue) { const n = Number(got[r.id]); if (n >= 1 && n <= 5) importance.set(r, n); }
    return [...queue].sort((a, b) => (importance.get(b) ?? 3) - (importance.get(a) ?? 3));
  } catch { return queue; }
}

const HINDI_FIX = (hi: any) => `Below is a short current-affairs card in Hindi for UPSC students. Correct its Hindi: spelling (मात्रा, नुक़्ता, अनुस्वार, हलंत), joined or broken words, grammar and gender agreement, and any unnatural word-for-word translation, so it reads like a good Hindi news app in simple everyday Hindi (Devanagari): the words people say, not office Hindi (शुरू not प्रारंभ, मदद not सहायता, के लिए not हेतु, और not एवं/तथा, हर not प्रत्येक, ज़रूरी not आवश्यक, सवाल not प्रश्न), short sentences. Keep exact exam terms (अनुच्छेद, संघवाद, मौलिक अधिकार).
Examples of fixes: "रिजव बैंक" -> "रिज़र्व बैंक", "जारी करदि है" -> "जारी कर दी है", "उपदेश" (for guidelines) -> "दिशा-निर्देश".
Do not add, drop or change any fact, number, date or name. Keep English acronyms (RBI, GDP, ISRO) and Article numbers as they are. Keep every list the same length.
Reply with JSON only, the same keys as the input.

${JSON.stringify(hi)}`;

/** The card with its Hindi corrected, or null (nothing to fix, no answer, or an answer that changed a number). */
export async function polishHindi(env: Env, card: any, ask: typeof callChat): Promise<any | null> {
  const h = card?.hi;
  if (!h?.headline) return null;
  const mcq = h.mcq ? { question: h.mcq.question, options: h.mcq.options, explanation: h.mcq.explanation } : null;
  const input: any = { headline: h.headline, summary: h.summary, glossary: h.glossary ?? [], whyForUpsc: h.whyForUpsc ?? [], keyFacts: h.keyFacts ?? [], ...(mcq ? { mcq } : {}), ...(h.mainsPrompt ? { mainsPrompt: h.mainsPrompt } : {}) };
  try {
    const out = await ask(env, "guard", [{ role: "user", content: HINDI_FIX(input) }], AUTO_HOPS);
    const m = out.text.match(/\{[\s\S]*\}/);
    const got = m ? JSON.parse(m[0]) : null;
    if (!got || typeof got.headline !== "string" || typeof got.summary !== "string") return null;
    const digits = (v: unknown) => (JSON.stringify(v).match(/\d+/g) ?? []).sort().join(",");
    if (digits(input) !== digits(got)) return null; // a number changed: keep the original
    const sameLen = (k: string) => !Array.isArray(input[k]) || (Array.isArray(got[k]) && got[k].length === input[k].length && got[k].every((x: unknown) => typeof x === "string"));
    if (!["glossary", "whyForUpsc", "keyFacts"].every(sameLen)) return null;
    if (mcq && !(got.mcq && typeof got.mcq.question === "string" && Array.isArray(got.mcq.options) && got.mcq.options.length === 4)) return null;
    const len = JSON.stringify(got).length / JSON.stringify(input).length;
    if (len < 0.7 || len > 1.4) return null;
    const hi = { ...h, headline: got.headline, summary: got.summary, glossary: got.glossary, whyForUpsc: got.whyForUpsc, keyFacts: got.keyFacts,
      ...(mcq ? { mcq: { ...h.mcq, question: got.mcq.question, options: got.mcq.options.map(String), explanation: String(got.mcq.explanation ?? h.mcq.explanation ?? "") } } : {}),
      ...(h.mainsPrompt && typeof got.mainsPrompt === "string" ? { mainsPrompt: got.mainsPrompt } : {}) };
    return JSON.stringify(hi) === JSON.stringify(h) ? null : { ...card, hi };
  } catch { return null; }
}

/** The card names its source with a link: the apps show it under every card. */
const hasSource = (card: any) => Array.isArray(card.sources) && card.sources.some((s: any) => s?.name && /^https?:\/\//.test(s?.url ?? ""));

/** A flag's kind, without its detail: "Number not in source: 12" counts as "Number not in source". */
export const heldReason = (flag: unknown) => String(flag).split(/[:(]/)[0].trim().slice(0, 60) || "flagged";

/** "3 serious tone, 2 Number not in source": the reasons, most common first. */
export const whyLine = (why: Record<string, number>) =>
  Object.entries(why).sort((a, b) => b[1] - a[1]).map(([k, n]) => `${n} ${k}`).join(", ");


/** Tells the owner by email what went out, so nobody has to open the Desk to know. Quietly skipped if mail is off. */
export async function chaiDigest(env: Env, day: string, auto: { picked: string[]; held: number; why?: Record<string, number>; reused?: string[]; unchecked?: string } | null, result: { published: boolean; cards?: number; reason?: string }) {
  const to = (await business(env)).email;
  if (!mailOn(env) || !/^\S+@\S+\.\S+$/.test(to)) return;
  const base = (env.PUBLIC_BASE_URL || "").replace(/\/$/, "");
  const lines = result.published
    ? [`Today's Chai (${day}) is out: ${result.cards} card${result.cards === 1 ? "" : "s"}.`,
       ...(auto?.picked.length ? ["", "Sent by the automatic check (shown in the app as not yet checked by an editor):", ...auto.picked.map((t) => "- " + t)] : []),
       ...(auto?.reused?.length ? ["", "A quiet news day: these came from unused stories of the last three days:", ...auto.reused.map((t) => "- " + t)] : []),
       ...(auto?.held ? ["", `${auto.held} more draft${auto.held === 1 ? " is" : "s are"} waiting for a person in the Desk.`] : [])]
    : [`No Chai went out today (${day}). ${result.reason ?? ""}`, auto ? "The automatic check found no draft it could pass on its own." : "The automatic Chai is switched off (Admin, Flags, chai_auto)."];
  if (auto?.why) lines.push("", `Why drafts waited: ${whyLine(auto.why)}.`);
  if (auto && !result.published && !auto.held && !auto.picked.length) lines.push("", "There were no drafts at all: the feeds had no new stories today.");
  if (auto?.unchecked) lines.push("", `The second check could not run: ${auto.unchecked}`);
  await sendMail(env, { to, subject: result.published ? `Chai out: ${result.cards} cards, ${day}` : `No Chai today, ${day}`, text: [...lines, "", `Desk: ${base.replace("//app.", "//admin.")}/desk`].join("\n") });
}

export type Ritual = "chai" | "quiz" | "mains" | "close";

export async function ritualText(env: Env, kind: Ritual): Promise<string | null> {
  const day = istDay();
  const row = await env.DB.prepare("SELECT json FROM briefs WHERE day = ?").bind(day).first<{ json: string }>();
  const brief = row ? JSON.parse(row.json) : null;
  switch (kind) {
    case "chai":
      return brief ? `Today's Chai is up ☕ ${brief.items.length} card${brief.items.length === 1 ? "" : "s"}, about ${Math.max(5, brief.items.length + 2)} minutes.` : null;
    case "quiz":
      return "Quiz o'clock. 5 Prelims questions are waiting in Practice, about 5 minutes.";
    case "mains": {
      const prompt = brief?.items.find((i: any) => i.examCorner?.mainsPrompt)?.examCorner.mainsPrompt;
      return prompt ? `Today's Mains question: ${prompt}` : "Today's Mains question is in Practice. One answer, 150 words.";
    }
    case "close":
      return "Close the day: one line on what you did today. Your mood stays on your phone.";
  }
}

/**
 * Chotu's ritual posts go through each pod's host gate (pod.ts): at most 2 Chotu posts a day, none from
 * 23:30 to 07:00 IST. Returns how many pods actually got the post.
 */
export async function postRitual(env: Env, kind: Ritual) {
  const text = await ritualText(env, kind);
  if (!text) return 0;
  const { results } = await env.DB.prepare("SELECT id FROM pods WHERE size > 0 AND merged_into IS NULL").all<{ id: string }>().catch(() => env.DB.prepare("SELECT id FROM pods").all<{ id: string }>());
  let n = 0;
  for (const { id } of results) {
    const stub = env.POD.get(env.POD.idFromName(id));
    const res = await stub.fetch(`https://pod/host?pod=${encodeURIComponent(id)}`, { method: "POST", body: JSON.stringify({ slot: kind, text }) });
    if (res.ok && (await res.json<{ posted: boolean }>()).posted) n++;
  }
  return n;
}

// --- API --------------------------------------------------------------------------

/** Every desk change is written to the audit log with who made it. */
export async function deskApi(req: Request, env: Env, path: string): Promise<Response> {
  const s = await requireStaff(req, env, "content");
  if (s instanceof Response) return s;
  const peek = req.method === "POST" ? await req.clone().json().catch(() => null) : null;
  const res = await deskInner(req, env, path, s);
  if (req.method !== "GET" && res.ok) await audit(env, s, `desk: ${req.method} ${path}`, path, auditDetail(peek));
  return res;
}

async function deskInner(req: Request, env: Env, path: string, s: Staff): Promise<Response> {
  if (path === "coverage" && req.method === "GET") return json(await coverage(env));
  // Content packs, the library and hand-written cards read their own bodies (some are file uploads).
  const content = (await authorApi(req, env, path, s)) ?? (await caDeskApi(req, env, path, s)) ?? (await contentApi(req, env, path, s));
  if (content) return content;
  const url = new URL(req.url);
  const body = req.method === "POST" ? await req.json<any>().catch(() => ({})) : {};
  const editor = approverName(s, body.editor);
  const who = label(s);
  const now = istDay();

  if (path === "queue" && req.method === "GET") {
    const day = url.searchParams.get("day") ?? now;
    const { results } = await env.DB.prepare("SELECT * FROM candidates WHERE day = ? ORDER BY status = 'rejected', COALESCE(position, 999), score DESC").bind(day).all<CandidateRow>();
    const brief = await env.DB.prepare("SELECT published_at FROM briefs WHERE day = ?").bind(day).first<{ published_at: string }>();
    return json({
      day,
      publishedAt: brief?.published_at ?? null,
      candidates: results.map((r) => ({ ...r, card: JSON.parse(r.card_json), flags: JSON.parse(r.flags), card_json: undefined, source_text: r.source_text.slice(0, 3000) })),
    });
  }

  if (path === "stories" && req.method === "POST") {
    // An editor adds a story by hand, e.g. from a newspaper: our own summary, their link.
    if (!body.title || !body.sourceUrl) return bad("title and sourceUrl are required");
    // day: queue it for a coming morning (a week's stories sent in one go, scripts/import-chai.mjs); today if left out.
    const day = /^\d{4}-\d{2}-\d{2}$/.test(String(body.day ?? "")) ? String(body.day) : now;
    const ahead = (Date.parse(day) - Date.parse(now)) / 86400_000;
    if (ahead < 0 || ahead > 21) return bad("day must be today or within the next three weeks");
    if (await env.DB.prepare("SELECT 1 FROM candidates WHERE day = ? AND source_url = ?").bind(day, String(body.sourceUrl)).first()) return json({ id: null, duplicate: true });
    const id = await addCandidate(env, { title: String(body.title), sourceName: String(body.sourceName || "Editor"), sourceUrl: String(body.sourceUrl), text: String(body.text ?? "").slice(0, 12000) }, day);
    return json({ id, day });
  }

  const card = path.match(/^cards\/([\w-]+)(?:\/(\w[\w-]*))?$/);
  if (card && req.method === "POST") {
    const [, id, action] = card;
    const row = await env.DB.prepare("SELECT * FROM candidates WHERE id = ?").bind(id).first<CandidateRow>();
    if (!row) return bad("No such card", 404);
    const c = JSON.parse(row.card_json);
    switch (action ?? "edit") {
      case "edit": {
        // Any edit clears both approvals, so nothing changes after an editor signed it off.
        const next = { ...body.card, id, sources: c.sources, checkedBy: null, checkedOn: null };
        if (next.tone !== "light") next.chotu = null;
        if (next.hi && next.tone !== "light") next.hi.chotu = null;
        const flags = autoChecks(next, row.source_text);
        await env.DB.prepare("UPDATE candidates SET card_json = ?, flags = ?, en_editor = NULL, en_checked_on = NULL, hi_editor = NULL, hi_checked_on = NULL WHERE id = ?")
          .bind(JSON.stringify(next), JSON.stringify(flags), id).run();
        await recordVersion(env, "card", id, JSON.stringify(next), "edit", who);
        return json({ ok: true, flags });
      }
      case "approve": {
        if (!editor) return bad("Add your name first; it shows on the card.");
        const lang = body.lang === "hi" ? "hi" : "en";
        if (!can(s, `approve:${lang}`)) return bad(lang === "hi" ? "Only a Hindi editor can approve the Hindi." : "Only an editor can approve the English.", 403);
        if (lang === "hi" && !c.hi) return bad("This card has no Hindi version yet.");
        if (lang === "en" && !c.summary) return bad("Write a summary before approving.");
        await env.DB.prepare(`UPDATE candidates SET status = 'approved', ${lang}_editor = ?, ${lang}_checked_on = ? WHERE id = ?`)
          .bind(editor, now, id).run();
        await recordVersion(env, "card", id, row.card_json, `approve ${lang} (${editor})`, who);
        // Approved cards grow the context library.
        if (lang === "en" && c.examCorner?.keyFacts?.length) {
          await addNote(env, { id: `card-${id}`, kind: "card", title: c.headline, body: [c.summary, ...c.examCorner.keyFacts].join(" "), source: c.sources?.[0]?.url });
        }
        return json({ ok: true });
      }
      case "unapprove":
        await env.DB.prepare("UPDATE candidates SET en_editor = NULL, en_checked_on = NULL, hi_editor = NULL, hi_checked_on = NULL, status = 'draft' WHERE id = ?").bind(id).run();
        await recordVersion(env, "card", id, row.card_json, "unapprove", who);
        return json({ ok: true });
      case "reject":
        await env.DB.prepare("UPDATE candidates SET status = 'rejected' WHERE id = ?").bind(id).run();
        await recordVersion(env, "card", id, row.card_json, "reject", who);
        return json({ ok: true });
      case "strip-joke":
        c.chotu = null;
        if (c.hi) c.hi.chotu = null;
        await env.DB.prepare("UPDATE candidates SET card_json = ? WHERE id = ?").bind(JSON.stringify(c), id).run();
        await recordVersion(env, "card", id, JSON.stringify(c), "remove joke", who);
        return json({ ok: true });
      case "mains-value":
        // About 1 in 5 cards: the apps add one quiet "worth keeping for GS2" line to these only. A mark, not an edit,
        // so the approvals stay.
        c.highValue = !c.highValue;
        await env.DB.prepare("UPDATE candidates SET card_json = ? WHERE id = ?").bind(JSON.stringify(c), id).run();
        await recordVersion(env, "card", id, JSON.stringify(c), c.highValue ? "high value for Mains" : "not high value", who);
        return json({ ok: true, highValue: c.highValue });
      case "position":
        await env.DB.prepare("UPDATE candidates SET position = ? WHERE id = ?").bind(Number(body.position) || null, id).run();
        return json({ ok: true });
    }
    return bad("Unknown action");
  }

  if (["publish", "pipeline", "ritual"].includes(path) && !can(s, "publish")) return bad("Only an editor can publish.", 403);
  if (path === "publish" && req.method === "POST") {
    const result = await publish(env, body.day ?? now);
    if (result.published) await postRitual(env, "chai");
    return json(result);
  }
  if (path === "pipeline" && req.method === "POST") {
    const { runPipeline } = await import("./pipeline");
    // {fetch: false}: only draft the stories still waiting (queued, or failed once), without reading the feeds again.
    return json({ log: await runPipeline(env, now, { fetch: body.fetch !== false }) });
  }
  if (path === "ritual" && req.method === "POST") {
    const kind = body.kind as Ritual;
    if (!["chai", "quiz", "mains", "close"].includes(kind)) return bad("kind must be chai, quiz, mains or close");
    return json({ pods: await postRitual(env, kind) });
  }

  if (path === "notes" && req.method === "GET") return json(await listNotes(env));
  if (path === "notes" && req.method === "POST") {
    if (!body.title || !body.body) return bad("title and body are required");
    return json({ id: await addNote(env, { kind: String(body.kind || "concept"), title: String(body.title), body: String(body.body), source: body.source ?? null }) });
  }
  if (path === "notes/seed" && req.method === "POST") {
    for (const n of seedNotes as any[]) await addNote(env, n);
    return json({ added: (seedNotes as any[]).length });
  }
  const note = path.match(/^notes\/([\w-]+)$/);
  if (note && req.method === "DELETE") {
    await env.DB.prepare("DELETE FROM notes WHERE id = ?").bind(note[1]).run();
    return json({ ok: true });
  }
  return bad("Not found", 404);
}

/** Moderator queue: member reports and Guardian distress alerts. */
export async function modApi(req: Request, env: Env, path: string): Promise<Response> {
  const s = await requireStaff(req, env, "moderate");
  if (s instanceof Response) return s;
  const peek = req.method === "POST" ? await req.clone().json().catch(() => null) : null;
  const res = await modInner(req, env, path);
  if (req.method !== "GET" && res.ok) await audit(env, s, `moderation: ${req.method} ${path}`, path, auditDetail(peek));
  return res;
}

async function modInner(req: Request, env: Env, path: string): Promise<Response> {
  if (path === "reports" && req.method === "GET") {
    const { results } = await env.DB.prepare("SELECT * FROM reports WHERE status = 'open' ORDER BY kind = 'distress' DESC, created_at DESC").all();
    return json(results);
  }
  const m = path.match(/^reports\/(\d+)$/);
  if (m && req.method === "POST") {
    const { action } = await req.json<{ action: string }>();
    const row = await env.DB.prepare("SELECT * FROM reports WHERE id = ?").bind(Number(m[1])).first<{ pod_id: string; message_id: string }>();
    if (!row) return bad("No such report", 404);
    if (action === "hide" && row.pod_id !== "chotu") {
      const stub = env.POD.get(env.POD.idFromName(row.pod_id));
      await stub.fetch(`https://pod/hide?pod=${encodeURIComponent(row.pod_id)}`, { method: "POST", body: JSON.stringify({ id: row.message_id }) });
    }
    await env.DB.prepare("UPDATE reports SET status = ? WHERE id = ?").bind(action === "hide" ? "hidden" : "closed", Number(m[1])).run();
    return json({ ok: true });
  }
  // Change a pod's lead (the first member to join leads by default).
  const lead = path.match(/^pods\/([\w-]+)\/lead$/);
  if (lead && req.method === "POST") {
    const { memberId, name } = await req.json<{ memberId: string; name?: string }>();
    const member = await env.DB.prepare("SELECT 1 FROM members WHERE member_id = ? AND pod_id = ?").bind(memberId, lead[1]).first();
    if (!member) return bad("That member isn't in this pod", 404);
    const stub = env.POD.get(env.POD.idFromName(lead[1]));
    await stub.fetch(`https://pod/lead?pod=${encodeURIComponent(lead[1])}`, { method: "POST", body: JSON.stringify({ memberId, name: name ?? "Pod lead" }) });
    await env.DB.prepare("UPDATE pods SET lead_member = ? WHERE id = ?").bind(memberId, lead[1]).run().catch(() => {});
    return json({ ok: true });
  }
  return bad("Not found", 404);
}
