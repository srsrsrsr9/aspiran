import type { Env } from "./shared";

/**
 * Cloudflare free-plan watch (owner, 2 Dec 2026: "send me an email when we are close to hitting these limits").
 * Every half hour, from the operations mail (alerts.ts), one call to Cloudflare's analytics API reads today's
 * account-wide totals and compares them with the free plan's daily limits. Each limit is mailed once a day at 60%
 * and once at 85%. The limits reset at 00:00 UTC (05:30 IST).
 *
 * Needs CF_ACCOUNT_ID (a var, not secret) and the secret CF_ANALYTICS_TOKEN (Account → Account Analytics → Read),
 * typed by the owner. Without the token it does nothing. Set WORKERS_PLAN to "paid" after the upgrade to stop it.
 */
export const FREE_LIMITS = { workers: 100_000, d1Read: 5_000_000, d1Write: 100_000, rooms: 100_000 } as const;
type Metric = keyof typeof FREE_LIMITS;
const NAMES: Record<Metric, string> = {
  workers: "app and website requests", d1Read: "database rows read", d1Write: "database rows written", rooms: "chat room requests",
};
const LEVELS = [85, 60];
export type Usage = Record<Metric, number>;
export interface UsageSeen { day: string; told: Partial<Record<Metric, number>>; working: boolean; errorDay: string }
export const USAGE_START: UsageSeen = { day: "", told: {}, working: false, errorDay: "" };

const fmt = (n: number) => n >= 1_000_000 ? (n / 1_000_000).toFixed(1).replace(/\.0$/, "") + " million" : n.toLocaleString("en-IN");

/** Today's totals from Cloudflare, or an error message. */
export async function readUsage(env: Env, at: Date): Promise<Usage | string> {
  const day = at.toISOString().slice(0, 10), acct = env.CF_ACCOUNT_ID ?? "";
  if (!/^[0-9a-f]{32}$/.test(acct)) return "CF_ACCOUNT_ID is missing";
  const query = `{ viewer { accounts(filter: {accountTag: "${acct}"}) {
    d1: d1AnalyticsAdaptiveGroups(limit: 1000, filter: {date_geq: "${day}"}) { sum { rowsRead rowsWritten } }
    w: workersInvocationsAdaptive(limit: 1000, filter: {datetime_geq: "${day}T00:00:00Z"}) { sum { requests } }
    o: durableObjectsInvocationsAdaptiveGroups(limit: 1000, filter: {date_geq: "${day}"}) { sum { requests } }
  } } }`;
  try {
    const r = await fetch("https://api.cloudflare.com/client/v4/graphql", {
      method: "POST", headers: { authorization: "Bearer " + env.CF_ANALYTICS_TOKEN, "content-type": "application/json" },
      body: JSON.stringify({ query }),
    });
    const b = await r.json().catch(() => null) as { data?: any; errors?: { message?: string }[] } | null;
    if (!r.ok || !b || b.errors?.length || !b.data) return `Cloudflare answered ${r.status}: ${(b?.errors ?? []).map((e) => e.message).join("; ").slice(0, 300) || "no data"}`;
    const a = b.data.viewer?.accounts?.[0];
    if (!a) return "Cloudflare returned no account (check CF_ACCOUNT_ID and the token's account)";
    const sum = (rows: any[] | undefined, f: string) => (rows ?? []).reduce((t, x) => t + (Number(x?.sum?.[f]) || 0), 0);
    return { workers: sum(a.w, "requests"), d1Read: sum(a.d1, "rowsRead"), d1Write: sum(a.d1, "rowsWritten"), rooms: sum(a.o, "requests") };
  } catch (e) {
    return "couldn't reach Cloudflare: " + String(e).slice(0, 200);
  }
}

/** Lines for the owner's mail, and what to remember. Pure, so the rules can be tested. */
export function usageLines(u: Usage | string, old: UsageSeen, day: string): { lines: string[]; next: UsageSeen } {
  const seen: UsageSeen = old.day === day ? { ...old, told: { ...old.told } } : { ...old, day, told: {} };
  const lines: string[] = [];
  if (typeof u === "string") {
    if (seen.errorDay !== day) { lines.push(`The free-plan usage check couldn't read Cloudflare's numbers today (${u}). Tell Claude.`); seen.errorDay = day; }
    return { lines, next: seen };
  }
  const close: string[] = [];
  for (const m of Object.keys(FREE_LIMITS) as Metric[]) {
    const pct = Math.floor((u[m] / FREE_LIMITS[m]) * 100), level = LEVELS.find((l) => pct >= l);
    if (level && (seen.told[m] ?? 0) < level) {
      close.push(`${NAMES[m]}: ${fmt(u[m])} of ${fmt(FREE_LIMITS[m])} today (${pct}%)`);
      seen.told[m] = level;
    }
  }
  if (close.length) {
    lines.push(`Cloudflare's free plan is getting close to today's limit. ${close.join("; ")}. ` +
      "If a limit is reached, the app stops working for everyone until 05:30 IST. Time to move to Workers Paid ($5 a month): " +
      "dash.cloudflare.com → Workers & Pages → Plans (steps in artefacts/runbook-workers-paid-2026-11-24.md), then tell Claude.");
  } else if (!seen.working) {
    lines.push("The free-plan usage check is working. Today so far: " +
      (Object.keys(FREE_LIMITS) as Metric[]).map((m) => `${NAMES[m]} ${Math.floor((u[m] / FREE_LIMITS[m]) * 100)}%`).join(", ") +
      ". You'll get a mail at 60% and 85% of any limit.");
  }
  seen.working = true;
  return { lines, next: seen };
}
