import { type Env, bad, istDay, json } from "./shared";
import { type Staff, label } from "./staff";
import { ensureCampaignSchema, longLink, shortLink } from "./campaigns";

/**
 * Centre marketing (admin → Marketing → Centre marketing): account-based marketing to UPSC coaching centres.
 * Owner's brief, 8 Dec 2026: student outreach is retail (Campaigns); centres are accounts. Keep up to 1,000 centres,
 * researched from public pages, let the marketer fill in what research couldn't find, suggest the next step for each,
 * give ready-to-copy scripts, and log how every touch went. In-person visits are not an option.
 *
 * The words used here:
 * - A centre is one account (one branch of a chain is its own centre; `brand` groups a chain).
 * - Its stage is where it is in the pipeline: identified → owner found → contacted → replied → demo booked → trial → won
 *   (or lost). Logging a touch moves the stage forward by itself; the marketer can also set it by hand.
 * - A touch is one attempt (a call, a WhatsApp, an email...) with who picked up, how it went, notes and a follow-up date.
 * - A centre campaign is a normal campaign (mkt_campaigns) whose short name starts with "abm-". Each centre gets its own
 *   short links in it, one per channel (app.aspiran.in/go/<campaign>-<centre>-wa), so a click, a landing on
 *   aspiran.in/for-coaching and a demo booked there (lead source coaching:demo, with the link's tags) come back to the
 *   centre. These link rows live in mkt_posts but stay off the Campaigns week list.
 * Messages are never sent from here: the marketer copies them and sends them herself.
 */

// --- Schema ------------------------------------------------------------------------------------------------------

export const ABM_SCHEMA = [
  `CREATE TABLE IF NOT EXISTS abm_centres (id TEXT PRIMARY KEY, name TEXT NOT NULL, brand TEXT, city TEXT NOT NULL, state TEXT, locality TEXT, tier INTEGER,
    address TEXT, website TEXT, phone TEXT, whatsapp TEXT, email TEXT, owner_name TEXT, owner_role TEXT, owner_phone TEXT, owner_email TEXT,
    linkedin TEXT, instagram TEXT, youtube TEXT, facebook TEXT, telegram TEXT, maps TEXT, size TEXT, langs TEXT, mode TEXT, courses TEXT,
    source_url TEXT, confidence TEXT, research_note TEXT, people TEXT, notes TEXT,
    stage TEXT NOT NULL DEFAULT 'identified', stage_at TEXT, lost_reason TEXT, campaign TEXT, assigned TEXT, follow_up TEXT, priority INTEGER,
    touches INTEGER NOT NULL DEFAULT 0, last_touch_at TEXT, last_outcome TEXT, enriched_at TEXT, enriched_by TEXT,
    created_by TEXT, created_at TEXT NOT NULL, updated_at TEXT NOT NULL)`,
  `CREATE INDEX IF NOT EXISTS abm_centres_city ON abm_centres(city)`,
  `CREATE INDEX IF NOT EXISTS abm_centres_stage ON abm_centres(stage, follow_up)`,
  `CREATE TABLE IF NOT EXISTS abm_touches (id INTEGER PRIMARY KEY AUTOINCREMENT, centre TEXT NOT NULL, at TEXT NOT NULL, by TEXT, channel TEXT NOT NULL,
    person TEXT, outcome TEXT NOT NULL, script TEXT, note TEXT, follow_up TEXT, campaign TEXT, stage_before TEXT, stage_after TEXT)`,
  `CREATE INDEX IF NOT EXISTS abm_touches_centre ON abm_touches(centre, at)`,
  `CREATE INDEX IF NOT EXISTS abm_touches_at ON abm_touches(at)`,
];

let done = false;
export async function ensureAbmSchema(env: Env) {
  if (done) return;
  await ensureCampaignSchema(env);
  await env.DB.batch(ABM_SCHEMA.map((s) => env.DB.prepare(s)));
  done = true;
}

// --- Words ---------------------------------------------------------------------------------------------------------

export const STAGES: Record<string, string> = {
  identified: "Identified", owner_found: "Owner found", contacted: "Contacted", replied: "Replied", demo_booked: "Demo booked",
  trial: "Trial", won: "Won", lost: "Lost",
};
const ORDER = ["identified", "owner_found", "contacted", "replied", "demo_booked", "trial", "won"];
export const CHANNELS: Record<string, string> = {
  call: "Phone call", whatsapp: "WhatsApp", email: "Email", linkedin: "LinkedIn", instagram: "Instagram DM", sms: "SMS",
  faculty: "Through a teacher", referral: "Referral", website: "Website / form", other: "Other",
};
export const PEOPLE: Record<string, string> = {
  front_desk: "Front desk / counsellor", sales: "Sales / admissions", manager: "Centre manager", owner: "Owner / founder / director",
  faculty: "Teacher", nobody: "Nobody (no answer)", other: "Someone else",
};
/** How a touch went. `to` is the stage it moves the centre to (never backwards, except "lost"); `days` the default follow-up. */
export const OUTCOMES: Record<string, { label: string; to?: string; days?: number }> = {
  no_answer: { label: "No answer / switched off", to: "contacted", days: 1 },
  wrong_number: { label: "Wrong or dead number", days: 0 },
  gatekept: { label: "Front desk didn't pass me on", to: "contacted", days: 2 },
  message_left: { label: "Left a message for the owner", to: "contacted", days: 2 },
  owner_details: { label: "Got the owner's name or number", to: "owner_found", days: 0 },
  sent: { label: "Sent (no reply yet)", to: "contacted", days: 3 },
  callback: { label: "Owner said call back later", to: "replied", days: 2 },
  interested: { label: "Owner interested", to: "replied", days: 1 },
  later: { label: "Not now, maybe later", to: "replied", days: 30 },
  demo_booked: { label: "Demo booked", to: "demo_booked", days: 1 },
  demo_done: { label: "Demo done", to: "demo_booked", days: 2 },
  trial_started: { label: "Trial started (owner code given)", to: "trial", days: 3 },
  won: { label: "Won (paying or signed)", to: "won" },
  not_interested: { label: "Not interested", to: "lost" },
  note: { label: "Just a note" },
};
export const LOST_REASONS = ["Not interested", "Has its own app", "Price", "Too small", "Closed / moved", "Wrong fit (not UPSC)", "No reply after many tries", "Other"];
const TIER1 = /^(delhi|new delhi|mumbai|bengaluru|bangalore|hyderabad|chennai|kolkata|pune|ahmedabad)$/i;
const TIER2 = /^(patna|prayagraj|allahabad|lucknow|jaipur|indore|bhopal|varanasi|kanpur|ranchi|dehradun|chandigarh|nagpur|bhubaneswar|cuttack|guwahati|raipur|jodhpur|udaipur|kota|gwalior|jabalpur|agra|meerut|gorakhpur|ghaziabad|noida|gurugram|gurgaon|faridabad|ludhiana|amritsar|jalandhar|jammu|srinagar|shimla|surat|vadodara|rajkot|nashik|aurangabad|kochi|thiruvananthapuram|coimbatore|madurai|visakhapatnam|vijayawada|mysuru|mysore|mangaluru|hubli|dharwad|bareilly|aligarh|muzaffarpur|gaya|bhagalpur|darbhanga|jamshedpur|dhanbad|siliguri|ajmer|bikaner|ujjain|sagar|rewa|satna|haldwani|rohtak|hisar|panipat|karnal|bathinda|patiala|mohali|warangal|tirupati|guntur|nellore|salem|tiruchirappalli|trichy|kozhikode|thrissur|belagavi|kalaburagi|jhansi|mathura|moradabad|saharanpur|ayodhya|faizabad|sultanpur|azamgarh|ballia|deoria|basti|purnia|begusarai|arrah|chhapra|hazipur|sasaram|bokaro|hazaribagh|bilaspur|durg|bhilai|sambalpur|berhampur|imphal|shillong|agartala|aizawl|kohima|itanagar|gangtok|port blair|pondicherry|puducherry)$/i;
export const tierOf = (city: string) => (TIER1.test(city.trim()) ? 1 : TIER2.test(city.trim()) ? 2 : 3);

// --- Cleaning ------------------------------------------------------------------------------------------------------

const now = () => new Date().toISOString();
const addDays = (day: string, n: number) => new Date(Date.parse(day + "T00:00:00Z") + n * 86400_000).toISOString().slice(0, 10);
const text = (v: unknown, n: number) => String(v ?? "").replace(/\r\n/g, "\n").trim().slice(0, n);
const line = (v: unknown, n: number) => text(v, n).replace(/\s+/g, " ");
const isDay = (v: unknown) => typeof v === "string" && /^\d{4}-\d{2}-\d{2}$/.test(v);
export const abmCampaignOk = (v: unknown) => typeof v === "string" && /^abm-[a-z0-9][a-z0-9-]{1,27}$/.test(v);
export const centreIdOk = (v: unknown) => typeof v === "string" && /^c[0-9]{4,5}$/.test(v);

/** An Indian mobile or landline as +91XXXXXXXXXX (or the digits as typed, for landlines with STD codes); "" if empty. */
export function phoneOf(v: unknown): string | null {
  const raw = line(v, 40);
  if (!raw) return "";
  const d = raw.replace(/[^\d]/g, "");
  // A landline written with its STD code apart ("0612-2500961", "(0755) 4077441") is not a mobile, even when the digits could be one.
  const std = /^\(?0\d{2,4}\)?[\s-]/.test(raw);
  if (!std && (/^(91)?[6-9]\d{9}$/.test(d) || /^0[6-9]\d{9}$/.test(d))) return "+91" + d.slice(-10);
  if (/^0?\d{10,11}$/.test(d)) return "0" + d.replace(/^0/, "");
  return null;
}
const urlOf = (v: unknown) => {
  let s = line(v, 300);
  if (!s) return "";
  if (!/^https?:\/\//i.test(s)) s = "https://" + s;
  try { const u = new URL(s); return /\./.test(u.hostname) ? u.toString() : null; } catch { return null; }
};

/** Every field the marketer can set, with how to clean it. A string back is the reason it was refused. */
const FIELDS: Record<string, (v: unknown) => unknown> = {
  name: (v) => line(v, 120) || null, brand: (v) => line(v, 80), city: (v) => line(v, 60) || null, state: (v) => line(v, 40), locality: (v) => line(v, 80),
  tier: (v) => (v === "" || v == null ? null : [1, 2, 3].includes(Number(v)) ? Number(v) : null), address: (v) => line(v, 300),
  website: urlOf, phone: phoneOf, whatsapp: phoneOf, email: (v) => { const s = line(v, 120).toLowerCase(); return !s ? "" : /^\S+@\S+\.\S+$/.test(s) ? s : null; },
  owner_name: (v) => line(v, 80), owner_role: (v) => line(v, 60), owner_phone: phoneOf,
  owner_email: (v) => { const s = line(v, 120).toLowerCase(); return !s ? "" : /^\S+@\S+\.\S+$/.test(s) ? s : null; },
  linkedin: urlOf, instagram: urlOf, youtube: urlOf, facebook: urlOf, telegram: urlOf, maps: urlOf,
  size: (v) => (["small", "medium", "large", ""].includes(String(v ?? "")) ? String(v ?? "") : ""), langs: (v) => (["hi", "en", "both", ""].includes(String(v ?? "")) ? String(v ?? "") : ""),
  mode: (v) => (["offline", "online", "both", ""].includes(String(v ?? "")) ? String(v ?? "") : ""), courses: (v) => line(v, 200),
  source_url: urlOf, confidence: (v) => (["high", "medium", "low", ""].includes(String(v ?? "")) ? String(v ?? "") : ""), research_note: (v) => text(v, 500),
  people: (v) => text(v, 1500), notes: (v) => text(v, 3000), assigned: (v) => line(v, 60), follow_up: (v) => (v === "" || v == null ? "" : isDay(v) ? v : null),
  priority: (v) => (v === "" || v == null ? null : [1, 2, 3].includes(Number(v)) ? Number(v) : null),
  campaign: (v) => (v === "" || v == null ? "" : abmCampaignOk(v) ? v : null),
};
const NULLABLE_NUM = new Set(["tier", "priority"]);
const LABELS: Record<string, string> = { phone: "Phone", whatsapp: "WhatsApp", email: "Email", owner_phone: "Owner's phone", owner_email: "Owner's email", website: "Website", follow_up: "Follow-up date", campaign: "Campaign" };

/** The given fields, cleaned. Only keys present in b are returned (so an inline edit changes one thing). */
export function cleanFields(b: any): Record<string, unknown> | string {
  const out: Record<string, unknown> = {};
  for (const [k, fn] of Object.entries(FIELDS)) {
    if (!(k in (b ?? {}))) continue;
    const v = fn(b[k]);
    if (v === null && !NULLABLE_NUM.has(k) && !(k === "name" || k === "city")) return `${LABELS[k] ?? k}: that doesn't look right.`;
    out[k] = v === "" ? null : v;
  }
  if ("name" in out && !out.name) return "The centre needs a name.";
  if ("city" in out && !out.city) return "The centre needs a city.";
  return out;
}

/** What's still missing for a centre to be worked: the owner's name, a way to reach someone, and the owner's own line. (Email and socials are nice to have, not counted.) */
export function missingOf(c: any): string[] {
  const m: string[] = [];
  if (!c.owner_name) m.push("owner name");
  if (!c.owner_phone && !c.whatsapp && !c.phone) m.push("phone or WhatsApp");
  if (!c.owner_phone && !c.owner_email && c.owner_name) m.push("owner's direct contact");
  return m;
}

// --- Links ---------------------------------------------------------------------------------------------------------

/** The per-centre link channels: key → [utm_source, utm_medium, label]. */
export const LINKS: Record<string, [string, string, string]> = {
  wa: ["whatsapp", "message", "WhatsApp to the owner"], fd: ["whatsapp", "forward", "WhatsApp for the front desk to forward"],
  em: ["email", "message", "Email"], li: ["linkedin", "message", "LinkedIn / Instagram DM"],
};
const DEFAULT_TARGET = "https://aspiran.in/for-coaching/";
export const linkId = (campaign: string, centre: string, ch: string) => `${campaign}-${centre}-${ch}`;

/** Makes the centre's short links in its campaign (once), so clicks and demo bookings come back to it. */
async function ensureLinks(env: Env, c: any, campaign: string, by: string) {
  const camp = await env.DB.prepare("SELECT id, target FROM mkt_campaigns WHERE id = ?").bind(campaign).first<any>();
  if (!camp) return [];
  const t = now(), target = camp.target || DEFAULT_TARGET;
  await env.DB.batch(Object.entries(LINKS).map(([k, [ch, fm, lab]]) => env.DB.prepare(
    `INSERT INTO mkt_posts (id, campaign, title, channel, format, lang, body, target, status, notes, created_by, created_at, updated_at)
     VALUES (?, ?, ?, ?, ?, 'both', NULL, ?, 'draft', 'Centre marketing link', ?, ?, ?) ON CONFLICT(id) DO NOTHING`,
  ).bind(linkId(campaign, c.id, k), campaign, `${c.name}, ${c.city}: ${lab}`, ch, fm, target, by, t, t)));
  return Object.keys(LINKS).map((k) => linkId(campaign, c.id, k));
}

/** The first centre campaign, made on first use, so every centre has links from day one. */
export const DEFAULT_CAMPAIGN = { id: "abm-pilot", name: "Centres: free 30-day pilot (owners first)", target: DEFAULT_TARGET,
  aim: "Reach the owner of each centre and get a free 30-day pilot started for one batch. Tier-2 cities first." };
async function ensureDefaultCampaign(env: Env) {
  const t = now();
  await env.DB.prepare(`INSERT INTO mkt_campaigns (id, name, aim, magnet, target, status, notes, plan, created_by, created_at, updated_at)
    VALUES (?, ?, ?, 'coaching', ?, 'on', 'Centre marketing (ABM). Links per centre; see Admin → Centre marketing.', 0, 'centre marketing', ?, ?) ON CONFLICT(id) DO NOTHING`)
    .bind(DEFAULT_CAMPAIGN.id, DEFAULT_CAMPAIGN.name, DEFAULT_CAMPAIGN.aim, DEFAULT_CAMPAIGN.target, t, t).run();
}

// --- Scripts -------------------------------------------------------------------------------------------------------

export type Script = { id: string; label: string; channel: string; when: string; text: string; subject?: string };

/** Ready-to-copy words for one centre, in Hinglish (Roman Hindi) or English. The sender's first name signs them. */
export function scriptsFor(c: any, links: Record<string, string>, lang: "hi" | "en", sender: string): Script[] {
  // The person signs as themselves; a shared key ("Owner key", "Admin") signs as Pooja, who does the outreach.
  const me = !sender || /key|owner|admin|staff/i.test(sender) ? "Pooja" : sender.split(/[\s(·,]/)[0] || "Pooja";
  const owner = c.owner_name ? c.owner_name.replace(/^(dr\.?|mr\.?|mrs\.?|ms\.?|shri|smt\.?)\s+/i, (m: string) => m) : "";
  const ji = owner ? `${owner} ji` : lang === "hi" ? "Sir/Ma'am" : "Sir/Ma'am";
  const centre = c.name, city = c.city;
  const wa = links.wa ?? DEFAULT_TARGET, fd = links.fd ?? DEFAULT_TARGET, em = links.em ?? DEFAULT_TARGET, li = links.li ?? DEFAULT_TARGET;
  const hi = lang === "hi";
  const s: Script[] = [];
  s.push({ id: "desk_call", channel: "call", label: "Call the front desk: ask for the owner by name", when: "First call, or when you don't have the owner's own number",
    text: hi ? [
      `Namaste, main ${me} bol rahi hoon, Aspiran se.`,
      owner ? `${ji} se do minute baat karni thi. Kya woh abhi available hain?` : `Aapke centre ke director ya owner kaun hain? Unka naam bata denge? Mujhe unse do minute baat karni thi.`,
      "",
      "(Agar poochein \"kis baare mein?\")",
      `${centre} ke students ke liye ek free cheez hai: 30 din ka free pilot, current affairs, PYQs aur daily revision, Hindi aur English mein, aapke centre ke naam ke saath. Centre ka koi kharcha nahi. Yeh decision ${owner ? owner + " ji" : "owner"} ka hoga, isliye unse baat karni hai.`,
      "",
      "(Agar \"abhi nahi hain\" ya \"number nahi de sakte\")",
      `Koi baat nahi. Main aapko WhatsApp pe ek chhota message bhej deti hoon, aap please ${owner ? owner + " ji" : "owner"} ko forward kar dijiye. Aapka WhatsApp number yahi hai? Aur woh kis time free hote hain, main tab call kar loongi.`,
    ].join("\n") : [
      `Hello, this is ${me} from Aspiran.`,
      owner ? `Could I speak to ${owner} for two minutes, please? Is ${owner} available now?` : "Who is the director or owner of the centre? May I have their name? I'd like two minutes with them.",
      "",
      "(If they ask what it's about)",
      `It's something free for ${centre}'s students: a 30-day pilot with current affairs, PYQs and daily revision in Hindi and English, under your centre's name. No cost to the centre. It's ${owner || "the owner"}'s call, so I'd like to tell them directly.`,
      "",
      "(If they're not in, or you can't share their number)",
      `No problem. I'll WhatsApp you a short note; please forward it to ${owner || "the owner"}. Is this number on WhatsApp? And when are they usually free? I'll call then.`,
    ].join("\n") });
  s.push({ id: "desk_forward", channel: "whatsapp", label: "WhatsApp for the front desk to forward", when: "Right after a front-desk call: gives them a reason to pass it up",
    text: hi ? [
      `Namaste! Main ${me}, Aspiran se. Abhi call pe baat hui thi.`,
      `Please yeh message ${owner ? owner + " ji" : "director/owner sir/ma'am"} ko forward kar dijiye 🙏`,
      "",
      `${centre} ke students ke liye: 30 din ka FREE pilot.`,
      "• Roz ke current affairs UPSC ki nazar se, Hindi + English",
      "• PYQs answer key ke saath, roz 3 revision sawaal",
      "• Aapke centre ka naam aur logo, teachers dekh sakte hain kaun peeche reh raha hai",
      "Centre ka koi kharcha nahi, koi card nahi.",
      "",
      `2 minute mein dekhiye: ${fd}`,
      "",
      `${me}, Aspiran`,
    ].join("\n") : [
      `Hello! This is ${me} from Aspiran, we just spoke on the phone.`,
      `Please forward this to ${owner || "the director/owner"} 🙏`,
      "",
      `For ${centre}'s students: a FREE 30-day pilot.`,
      "• Daily current affairs the UPSC way, Hindi + English",
      "• PYQs with answer keys, 3 revision questions a day",
      "• Your centre's name and logo; teachers see who is falling behind",
      "No cost to the centre, no card.",
      "",
      `A 2-minute look: ${fd}`,
      "",
      `${me}, Aspiran`,
    ].join("\n") });
  s.push({ id: "owner_wa", channel: "whatsapp", label: "WhatsApp the owner: first message", when: "As soon as you have the owner's own number",
    text: hi ? [
      `Namaste ${ji}, main ${me}, Aspiran se.`,
      "",
      `${centre} ke ek batch ke liye hum 30 din ka free pilot de rahe hain. Students ko milta hai roz ke current affairs UPSC ki nazar se, PYQs aur roz 3 revision sawaal, Hindi aur English mein, aapke centre ke naam aur logo ke saath. Aapke teachers ek console mein doubts, study plan aur kaun peeche hai, sab dekh sakte hain.`,
      "",
      `Centre ka koi kharcha nahi. 2 minute ka look: ${wa}`,
      "",
      "Kya is hafte 15 minute ka call ho sakta hai? Aap jo time bolein.",
    ].join("\n") : [
      `Hello ${ji}, this is ${me} from Aspiran.`,
      "",
      `We're offering ${centre} a free 30-day pilot for one batch. Students get daily current affairs the UPSC way, PYQs and 3 revision questions a day, in Hindi and English, under your centre's name and logo. Your teachers see doubts, study plans and who is falling behind in one console.`,
      "",
      `No cost to the centre. A 2-minute look: ${wa}`,
      "",
      "Could we do a 15-minute call this week? Any time that suits you.",
    ].join("\n") });
  s.push({ id: "owner_follow1", channel: "whatsapp", label: "Follow-up 1 (about 3 days later)", when: "No reply to the first message",
    text: hi ? [
      `${ji}, ek chhota follow-up 🙂`,
      `Ek baat jo centres ko sabse useful lagti hai: har student ka roz ka revision teacher ko dikhta hai, toh test se pehle pata chal jaata hai kaun peeche hai.`,
      `Ek batch pe 30 din free try kar sakte hain, setup 10 minute ka: ${wa}`,
      "Aap bolein toh main kal call kar loon?",
    ].join("\n") : [
      `${ji}, a quick follow-up 🙂`,
      "What centres find most useful: teachers see each student's daily revision, so they know who is behind before the test, not after.",
      `You can try it free on one batch for 30 days; setup takes 10 minutes: ${wa}`,
      "Shall I call you tomorrow?",
    ].join("\n") });
  s.push({ id: "owner_follow2", channel: "whatsapp", label: "Follow-up 2 (about a week later, last one)", when: "Still no reply: close the loop politely",
    text: hi ? [
      `${ji}, main aur message nahi karungi, bas itna: agar kabhi students ke liye Hindi mein roz ka revision aur current affairs chahiye ho, ${centre} ke liye 30 din ka free pilot khula hai.`,
      `Link: ${wa}`,
      "Dhanyavaad 🙏",
    ].join("\n") : [
      `${ji}, I won't keep messaging; just this: if you ever want daily revision and current affairs in Hindi and English for your students, a free 30-day pilot is open for ${centre}.`,
      `Link: ${wa}`,
      "Thank you 🙏",
    ].join("\n") });
  s.push({ id: "owner_call", channel: "call", label: "Call with the owner: 60-second talk", when: "When the owner picks up or calls back",
    text: hi ? [
      `${ji}, namaste, main ${me}, Aspiran se. Do minute milenge?`,
      "",
      "1. Aapke students ka sabse bada issue kya hai: current affairs ka regular revision, ya Hindi medium ka material? (Suniye. Unke shabd note kijiye.)",
      `2. Aspiran yahi karta hai: roz ke current affairs UPSC ki nazar se, PYQs, aur har din pichhle padhe hue se 3 sawaal, Hindi aur English mein. ${centre} ke naam aur logo ke saath.`,
      "3. Teachers ko console milta hai: doubts, study plan, aur kaun peeche reh raha hai.",
      "4. Ek batch pe 30 din free. Centre ka koi kharcha nahi. Aap students ko ek code denge, bas.",
      "5. Kya hum is hafte 15 minute ka screen-share demo kar lein? Kaunsa din theek rahega?",
      "",
      "Agar woh kahein:",
      "• \"Hamara apna app hai\" → Yeh uske saath chalta hai: roz ka revision aur current affairs, jo aapke teachers ka time bachata hai. Ek batch pe try karke dekhiye.",
      "• \"Students use nahi karenge\" → Isliye pilot hai. 30 din baad aap khud dekh lenge kitne students roz aaye.",
      "• \"Price kya hai?\" → Pilot free hai. Pilot ke baad, agar aap continue karna chahein, tab baat karte hain, per student ka chhota sa fee hai.",
      "• \"Data?\" → Centre sirf apne students ka centre wala kaam dekhta hai. Unke private chats aur baaki cheezein private rehti hain.",
    ].join("\n") : [
      `${ji}, hello, this is ${me} from Aspiran. Do you have two minutes?`,
      "",
      "1. What's your students' biggest struggle: keeping up with current affairs revision, or good Hindi-medium material? (Listen. Note their words.)",
      `2. Aspiran does exactly this: daily current affairs the UPSC way, PYQs, and 3 questions a day from what they read before, in Hindi and English, under ${centre}'s name and logo.`,
      "3. Teachers get a console: doubts, study plans, and who is falling behind.",
      "4. Free for 30 days on one batch. No cost to the centre. You give students a code, that's it.",
      "5. Can we do a 15-minute screen-share demo this week? Which day works?",
      "",
      "If they say:",
      "• \"We have our own app\" → This sits next to it: daily revision and current affairs, which saves your teachers time. Try it on one batch.",
      "• \"Students won't use it\" → That's what the pilot is for. In 30 days you'll see how many came back every day.",
      "• \"What does it cost?\" → The pilot is free. If you want to continue after it, there's a small fee per student; we'll talk then.",
      "• \"Data?\" → The centre sees only its students' centre work. Their private chats and everything else stay private.",
    ].join("\n") });
  s.push({ id: "owner_email", channel: "email", label: "Email the owner", when: "When you have an email (or as a second channel after WhatsApp)",
    subject: hi ? `${centre} ke students ke liye 30 din ka free pilot` : `A free 30-day pilot for ${centre}'s students`,
    text: hi ? [
      `Namaste ${ji},`,
      "",
      `Main ${me}, Aspiran se. Hum ${centre}, ${city} ke ek batch ke liye 30 din ka free pilot offer kar rahe hain.`,
      "",
      "Students ko: roz ke current affairs UPSC ki nazar se, PYQs answer key ke saath, aur roz 3 revision sawaal, Hindi aur English mein, aapke centre ke naam aur logo ke saath.",
      "Teachers ko: ek console jismein doubts, study plans aur kaun peeche reh raha hai.",
      "",
      `Centre ka koi kharcha nahi. 2 minute mein dekhiye: ${em}`,
      "",
      "Kya is hafte 15 minute ka call ho sakta hai? Bas reply mein ek time likh dijiye.",
      "",
      `${me}`,
      "Aspiran · aspiran.in",
    ].join("\n") : [
      `Dear ${ji},`,
      "",
      `I'm ${me} from Aspiran. We'd like to offer ${centre}, ${city} a free 30-day pilot for one batch.`,
      "",
      "Students get daily current affairs the UPSC way, PYQs with answer keys, and 3 revision questions a day, in Hindi and English, under your centre's name and logo.",
      "Teachers get a console with doubts, study plans and who is falling behind.",
      "",
      `There's no cost to the centre. A 2-minute look: ${em}`,
      "",
      "Could we have a 15-minute call this week? Just reply with a time that suits you.",
      "",
      `${me}`,
      "Aspiran · aspiran.in",
    ].join("\n") });
  s.push({ id: "dm", channel: "linkedin", label: "LinkedIn or Instagram DM (short)", when: "When the owner is active there, or WhatsApp got no reply",
    text: hi
      ? `Namaste ${ji}! Main ${me}, Aspiran se. ${centre} ke ek batch ke liye 30 din ka free pilot: roz ke current affairs, PYQs aur revision, Hindi + English, aapke centre ke naam se. 2 minute ka look: ${li}. Kya 15 minute ka call ho sakta hai?`
      : `Hello ${ji}! I'm ${me} from Aspiran. A free 30-day pilot for one batch at ${centre}: daily current affairs, PYQs and revision, Hindi + English, under your centre's name. A 2-minute look: ${li}. Could we do a 15-minute call?` });
  s.push({ id: "faculty", channel: "whatsapp", label: "Ask a teacher who teaches there", when: "Front desk keeps blocking you: teachers who teach at several centres know the owners",
    text: hi ? [
      `Namaste Sir/Ma'am, main ${me}, Aspiran se. Aap ${centre} mein padhate hain na?`,
      `Hum centres ko students ke liye 30 din ka free pilot de rahe hain (roz ka revision aur current affairs, Hindi + English). Kya aap ${owner ? owner + " ji" : "owner/director"} se ek intro karwa sakte hain, ya unka number share kar sakte hain? Aapke students ke liye bhi free hai.`,
      `Ek baar dekhiye: ${wa}`,
    ].join("\n") : [
      `Hello Sir/Ma'am, I'm ${me} from Aspiran. You teach at ${centre}, don't you?`,
      `We're giving centres a free 30-day pilot for their students (daily revision and current affairs, Hindi + English). Could you introduce me to ${owner || "the owner/director"}, or share their number? It's free for your students too.`,
      `Have a look: ${wa}`,
    ].join("\n") });
  s.push({ id: "demo_confirm", channel: "whatsapp", label: "Confirm the demo (day before)", when: "After a demo is booked",
    text: hi
      ? `Namaste ${ji}, kal ka 15 minute ka demo confirm kar rahi hoon. Main Google Meet ka link bhej doongi. Agar ek teacher bhi saath ho toh aur achha. Time badalna ho toh bas bata dijiye. ${me}, Aspiran`
      : `Hello ${ji}, confirming our 15-minute demo tomorrow. I'll send a Google Meet link. It helps if one teacher can join too. If the time needs to change, just tell me. ${me}, Aspiran` });
  s.push({ id: "trial_start", channel: "whatsapp", label: "Start the pilot (after the demo)", when: "Owner said yes: give the owner code from Admin → Coaching centres",
    text: hi ? [
      `${ji}, dhanyavaad! ${centre} ka 30 din ka pilot shuru karte hain.`,
      "1. Yeh owner code hai: [owner code from Admin → Coaching centres]",
      "2. app.aspiran.in/institute kholiye, apne Google account se sign in kijiye, code daaliye.",
      "3. Ek batch banaiye aur student code apne batch ke WhatsApp group mein daal dijiye.",
      "Pilot mein har student ko Aspiran Plus free hai. Koi dikkat ho toh mujhe yahin message kijiye.",
    ].join("\n") : [
      `${ji}, thank you! Let's start ${centre}'s 30-day pilot.`,
      "1. Your owner code: [owner code from Admin → Coaching centres]",
      "2. Open app.aspiran.in/institute, sign in with your Google account, and enter the code.",
      "3. Make a batch and share the student code in your batch's WhatsApp group.",
      "Every student gets Aspiran Plus free during the pilot. Message me here if anything is unclear.",
    ].join("\n") });
  s.push({ id: "trial_checkin", channel: "whatsapp", label: "Pilot check-in (day 3 and day 10)", when: "During the pilot",
    text: hi
      ? `${ji}, pilot kaisa chal raha hai? Kitne students ne join kiya? Agar students tak code nahi pahuncha, main ek chhota Hindi message bana deti hoon jo aap group mein daal sakein. Koi feedback ho toh zaroor bataiye 🙏`
      : `${ji}, how is the pilot going? How many students have joined? If the code hasn't reached them, I can write a short message for your batch group. Any feedback is welcome 🙏` });
  return s;
}

// --- Suggestions ---------------------------------------------------------------------------------------------------

export type Next = { title: string; why: string; scripts: string[]; tone: "now" | "soon" | "wait" | "done"; research?: boolean };

/**
 * The next step for one centre, from what we know and what happened last. Built in the owner's advice (8 Dec 2026):
 * find the owner by name first, ask for them by name, WhatsApp the owner directly with a short look and a one-line
 * value, give the front desk a reason to pass it up, go through teachers who teach at several centres, tier-2 first.
 */
export function nextFor(c: any, recent: any[], signals: { click: number; land: number; leads: number; demo: boolean }, today = istDay()): Next {
  const last = recent[0];
  const tries = recent.filter((t) => t.outcome !== "note").length;
  const due = c.follow_up && c.follow_up <= today;
  const directLine = c.owner_phone || (c.owner_name && c.whatsapp);
  const gatekept = recent.filter((t) => t.outcome === "gatekept").length;
  const silent = recent.filter((t) => ["sent", "no_answer", "message_left"].includes(t.outcome)).length;
  if (c.stage === "won") return { title: "Keep them happy", why: "Check in every two weeks: how many students use it, what teachers want next. Ask for one referral to another centre owner.", scripts: ["trial_checkin"], tone: "done" };
  if (c.stage === "lost") return { title: "Parked", why: c.lost_reason ? `Lost: ${c.lost_reason}. Try again in 3 months with something new, if it fits.` : "Try again in 3 months with something new, if it fits.", scripts: [], tone: "done" };
  if (signals.demo && ORDER.indexOf(c.stage) < ORDER.indexOf("demo_booked"))
    return { title: "They booked a demo on the website", why: "Someone from this centre booked a demo through its link. Call or WhatsApp to confirm the time, then log it as \"Demo booked\".", scripts: ["demo_confirm", "owner_call"], tone: "now" };
  if ((signals.click || signals.land) && ["contacted", "owner_found"].includes(c.stage))
    return { title: "They opened your link", why: `The link was opened ${signals.click + signals.land} time(s). Good moment to call the owner while it's fresh.`, scripts: ["owner_call", "owner_follow1"], tone: "now" };
  if (c.stage === "trial") return { title: due ? "Pilot check-in is due" : "Pilot running", why: "Check in on day 3 and day 10: how many students joined, any problem with codes. Near day 25, ask whether they want to continue.", scripts: ["trial_checkin"], tone: due ? "now" : "wait" };
  if (c.stage === "demo_booked") {
    if (last?.outcome === "demo_done") return { title: "Start the pilot", why: "The demo is done. Send the owner code and the three steps today, while it's fresh.", scripts: ["trial_start"], tone: "now" };
    return { title: due ? "Confirm the demo" : "Demo booked", why: "Confirm the day before. After the demo, log \"Demo done\" or \"Trial started\".", scripts: ["demo_confirm", "trial_start"], tone: due ? "now" : "wait" };
  }
  if (c.stage === "replied") {
    if (last?.outcome === "later") return { title: due ? "Their \"later\" is now" : "Asked to wait", why: "They said not now. Come back on the follow-up date with one new thing (a new feature, a nearby centre that started).", scripts: ["owner_follow1"], tone: due ? "now" : "wait" };
    return { title: "Book the demo", why: "They replied. Offer two times for a 15-minute screen-share demo, today or tomorrow. A teacher joining helps.", scripts: ["owner_call", "demo_confirm"], tone: "now" };
  }
  if (!c.owner_name) return { title: "Find the owner's name first", why: "Calls without a name stop at the front desk. Look at the website's About page, Google Maps (owners often reply to reviews), the centre's YouTube channel, and LinkedIn. Or ask the front desk: \"Director kaun hain?\"",
    scripts: ["desk_call"], tone: "now", research: true };
  if (!c.owner_phone && !c.whatsapp && !c.phone && !c.email) return { title: "Find a way to reach them", why: "No phone, WhatsApp or email yet. Check Google Maps, Justdial, the website's contact page and Instagram bio.", scripts: [], tone: "now", research: true };
  if (c.stage === "identified" || c.stage === "owner_found") {
    if (directLine) return { title: `WhatsApp ${c.owner_name} directly`, why: "You have the owner's name and a number. A short WhatsApp with the 2-minute look works better than a cold call. Then call the next day.", scripts: ["owner_wa", "owner_call"], tone: "now" };
    return { title: `Call and ask for ${c.owner_name} by name`, why: "Asking for the owner by name gets past the front desk more often. If they won't connect you, send the forward message so they have a reason to pass it up.", scripts: ["desk_call", "desk_forward"], tone: "now" };
  }
  // Contacted: follow up, change channel after a few tries, park after many.
  if (tries >= 6) return { title: "Park it or try a teacher", why: `${tries} tries with no real reply. Either ask a teacher who teaches there for an intro, or mark it lost ("No reply after many tries") and move on.`, scripts: ["faculty"], tone: due ? "now" : "soon" };
  if (gatekept >= 2) return { title: "Go round the front desk", why: `The front desk stopped you ${gatekept} times. Try a teacher who teaches there (many teach at 2-3 centres), the owner on LinkedIn or Instagram, or email.`, scripts: ["faculty", "dm", "owner_email"], tone: due ? "now" : "soon" };
  if (silent >= 2 && last?.channel === "whatsapp") return { title: "Try another channel", why: "Two WhatsApps without a reply. Call the owner (by name), or email or DM them.", scripts: ["owner_call", "owner_email", "dm"], tone: due ? "now" : "soon" };
  if (silent >= 3) return { title: "Last follow-up", why: "Send the polite last message, then wait. Many owners reply weeks later.", scripts: ["owner_follow2"], tone: due ? "now" : "soon" };
  if (last?.outcome === "no_answer") return { title: "Call again at another time", why: "No answer last time. Try late morning (11-12) or after 4 pm, when classes break. Or WhatsApp.", scripts: ["desk_call", "owner_wa"], tone: due ? "now" : "soon" };
  if (last?.outcome === "gatekept" || last?.outcome === "message_left") return { title: "Send the forward message", why: "Give the front desk something easy to pass up, then follow up in two days asking for the owner by name.", scripts: ["desk_forward", "owner_follow1"], tone: due ? "now" : "soon" };
  return { title: due ? "Follow up today" : "Waiting for a reply", why: due ? "The follow-up date is here. Send follow-up 1 (short, one new reason)." : `Next follow-up ${c.follow_up ? "on " + c.follow_up : "in a few days"}.`, scripts: ["owner_follow1", "owner_call"], tone: due ? "now" : "wait" };
}

/** Search pages that help find the owner and contacts (Pooja opens them herself). */
export function researchLinks(c: any) {
  const q = (s: string) => encodeURIComponent(s);
  const nm = `"${c.name}" ${c.city}`;
  return [
    ["Owner on Google", `https://www.google.com/search?q=${q(`${nm} founder OR director OR owner`)}`],
    ["Google Maps", `https://www.google.com/maps/search/${q(`${c.name} ${c.locality ?? ""} ${c.city}`.replace(/\s+/g, " "))}`],
    ["Justdial", `https://www.google.com/search?q=${q(`${c.name} ${c.city} site:justdial.com`)}`],
    ["LinkedIn", `https://www.linkedin.com/search/results/all/?keywords=${q(`${c.name} ${c.city} founder`)}`],
    ["YouTube", `https://www.youtube.com/results?search_query=${q(`${c.name} ${c.city}`)}`],
    ["Instagram", `https://www.google.com/search?q=${q(`${c.name} ${c.city} site:instagram.com`)}`],
  ];
}

// --- Reading -------------------------------------------------------------------------------------------------------

const all = async <T = any>(env: Env, sql: string, ...b: unknown[]) => ((await env.DB.prepare(sql).bind(...b).all<T>()).results ?? []);

/** Clicks and landings per centre (all its link ids), and website leads that carry one of its links' tags. */
async function signalsFor(env: Env, ids: string[]) {
  const out = new Map<string, { click: number; land: number; visit: number; leads: number; demo: boolean }>();
  for (const id of ids) out.set(id, { click: 0, land: 0, visit: 0, leads: 0, demo: false });
  if (!ids.length) return out;
  const rows = await all<{ content: string; step: string; n: number }>(env,
    "SELECT content, step, SUM(n) AS n FROM mkt_touch WHERE campaign LIKE 'abm-%' AND step IN ('click', 'land', 'visit') GROUP BY content, step");
  for (const r of rows) {
    const m = /-(c\d{4,5})-[a-z]{2}$/.exec(r.content);
    const s = m && out.get(m[1]);
    if (s) (s as any)[r.step] += r.n;
  }
  const leads = await all<{ details: string; source: string | null }>(env, "SELECT details, source FROM web_leads WHERE details LIKE '%abm-%' LIMIT 2000").catch(() => []);
  for (const l of leads) {
    const m = /abm-[a-z0-9-]+-(c\d{4,5})-[a-z]{2}/.exec(l.details);
    const s = m && out.get(m[1]);
    if (s) { s.leads++; if (/coaching:demo/.test(l.source ?? "")) s.demo = true; }
  }
  return out;
}

const LIST_COLS = `id, name, brand, city, state, locality, tier, website, phone, whatsapp, email, owner_name, owner_role, owner_phone, owner_email, linkedin, instagram, youtube, facebook,
  size, langs, mode, source_url, confidence, stage, stage_at, lost_reason, campaign, assigned, follow_up, priority, touches, last_touch_at, last_outcome, enriched_at, updated_at`;

/** Everything the page needs in one call: up to 1,000 centres (light columns), campaigns, counts and words. */
export async function abmOverview(env: Env) {
  await ensureAbmSchema(env);
  await ensureDefaultCampaign(env);
  const today = istDay();
  const centres = await all<any>(env, `SELECT ${LIST_COLS} FROM abm_centres ORDER BY COALESCE(priority, 9), tier = 2 DESC, city, name LIMIT 3000`);
  const sig = await signalsFor(env, centres.map((c) => c.id));
  const recentByCentre = new Map<string, any[]>();
  for (const t of await all<any>(env, "SELECT centre, at, channel, person, outcome FROM abm_touches WHERE at >= ? ORDER BY at DESC", new Date(Date.now() - 120 * 86400_000).toISOString()))
    (recentByCentre.get(t.centre) ?? recentByCentre.set(t.centre, []).get(t.centre)!).push(t);
  const rows = centres.map((c) => {
    const s = sig.get(c.id)!;
    return { ...c, missing: missingOf(c), next: nextFor(c, recentByCentre.get(c.id) ?? [], s, today), signals: s };
  });
  const campaigns = await all<any>(env, "SELECT id, name, aim, target, status FROM mkt_campaigns WHERE id LIKE 'abm-%' ORDER BY created_at");
  return { today, centres: rows, campaigns, stages: STAGES, channels: CHANNELS, people: PEOPLE,
    outcomes: Object.fromEntries(Object.entries(OUTCOMES).map(([k, v]) => [k, v.label])), lostReasons: LOST_REASONS, defaultCampaign: DEFAULT_CAMPAIGN.id };
}

/** One centre in full: fields, every touch, its links, signals, the next step and the scripts. */
export async function abmCentre(env: Env, s: Staff, id: string, url: URL, origin: string) {
  await ensureAbmSchema(env);
  await ensureDefaultCampaign(env);
  const c = await env.DB.prepare("SELECT * FROM abm_centres WHERE id = ?").bind(id).first<any>();
  if (!c) return bad("No such centre.", 404);
  const campaign = c.campaign || DEFAULT_CAMPAIGN.id;
  const linkIds = await ensureLinks(env, c, campaign, label(s));
  const posts = linkIds.length ? await all<any>(env, `SELECT id, campaign, channel, format, target FROM mkt_posts WHERE id IN (${linkIds.map(() => "?").join(",")})`, ...linkIds) : [];
  const links: Record<string, string> = {}, longs: Record<string, string> = {};
  for (const k of Object.keys(LINKS)) { const p = posts.find((x) => x.id.endsWith("-" + k)); if (p) { links[k] = shortLink(origin, p.id); longs[k] = longLink(p); } }
  const touches = await all<any>(env, "SELECT * FROM abm_touches WHERE centre = ? ORDER BY at DESC LIMIT 200", id);
  const sig = (await signalsFor(env, [id])).get(id)!;
  const leads = await all<any>(env, "SELECT visitor_id, name, contact, source, details, first_seen FROM web_leads WHERE details LIKE ? ORDER BY first_seen DESC LIMIT 20", `%-${id}-%`).catch(() => []);
  const lang = url.searchParams.get("lang") === "en" ? "en" : "hi";
  return json({
    centre: { ...c, missing: missingOf(c) }, campaign, touches, links, longs, signals: sig,
    leads: leads.map((l) => { let d: any = {}; try { d = JSON.parse(l.details); } catch { /* */ } return { name: l.name, contact: l.contact, source: l.source, first_seen: l.first_seen, centre: d.centre, city: d.city, role: d.role, students: d.students }; }),
    next: nextFor(c, touches, sig), scripts: scriptsFor(c, links, lang, label(s)), lang, research: researchLinks(c),
    linkLabels: Object.fromEntries(Object.entries(LINKS).map(([k, v]) => [k, v[2]])),
  });
}

// --- Writing -------------------------------------------------------------------------------------------------------

async function newCentreId(env: Env) {
  const r = await env.DB.prepare("SELECT MAX(CAST(substr(id, 2) AS INTEGER)) AS n FROM abm_centres WHERE id GLOB 'c[0-9]*'").first<{ n: number | null }>();
  const n = (r?.n ?? 0) + 1;
  return "c" + String(n).padStart(4, "0");
}
const ENRICH = new Set(["owner_name", "owner_role", "owner_phone", "owner_email", "phone", "whatsapp", "email", "website", "linkedin", "instagram", "youtube", "facebook", "telegram", "maps"]);

/** Makes a centre (no id) or changes the fields given (with id): inline edits send one field at a time. */
export async function saveCentre(env: Env, s: Staff, b: any) {
  await ensureAbmSchema(env);
  const f = cleanFields(b);
  if (typeof f === "string") return bad(f);
  const t = now(), by = label(s);
  if (b?.id) {
    if (!centreIdOk(b.id)) return bad("No such centre.", 404);
    const had = await env.DB.prepare("SELECT id FROM abm_centres WHERE id = ?").bind(b.id).first();
    if (!had) return bad("No such centre.", 404);
    const keys = Object.keys(f);
    if (!keys.length) return bad("Nothing to change.");
    if ("city" in f && !("tier" in f)) f.tier = tierOf(String(f.city));
    const enriched = keys.some((k) => ENRICH.has(k));
    const sets = Object.keys(f).map((k) => `${k} = ?`).concat(enriched ? ["enriched_at = ?", "enriched_by = ?"] : [], ["updated_at = ?"]);
    await env.DB.prepare(`UPDATE abm_centres SET ${sets.join(", ")} WHERE id = ?`).bind(...Object.values(f), ...(enriched ? [t, by] : []), t, b.id).run();
    // A name for the owner moves an untouched centre to "owner found".
    if (f.owner_name) await env.DB.prepare("UPDATE abm_centres SET stage = 'owner_found', stage_at = ? WHERE id = ? AND stage = 'identified'").bind(t, b.id).run();
    const c = await env.DB.prepare(`SELECT ${LIST_COLS} FROM abm_centres WHERE id = ?`).bind(b.id).first<any>();
    return json({ ok: true, centre: { ...c, missing: missingOf(c) } });
  }
  if (!f.name || !f.city) return bad("A new centre needs at least a name and a city.");
  const dupe = await env.DB.prepare("SELECT id FROM abm_centres WHERE lower(name) = lower(?) AND lower(city) = lower(?)").bind(f.name, f.city).first<{ id: string }>();
  if (dupe) return bad(`That centre is already on the list (${dupe.id}).`);
  const id = await newCentreId(env);
  const row: Record<string, unknown> = { tier: tierOf(String(f.city)), ...f, id, stage: f.owner_name ? "owner_found" : "identified", stage_at: t, created_by: by, created_at: t, updated_at: t };
  const keys = Object.keys(row);
  await env.DB.prepare(`INSERT INTO abm_centres (${keys.join(", ")}) VALUES (${keys.map(() => "?").join(", ")})`).bind(...Object.values(row)).run();
  return json({ ok: true, id });
}

/** Rows from a spreadsheet (CSV turned into objects in the browser). Matches by id, or by name + city; fills only what's given. */
export async function importCentres(env: Env, s: Staff, rows: any[]) {
  await ensureAbmSchema(env);
  if (!Array.isArray(rows) || !rows.length) return bad("No rows.");
  if (rows.length > 1500) return bad("At most 1,500 rows at a time.");
  let added = 0, changed = 0;
  const problems: string[] = [];
  const t = now(), by = label(s);
  const existing = await all<{ id: string; name: string; city: string }>(env, "SELECT id, name, city FROM abm_centres");
  const byKey = new Map(existing.map((c) => [`${c.name.toLowerCase()}|${c.city.toLowerCase()}`, c.id]));
  const ids = new Set(existing.map((c) => c.id));
  let nextN = existing.reduce((m, c) => Math.max(m, /^c\d+$/.test(c.id) ? Number(c.id.slice(1)) : 0), 0);
  const stmts: D1PreparedStatement[] = [];
  rows.forEach((raw, i) => {
    const b: Record<string, unknown> = {};
    for (const [k, v] of Object.entries(raw ?? {})) if (k in FIELDS && String(v ?? "").trim() !== "") b[k] = v;
    const f = cleanFields(b);
    if (typeof f === "string") { if (problems.length < 20) problems.push(`Row ${i + 2}: ${f}`); return; }
    const id = centreIdOk(raw?.id) && ids.has(raw.id) ? raw.id : f.name && f.city ? byKey.get(`${String(f.name).toLowerCase()}|${String(f.city).toLowerCase()}`) : undefined;
    if (id) {
      const keys = Object.keys(f);
      if (!keys.length) return;
      stmts.push(env.DB.prepare(`UPDATE abm_centres SET ${keys.map((k) => `${k} = ?`).join(", ")}, enriched_at = ?, enriched_by = ?, updated_at = ? WHERE id = ?`).bind(...Object.values(f), t, by, t, id));
      changed++;
      return;
    }
    if (!f.name || !f.city) { if (problems.length < 20) problems.push(`Row ${i + 2}: a new centre needs a name and a city.`); return; }
    const nid = "c" + String(++nextN).padStart(4, "0");
    byKey.set(`${String(f.name).toLowerCase()}|${String(f.city).toLowerCase()}`, nid);
    const row: Record<string, unknown> = { tier: tierOf(String(f.city)), ...f, id: nid, stage: f.owner_name ? "owner_found" : "identified", stage_at: t, created_by: by, created_at: t, updated_at: t };
    stmts.push(env.DB.prepare(`INSERT INTO abm_centres (${Object.keys(row).join(", ")}) VALUES (${Object.keys(row).map(() => "?").join(", ")})`).bind(...Object.values(row)));
    added++;
  });
  for (let i = 0; i < stmts.length; i += 50) await env.DB.batch(stmts.slice(i, i + 50));
  return json({ ok: true, added, changed, problems });
}

/** Sets the stage by hand (with a reason when lost). */
export async function setStage(env: Env, s: Staff, id: string, b: any) {
  await ensureAbmSchema(env);
  const stage = String(b?.stage ?? "");
  if (!(stage in STAGES)) return bad("Pick a stage.");
  const reason = stage === "lost" ? line(b?.reason, 120) || "Other" : null;
  const c = await env.DB.prepare("SELECT stage FROM abm_centres WHERE id = ?").bind(id).first<any>();
  if (!c) return bad("No such centre.", 404);
  const t = now();
  await env.DB.batch([
    env.DB.prepare("UPDATE abm_centres SET stage = ?, stage_at = ?, lost_reason = ?, updated_at = ? WHERE id = ?").bind(stage, t, reason, t, id),
    env.DB.prepare("INSERT INTO abm_touches (centre, at, by, channel, person, outcome, note, stage_before, stage_after) VALUES (?, ?, ?, 'other', NULL, 'note', ?, ?, ?)")
      .bind(id, t, label(s), `Stage set to ${STAGES[stage]}${reason ? ` (${reason})` : ""}.`, c.stage, stage),
  ]);
  return json({ ok: true });
}

/** Logs one touch: moves the stage forward from the outcome, and sets the next follow-up (given, or the outcome's default). */
export async function logTouch(env: Env, s: Staff, id: string, b: any) {
  await ensureAbmSchema(env);
  const c = await env.DB.prepare("SELECT id, stage, campaign FROM abm_centres WHERE id = ?").bind(id).first<any>();
  if (!c) return bad("No such centre.", 404);
  const channel = String(b?.channel ?? ""), outcome = String(b?.outcome ?? ""), person = b?.person ? String(b.person) : null;
  if (!(channel in CHANNELS)) return bad("Pick how you reached them.");
  if (!(outcome in OUTCOMES)) return bad("Pick how it went.");
  if (person && !(person in PEOPLE)) return bad("Pick who you spoke to.");
  if (b?.follow_up && !isDay(b.follow_up)) return bad("Follow-up date: YYYY-MM-DD.");
  const o = OUTCOMES[outcome];
  let stage = c.stage;
  if (o.to === "lost") stage = "lost";
  else if (o.to && (c.stage === "lost" || ORDER.indexOf(o.to) > ORDER.indexOf(c.stage))) stage = o.to;
  const today = istDay();
  const follow = b?.follow_up || (o.days != null && o.days > 0 ? addDays(today, o.days) : stage === "won" || stage === "lost" ? null : undefined);
  const t = now();
  const note = text(b?.note, 2000) || null;
  await env.DB.batch([
    env.DB.prepare("INSERT INTO abm_touches (centre, at, by, channel, person, outcome, script, note, follow_up, campaign, stage_before, stage_after) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)")
      .bind(id, t, label(s), channel, person, outcome, b?.script ? line(b.script, 30) : null, note, follow ?? null, c.campaign || DEFAULT_CAMPAIGN.id, c.stage, stage),
    env.DB.prepare(`UPDATE abm_centres SET stage = ?, stage_at = CASE WHEN stage = ? THEN stage_at ELSE ? END, lost_reason = ?, touches = touches + ?, last_touch_at = ?, last_outcome = ?,
      follow_up = ${follow === undefined ? "follow_up" : "?"}, updated_at = ? WHERE id = ?`)
      .bind(stage, stage, t, stage === "lost" ? line(b?.reason, 120) || "Not interested" : null, outcome === "note" ? 0 : 1, t, outcome, ...(follow === undefined ? [] : [follow]), t, id),
  ]);
  return json({ ok: true, stage, follow_up: follow ?? null });
}

/** Changes many centres at once: campaign, stage (not lost), who's on it, priority, or a follow-up date. */
export async function bulkCentres(env: Env, s: Staff, b: any) {
  await ensureAbmSchema(env);
  const ids: string[] = Array.isArray(b?.ids) ? b.ids.filter(centreIdOk).slice(0, 1500) : [];
  if (!ids.length) return bad("Pick some centres first.");
  const f = cleanFields(Object.fromEntries(["campaign", "assigned", "priority", "follow_up"].filter((k) => k in (b?.set ?? {})).map((k) => [k, b.set[k]])));
  if (typeof f === "string") return bad(f);
  if (!Object.keys(f).length) return bad("Nothing to change.");
  if (f.campaign && !(await env.DB.prepare("SELECT 1 FROM mkt_campaigns WHERE id = ?").bind(f.campaign).first())) return bad("No such campaign.");
  const t = now();
  const stmts = [];
  for (let i = 0; i < ids.length; i += 90) {
    const part = ids.slice(i, i + 90);
    stmts.push(env.DB.prepare(`UPDATE abm_centres SET ${Object.keys(f).map((k) => `${k} = ?`).join(", ")}, updated_at = ? WHERE id IN (${part.map(() => "?").join(",")})`).bind(...Object.values(f), t, ...part));
  }
  await env.DB.batch(stmts);
  return json({ ok: true, changed: ids.length });
}

export async function deleteCentre(env: Env, id: string) {
  await ensureAbmSchema(env);
  const c = await env.DB.prepare("SELECT touches FROM abm_centres WHERE id = ?").bind(id).first<any>();
  if (!c) return bad("No such centre.", 404);
  if (c.touches) return bad("This centre has touches logged; mark it lost instead, so the numbers add up.");
  await env.DB.prepare("DELETE FROM abm_centres WHERE id = ?").bind(id).run();
  return json({ ok: true });
}

/** A centre campaign: a normal campaign whose short name starts with abm-, so its links count like any other. */
export async function saveAbmCampaign(env: Env, s: Staff, b: any) {
  await ensureAbmSchema(env);
  let id = String(b?.id ?? "").trim().toLowerCase();
  if (id && !id.startsWith("abm-")) id = "abm-" + id;
  if (!abmCampaignOk(id)) return bad("Short name: 2 to 28 small letters, numbers or dashes (it starts with abm-).");
  const name = line(b?.name, 80);
  if (!name) return bad("Give the campaign a name.");
  const target = line(b?.target, 300) || DEFAULT_TARGET;
  if (!/^https:\/\//.test(target)) return bad("The link must start with https://");
  const t = now();
  const had = await env.DB.prepare("SELECT 1 FROM mkt_campaigns WHERE id = ?").bind(id).first();
  if (b?.isNew && had) return bad(`There is already a campaign called "${id}".`);
  await env.DB.prepare(`INSERT INTO mkt_campaigns (id, name, aim, magnet, target, status, notes, plan, created_by, created_at, updated_at)
    VALUES (?, ?, ?, 'coaching', ?, ?, ?, 0, ?, ?, ?) ON CONFLICT(id) DO UPDATE SET name = excluded.name, aim = excluded.aim, target = excluded.target, status = excluded.status, notes = excluded.notes, updated_at = excluded.updated_at`)
    .bind(id, name, text(b?.aim, 400) || null, target, ["on", "paused", "done"].includes(b?.status) ? b.status : "on", text(b?.notes, 1000) || null, label(s), t, t).run();
  return json({ ok: true, id });
}

// --- Funnel --------------------------------------------------------------------------------------------------------

/** Centres reached at each stage (a centre further on counts at every stage before it), per campaign, city and tier; and what touches lead to. */
export async function abmFunnel(env: Env, days: number) {
  await ensureAbmSchema(env);
  const centres = await all<any>(env, "SELECT id, city, state, tier, stage, campaign, touches, lost_reason FROM abm_centres");
  const since = new Date(Date.now() - days * 86400_000).toISOString();
  const touches = await all<any>(env, "SELECT centre, at, channel, person, outcome, campaign FROM abm_touches WHERE at >= ? AND outcome != 'note'", since);
  const reached = (stage: string) => (c: any) => stage === "lost" ? c.stage === "lost" : c.stage !== "lost" ? ORDER.indexOf(c.stage) >= ORDER.indexOf(stage) : false;
  // A lost centre still counts for the stages it got to before: the touch log says how far it went.
  const furthest = new Map<string, number>();
  for (const t of await all<any>(env, "SELECT centre, stage_after FROM abm_touches WHERE stage_after IS NOT NULL AND stage_after != 'lost'"))
    furthest.set(t.centre, Math.max(furthest.get(t.centre) ?? 0, ORDER.indexOf(t.stage_after)));
  const level = (c: any) => (c.stage === "lost" ? Math.max(furthest.get(c.id) ?? 0, ORDER.indexOf("contacted")) : ORDER.indexOf(c.stage));
  const row = (list: any[]) => {
    const r: Record<string, number> = { centres: list.length, touches: 0, lost: list.filter((c) => c.stage === "lost").length };
    for (const st of ORDER.slice(1)) r[st] = list.filter((c) => level(c) >= ORDER.indexOf(st)).length;
    r.touches = list.reduce((a, c) => a + (c.touches ?? 0), 0);
    return r;
  };
  const groupBy = (key: (c: any) => string) => {
    const m = new Map<string, any[]>();
    for (const c of centres) (m.get(key(c)) ?? m.set(key(c), []).get(key(c))!).push(c);
    return [...m.entries()].map(([id, list]): any => ({ id, ...row(list) })).sort((a: any, b: any) => b.contacted - a.contacted || b.centres - a.centres);
  };
    // Touch outcomes by channel and by who picked up: which routes get to the owner and to a reply.
  const byChannel = new Map<string, Record<string, number>>();
  for (const t of touches) {
    const r = byChannel.get(t.channel) ?? byChannel.set(t.channel, { touches: 0, owner: 0, positive: 0, gatekept: 0, silent: 0 }).get(t.channel)!;
    r.touches++;
    if (t.person === "owner") r.owner++;
    if (["interested", "callback", "demo_booked", "demo_done", "trial_started", "won", "owner_details"].includes(t.outcome)) r.positive++;
    if (t.outcome === "gatekept") r.gatekept++;
    if (["no_answer", "sent"].includes(t.outcome)) r.silent++;
  }
  const outcomes: Record<string, number> = {};
  for (const t of touches) outcomes[t.outcome] = (outcomes[t.outcome] ?? 0) + 1;
  const links = await all<any>(env, "SELECT campaign, step, SUM(n) AS n FROM mkt_touch WHERE campaign LIKE 'abm-%' GROUP BY campaign, step");
  const linkBy: Record<string, Record<string, number>> = {};
  for (const l of links) (linkBy[l.campaign] ??= {})[l.step] = l.n;
  const lost: Record<string, number> = {};
  for (const c of centres) if (c.stage === "lost") lost[c.lost_reason || "Other"] = (lost[c.lost_reason || "Other"] ?? 0) + 1;
  const perDay = new Map<string, number>();
  for (const t of touches) { const d = new Date(Date.parse(t.at) + 5.5 * 3600_000).toISOString().slice(0, 10); perDay.set(d, (perDay.get(d) ?? 0) + 1); }
  const today = istDay();
  return json({
    days, total: row(centres), stagesNow: Object.fromEntries(Object.keys(STAGES).map((k) => [k, centres.filter((c) => c.stage === k).length])),
    campaigns: groupBy((c) => c.campaign || DEFAULT_CAMPAIGN.id).map((r) => ({ ...r, links: linkBy[r.id] ?? {} })),
    cities: groupBy((c) => c.city), tiers: groupBy((c) => "Tier " + (c.tier ?? tierOf(c.city))), channels: [...byChannel.entries()].map(([id, r]): any => ({ id, ...r })).sort((a: any, b: any) => b.touches - a.touches),
    outcomes, lost, touchesPerDay: Array.from({ length: Math.min(days, 30) }, (_, i) => { const d = addDays(today, i - Math.min(days, 30) + 1); return { day: d, n: perDay.get(d) ?? 0 }; }),
    touchCount: touches.length, reachedOwner: new Set(touches.filter((t) => t.person === "owner").map((t) => t.centre)).size,
  });
}

// --- Admin routes --------------------------------------------------------------------------------------------------

type Route = (method: string, re: RegExp, perm: string, fn: (ctx: { req: Request; env: Env; s: Staff; body: any; url: URL; m: RegExpMatchArray }) => Promise<Response>) => void;
const linkOrigin = (url: URL) => (/(^|\.)aspiran\.in$/.test(url.hostname) ? "https://app.aspiran.in" : url.origin);

/** Looking needs "analytics"; changing anything needs "campaigns" (admins and the Marketer role). */
export function abmRoutes(route: Route) {
  route("GET", /^abm$/, "analytics", async ({ env }) => json(await abmOverview(env)));
  route("GET", /^abm\/funnel$/, "analytics", async ({ env, url }) => abmFunnel(env, Math.min(Math.max(Number(url.searchParams.get("days")) || 90, 7), 365)));
  route("GET", /^abm\/centres\/(c\d{4,5})$/, "analytics", async ({ env, s, m, url, req }) => abmCentre(env, s, m[1], url, linkOrigin(new URL(req.url))));
  route("POST", /^abm\/centres$/, "campaigns", async ({ env, s, body }) => saveCentre(env, s, body));
  route("POST", /^abm\/centres\/(c\d{4,5})\/stage$/, "campaigns", async ({ env, s, body, m }) => setStage(env, s, m[1], body));
  route("POST", /^abm\/centres\/(c\d{4,5})\/touch$/, "campaigns", async ({ env, s, body, m }) => logTouch(env, s, m[1], body));
  route("POST", /^abm\/centres\/(c\d{4,5})\/delete$/, "campaigns", async ({ env, m }) => deleteCentre(env, m[1]));
  route("POST", /^abm\/import$/, "campaigns", async ({ env, s, body }) => importCentres(env, s, body?.data));
  route("POST", /^abm\/bulk$/, "campaigns", async ({ env, s, body }) => bulkCentres(env, s, body));
  route("POST", /^abm\/campaigns$/, "campaigns", async ({ env, s, body }) => saveAbmCampaign(env, s, body));
}
