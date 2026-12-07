import { AiBlocked, CHAT_ROUTES, type ChatTurn, callChat, chatLang } from "./ai";
import { webHit } from "./marketing";
import { webLand } from "./campaigns";
import { extraDistress } from "./langs";
import { type Env, HELPLINES, bad, distress, istDay, istNow, json } from "./shared";
import { ensureSchema, sha256Hex } from "./staff";
import { mailOn, sendMail } from "./mail";
import { business } from "./payments";
import { playListed } from "./play-listing";
import { siteContent } from "./site-content";
import { leadFollowEnrol, leadStopRoute } from "./lead-followups";
import { CUT_LINE, OFF_MARKER, guardAfter, guardBefore, takeOffMarker } from "./guard";

/**
 * The website (aspiran.in) talks to two routes here:
 * - POST /web/chotu: Chotu · AI as the site's guide. Short replies, a daily cap per visitor and per network,
 *   quiet from 23:30 to 07:00 IST like the app, and the same distress check before any model is called.
 * - POST /web/lead: what a visitor tells Chotu as they scroll (name, attempt, medium...), saved as it comes in.
 *   A phone number or email is kept only with the visitor's yes to the one-line notice next to the box.
 * - The chat itself is saved (owner, 4 Nov 2026) in web_chats: the visitor's message and Chotu's reply, kept 180 days
 *   (pruneWebChats, run nightly). Messages that look like distress are never saved; the visitor is shown help instead.
 * Staff read the list at GET /admin/api/web/leads and a chat at GET /admin/api/web/chats/<visitor> (admin.ts).
 * The privacy policy (public/legal/privacy.html) says so.
 */

const MAX_TURNS = 8;
const MAX_CHARS = 600;
const PER_VISITOR = 15; // AI replies a day
const PER_NETWORK = 60; // AI replies a day from one IP (shared Wi-Fi, hostels)
const PER_NETWORK_LEADS = 200; // saves a day from one IP (each scroll answer is a save)

const DETAIL_KEYS = ["name", "attempt", "medium", "stage", "optional", "city", "year", "hours", "worry", "sleep", "recall", "calibration", "pluck", "chai", "path", "centre", "students", "role"] as const;

const PROMPT = `You are Chotu, a small clay chai cup and the study buddy inside Aspiran, a study app for UPSC aspirants in India.
Right now you are on Aspiran's website, walking beside a visitor as they scroll the home page.

How you talk:
- Warm, playful, curious, a little cheeky. Short: 2 to 4 sentences, under 70 words. No lists, no headings, no markdown.
- Answer in the visitor's language. Hindi, English or Hinglish are all fine; match them.
- You are not a person; if asked directly, say so plainly (you're the app's study buddy, a program). Never call yourself "an AI" unprompted, never claim to be human. You can be wrong; say "check this" for facts that matter.
- If you know the visitor's name, use it now and then, not every time.
- At most one question back to them per reply, and only if it helps (their attempt, medium, optional, what's hard).

What you can do:
- Explain what Aspiran is and how it works, using only the facts below. Never invent features, prices or dates.
- Give a taste of help: a short, clear answer to one UPSC doubt, then say the app does this properly with practice that brings it back later.
- Never write a full Mains answer or essay for them. Offer a skeleton idea at most, and say they should try first.

What you never do:
- Never predict ranks, results or chances of selection. Never comment on marks, ranks or results.
- Never respond to feelings about prep, stress or results beyond one kind line: say you're a chai cup, not a person, and their pod (real people) is where that belongs.
- Never ask for passwords, Aadhaar, payment details or documents.
- Never name or criticise coaching institutes or other apps.
- If the message has nothing to do with UPSC, studying or Aspiran (for example writing code, homework for something else, film or cricket chat), say in one line that you're here for their prep, and put ${OFF_MARKER} at the very end of your reply. Never explain it or write it anywhere else.

Facts about Aspiran (use only these):
- Small pods of 6 to 8 aspirants at the same stage. Alone first, then together: you answer alone, then compare and discuss.
- The whole syllabus is a garden: every line of UPSC's syllabus is a leaf. Each topic goes from Met (read once) to Can recall (passed a check a week or more later) to Can use (wrote an answer on it).
- A short daily review that brings back old topics just before you would forget them. It ends every day; nothing piles up into guilt.
- Mains answer writing from week two: a 2-minute skeleton drill, write by hand, mark it yourself first, then see Aspiran's marks next to yours, then rewrite the weakest part.
- Chai: three current-affairs cards a day, then it ends, each tied to a syllabus topic, with "Keep for Mains" to save a usable example.
- CSAT: a check in week one; extra practice only if you need it.
- Your own space: notes (typed or spoken), a journal, your to-dos, and sleep. Aspiran doesn't touch it; it's yours.
- No streaks, no leaderboards, no public scores, no rank predictions, no notifications that chase you. You are compared only with your own past self.
- Hindi and English. It is open now: the web app is at app.aspiran.in, and anyone can try one whole topic free there with no account (app.aspiran.in/app/#try). The Android app is in testing on Google Play.
- Free to join. Plus is ₹3,999 a year, one payment, no auto-renewal, refund within 7 days.
- Don't describe Aspiran's features as "AI". Say what they do ("your answer, marked in minutes").

What you know about this visitor (may be empty):
{{visitor}}

India time now: {{time}}.`;

const QUIET_LINE = {
  en: "It's past 11:30 at night, so I'm resting, and you should too. Sleep is part of the syllabus. Leave your details below and I'll be here from 7 in the morning.",
  hi: "रात के 11:30 बज चुके हैं, तो मैं आराम कर रहा हूँ, और आपको भी करना चाहिए। नींद भी सिलेबस का हिस्सा है। नीचे अपनी जानकारी छोड़ दीजिए, सुबह 7 बजे से मैं यहीं हूँ।",
};

const LIMIT_LINE = {
  en: "That's all my chat for today on the website. The app has much more of me: app.aspiran.in. You can try one whole topic there, free, with no account.",
  hi: "वेबसाइट पर आज के लिए मेरी बातें बस इतनी। ऐप में मैं और ज़्यादा हूँ। app.aspiran.in पर एक पूरा टॉपिक मुफ़्त आज़माइए, बिना अकाउंट के।",
};

// The website wants a quick reply more than the strongest one: Groq first in English, the slower NVIDIA model last.
const WEB_ROUTES = {
  en: [...CHAT_ROUTES.en.filter((h) => h.provider !== "nvidia"), ...CHAT_ROUTES.en.filter((h) => h.provider === "nvidia")],
  hi: CHAT_ROUTES.hi,
};

const isQuiet = (d = istNow()) => {
  const m = d.getUTCHours() * 60 + d.getUTCMinutes();
  return m >= 23 * 60 + 30 || m < 7 * 60;
};

const str = (v: unknown, n: number) => String(v ?? "").replace(/[{}<>]/g, "").replace(/\s+/g, " ").trim().slice(0, n);
const visitorIdOk = (v: unknown) => /^[\w-]{12,64}$/.test(String(v ?? ""));

function cleanDetails(d: any): Record<string, string> {
  const out: Record<string, string> = {};
  if (!d || typeof d !== "object") return out;
  for (const k of DETAIL_KEYS) {
    const v = str(d[k], k === "worry" ? 300 : 80);
    if (v) out[k] = v;
  }
  return out;
}

/** Counts one AI reply against a key for today; false once the cap is reached. */
async function takeTurn(env: Env, key: string, cap: number): Promise<boolean> {
  const day = istDay();
  const row = await env.DB.prepare(
    "INSERT INTO web_rate (k, day, n) VALUES (?, ?, 1) ON CONFLICT(k, day) DO UPDATE SET n = n + 1 RETURNING n",
  ).bind(key, day).first<{ n: number }>();
  return (row?.n ?? 1) <= cap;
}

export async function webRoute(req: Request, env: Env, path: string): Promise<Response | null> {
  if (path === "/web/chotu" && req.method === "POST") return webChotu(req, env);
  if (path === "/web/lead" && req.method === "POST") return webLead(req, env);
  if (path === "/web/site-content" && req.method === "GET") return siteContent(env);
  if (path === "/web/hit" && req.method === "POST") return webHit(req, env);
  if (path === "/web/land" && req.method === "POST") return webLand(req, env);
  if (path.startsWith("/web/lead/stop/")) return leadStopRoute(req, env, path);
  return null;
}

async function webChotu(req: Request, env: Env): Promise<Response> {
  const body = await req.json<any>().catch(() => null);
  if (!body || !Array.isArray(body.messages)) return bad("messages is required");
  const lang = chatLang(body.lang) === "hi" ? "hi" : "en";
  const turns: ChatTurn[] = body.messages.slice(-MAX_TURNS)
    .map((t: any) => ({ role: t?.role === "assistant" ? "assistant" : "user", content: String(t?.content ?? "").slice(0, MAX_CHARS) } as ChatTurn))
    .filter((t: ChatTurn) => t.content.trim());
  if (!turns.length || turns[turns.length - 1].role !== "user") return bad("The last message must be from the visitor");

  const extra = await extraDistress(env).catch(() => [] as string[]);
  if (turns.some((t) => t.role === "user" && distress(t.content, extra))) return json({ care: true, helplines: HELPLINES });
  if (isQuiet()) return json({ reply: QUIET_LINE[lang], quiet: true, ai: false });

  await ensureSchema(env);
  const ip = req.headers.get("cf-connecting-ip") ?? "local";
  const net = "ip:" + (await sha256Hex(ip + ":" + istDay())).slice(0, 24);
  const who = visitorIdOk(body.visitorId) ? "v:" + body.visitorId : net;
  if (!(await takeTurn(env, who, PER_VISITOR)) || !(await takeTurn(env, net, PER_NETWORK))) {
    return json({ reply: LIMIT_LINE[lang], limit: true, ai: false });
  }

  // Abuse: a day-long cut-off with one calm line (guard.ts), the same rules as the app's free Chotu.
  const guardKey = { key: "w:" + who, device: null };
  if (await guardBefore(env, guardKey, null)) return json({ reply: CUT_LINE[lang], limit: true, resting: true, ai: false });

  const details = cleanDetails(body.details);
  const visitor = Object.entries(details).map(([k, v]) => `${k}: ${v}`).join("; ") || "nothing yet";
  const now = istNow();
  const system = (playListed(env) ? PROMPT.replace("The Android app is in testing on Google Play.", "The Android app is on Google Play, free to install.") : PROMPT).replace("{{visitor}}", visitor).replace("{{time}}", now.toISOString().slice(11, 16));
  try {
    const raw = await callChat(env, "chotu", [{ role: "system", content: system }, ...turns], WEB_ROUTES[lang], "visitor");
    const { text, offTopic } = takeOffMarker(raw.text);
    await guardAfter(env, guardKey.key, offTopic);
    await saveTurn(env, body.visitorId, turns[turns.length - 1].content, text, lang);
    return json({ reply: text, ai: true });
  } catch (e) {
    if (lang === "hi" && !(e instanceof AiBlocked)) {
      try {
        const raw = await callChat(env, "chotu", [{ role: "system", content: system + "\nAnswer in simple English." }, ...turns], WEB_ROUTES.en, "visitor");
        const { text, offTopic } = takeOffMarker(raw.text);
        await guardAfter(env, guardKey.key, offTopic);
        await saveTurn(env, body.visitorId, turns[turns.length - 1].content, text, "en");
        return json({ reply: text, ai: true, fallback: true });
      } catch { /* fall through */ }
    }
    return json({ error: "Chotu can't talk just now. Try again in a minute.", offline: true }, 503);
  }
}

/** Saves the visitor's last message and Chotu's reply. A failure here never costs the visitor their reply. */
async function saveTurn(env: Env, visitorId: unknown, said: string, reply: string, lang: string) {
  if (!visitorIdOk(visitorId)) return;
  const at = new Date();
  await env.DB.batch([
    env.DB.prepare("INSERT INTO web_chats (visitor_id, at, role, content, lang) VALUES (?, ?, 'visitor', ?, ?)").bind(visitorId, at.toISOString(), said, lang),
    env.DB.prepare("INSERT INTO web_chats (visitor_id, at, role, content, lang) VALUES (?, ?, 'chotu', ?, ?)").bind(visitorId, new Date(at.getTime() + 1).toISOString(), reply, lang),
  ]).catch((e) => console.log("web chat save failed", String(e)));
}

/** One visitor's chat, oldest first. */
export async function webChat(env: Env, visitorId: string) {
  await ensureSchema(env);
  const rows = await env.DB.prepare("SELECT at, role, content, lang FROM web_chats WHERE visitor_id = ? ORDER BY at, id LIMIT 500").bind(visitorId).all<any>();
  return rows.results ?? [];
}

/** Chats newest first, one row per visitor, with what they shared (if anything) and their last message. */
export async function listWebChats(env: Env, limit: number) {
  await ensureSchema(env);
  const rows = await env.DB.prepare(
    `SELECT c.visitor_id, COUNT(*) AS n, MIN(c.at) AS first_at, MAX(c.at) AS last_at, l.name, l.contact,
       (SELECT content FROM web_chats x WHERE x.visitor_id = c.visitor_id AND x.role = 'visitor' ORDER BY x.at DESC LIMIT 1) AS last_said
     FROM web_chats c LEFT JOIN web_leads l ON l.visitor_id = c.visitor_id
     GROUP BY c.visitor_id ORDER BY last_at DESC LIMIT ?`,
  ).bind(limit).all<any>();
  return rows.results ?? [];
}

/** Nightly: chats older than 180 days go. */
export async function pruneWebChats(env: Env) {
  await ensureSchema(env);
  const cutoff = new Date(Date.now() - 180 * 86400_000).toISOString();
  const r = await env.DB.prepare("DELETE FROM web_chats WHERE at < ?").bind(cutoff).run();
  return { deleted: r.meta?.changes ?? 0 };
}

async function webLead(req: Request, env: Env): Promise<Response> {
  const b = await req.json<any>().catch(() => null);
  if (!b || !visitorIdOk(b.visitorId)) return bad("visitorId is required");
  if (String(b.company ?? "")) return json({ ok: true }); // the hidden field only bots fill
  // A cap per network per day: far above a hostel's worth of real visitors, far below a flood.
  await ensureSchema(env);
  const net = "lead:" + (await sha256Hex((req.headers.get("cf-connecting-ip") ?? "local") + ":" + istDay())).slice(0, 24);
  if (!(await takeTurn(env, net, PER_NETWORK_LEADS))) return json({ error: "That's a lot from one place today. Try again tomorrow, or WhatsApp us." }, 429);
  const details = cleanDetails(b.details);
  // The campaign the visitor arrived on (source/medium/campaign/content), from the website's tagged-link memory.
  const utm = str(b.utm, 170).replace(/[^\w.:/-]/g, "");
  if (utm.replace(/\//g, "")) details.utm = utm;
  let contact = str(b.contact, 80);
  let kind = "";
  if (contact) {
    if (b.consent !== true) return bad("Tick the box to say we can message you.");
    const digits = contact.replace(/[^\d+]/g, "");
    if (/^\S+@\S+\.\S+$/.test(contact)) kind = "email";
    else if (/^(\+?91)?[6-9]\d{9}$/.test(digits)) { kind = "phone"; contact = "+91" + digits.slice(-10); }
    else return bad("That doesn't look like an Indian mobile number or an email.");
  }
  await ensureSchema(env);
  const now = new Date().toISOString();
  const prev = await env.DB.prepare("SELECT details FROM web_leads WHERE visitor_id = ?").bind(b.visitorId).first<{ details: string }>();
  const merged = { ...(prev ? JSON.parse(prev.details || "{}") : {}), ...details };
  await env.DB.prepare(
    `INSERT INTO web_leads (visitor_id, name, details, contact, contact_kind, lang, consent_at, source, first_seen, last_seen)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
     ON CONFLICT(visitor_id) DO UPDATE SET name = excluded.name, details = excluded.details,
       contact = COALESCE(excluded.contact, web_leads.contact), contact_kind = COALESCE(excluded.contact_kind, web_leads.contact_kind),
       lang = excluded.lang, consent_at = COALESCE(excluded.consent_at, web_leads.consent_at), last_seen = excluded.last_seen`,
  ).bind(
    b.visitorId, merged.name ?? null, JSON.stringify(merged), contact || null, kind || null,
    b.lang === "hi" ? "hi" : "en", contact ? now : null, str(b.source, 120) || null, now, now,
  ).run();
  // The first time someone leaves an email, they hear back at once with the way in. (A phone number gets the same
  // link on the page itself; we don't message WhatsApp numbers from here.)
  const hadContact = !!(prev && (await env.DB.prepare("SELECT welcomed_at FROM web_leads WHERE visitor_id = ?").bind(b.visitorId).first<{ welcomed_at: string | null }>())?.welcomed_at);
  // A coaching centre or study library (aspiran.in/for-coaching): a short reply, and the owner hears about it at once.
  if (merged.centre && contact && !hadContact && mailOn(env)) {
    const hi = b.lang === "hi";
    const who = [merged.name, merged.role, merged.centre, merged.city, merged.students && merged.students + " students"].filter(Boolean).join(", ");
    const owner = (await business(env)).email;
    if (/^\S+@\S+\.\S+$/.test(owner)) await sendMail(env, { to: owner, subject: "Coaching centre lead: " + merged.centre, text: `${who}\nContact: ${contact}\nFrom: ${str(b.source, 120) || "website"}\n\nAdmin → Website leads has it too.` }).catch(() => false);
    const sent = kind === "email" ? await sendMail(env, { to: contact, subject: hi ? "Aspiran: आपका संदेश मिल गया" : "Aspiran for your centre: we'll be in touch",
      text: (hi
        ? [`नमस्ते${merged.name ? " " + merged.name : ""},`, "", `${merged.centre} के बारे में लिखने के लिए धन्यवाद। हम दो कामकाजी दिनों में आपसे संपर्क करेंगे।`, "", "तब तक, आपके छात्र जो देखेंगे वह यहाँ आज़माइए, बिना अकाउंट के: https://app.aspiran.in/app/#try", "", "Aspiran"]
        : [`Hello${merged.name ? " " + merged.name : ""},`, "", `Thanks for writing about ${merged.centre}. We'll get in touch within two working days.`, "", "Meanwhile, try what your students would see, no account needed: https://app.aspiran.in/app/#try", "", "Reply to this email if you have a question. A person reads it.", "", "Aspiran"]).join("\n") }).catch(() => false) : true;
    if (sent) await env.DB.prepare("UPDATE web_leads SET welcomed_at = ? WHERE visitor_id = ?").bind(now, b.visitorId).run().catch(() => {});
    return json({ ok: true, saved: Object.keys(merged).length, contact: true });
  }
  // The free sign-up on aspiran.in's locked pages (source "unlock/<where>", website JoinGate): its tick says "Aspiran can
  // message me about my prep", so they get the day 1, 3 and 7 follow-ups (lead-followups.ts). Other forms' wording
  // promises one email, so they don't.
  const unlock = /^unlock\//.test(str(b.source, 120));
  if (contact && unlock && (kind === "email" || kind === "phone")) await leadFollowEnrol(env, b.visitorId, kind, b.lang).catch((e) => console.warn("lead follow-up enrol failed", e));
  if (kind === "email" && !hadContact && mailOn(env)) {
    const app = (env.PUBLIC_BASE_URL || "https://app.aspiran.in").replace(/\/$/, "");
    const hi = b.lang === "hi";
    const q = "utm_source=email&utm_medium=email&utm_campaign=lead-followup&utm_content=d0";
    const sent = await sendMail(env, unlock ? { to: contact, subject: hi ? "Aspiran: सब कुछ खुल गया" : "Aspiran: everything is open for you",
      text: (hi
        ? ["नमस्ते,", "", "aspiran.in पर हर नोट, आंसर फ़्रेम, केस, लैब और वीडियो अब उस डिवाइस पर आपके लिए खुला है।", "",
          `जो पढ़ें वो भूलने से पहले वापस आए, इसके लिए फ़्री ऐप: ${app}/app/?${q}&lang=hi`, "",
          "कल हम एक छोटा ईमेल भेजेंगे: आज़माने लायक़ तीन चीज़ें। कुल तीन ईमेल, फिर बस। हर ईमेल में बंद करने का लिंक है।", "", "कोई सवाल हो तो इसी ईमेल का जवाब दीजिए।", "", "Aspiran"]
        : ["Hello,", "", "Every note, answer frame, case, lab and video on aspiran.in is now open for you on that device.", "",
          `When you want what you read to come back before you forget it, that's the free app: ${app}/app/?${q}`, "",
          "Tomorrow we'll send one short email with three things worth trying. Three emails in all, then we stop. Each one has a link to stop them.", "", "Reply to this email if you have a question. A person reads it.", "", "Aspiran"]).join("\n") } : { to: contact, subject: hi ? "Aspiran: आपकी जगह पक्की है" : "Your seat at Aspiran, and the way in",
      text: (hi
        ? [`नमस्ते${merged.name ? " " + merged.name : ""},`, "", "आपकी जगह पक्की है। इंतज़ार की ज़रूरत नहीं: Aspiran अभी खुला है।", "", `एक पूरा टॉपिक मुफ़्त आज़माइए, बिना अकाउंट के: ${app}/app/#try`, `या सीधे अंदर आइए: ${app}/app/`, "", "कोई सवाल हो तो इसी ईमेल का जवाब दीजिए।", "", "Aspiran"]
        : [`Hello${merged.name ? " " + merged.name : ""},`, "", "Your seat is saved. And there's no need to wait: Aspiran is open now.", "", `Try one whole topic free, no account needed: ${app}/app/#try`, `Or come straight in: ${app}/app/`, "", "Reply to this email if you have a question. A person reads it.", "", "Aspiran"]).join("\n") }).catch(() => false);
    if (sent) await env.DB.prepare("UPDATE web_leads SET welcomed_at = ? WHERE visitor_id = ?").bind(now, b.visitorId).run().catch(() => {});
  }
  return json({ ok: true, saved: Object.keys(merged).length, contact: !!contact, app: (env.PUBLIC_BASE_URL || "https://app.aspiran.in").replace(/\/$/, "") + "/app/#try" });
}

/** For the admin list: newest first, with contact details only for rows that have them. */
export async function listLeads(env: Env, limit: number, onlyContact: boolean) {
  await ensureSchema(env);
  const rows = await env.DB.prepare(
    `SELECT visitor_id, name, details, contact, contact_kind, lang, consent_at, source, first_seen, last_seen FROM web_leads
     ${onlyContact ? "WHERE contact IS NOT NULL" : ""} ORDER BY last_seen DESC LIMIT ?`,
  ).bind(limit).all<any>();
  return (rows.results ?? []).map((r) => ({ ...r, details: JSON.parse(r.details || "{}") }));
}
