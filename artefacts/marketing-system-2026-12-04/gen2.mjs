// Version 2 (owner feedback, 4 Dec): Hindi for retail, English for centres, X added, a daily news video as the
// driver, pods demoted to a measured test, realistic targets. Builds days.json, plan.md and index.html.
import fs from 'node:fs';
const OUT = '/Users/srinivasvedantam/Documents/app/artefacts/marketing-system-2026-12-04';
const START = Date.UTC(2026, 11, 5);
const WD = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
const MON = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const phaseOf = d => d <= 14 ? 1 : d <= 42 ? 2 : d <= 72 ? 3 : 4;

const WEEKS = [
  { pyq: 'मौलिक अधिकार और पाँच रिट', en: 'Fundamental Rights and the five writs', ex: '238 Five writs' },
  { pyq: 'मानसून और भारत की जलवायु', en: "Monsoon and India's climate", ex: '201 Why the monsoon comes' },
  { pyq: 'महँगाई, RBI और पैसा', en: 'Inflation, the RBI and money', ex: '228 Inflation and the RBI' },
  { pyq: 'टाइगर रिज़र्व और रामसर साइट', en: 'Tiger reserves and Ramsar sites', ex: '233 Ramsar sites' },
  { pyq: 'अंतरिक्ष मिशन: चंद्रयान से आदित्य-L1', en: 'Space missions, Chandrayaan to Aditya-L1', ex: '214 Aditya-L1' },
  { pyq: 'आधुनिक इतिहास: 1905 से 1947', en: 'Modern history, 1905 to 1947', ex: '248 Bengal 1905 and Swadeshi' },
  { pyq: 'प्रस्तावना और मूल ढाँचा', en: 'The Preamble and basic structure', ex: '289 The Preamble, word by word' },
  { pyq: 'बजट के शब्द: राजकोषीय घाटा, GST, वित्त आयोग', en: 'Budget words: fiscal deficit, GST, Finance Commission', ex: '231 Fiscal deficit' },
  { pyq: 'वेटलैंड, ओज़ोन और जलवायु संधियाँ', en: 'Wetlands, ozone and climate treaties', ex: '260 Wetlands' },
  { pyq: 'संसद और राष्ट्रपति', en: 'Parliament and the President', ex: '236 How India elects its President' },
  { pyq: 'मंदिर स्थापत्य: नागर और द्रविड़', en: 'Temple architecture: Nagara and Dravida', ex: '245 Khajuraho and the Nagara temple' },
  { pyq: 'ख़बरों में विज्ञान: mRNA, CRISPR, AMR', en: 'Science in the news: mRNA, CRISPR, AMR', ex: '222 How an mRNA vaccine works' },
  { pyq: 'GDP और चालू खाता', en: 'GDP and the current account', ex: '272 GDP and GNP' },
  { pyq: 'समुद्री धाराएँ, चक्रवात और सुनामी', en: 'Ocean currents, cyclones and tsunamis', ex: '252 Ocean currents' },
];

const NEWS = 'आज की चाय: 75–90 second Hindi news video at 08:00 (3 stories from Chai, neutral, quiz at the end), English cut for X';
function slot(wd, w) {
  const W = WEEKS[Math.max(0, Math.min(w, WEEKS.length - 1))];
  const prev = WEEKS[Math.max(0, w - 1)];
  switch (wd) {
    case 1: return ['PYQ Monday', `“${W.pyq}”: UPSC ने साल-दर-साल क्या पूछा. Hindi card set, a Short, a free PYQ page.`, 'YouTube Shorts · Reels · X · Telegram · Google'];
    case 2: return ['Explainer Tuesday', `Explainer ${W.ex}, Hindi first: Short, full video, page on aspiran.in.`, 'YouTube · Reels · X · Google'];
    case 3: return ['Remember Wednesday', `“याद है?” 3 questions from last week’s news videos and “${prev.pyq}”. Poll, then the answer.`, 'Telegram poll · X poll · WhatsApp status'];
    case 4: return ['Hindi Thursday', `5–8 minute Hindi video: “${W.pyq}”, PYQs on screen (skip in a heavy week).`, 'YouTube · Instagram carousel'];
    case 5: return ['For teachers (English)', `English thread on X and LinkedIn for teachers and centres: “${W.en}”, how students forget it, how a batch can revise it.`, 'X (English) · LinkedIn'];
    case 6: return ['हफ़्ते की चाय', 'The week’s 21 news items as a 10-card Hindi revision pack. “Send it to a friend who studies.”', 'WhatsApp · Telegram · X'];
    case 0: return ['Sunday quiz', 'The week’s news in 10 questions in the app (recall, no score shown). Owner’s weekly note, 30-minute review.', 'In the app · X · Telegram'];
  }
}

const CHECK = {
  1: 'Sign-ups by source last week (Admin → Marketing). Which link brought people?',
  2: 'News video: average % watched, and link clicks (YouTube Studio, X analytics).',
  3: 'New sign-ups who did today’s 3 questions on day 1.',
  4: 'Centre pipeline: calls → demos → pilots → paying.',
  5: 'Weekly learners (studied 3+ days this week): the one number.',
  6: 'X followers and impressions; Telegram subscribers.',
  0: 'Weekly review: the whole scorecard, then one fix, one double-down, one stop.',
};

const DAILY_OWNER = 'Daily (60 min): news video (30), X: post the thread and 10 useful replies to UPSC posts (20), forward to 3 WhatsApp groups (10).';

const OWNER = {
  1: { 1: ['3 centre calls (English pitch).'], 2: ['3 centre calls.'], 3: ['3 centre calls; send the demo login to the interested ones.'], 4: ['3 centre calls.', 'Record Hindi Thursday.'], 5: ['3 centre calls.', 'Post the English thread for teachers.'], 6: ['Forward the Hindi pack to your groups.'], 0: ['Weekly note, then the 30-minute review with Claude’s report.'] },
  2: { 1: ['3 centre calls or follow-ups (English).'], 2: ['Pilot check-in: call the pilot teacher (10 min).'], 3: ['3 centre calls or follow-ups.', 'Join 2 Hindi UPSC groups (read before posting).'], 4: ['Record Hindi Thursday (45 min), or skip if the week is heavy.'], 5: ['English thread for teachers on X and LinkedIn.'], 6: ['Forward the Hindi pack; ask the pilot teacher to post it in the batch group.'], 0: ['Weekly note, then the 30-minute review.'] },
  3: { 1: ['Pilot conversion call (at day 25 or later): price, start date, who signs.'], 2: ['10 minutes with Claude’s Plus numbers: where people stop before paying.'], 3: ['3 centre calls in new towns (English).'], 4: ['Record Hindi Thursday.'], 5: ['English thread for teachers.'], 6: ['Forward the Hindi pack.'], 0: ['Weekly note, then the 30-minute review.'] },
  4: { 1: ['Message 5 college UPSC clubs or teachers (Hindi or English as they write).'], 2: ['Ask each paying centre for 2 introductions.'], 3: ['3 centre calls.'], 4: ['Record Hindi Thursday.'], 5: ['English thread for teachers.'], 6: ['Forward the Hindi pack.'], 0: ['Weekly note, then the 30-minute review.'] },
};

const CLAUDE = {
  1: ['Check today’s news video facts against the cards; make and post it everywhere.', 'Publish the PYQ page, cards and Short; tag every link.', 'Put last week’s sign-ups by source into the tracker.'],
  2: ['News video: check, make, post.', 'Cut and caption the explainer Short; publish the explainer page.'],
  3: ['News video: check, make, post.', 'Build the “याद है?” poll from last week’s videos.'],
  4: ['News video: check, make, post.', 'Captions and thumbnail for the Hindi video.', 'Update the centre pipeline sheet.'],
  5: ['News video: check, make, post.', 'Draft the English teachers’ thread from the owner’s notes and this week’s counts.'],
  6: ['News video: check, make, post.', 'Build the Hindi revision pack from the week’s 21 news items.'],
  0: ['News video (calm Sunday edition): check, make, post.', 'Build the Sunday quiz.', 'Weekly report against targets and rules; update this plan and the status page.'],
};

const SPECIAL = {
  1: { moment: 'Start', owner: ['Read this plan. Decide: the news video voice (3 samples), its host (Chotu’s voice or a plain narrator), the X handle.', 'Start the centre list: 30 small centres that teach in English or both (town, name, phone, who decides).'], claude: ['Three 30-second voice samples of the same Hindi script (Sumeet, Shilpa, a Sarvam Hindi voice).', 'Baseline numbers into the tracker; one tagged link per channel.'], post: ['Engine warm-up', 'Telegram Chai only (automatic).', 'Telegram'], mode: 'set' },
  2: { owner: ['Make the X account (runbook): Hindi name and bio, link to aspiran.in, pinned post. You type the password.', 'Run the news prompt once on free ChatGPT with today’s Chai; send Claude the result.'], claude: ['X set-up runbook and profile text (Hindi bio, English line for teachers).', 'Start the news video maker: today.json → fact check → voice → 9:16 video with Hindi captions.'], post: ['First script', 'No video yet: today’s script posted as a Hindi X thread and Telegram post.', 'X · Telegram'], mode: 'set' },
  3: { owner: ['Run the news prompt; post the Hindi thread on X.', '3 centre calls.'], claude: ['Maker: fact check and voice working.', 'Centre pitch kit in English: one page, call script, pilot letter, demo login.'], post: ['PYQ Monday', 'Fundamental Rights PYQ cards (Hindi) + today’s news as an X thread with picture cards.', 'X · Telegram · YouTube Shorts'], mode: 'set' },
  4: { claude: ['Maker: cards and captions working; first test video for your look.'], mode: 'add' },
  5: { claude: ['Maker finished; first full video tomorrow.'], mode: 'add' },
  6: { moment: 'First news video', owner: ['Watch the first video once; say what to change.'], claude: ['First full news video posted on YouTube Shorts, Reels, X, Telegram, WhatsApp Channel.'], mode: 'add' },
  7: { claude: ['Fix what you flagged; lock the format for 2 weeks.'], mode: 'add' },
  9: { claude: ['First weekly report: video watch %, X, sign-ups by source.'], mode: 'add' },
  10: { claude: ['Play Store listing in Hindi: text and screenshots, with a runbook for you to upload.'], mode: 'add' },
  11: { owner: ['If a centre said yes: pilot set-up call (English).'], claude: ['Set up the pilot centre: codes, a batch plan, the daily news video in their batch group.'], mode: 'add' },
  12: { claude: ['Check the day-10 recall moment and the Plus ask after it.'], mode: 'add' },
  13: { claude: ['Runbook for the website page-view key (you type the secret).'], mode: 'add' },
  14: { moment: 'Phase 1 check', goal: 'By today: news video daily for a week, X live, 30 centres listed, 15 talked to, 1 pilot agreed, 25 sign-ups.', claude: ['Phase 1 review; first look at which news story types get watched.'], mode: 'add' },
  15: { moment: 'Pilot starts (if agreed)', mode: 'add' },
  21: { moment: 'Christmas', owner: ['Light day: news video only.'], mode: 'set' },
  24: { owner: ['Approve the 1 January launch: “हर सुबह 8 बजे, आज की चाय” + the Akela nahi film (Hindi).'], claude: ['1 January kit: a 20-second trailer of the news video, banner on aspiran.in, pinned posts, scheduled for 08:00.'], mode: 'add' },
  28: { moment: '1 Jan: launch', owner: ['Pin the trailer on X, YouTube and Instagram; send it to all your groups.'], claude: ['Launch at 08:00; check sign-ups every 3 hours; fix anything broken the same day.'], post: ['नया साल, रोज़ की चाय', '“हर सुबह 8 बजे, आज की ख़बर, UPSC की नज़र से।” Trailer + the day’s video. English line for X: “Every morning at 8.”', 'Everywhere, pinned'], mode: 'set' },
  30: { moment: 'Day 30 checkpoint', goal: 'Targets: 60 sign-ups, 25 weekly learners, 1,000 average views a video, 300 on X, 1 pilot live.', claude: ['Day-30 review; apply the rules; cut the weakest channel.'], mode: 'add' },
  35: { moment: 'Pods test opens', claude: ['Pods become opt-in: “पढ़ाई साथ करें?” after the first week. Measure week-4 return, pod against solo.'], mode: 'add' },
  40: { moment: 'National Youth Day', owner: ['Send the campus kit to 5 college UPSC clubs.'], claude: ['Campus kit: one Hindi poster, the news video QR.'], mode: 'add' },
  42: { moment: 'Sankranti', goal: 'Phase 2 check: 120 sign-ups, 45 weekly learners.', claude: ['Telugu one-off news video (test) and Phase 2 review.'], mode: 'add' },
  43: { moment: 'Conversion phase', claude: ['Plus ask at the day-10 recall moment for everyone eligible; watch checkouts daily this week.'], mode: 'add' },
  50: { moment: 'Parakram Diwas', mode: 'add' },
  52: { moment: 'National Voters’ Day', mode: 'add' },
  53: { moment: 'Republic Day', owner: ['Light day: news video only.'], post: ['गणतंत्र दिवस', 'Calm news video + Explainer 289 The Preamble, word by word.', 'YouTube · Reels · X · Telegram'], mode: 'set' },
  56: { owner: ['Block 1 February, 11:00–21:00, for Budget day.'], claude: ['Budget kit: X thread templates (Hindi and English), 20 Budget words, 10-card shell.'], mode: 'add' },
  58: { moment: 'Economic Survey (expected)', owner: ['Note 5 numbers from the Survey.'], mode: 'add' },
  59: { moment: '1 Feb: Union Budget', owner: ['Live X thread in Hindi while the speech runs (Claude drafts each post from the official text).', 'Approve “बजट 10 कार्ड में” in the evening.'], claude: ['Budget special video (2 minutes) the same evening, Hindi and English; facts only from the speech and Budget papers.'], post: ['बजट 2027', 'Live X thread (Hindi, plus an English one for teachers) + “बजट 10 कार्ड में। मई में भी याद।” video.', 'X · everywhere'], mode: 'set' },
  60: { moment: 'Day 60 checkpoint', goal: 'Targets: 200 sign-ups, 70 weekly learners, 4 Plus, 1 centre paying or close, 1,000 on X.', claude: ['Day-60 review; Budget numbers.'], mode: 'add' },
  62: { moment: 'RBI policy (check date)', claude: ['Repo rate news special (Explainer 229 as the follow-up).'], mode: 'add' },
  68: { moment: 'UPSC notification (expected)', claude: ['X thread and video: “फ़ॉर्म कैसे भरें”, step by step, within hours of the notice.'], mode: 'add' },
  72: { goal: 'Phase 3 check: 300 sign-ups, 100 weekly learners, 6 Plus.', claude: ['Phase 3 review; the pods test result so far.'], mode: 'add' },
  73: { moment: 'Growth phase', owner: ['Decide on pods using the test numbers: push, keep as an option, or park.'], mode: 'add' },
  80: { claude: ['Telugu state-exam test page (TSPSC, APPSC).'], mode: 'add' },
  86: { moment: 'National Science Day', mode: 'add' },
  90: { goal: 'Check: 450 sign-ups and 150 weekly learners in sight?', claude: ['Prelims revision series plan (March to May), calm, no countdown.'], mode: 'add' },
  96: { claude: ['Draft the day-100 review.'], mode: 'add' },
  100: { moment: 'Day 100 review', goal: 'Targets: 450 sign-ups, 150 weekly learners, 10 Plus, 2 centres paying, 2,500 on X, 5,000 average views a video.', owner: ['Day-100 review with Claude (60 min). Decide the next 100 days.'], claude: ['Day-100 report and the next plan.'], mode: 'set' },
};

const days = [];
for (let d = 1; d <= 100; d++) {
  const t = new Date(START + (d - 1) * 864e5);
  const wd = t.getUTCDay();
  const w = Math.max(0, Math.floor((d - 3) / 7));
  const p = phaseOf(d);
  let [s, post, where] = slot(wd, w);
  let owner = [...(OWNER[p][wd] || [])];
  let claude = [...CLAUDE[wd]];
  const sp = SPECIAL[d] || {};
  if (sp.mode === 'set') { owner = sp.owner || owner; claude = sp.claude || claude; }
  else { owner = owner.concat(sp.owner || []); claude = claude.concat(sp.claude || []); }
  if (sp.post) [s, post, where] = sp.post;
  const news = d >= 6 ? NEWS : '';
  days.push({ d, date: t.toISOString().slice(0, 10), label: `${WD[wd]} ${t.getUTCDate()} ${MON[t.getUTCMonth()]}`, wd: WD[wd], p, slot: s, post, where, news, owner, claude, check: CHECK[wd], moment: sp.moment || '', goal: sp.goal || '' });
}
fs.writeFileSync(`${OUT}/days.json`, JSON.stringify(days, null, 1));

const PH = { 1: 'Phase 1 · Set up the engine', 2: 'Phase 2 · The daily habit', 3: 'Phase 3 · Convert, and the Budget', 4: 'Phase 4 · Compound, seed 2028' };
let md = `# Aspiran: the 100-day plan, day by day (5 Dec 2026 to 14 Mar 2027), version 2\n\nVersion 2 (owner, 4 Dec): Hindi for aspirants, English for centres; X added; a daily Hindi news video is the driver; pods are a measured test from day 35. The system is in \`index.html\`; the news video prompt is in \`daily-news-video-prompt.md\`.\n\n${DAILY_OWNER} (From day 6.)\n`;
let cur = 0;
for (const x of days) {
  if (x.p !== cur) { cur = x.p; md += `\n## ${PH[cur]}\n`; }
  md += `\n### Day ${x.d} · ${x.label}${x.moment ? ' · ' + x.moment : ''}\n`;
  if (x.goal) md += `- **Goal:** ${x.goal}\n`;
  if (x.news) md += `- **Every day:** ${x.news}\n`;
  md += `- **Also (${x.slot}):** ${x.post} _(${x.where})_\n- **Owner:** ${x.owner.join(' ')}\n- **Claude:** ${x.claude.join(' ')}\n- **Look at:** ${x.check}\n`;
}
fs.writeFileSync(`${OUT}/plan.md`, md);
const tpl = fs.readFileSync(new URL('./page2.html', import.meta.url), 'utf8');
fs.writeFileSync(`${OUT}/index.html`, tpl.replace('/*DAYS*/[]', JSON.stringify(days)));
console.log('ok', days.length, fs.statSync(`${OUT}/index.html`).size);
