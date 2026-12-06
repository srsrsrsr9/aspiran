import { getSetting, setSetting } from "./staff";
import type { Env } from "./shared";

/**
 * Test accounts (owner, 6 Dec 2026): an account that may use "Reset everything" in the app, to start again as a brand
 * new visitor. A tester is an email on the admin list, or any account that has made a Play license-tester purchase
 * (its email is added to the list then, so it stays a tester after a reset). The local dev server treats everyone as one.
 */
export const TESTERS_KEY = "test_accounts";
type Testers = { emails: string[] };

const clean = (e: unknown) => String(e ?? "").trim().toLowerCase();
const validEmail = (e: string) => /^[^\s@]{1,64}@[^\s@]{1,190}\.[^\s@]{2,}$/.test(e);

export const testerEmails = async (env: Env) => (await getSetting<Testers>(env, TESTERS_KEY, { emails: [] })).emails ?? [];

export async function setTesterEmails(env: Env, emails: unknown, by: string): Promise<string[]> {
  const list = [...new Set((Array.isArray(emails) ? emails : String(emails ?? "").split(/[\s,;]+/)).map(clean).filter(validEmail))].slice(0, 50);
  await setSetting(env, TESTERS_KEY, { emails: list }, by);
  return list;
}

/** After a license-tester purchase: remember the account's email so a reset keeps it a tester. */
export async function rememberTester(env: Env, memberId: string) {
  const row = await env.DB.prepare("SELECT email FROM accounts WHERE member_id = ?").bind(memberId).first<{ email: string | null }>();
  const email = clean(row?.email);
  if (!validEmail(email)) return;
  const list = await testerEmails(env);
  if (!list.includes(email)) await setTesterEmails(env, [...list, email], "play test purchase");
}

export async function isTester(env: Env, memberId: string | null | undefined): Promise<boolean> {
  if (env.AUTH_MODE === "dev") return true;
  if (!memberId) return false;
  const row = await env.DB.prepare("SELECT email FROM accounts WHERE member_id = ?").bind(memberId).first<{ email: string | null }>();
  const email = clean(row?.email);
  if (email && (await testerEmails(env)).includes(email)) return true;
  return !!(await env.DB.prepare("SELECT 1 FROM play_purchases WHERE member_id = ? AND test = 1 LIMIT 1").bind(memberId).first());
}
