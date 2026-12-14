import { mailOn, sendMail } from "./mail";
import { type Env, istDay } from "./shared";
import { ensureSchema, getSetting, llmControls, setSetting } from "./staff";
import { readUsage, USAGE_START, type UsageSeen, usageLines } from "./usage-watch";

/**
 * Operations mail, every half hour from the cron, to SUPPORT_CONTACT: something is waiting for a person, or the server
 * is in trouble. Counts and a link only: never a member's name or id, and never a word anyone wrote. Each kind is
 * mailed when it is new, so a quiet half hour sends nothing. Care alerts go out at any hour.
 */
const ERRORS = 10; // unhandled errors in one half hour
interface Seen { care: number; report: number; day: string; errors: number; capMailed: string; downMailed: string; capWarned?: string; usage?: UsageSeen }
const KEY = "ops_alerts";

export async function opsAlerts(env: Env, at = new Date()): Promise<string[]> {
  const to = env.SUPPORT_CONTACT ?? "";
  if (!mailOn(env) || !to.includes("@")) return [];
  await ensureSchema(env);
  const day = istDay(at);
  const old = await getSetting<Seen>(env, KEY, { care: -1, report: -1, day, errors: 0, capMailed: "", downMailed: "" });
  const max = async (sql: string) => (await env.DB.prepare(sql).first<{ n: number }>())?.n ?? 0;
  const care = await max("SELECT COALESCE(MAX(id), 0) AS n FROM reports WHERE kind = 'distress'");
  const report = await max("SELECT COALESCE(MAX(id), 0) AS n FROM reports WHERE kind != 'distress'");
  const count = async (metric: string) => (await env.DB.prepare("SELECT n FROM daily_counts WHERE day = ? AND metric = ?").bind(day, metric).first<{ n: number }>())?.n ?? 0;
  const errors = await count("server_errors"), before = old.day === day ? old.errors : 0;
  const calls = await count("llm_calls_ok");
  const tokens = await count("llm_tokens_ok"), cap = await llmControls(env);
  const down = Object.keys(await getSetting<Record<string, unknown>>(env, "ai_down", {})).sort().join(", ");
  const next: Seen = { care, report, day, errors, capMailed: old.capMailed, downMailed: down, capWarned: old.capWarned ?? "", usage: old.usage ?? USAGE_START };
  const lines: string[] = [];
  // The first run only notes where things stand, so old alerts don't go out again.
  if (old.care >= 0 && care > old.care) lines.push("CARE: someone's message looks like distress. Open the Safety queue now.");
  // Only reports the auto-moderator left for a person (automod.ts) are worth a mail.
  const waiting = old.report >= 0 && report > old.report
    ? await max(`SELECT COUNT(*) AS n FROM reports WHERE kind != 'distress' AND status = 'open' AND id > ${Number(old.report)}`) : 0;
  if (waiting) lines.push("A reported message needs a person (the auto-moderator wasn't sure, or it's serious). Please look within 24 hours.");
  if (errors - before >= ERRORS) lines.push(`The server had ${errors - before} unexpected errors in the last half hour.`);
  if ((calls >= cap.dailyCallCap || tokens >= cap.dailyTokenCap) && old.capMailed !== day) { lines.push("Today's limit on model calls is used up. Chotu and marking answer \"offline\" until midnight, or until you raise it in Admin."); next.capMailed = day; }
  else if ((calls >= cap.dailyCallCap * 0.8 || tokens >= cap.dailyTokenCap * 0.8) && old.capWarned !== day && old.capMailed !== day) {
    lines.push(`Today's limit on model calls is 80% used (${calls} of ${cap.dailyCallCap} calls, ${tokens.toLocaleString("en-IN")} of ${cap.dailyTokenCap.toLocaleString("en-IN")} tokens). At the limit Chotu and marking say "offline" until midnight. Admin → Helpers and usage raises it.`);
    next.capWarned = day;
  }
  if (down && down !== old.downMailed) lines.push(`Set aside after a billing or key problem: ${down}.`);
  // Cloudflare's free-plan limits (usage-watch.ts): only with the analytics token, and only while on the free plan.
  if (env.CF_ANALYTICS_TOKEN && env.WORKERS_PLAN !== "paid") {
    const u = usageLines(await readUsage(env, at), next.usage ?? USAGE_START, at.toISOString().slice(0, 10));
    lines.push(...u.lines); next.usage = u.next;
  }
  let sent = true;
  if (lines.length) sent = await sendMail(env, { to, subject: lines[0].startsWith("CARE") ? "Aspiran: a care alert is waiting" : "Aspiran: needs a look",
    text: lines.map((l) => "- " + l).join("\n") + "\n\nhttps://admin.aspiran.in/admin\n" });
  // Not sent: nothing is marked as told, and the next half hour tries again.
  if (sent && (lines.length || JSON.stringify(next) !== JSON.stringify(old))) await setSetting(env, KEY, next, "alerts");
  return lines;
}
