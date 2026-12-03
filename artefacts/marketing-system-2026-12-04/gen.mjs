// Builds the 100-day plan (days.json, plan.md) and the page (index.html) from one data source.
import fs from 'node:fs';
const OUT = '/Users/srinivasvedantam/Documents/app/artefacts/marketing-system-2026-12-04';
fs.mkdirSync(OUT, { recursive: true });

const START = Date.UTC(2026, 11, 5); // Day 1 = Sat 5 Dec 2026
const WD = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
const MON = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const phaseOf = d => d <= 14 ? 1 : d <= 42 ? 2 : d <= 72 ? 3 : 4;

// Weekly topics: Monday PYQ topic, Tuesday explainer from the 201–300 library, extra Shorts for the week.
const WEEKS = [
  { pyq: 'Fundamental Rights and the five writs', ex: '238 Five writs', shorts: ['241 Article 21', '235 Rights and Directive Principles', '288 Judicial review'] },
  { pyq: "Monsoon and India's climate", ex: '201 Why the monsoon comes', shorts: ['204 El Niño and India’s rain', '206 Western disturbances', '208 Jet streams'] },
  { pyq: 'Inflation, the RBI and money', ex: '228 Inflation and the RBI', shorts: ['229 Repo rate', '274 How banks create money', '219 How UPI moves money'] },
  { pyq: 'Protected areas: tiger reserves and Ramsar sites', ex: '233 Ramsar sites', shorts: ['232 Project Tiger', '277 Biodiversity hotspots', '209 Why corals turn white'] },
  { pyq: 'Space missions, Chandrayaan to Aditya-L1', ex: '214 Aditya-L1', shorts: ['202 Chandrayaan-3', '217 Gaganyaan', '218 NavIC'] },
  { pyq: 'Modern history, 1905 to 1947', ex: '248 Bengal 1905 and Swadeshi', shorts: ['295 Home Rule Leagues', '296 Simon Commission', '249 Poona Pact'] },
  { pyq: 'The Preamble and basic structure', ex: '289 The Preamble, word by word', shorts: ['203 Basic structure', '297 The first general election', '282 Model Code of Conduct'] },
  { pyq: 'Budget words: fiscal deficit, GST, Finance Commission', ex: '231 Fiscal deficit', shorts: ['230 How GST works', '239 Finance Commission', '275 Buffer stocks and the FCI'] },
  { pyq: 'Wetlands, ozone and climate treaties', ex: '260 Wetlands, the kidneys of the land', shorts: ['234 The ozone hole', '280 Carbon credits', '213 The carbon cycle'] },
  { pyq: 'Parliament and the President', ex: '236 How India elects its President', shorts: ['237 Lok Sabha and Rajya Sabha', '281 The Speaker’s chair', '284 What a Governor can do'] },
  { pyq: 'Temple architecture: Nagara and Dravida', ex: '245 Khajuraho and the Nagara temple', shorts: ['246 Brihadisvara', '291 Kailasa at Ellora', '244 Sanchi gateways'] },
  { pyq: 'Science in the news: mRNA, CRISPR, AMR', ex: '222 How an mRNA vaccine works', shorts: ['267 CRISPR', '223 Antimicrobial resistance', '224 India’s three-stage nuclear plan'] },
  { pyq: 'Economy basics: GDP and the current account', ex: '272 GDP and GNP', shorts: ['273 Current account deficit', '298 The Green Revolution', '225 Green hydrogen'] },
  { pyq: 'Oceans, cyclones and tsunamis', ex: '252 Ocean currents', shorts: ['205 How a cyclone is born', '254 A tsunami crossing', '253 Tropical and temperate cyclones'] },
  { pyq: 'Oceans, cyclones and tsunamis', ex: '252 Ocean currents', shorts: ['255 Barren Island', '256 Himalayan landslides', '257 Glaciers and rivers'] },
];

// Content slot per weekday. Week index w counts Mondays from 7 Dec.
function slot(wd, w) {
  const W = WEEKS[Math.max(0, Math.min(w, WEEKS.length - 1))];
  const prev = WEEKS[Math.max(0, w - 1)];
  switch (wd) {
    case 1: return ['PYQ Monday', `“${W.pyq}”: what UPSC asked, year by year. Card set (Hindi and English) + 45-second Short + free PYQ page on aspiran.in.`, 'YouTube Shorts · Reels · Telegram · WhatsApp Channel · Google'];
    case 2: return ['Explainer Tuesday', `Explainer ${W.ex}: 60-second Short, full video on YouTube, explainer page on aspiran.in.`, 'YouTube · Reels · Telegram · Google'];
    case 3: return ['Remember Wednesday', `“Do you still remember?” 3 questions from last week’s Chai and “${prev.pyq}”. Poll, then the answer card with “Try one topic”.`, 'Telegram poll · WhatsApp status · Instagram story'];
    case 4: return ['Hindi Thursday', `5–8 minute Hindi video: “${W.pyq}”, with the PYQs on screen. Same as an Instagram carousel. Short of the day: ${W.shorts[0]}.`, 'YouTube (Hindi) · Instagram carousel'];
    case 5: return ['From the pods', `This week in pods: counts only (cards revised, Sunday reviews held, new pods), one ritual, one member note with consent. Short of the day: ${W.shorts[1]}.`, 'LinkedIn (owner) · Telegram · Instagram story'];
    case 6: return ['Week in 10 cards', `This week’s Chai and “${W.pyq}” as a 10-card revision pack, Hindi and English. “Send it to your group, revise it together on Sunday.” Short of the day: ${W.shorts[2]}.`, 'WhatsApp groups · centre batches · Telegram'];
    case 0: return ['Pod Sunday', 'The pod review ritual in the app (20 minutes). Owner’s weekly note. 30-minute numbers review.', 'In the app · LinkedIn (owner)'];
  }
}

const CHECK = {
  1: 'Sign-ups by source last week (Admin → Marketing). Which link brought people?',
  2: 'Short views and link clicks (YouTube Studio).',
  3: 'New sign-ups in a pod within 48 hours. Below 50%? Fix before pushing more reach.',
  4: 'Centre pipeline: calls → demos → pilots → paying.',
  5: 'Active pods this week (the one number).',
  6: 'Telegram subscribers, pack forwards, group links made.',
  0: 'Weekly review: the whole scorecard, then one fix, one double-down, one stop.',
};

// Owner's default work by phase and weekday (on top of the daily 25 minutes).
const OWNER = {
  1: { 1: ['5 centre calls (script A).'], 2: ['5 centre calls.'], 3: ['5 centre calls; send the demo login to the interested ones.'], 4: ['5 centre calls.', 'Record Hindi Thursday.'], 5: ['5 centre calls.', 'Post “From the pods” on LinkedIn.'], 6: ['Forward the 10-card pack to your 20 groups with the group link.'], 0: ['Run your own pod review.', 'Weekly note, then the 30-minute review with Claude’s report.'] },
  2: { 1: ['5 centre calls or follow-ups.', 'LinkedIn: one post for centre owners.'], 2: ['Pilot check-in: call each pilot teacher (10 min each).'], 3: ['5 centre calls or follow-ups.', 'Join 2 new study groups (Telegram or WhatsApp); read before posting.'], 4: ['Record Hindi Thursday (45 min).'], 5: ['Post “From the pods” on LinkedIn with Claude’s counts.'], 6: ['Forward the 10-card pack to groups; ask each pilot teacher to post it in the batch group.'], 0: ['Pod review in your own pod.', 'Weekly note, then the 30-minute review.'] },
  3: { 1: ['Pilot conversion calls (pilots at day 25 or later): price, renewal date, who signs.'], 2: ['10 minutes with Claude’s Plus numbers: where people stop before paying.'], 3: ['Ask 2 members for a short note about their pod (with written consent).', '3 centre calls in new towns.'], 4: ['Record Hindi Thursday.'], 5: ['Post “From the pods” on LinkedIn.'], 6: ['Forward the pack; ask every pod to send it to one friend group.'], 0: ['Pod review.', 'Weekly note, then the 30-minute review.'] },
  4: { 1: ['Message 5 college UPSC clubs or teachers about campus pods.'], 2: ['Ask each paying centre for 2 introductions to other centres.'], 3: ['Collect 2 member notes (with consent).', '3 centre calls.'], 4: ['Record Hindi Thursday.'], 5: ['Post “From the pods” on LinkedIn.'], 6: ['Forward the pack; push “2 open seats in your pod”.'], 0: ['Pod review.', 'Weekly note, then the 30-minute review.'] },
};

// Claude's default work by weekday.
const CLAUDE = {
  1: ['Publish the PYQ topic page, card set and Short; tag every link.', 'Put last week’s sign-ups by source into the tracker.'],
  2: ['Cut and caption the explainer Short (9:16, Hindi and English captions); publish the explainer page.'],
  3: ['Build the recall poll from last week’s Chai.', 'Refill or merge pods with fewer than 3 active members.'],
  4: ['Captions, thumbnail and description for the Hindi video; Instagram carousel.', 'Update the centre pipeline sheet.'],
  5: ['Pull this week’s pod counts for the owner’s post; draft the post from the owner’s notes.'],
  6: ['Build the 10-card pack (Hindi and English) and send it to the pilot centres’ batches.'],
  0: ['Weekly report against the targets and the decision rules; update this plan and the status page.'],
};

// Specific days: replace or add to the defaults. mode 'set' replaces owner/claude, 'add' appends.
const SPECIAL = {
  1: { moment: 'Start', owner: ['Read this plan. Decide: centres first, Pod Pass, refund guarantee for the first cohort.', 'Start the centre list: 40 small centres (town, name, phone, who decides). Start with towns you or friends know, and Telugu centres in Hyderabad and Vijayawada.'], claude: ['Baseline: this week’s sign-ups, pods, Plus, Telegram subscribers into the tracker.', 'Link sheet: one tagged link per channel and campaign.'], post: ['Engine warm-up', 'Telegram Chai only (automatic). New formats start Monday.', 'Telegram'], mode: 'set' },
  2: { owner: ['Finish the 40-centre list.', 'List 20 groups (WhatsApp or Telegram) you are in or can join.', 'Write 3 lines: why you started Aspiran. This becomes your first LinkedIn note.'], claude: ['Centre pitch kit: one page (Hindi and English), call script, 30-day pilot letter, demo login.', 'Draft the first weekly note from your 3 lines.'], mode: 'set' },
  3: { owner: ['5 centre calls (script A).', 'Post your first LinkedIn note: “Why I’m building Aspiran”.'], claude: ['Group link: check what today’s pod invite does; build “Make this group a pod” (one link, up to 5 people land in the same pod).'], mode: 'set' },
  4: { claude: ['Finish the group link; tests.'], mode: 'add' },
  5: { claude: ['Revision-season page on aspiran.in, Hindi first: “Coaching’s over. Revision starts now. Not alone.” One button: make your group a pod.'], mode: 'add' },
  6: { owner: ['5 centre calls.', 'Record the first Hindi Thursday (Fundamental Rights and the writs).'], claude: ['Deploy the group link and the revision-season page; check both live.', 'Hindi captions for Thursday’s video.'], mode: 'set' },
  7: { owner: ['5 centre calls.', 'First Friday post: what a pod is and how the Sunday review works (no counts yet).'], claude: ['Shorts pipeline: 10 explainers cut to 9:16 with Hindi and English captions, ready for your approval.'], mode: 'set' },
  8: { owner: ['Forward the first 10-card pack to your 20 groups with the group link.', 'Ask 3 friend groups to try it as pods for two Sundays.'], claude: ['The 10-card pack builder: from the week’s Chai to a pack in both languages.'], mode: 'set' },
  9: { claude: ['First weekly report.'], mode: 'add' },
  10: { owner: ['Follow-ups: aim for 2 pilots agreed by Wednesday.'], claude: ['Play Store listing in Hindi: text and screenshots, with a runbook for you to upload.'], mode: 'add' },
  11: { owner: ['Pilot 1 set-up call: the teacher gets the owner code and the batch plan.'], claude: ['Set up pilot centre(s) in admin: codes, a batch plan from Chai and PYQs, pods from the batch.'], mode: 'set' },
  12: { claude: ['Check the day-10 recall moment and the Plus ask that follows it; fix the copy.', 'Check pod refill and merge.'], mode: 'set' },
  13: { claude: ['Runbook for the website page-view key (you type the secret), so “Seen” counts every free page.'], mode: 'add' },
  14: { moment: 'Phase 1 check', goal: 'By today: 40 centres listed, 15 talked to, 3 pilots agreed, 20 groups seeded, group link and revision page live, 30 sign-ups.', owner: ['5 centre calls; confirm 3 pilot start dates.', 'Post “From the pods”.'], claude: ['Phase 1 review; queue all content to 3 January, Jan 1 launch included.'], mode: 'set' },
  15: { moment: 'Pilots start', owner: ['Pilot 1 starts: 10-minute welcome call with the batch teacher.'], mode: 'add' },
  16: { claude: ['Onboard pilot batches into pods (same-batch pods first).'], mode: 'add' },
  21: { moment: 'Christmas', owner: ['Light day: Friday post only.'], mode: 'set' },
  24: { owner: ['Approve the 1 January launch: the “Akela nahi” film in Hindi, English and Telugu, and the line “This year, revise as five”.'], claude: ['Cut the Akela nahi film for each platform (9:16, 1:1, 16:9); revision page banner; schedule everything for 1 January, 08:00 IST.'], mode: 'add' },
  27: { owner: ['Write your 1 January LinkedIn post: “This year, revise as five.”'], claude: ['Check every 1 January link and the group-link flow on a phone, in Hindi and English.'], mode: 'add' },
  28: { moment: '1 Jan: revision season launch', owner: ['Post your LinkedIn note; pin the film on YouTube, Instagram and Telegram.', 'Send the film to all your groups and pilot teachers: “Make this group a pod.”'], claude: ['Launch goes out at 08:00; check sign-ups and group links every 3 hours; fix anything broken the same day.'], post: ['Revision season', '“Akela nahi” film (Hindi, English, Telugu) + “This year, revise as five.” Every link is a group link.', 'Everywhere, pinned'], mode: 'set' },
  29: { owner: ['Ask every new pod to invite 2 more people (“2 open seats”).'], mode: 'add' },
  30: { moment: 'Day 30 checkpoint', goal: 'Targets: 100 sign-ups, 12 active pods, 3 pilots live, 300 Telegram subscribers, first Plus sale.', claude: ['Day-30 review: apply the decision rules; cut the weakest channel.'], mode: 'add' },
  40: { moment: 'National Youth Day', owner: ['Send the campus pod kit to 5 college UPSC clubs.'], claude: ['Campus pod kit: one poster, one message, a group link per college.'], mode: 'add' },
  42: { moment: 'Sankranti and Pongal', goal: 'Phase 2 check: 150 sign-ups, 20 active pods, 3 pilots live.', owner: ['Send the Telugu film and “ఒంటరిగా కాదు” to Telugu groups and centres.'], claude: ['Telugu post and Telugu cut of the film; Phase 2 review.'], post: ['Sankranti', 'Telugu “Akela nahi” film + Telugu Chai card. Hindi Thursday as usual.', 'WhatsApp · Telegram · YouTube'], mode: 'add' },
  43: { moment: 'Conversion phase', claude: ['Turn on the Plus ask at the day-10 recall moment for everyone eligible; watch checkouts daily this week.'], mode: 'add' },
  50: { moment: 'Parakram Diwas', post: ['Week in 10 cards', 'Pack of the week + Short on Netaji and the INA from the modern-history set.', 'WhatsApp groups · centre batches · Telegram'], mode: 'add' },
  52: { moment: 'National Voters’ Day (25 Jan)', post: ['PYQ Monday', 'Budget words (fiscal deficit, GST, Finance Commission) + Voters’ Day Shorts: 297 The first general election, 282 Model Code of Conduct.', 'YouTube Shorts · Reels · Telegram · Google'], mode: 'add' },
  53: { moment: 'Republic Day', owner: ['Light day: approve the Republic Day posts only.'], post: ['Republic Day', 'Explainer 289 The Preamble, word by word + 235 Rights and Directive Principles.', 'YouTube · Reels · Telegram · Google'], mode: 'set' },
  56: { owner: ['Prepare for Budget day: block 18:00–22:00 on 1 February.'], claude: ['Budget kit: 10-card template, glossary of 20 Budget words (Hindi and English), page shell.'], mode: 'add' },
  58: { moment: 'Economic Survey (expected around now)', owner: ['Note 5 numbers from the Economic Survey for the Budget cards.'], mode: 'add' },
  59: { moment: '1 Feb: Union Budget', owner: ['Budget day: write “Budget 2027 in 10 cards” the same evening.'], claude: ['Same night: check facts, format the 10 cards in Hindi and English, publish the page, Telegram, 3 Shorts.'], post: ['Budget in 10 cards', '“Budget 2027 in 10 cards. Still remembered in May.” Recall cards go into every pod’s review.', 'Everywhere'], mode: 'set' },
  60: { moment: 'Day 60 checkpoint · World Wetlands Day', goal: 'Targets: 300 sign-ups, 35 active pods, 10 Plus, 1 centre paying, 1,000 Telegram subscribers.', claude: ['Day-60 review; Budget content numbers.'], mode: 'add' },
  62: { moment: 'RBI policy (early Feb, check the date)', claude: ['Repo rate Short (229) on the RBI policy day.'], mode: 'add' },
  65: { owner: ['Pod Pass: if you said yes on day 1, approve the launch copy.'], claude: ['Pod Pass live on the web (Play billing on Android), if approved.'], mode: 'add' },
  68: { moment: 'UPSC 2027 notification (expected Feb; move to the real date)', claude: ['“How to fill the UPSC form, step by step” page and Short, Hindi and English, published within hours of the notification.'], mode: 'add' },
  72: { goal: 'Phase 3 check: 10 Plus, 1–2 centres paying, 40 active pods.', claude: ['Phase 3 review.'], mode: 'add' },
  73: { moment: 'Growth phase', owner: ['Push “2 open seats in your pod” to every pod.'], mode: 'add' },
  80: { claude: ['Telugu state-exam test page (TSPSC and APPSC GS overlap with UPSC), with sign-up by exam.'], mode: 'add' },
  86: { moment: 'National Science Day (28 Feb)', post: ['Pod Sunday', 'Science Short (267 CRISPR) + pod review + weekly note.', 'In the app · YouTube · LinkedIn'], mode: 'add' },
  90: { goal: 'Check: 600 sign-ups and 60 active pods in sight?', claude: ['Prelims revision plan for pods (March to May), calm, no countdown.'], mode: 'add' },
  96: { claude: ['Draft the day-100 review: what each loop did, what to keep, what to drop.'], mode: 'add' },
  100: { moment: 'Day 100 review', goal: 'Targets: 700 sign-ups, 70 active pods, 30 Plus, 3 centres paying, 2,500 Telegram subscribers, week-4 return 35%.', owner: ['Day-100 review with Claude (60 min). Decide the next 100 days.'], claude: ['Day-100 report and the next 100-day plan.'], mode: 'set' },
};

const days = [];
for (let d = 1; d <= 100; d++) {
  const t = new Date(START + (d - 1) * 864e5);
  const wd = t.getUTCDay();
  const w = Math.max(0, Math.floor((d - 3) / 7)); // Mon 7 Dec (day 3) → week 0
  const p = phaseOf(d);
  let [s, post, where] = slot(wd, w);
  let owner = [...(OWNER[p][wd] || [])];
  let claude = [...CLAUDE[wd]];
  const sp = SPECIAL[d] || {};
  if (sp.mode === 'set') { owner = sp.owner || owner; claude = sp.claude || claude; }
  else { owner = owner.concat(sp.owner || []); claude = claude.concat(sp.claude || []); }
  if (sp.post) [s, post, where] = sp.post;
  days.push({ d, date: t.toISOString().slice(0, 10), label: `${WD[wd]} ${t.getUTCDate()} ${MON[t.getUTCMonth()]}`, wd: WD[wd], p, slot: s, post, where, owner, claude, check: CHECK[wd], moment: sp.moment || '', goal: sp.goal || '' });
}

fs.writeFileSync(`${OUT}/days.json`, JSON.stringify(days, null, 1));

// Markdown copy of the daily plan.
const PH = { 1: 'Phase 1 · Set up the engine', 2: 'Phase 2 · Revision season opens', 3: 'Phase 3 · Convert, and the Budget', 4: 'Phase 4 · Compound, and seed 2028' };
let md = '# Aspiran: the 100-day plan, day by day (5 Dec 2026 to 14 Mar 2027)\n\nThe system behind it is in `index.html` (published page). Every day the owner also spends 25 minutes: forward the Chai to 3 groups (10), reply to comments and messages (15).\n';
let cur = 0;
for (const x of days) {
  if (x.p !== cur) { cur = x.p; md += `\n## ${PH[cur]}\n`; }
  md += `\n### Day ${x.d} · ${x.label}${x.moment ? ' · ' + x.moment : ''}\n`;
  if (x.goal) md += `- **Goal:** ${x.goal}\n`;
  md += `- **Post (${x.slot}):** ${x.post} _(${x.where})_\n- **Owner:** ${x.owner.join(' ')}\n- **Claude:** ${x.claude.join(' ')}\n- **Look at:** ${x.check}\n`;
}
fs.writeFileSync(`${OUT}/plan.md`, md);

const tpl = fs.readFileSync(new URL('./page.html', import.meta.url), 'utf8');
fs.writeFileSync(`${OUT}/index.html`, tpl.replace('/*DAYS*/[]', JSON.stringify(days)));
console.log('days', days.length, days[0].label, days[99].label, 'bytes', fs.statSync(`${OUT}/index.html`).size);
