import { type Env, istDay } from "./shared";
import { sha256Hex } from "./staff";

/** Reports of Chotu's and Jeetu's replies: plenty for a person, not enough to bury the moderators' queue. */
export const REPORTS_PER_DAY = 30;

/** Counts one report for this member (or, with no member, this connection) today. False once the day's are used. */
export async function reportAllowed(env: Env, req: Request, member: string | null): Promise<boolean> {
  const who = member ?? "ip-" + (await sha256Hex("report:" + istDay() + (req.headers.get("cf-connecting-ip") ?? "local"))).slice(0, 32);
  const row = await env.DB.prepare("INSERT INTO usage (member_id, day, kind, n) VALUES (?, ?, 'report', 1) ON CONFLICT(member_id, day, kind) DO UPDATE SET n = n + 1 RETURNING n")
    .bind(who, istDay()).first<{ n: number }>();
  return (row?.n ?? 1) <= REPORTS_PER_DAY;
}

/** Names a member can't use in a pod or room: they would pass for Aspiran, a moderator or Chotu. */
const STAFF_NAMES = /^(chotu|jeetu|aspiran\b.*|.*\b(moderator|admin|care team|support team|official)\b.*|pod|study room|answer hour|system)$/i;
export const safeName = (name: string | null): string => {
  const n = String(name ?? "").normalize("NFKC").replace(/[\p{C}]/gu, "").replace(/\s+/g, " ").trim().slice(0, 40);
  return !n || STAFF_NAMES.test(n.replace(/[^\p{L}\p{M}\p{N} ]/gu, " ").replace(/\s+/g, " ").trim()) ? "Member" : n;
};
