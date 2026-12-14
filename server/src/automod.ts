import { type Hop, callChat } from "./ai";
import { extraDistress } from "./langs";
import { type Env, distress } from "./shared";
import { ensureSchema, flags } from "./staff";

/**
 * The auto-moderator (owner, 14 Dec 2026: "automate these with Groq"). Every member report in Admin → Moderation is
 * read by a Groq model first, as soon as it is filed and again by the half-hourly sweep for anything missed.
 *
 * What it may do on its own: close a report that breaks no rule ("No action needed"), or hide a message that clearly
 * breaks one (spam, abuse, a plainly wrong or misleading study fact). Every decision is written into the report's
 * notes, signed "Auto-moderator (Groq)", so Admin shows what was done and why, and a person can reopen it.
 *
 * What it never does on its own: pause anyone's chat, or close anything that looks like distress, self-harm, a
 * threat, sexual content or targeted harassment. Those, and anything the model isn't sure of (or can't be reached
 * for), stay open for a person; a serious message is still hidden first so nobody else sees it meanwhile.
 * The `auto_moderation` flag in Admin → Flags switches it off.
 */

export const AUTO = "Auto-moderator (Groq)";
const SURE = 0.8; // below this the model's call is only a suggestion and the report waits for a person
const PER_RUN = 5;
const SERIOUS = new Set(["self_harm", "threat", "sexual", "harassment", "hate"]);
const CATEGORIES = ["none", "spam", "abuse", "harassment", "hate", "sexual", "self_harm", "threat", "personal_info", "misleading", "off_topic", "other"] as const;

const HOPS: Hop[] = [
  { provider: "groq", model: "openai/gpt-oss-120b", extra: { temperature: 0, reasoning_effort: "low", include_reasoning: false, max_completion_tokens: 600, response_format: { type: "json_object" } }, timeoutMs: 25_000 },
  { provider: "groq", model: "openai/gpt-oss-20b", extra: { temperature: 0, reasoning_effort: "low", include_reasoning: false, max_completion_tokens: 600, response_format: { type: "json_object" } }, timeoutMs: 25_000 },
];

const SYSTEM = `You moderate study-group chat in Aspiran, an app for Indian civil services (UPSC) aspirants. A member reported one message. Decide what happens to it.

Community rules: be kind; no abuse, slurs, harassment, threats or sexual content; no spam, ads, selling or links to paid groups; no sharing anyone's phone number, address or other personal details; no cheating help (leaked papers); stay roughly on studying. Study helpers (authors ending "· study helper", "Chotu" or "Jeetu") are the app's own labelled AI helpers: judge their messages on whether they are wrong, misleading or inappropriate, not on being from a bot.

Many reports are mistakes or dislikes ("member report" with no detail is common). A harmless, on-topic message that breaks no rule should be kept.

Answer with JSON only:
{"decision": "keep" | "hide" | "person", "category": one of ${CATEGORIES.map((c) => `"${c}"`).join(", ")}, "confidence": 0 to 1, "pause_suggested": true | false, "why": "one plain sentence a moderator can read"}

- keep: breaks no rule. hide: clearly breaks a rule, or states a study fact that is plainly wrong. person: unclear, or needs judgement about the member.
- Any hint of self-harm, suicide, a threat, or sexual content involving anyone: category accordingly; never "keep".
- pause_suggested only for repeated or severe abuse by a member, never for a study helper.
- Do not guess facts you are unsure of. If correctness of a recent fact is the only question, use "keep" unless it is clearly wrong.`;

export interface Verdict { decision: "keep" | "hide" | "person"; category: string; confidence: number; pause_suggested: boolean; why: string }

/** The model's JSON, made safe: anything odd becomes "person". */
export function parseVerdict(raw: string): Verdict {
  let j: any = null;
  try { j = JSON.parse(raw.slice(raw.indexOf("{"), raw.lastIndexOf("}") + 1)); } catch { /* below */ }
  const decision = ["keep", "hide", "person"].includes(j?.decision) ? j.decision : "person";
  const category = CATEGORIES.includes(j?.category) ? j.category : "other";
  const c = Number(j?.confidence);
  return { decision, category, confidence: Number.isFinite(c) ? Math.min(1, Math.max(0, c)) : 0, pause_suggested: j?.pause_suggested === true, why: String(j?.why ?? "No reason given.").slice(0, 300) };
}

const isHelper = (r: { member_id?: string | null; author?: string | null }) =>
  !!r.member_id && (r.member_id.startsWith("friend:") || ["chotu", "system", "moderator"].includes(r.member_id)) || /· study helper$/.test(r.author ?? "");

/** What the code does with a verdict. Pure, so the rules can be tested without a model. */
export function plan(v: Verdict, helper: boolean): { hide: boolean; status: "open" | "hidden" | "closed"; note: string } {
  const serious = SERIOUS.has(v.category);
  const sure = v.confidence >= SURE;
  const pause = v.pause_suggested && !helper ? " Suggests pausing their chat (Members → Pause chat); left for you." : "";
  if (serious) return { hide: true, status: "open", note: `Serious (${v.category}): message hidden for now, needs a person. ${v.why}${pause}` };
  if (v.decision === "hide" && sure) return { hide: true, status: pause ? "open" : "hidden", note: `Hidden (${v.category}). ${v.why}${pause}` };
  if (v.decision === "keep" && sure) return { hide: false, status: "closed", note: `No action needed. ${v.why}` };
  return { hide: false, status: "open", note: `Not sure (${v.decision}, ${Math.round(v.confidence * 100)}%), left for a person. ${v.why}${pause}` };
}

/** The pod a report's message lives in. Older reports lost it (see PodRoom's constructor); the author's pod stands in. */
export async function reportPod(env: Env, row: { pod_id?: string | null; member_id?: string | null }): Promise<string | null> {
  if (row.pod_id) return row.pod_id;
  if (!row.member_id) return null;
  return (await env.DB.prepare("SELECT pod_id FROM members WHERE member_id = ?").bind(row.member_id).first<{ pod_id: string | null }>())?.pod_id ?? null;
}

/** Hides a reported message in its pod. False when the pod isn't known or the message wasn't there. */
export async function hideReported(env: Env, row: { pod_id?: string | null; member_id?: string | null; message_id: string }): Promise<boolean> {
  const pod = await reportPod(env, row);
  if (!pod) return false;
  const res = await env.POD.get(env.POD.idFromName(pod)).fetch(`https://pod/hide?pod=${encodeURIComponent(pod)}`, { method: "POST", body: JSON.stringify({ id: row.message_id }) });
  const out = await res.json<{ hidden?: number }>().catch(() => ({ hidden: 1 }));
  return (out.hidden ?? 1) > 0;
}

/** Reviews open member reports the auto-moderator hasn't seen yet (or just [id]). Returns what it did. */
export async function autoModerate(env: Env, opts: { id?: number; ask?: (system: string, user: string) => Promise<string> } = {}) {
  await ensureSchema(env);
  if (!(await flags(env)).auto_moderation) return [];
  const { results } = await env.DB.prepare(
    `SELECT * FROM reports WHERE kind = 'report' AND status = 'open' AND COALESCE(notes, '') NOT LIKE ? ${opts.id ? "AND id = ?" : ""} ORDER BY id LIMIT ${PER_RUN}`,
  ).bind(`%${AUTO}%`, ...(opts.id ? [opts.id] : [])).all<any>();
  const ask = opts.ask ?? (async (system: string, user: string) =>
    (await callChat(env, "moderate", [{ role: "system", content: system }, { role: "user", content: user }], HOPS, "team")).text);
  const done: { id: number; status: string; note: string }[] = [];
  for (const r of results) {
    const helper = isHelper(r);
    let p: ReturnType<typeof plan>;
    if (!r.text) p = { hide: false, status: "closed", note: "No action needed. The message was already deleted." };
    else if (!helper && distress(r.text, await extraDistress(env).catch(() => []))) p = { hide: false, status: "open", note: "Looks like distress: left for a person. Check the Safety queue too." };
    else {
      try {
        const user = `Author: ${helper ? `${r.author} (the app's own AI study helper)` : "a member"}\nReason given by the reporter: ${r.reason || "(none)"}\nReported message:\n"""${String(r.text).slice(0, 2000)}"""`;
        p = plan(parseVerdict(await ask(SYSTEM, user)), helper);
      } catch {
        // Groq down, the daily AI limit, or AI switched off in Admin: the next sweep tries again.
        continue;
      }
    }
    if (p.hide && !(await hideReported(env, r))) {
      p = { ...p, status: "open", note: p.note + " Couldn't hide it automatically (pod not found); please hide it by hand." };
    }
    const notes = JSON.parse(r.notes ?? "[]");
    notes.push({ at: new Date().toISOString(), by: AUTO, action: p.status === "open" ? "needs a person" : p.status === "hidden" ? "hide" : "close", note: p.note });
    await env.DB.prepare("UPDATE reports SET status = ?, notes = ?, handled_by = ?, updated_at = ? WHERE id = ?")
      .bind(p.status, JSON.stringify(notes), p.status === "open" ? null : AUTO, new Date().toISOString(), r.id).run();
    done.push({ id: r.id, status: p.status, note: p.note });
  }
  return done;
}
