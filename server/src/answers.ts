import { AiBlocked, type Hop, type VisionTurn, callChat } from "./ai";
import { type Env, HELPLINES, bad, distress, json } from "./shared";
import { extraDistress } from "./langs";
import { bump } from "./staff";
import { logEvent } from "./metrics";
import { checkFeedback, checkRewrite, recordFeedback } from "./plus";
import { clip, moved, readFeedback, wordsIn } from "./rubric";
import { LAB_BY_SLUG, labCatalogText } from "./labs-catalog";

/**
 * Answer Studio (sell-first plan, W5): rubric feedback on one Mains answer, from a photo of the handwritten sheet
 * or typed text. POST /answers/evaluate {memberId, question, words: 150 | 250, text?, image?: {mime, data (base64)}, lang?: "hi"}.
 * Hindi-medium answers are marked by the same rubric with the feedback in Hindi (LANG_RULES).
 *
 * Five areas, each with a band against a typical scoring answer (below, at or above) and one fix: the directive
 * word, structure, content coverage, examples and data, and the conclusion. Plus a word count and a model-answer
 * skeleton. The photo is only passed to the model: it is never written to storage or logs.
 *
 * Allowance (plus.ts): 3 a week free, unlimited on Plus. A use is counted only once feedback has been given.
 *
 * Marks Back (4 Dec 2026): each part that fell short also names the one aspiran.in lab that teaches what was missing
 * (checked against labs-catalog.ts), and the reply carries up to 2 multiple-choice checks on the missed facts. Send
 * `rewriteOf: {directive: "below", ...}` (the first review's bands) with the rewritten answer: it is reviewed free,
 * once for each review counted this week (checkRewrite), and the reply adds `moved`: up, same or down per part.
 */

const MAX_IMAGE_B64 = 5_600_000; // about 4 MB of picture
const MAX_TEXT = 6000;
const MIMES = new Set(["image/jpeg", "image/png", "image/webp"]);

/** Vision-capable models, best first. Low temperature: grading should be steady from one try to the next. */
// SubQ Savant goes first (owner, 4 Dec 2026). With no SUBQ_API_KEY on the server it is skipped, so the others carry on.
// Reasoning can't be switched off there; "low" keeps a review near the others' speed. $0.10 in, $0.50 out per million.
const SAVANT: Hop = { provider: "subq", model: "subq-savant-1.4", extra: { temperature: 1, reasoning_effort: "low", max_tokens: 4000 }, timeoutMs: 60_000 };
export const EVAL_HOPS: Hop[] = [
  SAVANT,
  { provider: "google", model: "gemini-3.8-flash", extra: { temperature: 0.2, reasoning_effort: "low", max_tokens: 2400 }, timeoutMs: 40_000 },
  { provider: "nvidia", model: "google/gemma-4-31b-it", extra: { temperature: 0.2, max_tokens: 2400 }, timeoutMs: 40_000 },
  // Groq shut Llama 4 Scout down on 17 Jul 2026 (console.groq.com/docs/deprecations). Qwen 3.8 27B, already Chotu's
  // first choice, reads pictures too, so it is the last vision backup (24 Nov 2026).
  { provider: "groq", model: "qwen/qwen3.8-27b", extra: { temperature: 0.2, reasoning_format: "hidden", max_completion_tokens: 2400 }, timeoutMs: 30_000 },
];

/** Typed answers need no vision, so the fast text model goes first; the vision models follow as fallbacks. */
export const TYPED_EVAL_HOPS: Hop[] = [
  SAVANT,
  { provider: "groq", model: "openai/gpt-oss-120b", extra: { temperature: 0.2, reasoning_effort: "medium", include_reasoning: false, max_completion_tokens: 2400 }, timeoutMs: 30_000 },
  ...EVAL_HOPS.slice(1),
];

/** Hindi-medium answers: the model that reads and writes Hindi best goes first, typed or photographed. */
// Hindi feedback takes about twice the tokens of English: with 1,800 the reply was cut off and couldn't be read (17 Nov 2026).
const HINDI_TYPED_HOP: Hop = { ...TYPED_EVAL_HOPS[1], extra: { ...TYPED_EVAL_HOPS[1].extra, max_completion_tokens: 5000 }, timeoutMs: 45_000 };
export const HINDI_EVAL_HOPS: Hop[] = [SAVANT, EVAL_HOPS[1], HINDI_TYPED_HOP, ...EVAL_HOPS.slice(2)];

const DEVANAGARI = /[\u0900-\u097F]/g;
/** Mostly Devanagari? Then it is a Hindi-medium answer, whatever the app said. */
export const looksHindi = (t: string) => { const letters = t.replace(/[\s\d\p{P}]/gu, ""); return letters.length > 0 && (t.match(DEVANAGARI)?.length ?? 0) > letters.length * 0.4; };

/**
 * The language line. "hi": a Hindi-medium answer, marked as UPSC marks Hindi-medium copies, feedback in Hindi.
 * "auto": a photo from an app that didn't say (older Android builds), so the model follows the sheet's language.
 */
const LANG_RULES = {
  en: "",
  hi: `

This is a Hindi-medium answer. Mark it exactly as a Hindi-medium copy is marked in the real exam: the same five areas, the same standard. Do not mark it down for being in Hindi, for standard Hindi administrative terms, or for an English term written in brackets or in Roman script where that is the usual practice (for example GDP, GST, NITI Aayog). Do mark down unclear Hindi, literal translation that hides the meaning, and wrong Hindi terms for constitutional or economic ideas, and give the correct term in the fix.
Write every "note", every "fix", the whole "skeleton" and the "summary" in simple, standard Hindi in Devanagari script, the way a good Hindi-medium teacher writes in the margin. Keep the JSON keys and the band values ("below", "at", "above") in English exactly as given.`,
  auto: `

If the answer is written in Hindi, treat it as a Hindi-medium answer: mark it by the same standard, never mark it down for being in Hindi, and write every "note", "fix", the "skeleton" and the "summary" in simple Hindi in Devanagari script. Otherwise write them in English. Keep the JSON keys and the band values in English either way.`,
};

const PROMPT = (question: string, words: number, source: string, lang: keyof typeof LANG_RULES = "en") => BASE_PROMPT(question, words, source) + LANG_RULES[lang];

const BASE_PROMPT = (question: string, words: number, source: string, scale = words === 250 ? 1.5 : 1) => `You are an experienced UPSC Civil Services Mains evaluator. Grade one answer to this question, written for a ${words}-word limit:

"${question}"

The answer is ${source}. If it is a photo, read the handwriting carefully; if you can't read part of it, say so in that area's note rather than guessing.

Judge against a typical answer that scores well in the real exam (not a perfect one). For each of the five areas give a band: "below", "at" or "above" that answer, a one-sentence note on what you saw, and ONE specific fix the writer can apply in their next answer.
- directive: did it do what the directive word asks (discuss, critically examine, analyse, comment, explain...)?
- structure: introduction, body that is easy to scan (sub-headings, points, flow), and a link back to the question.
- content: coverage of the main dimensions the question expects; anything important missing.
- examples: examples, data, reports, committees, cases, articles or schemes that back the points.
- conclusion: a balanced, forward-looking ending tied to the question.

Also give each area "marks", halves allowed, out of: directive ${2 * scale}, structure ${1.5 * scale}, content ${3 * scale}, examples ${2 * scale}, conclusion ${1.5 * scale} (${10 * scale} in all). Mark as strictly as the real exam: an average answer gets about 4 to 5 of 10, a typical scoring answer 5 to 6, and 7 is excellent. Keep marks and band consistent.

For each area that is "below" or "at", also pick the ONE lab from the Aspiran list below whose topic best teaches what this answer was missing in that area, and put its slug in "lab". Leave "lab" as "" when no lab clearly fits (most answers will have only one or two fitting labs; never force one). Use only slugs from this list:
${labCatalogText()}

Then write 2 quick multiple-choice checks on facts, articles, cases, committees or data that this answer should have used and didn't, each with 4 options and the index (0 to 3) of the right one. Make sure the right option is correct.

Also count the words in the answer, give a short skeleton of a model answer (an intro line, 4 to 6 body points, a conclusion line), and one warm, honest summary line for the writer.

Reply with JSON only, no other text:
{"wordCount": number, "readable": boolean, "areas": {"directive": {"band": "below|at|above", "marks": number, "note": "...", "fix": "...", "lab": ""}, "structure": {...}, "content": {...}, "examples": {...}, "conclusion": {...}}, "skeleton": {"intro": "...", "body": ["..."], "conclusion": "..."}, "summary": "...", "check": [{"q": "...", "options": ["...", "...", "...", "..."], "answer": 0}]}
Each area object also has "lab": "slug or empty".`;

const validId = (v: unknown) => /^[\w-]{16,64}$/.test(String(v ?? ""));

export async function answersRoute(req: Request, env: Env, path: string): Promise<Response | null> {
  if (path !== "/answers/evaluate" || req.method !== "POST") return null;
  const body = await req.json<any>().catch(() => null);
  if (!body) return bad("A JSON body is required");
  const memberId = String(body.memberId ?? "");
  if (!validId(memberId)) return bad("memberId is required");
  const question = clip(body.question, 600);
  if (!question) return bad("question is required");
  const words = Number(body.words) === 250 ? 250 : 150;
  const text = String(body.text ?? "").trim().slice(0, MAX_TEXT);
  const img = body.image && typeof body.image === "object" ? body.image : null;
  if (!text && !img) return bad("Send the answer as text, or a photo of it");
  if (img && (!MIMES.has(String(img.mime)) || typeof img.data !== "string" || !img.data || img.data.length > MAX_IMAGE_B64)) {
    return bad("The photo must be a JPEG, PNG or WebP under 4 MB");
  }

  // Same rule as Chotu: on a distress phrase the model is never called.
  if (text && distress(text, await extraDistress(env).catch(() => [] as string[]))) return json({ care: true, helplines: HELPLINES });

  // A rewrite of an answer already reviewed (Marks Back): its first bands come along, and its check is free once per review.
  const rewriteOf = body.rewriteOf && typeof body.rewriteOf === "object" && !Array.isArray(body.rewriteOf) ? body.rewriteOf as Record<string, unknown> : null;
  const freeRewrite = rewriteOf ? (await checkRewrite(env, memberId)).ok : false;
  const allowance = await checkFeedback(env, memberId);
  const who = allowance.plus ? "plus" : "free";
  if (!allowance.ok && !freeRewrite) {
    return json({ error: "That's your 3 free answer reviews for this week. They come back on Monday, or Plus makes them unlimited.", limit: allowance.limit, left: 0, moment: "feedback_used" }, 402);
  }

  const source = img ? "in the photo of a handwritten sheet below" : "typed below";
  // Hindi when the app says so, or when the typed answer or the question is in Devanagari. A photo with no word
  // from the app lets the model follow the sheet.
  const saidHindi = /^hi/i.test(String(body.lang ?? "")) || body.hindi === true;
  const lang = saidHindi || (text && looksHindi(text)) || looksHindi(question) ? "hi" : img ? "auto" : "en";
  const content: VisionTurn["content"] = [{ type: "text", text: PROMPT(question, words, source, lang) + (text ? `\n\nANSWER:\n${text}` : "") }];
  if (img) content.push({ type: "image_url", image_url: { url: `data:${img.mime};base64,${img.data}` } });

  try {
    let fb = null as ReturnType<typeof readFeedback>, model = "";
    // One retry if the reply isn't usable JSON: free models sometimes wander.
    for (let i = 0; i < 2 && !fb; i++) {
      const out = img
        ? await callChat(env, "evaluate", [{ role: "user", content }], EVAL_HOPS, who, memberId)
        : await callChat(env, "evaluate", [{ role: "user", content: content[0].type === "text" ? content[0].text : "" }], lang === "hi" ? HINDI_EVAL_HOPS : TYPED_EVAL_HOPS, who, memberId);
      fb = readFeedback(out.text, text && !img ? wordsIn(text) : null, (slug) => LAB_BY_SLUG.get(slug), words === 250 ? 15 : 10);
      model = out.model;
    }
    if (!fb) return json({ error: "The reviewer's reply didn't come through properly. Try again in a minute; this one isn't counted." }, 502);
    const rewrite = !!rewriteOf && freeRewrite && !allowance.plus;
    await recordFeedback(env, memberId, rewriteOf && freeRewrite ? "rewrite" : "feedback");
    await bump(env, "answer_evals");
    await logEvent(env, "answer_evaluated", { memberId }, { words: String(words), via: img ? "photo" : "text", lang, rewrite: rewriteOf ? "1" : "0", labs: String(Object.values(fb.areas).filter((a) => a.lab).length) });
    const left = allowance.left === null ? null : rewrite ? allowance.left : Math.max(0, allowance.left - 1);
    const before = rewriteOf && Number.isFinite(Number(rewriteOf.score)) ? Number(rewriteOf.score) : null;
    return json({ ...fb, moved: moved(rewriteOf, fb.areas), gained: before === null ? null : Math.round((fb.score - before) * 2) / 2, lang, words, limitWords: words, overLimit: fb.wordCount > words * 1.1, model, ai: true, left, limit: allowance.limit });
  } catch (e) {
    if (e instanceof AiBlocked) return json({ error: "Answer review is offline right now.", offline: true }, 503);
    return json({ error: "Couldn't review the answer just now. Try again in a minute; this one isn't counted." }, 502);
  }
}
