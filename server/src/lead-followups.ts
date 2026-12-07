// Follow-ups for people who leave an email or WhatsApp number on aspiran.in (owner, 7 Dec 2026: website sign-ups got one
// welcome email and nothing after it). Three short messages, on days 1, 3 and 7 after they left it, each with one thing to
// do and the way into the app. Only with the yes they ticked next to the box ("Aspiran can message me about my prep").
//
// - Email goes out by itself from the half-hourly cron (with sendSeries), with a stop link and List-Unsubscribe.
// - WhatsApp: the server can't send WhatsApp messages, so Admin → Website leads lists the ones due, each with a
//   ready-made message that opens in WhatsApp; staff send it and press "Sent". "Reply STOP" in the message → "Stop".
// - Someone who has made an app account with the same email or phone stops getting them (they've joined; nothing to sell).
// - A step that couldn't go out within 4 days of its day is skipped, never sent late in a bunch. Coaching centres
//   (aspiran.in/for-coaching) are not enrolled: a person replies to them.
//
//   GET|POST /web/lead/stop/<code>     stops every follow-up still to come
//
// No "AI" words, no promised results, no ranks. Plain text, English and Hindi side by side.

import { sendMail } from "./mail";
import { logEvent } from "./metrics";
import { PLAY_URL, playListed } from "./play-listing";
import { ensureSchema } from "./staff";
import { type Env, istDay, json } from "./shared";

export const LEAD_STEPS = [{ id: "d1", day: 1 }, { id: "d3", day: 3 }, { id: "d7", day: 7 }] as const;
type StepId = (typeof LEAD_STEPS)[number]["id"];
const RUN_MAX = 40;
const MAX_TRIES = 2;
const LATE_DAYS = 4;
const CODE = /^[a-f0-9]{32}$/;

const addDays = (day: string, n: number) => new Date(Date.parse(day + "T12:00:00Z") + n * 86400_000).toISOString().slice(0, 10);
const appBase = (env: Env) => (env.PUBLIC_BASE_URL || "https://app.aspiran.in").replace(/\/$/, "");
const newCode = () => Array.from(crypto.getRandomValues(new Uint8Array(16)), (x) => x.toString(16).padStart(2, "0")).join("");
export const leadStopLink = (env: Env, code: string) => `${appBase(env)}/web/lead/stop/${code}`;

export type FollowRow = { code: string; visitor_id: string; kind: "email" | "phone"; lang: string; start_day: string; step: number; tries: number;
  last_sent_at: string | null; stopped_at: string | null; done_at: string | null; joined_at: string | null; created_at: string };

/** Enrols a lead the first time they leave a contact with their yes. Called from web.ts's /web/lead. */
export async function leadFollowEnrol(env: Env, visitorId: string, kind: "email" | "phone", lang: string) {
  await ensureSchema(env);
  const now = new Date();
  await env.DB.prepare(`INSERT OR IGNORE INTO lead_followups (code, visitor_id, kind, lang, start_day, created_at) VALUES (?, ?, ?, ?, ?, ?)`)
    .bind(newCode(), visitorId, kind, lang === "hi" ? "hi" : "en", istDay(now), now.toISOString()).run();
}

/** Stops what's still to come (the stop link, "Delete my data", or staff after a "STOP" reply). */
export async function leadFollowStop(env: Env, code: string) {
  await env.DB.prepare("UPDATE lead_followups SET stopped_at = COALESCE(stopped_at, ?) WHERE code = ?").bind(new Date().toISOString(), code).run();
}

const utm = (src: "email" | "whatsapp", step: string) => `utm_source=${src}&utm_medium=${src === "email" ? "email" : "message"}&utm_campaign=lead-followup&utm_content=${step}`;

/** The words of one step, for email or WhatsApp. Links carry where they came from (Admin → Results). */
export function leadFollowText(env: Env, step: StepId, lang: string, via: "email" | "whatsapp", code: string) {
  const hi = lang === "hi", q = utm(via, step), site = "https://aspiran.in", P = hi ? "/hi" : "";
  const app = `${appBase(env)}/app/?${q}${hi ? "&lang=hi" : ""}`;
  const play = playListed(env) ? `${PLAY_URL}&referrer=${encodeURIComponent(q)}` : null;
  const stopEmail = leadStopLink(env, code);
  const M: Record<StepId, { subject: [string, string]; email: [string[], string[]]; wa: [string, string] }> = {
    d1: {
      subject: ["Three things to try on Aspiran today", "आज Aspiran पर ये तीन चीज़ें आज़माइए"],
      email: [[
        "Hello,", "",
        "Yesterday you opened everything on aspiran.in. Here are three things worth ten minutes today:", "",
        `1. One real Prelims PYQ, and say how sure you are before you answer: ${site}/pyq/?${q}`,
        `2. Today's current affairs, three short cards: ${site}/current-affairs/?${q}`,
        `3. A lab: be the Governor in a hung assembly, and decide: ${site}/labs/floor/?${q}`, "",
        `When you want what you read to come back before you forget it, that's the free app: ${app}`,
      ], [
        "नमस्ते,", "",
        "कल आपने aspiran.in पर सब कुछ खोला। आज दस मिनट के लिए ये तीन चीज़ें:", "",
        `1. प्रीलिम्स का एक असली PYQ, और जवाब से पहले बताइए कितने पक्के हैं: ${site}${P}/pyq/?${q}`,
        `2. आज के करंट अफ़ेयर्स, तीन छोटे कार्ड: ${site}${P}/current-affairs/?${q}`,
        `3. एक लैब: त्रिशंकु विधानसभा में राज्यपाल बनिए, और फ़ैसला लीजिए: ${site}/labs/floor/?${q}`, "",
        `जो पढ़ें वो भूलने से पहले वापस आए, इसके लिए फ़्री ऐप है: ${app}`,
      ]],
      wa: [
        `Hi, this is Aspiran. Three things worth ten minutes today: one real Prelims PYQ ${site}/pyq/?${q} , today's current affairs ${site}/current-affairs/?${q} , and the Governor lab ${site}/labs/floor/?${q} . Reply STOP and we won't message again.`,
        `नमस्ते, Aspiran से। आज दस मिनट के लिए: एक असली PYQ ${site}/hi/pyq/?${q} , आज के करंट अफ़ेयर्स ${site}/hi/current-affairs/?${q} , और राज्यपाल वाली लैब ${site}/labs/floor/?${q} । मैसेज नहीं चाहिए तो STOP लिखिए।`,
      ],
    },
    d3: {
      subject: ["Three days on: how much is still there?", "तीन दिन बाद: कितना याद है?"],
      email: [[
        "Hello,", "",
        "Most of what we read is gone within a few days. That's how memory works, not a sign you're careless.", "",
        "The fix is simple. Recall instead of rereading: close the page and try to answer. Then space it out: a day, a few days, a week.", "",
        "Doing that by hand for the whole syllabus is a lot of bookkeeping. Aspiran's free app keeps track for you and brings each question back just before you'd lose it. 15 minutes a day, then it ends.", "",
        `Start here: ${app}`,
        ...(play ? [`On Android: ${play}`] : []),
      ], [
        "नमस्ते,", "",
        "हम जो पढ़ते हैं, उसका ज़्यादातर हिस्सा कुछ दिनों में भूल जाते हैं। लापरवाही से नहीं, याददाश्त ऐसे ही काम करती है।", "",
        "उपाय आसान है। दोबारा पढ़िए मत, याद कीजिए: पेज बंद करके जवाब देने की कोशिश कीजिए। फिर अंतर रखिए: एक दिन, कुछ दिन, एक हफ़्ता।", "",
        "पूरे सिलेबस के लिए यह हिसाब हाथ से रखना भारी है। Aspiran का फ़्री ऐप यह हिसाब रखता है और हर सवाल ठीक भूलने से पहले लौटाता है। रोज़ 15 मिनट, फिर ख़त्म।", "",
        `यहाँ से शुरू कीजिए: ${app}`,
        ...(play ? [`Android पर: ${play}`] : []),
      ]],
      wa: [
        `Aspiran here. Most of what we read is gone in a few days; recalling it at the right time is what makes it stay. The free app does that for you, 15 minutes a day: ${play ?? app} . Reply STOP and we won't message again.`,
        `Aspiran से। जो पढ़ते हैं, ज़्यादातर कुछ दिनों में भूल जाते हैं; सही समय पर याद करने से टिकता है। फ़्री ऐप यही करता है, रोज़ 15 मिनट: ${play ?? app} । मैसेज नहीं चाहिए तो STOP लिखिए।`,
      ],
    },
    d7: {
      subject: ["Write one Mains answer this week, and get it marked", "इस हफ़्ते एक मेन्स आंसर लिखिए, और जँचवाइए"],
      email: [[
        "Hello,", "",
        "Reading answer frames helps. Writing is what gets marks.", "",
        "In the app, write a Mains answer on paper and take a photo, or type it, in English or Hindi. Mark it yourself first, then see Aspiran's marks on 5 parts, with one fix for each. 3 answers a week are free.", "",
        `Write one: ${app}`, "",
        "This is the last of these three emails.",
      ], [
        "नमस्ते,", "",
        "आंसर फ़्रेम पढ़ना मदद करता है। नंबर लिखने से आते हैं।", "",
        "ऐप में मेन्स आंसर काग़ज़ पर लिखकर फ़ोटो लीजिए, या टाइप कीजिए, हिंदी या इंग्लिश में। पहले ख़ुद नंबर दीजिए, फिर 5 हिस्सों पर Aspiran के नंबर देखिए, हर एक के सुधार के साथ। हफ़्ते में 3 आंसर फ़्री।", "",
        `एक लिखिए: ${app}`, "",
        "इन तीन ईमेल में यह आख़िरी है।",
      ]],
      wa: [
        `Aspiran here, last message from us. Write one Mains answer this week (paper and a photo is fine) and get it marked on 5 parts, free: ${app} . Reply STOP and we won't message again.`,
        `Aspiran से, यह आख़िरी मैसेज है। इस हफ़्ते एक मेन्स आंसर लिखिए (काग़ज़ और फ़ोटो चलेगा) और 5 हिस्सों पर फ़्री जँचवाइए: ${app} । मैसेज नहीं चाहिए तो STOP लिखिए।`,
      ],
    },
  };
  const m = M[step], l = hi ? 1 : 0;
  if (via === "whatsapp") return { text: m.wa[l] };
  const footer = hi
    ? `यह ईमेल इसलिए मिला क्योंकि आपने aspiran.in पर अपना ईमेल दिया और हाँ कहा कि Aspiran आपको मैसेज कर सकता है। ये ईमेल बंद करें: ${stopEmail}`
    : `You're getting this because you left your email on aspiran.in and said Aspiran could message you. Stop these emails: ${stopEmail}`;
  return { subject: m.subject[l], text: [...m.email[l], "", "Aspiran", "", footer].join("\n"),
    headers: { "List-Unsubscribe": `<${stopEmail}>`, "List-Unsubscribe-Post": "List-Unsubscribe=One-Click" } };
}

type Due = FollowRow & { contact: string | null };
/** Rows with a step not yet done, and their contact. A lead with no contact any more (deleted) is skipped. */
async function open(env: Env, kind: "email" | "phone"): Promise<Due[]> {
  const { results } = await env.DB.prepare(
    `SELECT f.*, w.contact FROM lead_followups f LEFT JOIN web_leads w ON w.visitor_id = f.visitor_id
     WHERE f.kind = ? AND f.stopped_at IS NULL AND f.done_at IS NULL AND f.step < ? ORDER BY f.created_at LIMIT 500`,
  ).bind(kind, LEAD_STEPS.length).all<Due>();
  return results;
}

/** Has this person made an app account? Then they've joined: no more follow-ups. */
async function joined(env: Env, kind: "email" | "phone", contact: string) {
  const r = kind === "email"
    ? await env.DB.prepare("SELECT 1 AS y FROM accounts WHERE lower(email) = lower(?) LIMIT 1").bind(contact).first()
    : await env.DB.prepare("SELECT 1 AS y FROM accounts WHERE phone = ? OR phone = ? LIMIT 1").bind(contact, contact.replace(/^\+91/, "")).first();
  return !!r;
}

const advance = (env: Env, row: FollowRow, sentNow: boolean) => {
  const now = new Date().toISOString(), last = row.step + 1 >= LEAD_STEPS.length;
  return env.DB.prepare(`UPDATE lead_followups SET step = step + 1, tries = 0${sentNow ? ", last_sent_at = ?1" : ""}${last ? ", done_at = ?1" : ""} WHERE code = ?2 AND step = ?3`)
    .bind(now, row.code, row.step).run();
};

/** Sorts a row before sending: gone, joined, too late, or due. */
async function triage(env: Env, row: Due, day: string): Promise<"wait" | "skip" | "due" | "gone"> {
  if (!row.contact) { await leadFollowStop(env, row.code); return "gone"; }
  if (await joined(env, row.kind, row.contact)) {
    await env.DB.prepare("UPDATE lead_followups SET joined_at = COALESCE(joined_at, ?), done_at = COALESCE(done_at, ?) WHERE code = ?")
      .bind(new Date().toISOString(), new Date().toISOString(), row.code).run();
    return "gone";
  }
  const due = addDays(row.start_day, LEAD_STEPS[row.step].day);
  if (due > day) return "wait";
  if (due < addDays(day, -LATE_DAYS) || row.tries >= MAX_TRIES) { await advance(env, row, false); return "skip"; }
  return "due";
}

/** The emails that are due now, at most RUN_MAX a run. A row is claimed (tries + 1) before sending. */
export async function sendLeadFollowups(env: Env, day = istDay()) {
  await ensureSchema(env);
  let sent = 0, failed = 0, skipped = 0, joinedN = 0;
  for (const row of await open(env, "email")) {
    if (sent + failed >= RUN_MAX) break;
    const t = await triage(env, row, day);
    if (t === "gone") { joinedN++; continue; }
    if (t === "skip") { skipped++; continue; }
    if (t !== "due") continue;
    const claim = await env.DB.prepare("UPDATE lead_followups SET tries = tries + 1 WHERE code = ? AND step = ? AND tries = ?").bind(row.code, row.step, row.tries).run();
    if (!claim.meta.changes) continue;
    const step = LEAD_STEPS[row.step];
    const ok = await sendMail(env, { to: row.contact!, ...(leadFollowText(env, step.id, row.lang, "email", row.code) as { subject: string; text: string; headers: Record<string, string> }) });
    if (ok) { await advance(env, row, true); await logEvent(env, "lead_followup_sent", {}, { step: step.id, via: "email" }); sent++; }
    else failed++;
  }
  return { sent, failed, skipped, stopped: joinedN };
}

/** For Admin: the WhatsApp messages due today, each ready to open in WhatsApp. */
export async function whatsappDue(env: Env, day = istDay()) {
  await ensureSchema(env);
  const out = [];
  for (const row of await open(env, "phone")) {
    if ((await triage(env, row, day)) !== "due") continue;
    const step = LEAD_STEPS[row.step], { text } = leadFollowText(env, step.id, row.lang, "whatsapp", row.code);
    out.push({ code: row.code, contact: row.contact, lang: row.lang, step: step.id, due: addDays(row.start_day, step.day), text,
      wa: `https://wa.me/${row.contact!.replace(/\D/g, "")}?text=${encodeURIComponent(text)}` });
  }
  return out;
}

/** Staff pressed "Sent" on a WhatsApp follow-up (only the step shown, so a double tap can't skip one). */
export async function whatsappSent(env: Env, code: string, step: string) {
  const row = await env.DB.prepare("SELECT * FROM lead_followups WHERE code = ? AND kind = 'phone'").bind(code).first<FollowRow>();
  if (!row || row.stopped_at || row.done_at || LEAD_STEPS[row.step]?.id !== step) return false;
  await advance(env, row, true);
  await logEvent(env, "lead_followup_sent", {}, { step, via: "whatsapp" });
  return true;
}

/** For Admin: counts only. */
export async function leadFollowFunnel(env: Env) {
  await ensureSchema(env);
  const r = await env.DB.prepare(`SELECT COUNT(*) AS enrolled, SUM(kind = 'email') AS email, SUM(kind = 'phone') AS whatsapp,
    SUM(stopped_at IS NOT NULL) AS stopped, SUM(joined_at IS NOT NULL) AS joined, SUM(done_at IS NOT NULL AND joined_at IS NULL) AS finished,
    SUM(step) AS sent FROM lead_followups`).first<Record<string, number | null>>();
  return Object.fromEntries(Object.entries(r ?? {}).map(([k, v]) => [k, v ?? 0]));
}

const STOP_PAGE = (hi: boolean) => `<!doctype html><html lang="${hi ? "hi" : "en"}"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Aspiran</title><body style="font:17px/1.5 system-ui,sans-serif;max-width:560px;margin:48px auto;padding:0 16px;color:#2A1B12;background:#F7F2EA">
<h1 style="font-size:22px">${hi ? "हो गया।" : "Done."}</h1>
<p>${hi ? "हम आपको ये ईमेल अब नहीं भेजेंगे।" : "We won't send you these emails again."}</p>
<p><a href="https://aspiran.in/" style="color:#9A4E0E">aspiran.in</a></p></body></html>`;

/** GET|POST /web/lead/stop/<code>: one click, no sign-in (the link is the key). */
export async function leadStopRoute(req: Request, env: Env, path: string): Promise<Response | null> {
  const m = path.match(/^\/web\/lead\/stop\/([^/]+)$/);
  if (!m) return null;
  if (!CODE.test(m[1])) return json({ error: "That link isn't right. It may have been cut short." }, 404);
  await ensureSchema(env);
  const r = await env.DB.prepare("SELECT lang FROM lead_followups WHERE code = ?").bind(m[1]).first<{ lang: string }>();
  if (r) await leadFollowStop(env, m[1]);
  return req.method === "GET" ? new Response(STOP_PAGE(r?.lang === "hi"), { headers: { "content-type": "text/html; charset=utf-8", "cache-control": "no-store" } }) : json({ ok: true });
}
