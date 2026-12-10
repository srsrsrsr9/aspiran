-- Pooja's 9 Dec 2026 notes (artefacts/marketing-system-2026-12-04/apply_dec9.py). Safe to run twice.
--   npx wrangler d1 execute upsc-pods --env production --remote --file=migrations/0027_pooja_dec9.sql
-- Touches only posts that were never posted.
INSERT INTO mkt_campaigns (id, name, aim, magnet, target, status, starts, ends, notes, plan, created_by, created_at, updated_at) VALUES ('on-camera', 'Aspiran on camera (recorded by the team)', 'Short Hindi videos recorded on a phone: what Aspiran is, how to study, how to use the app. A real face builds trust; posted on YouTube, Instagram, Facebook and X.', NULL, 'https://aspiran.in/hi/', 'on', '2026-12-11', '2027-01-08', NULL, 1, 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
-- YouTube: videos only (these had no video to post).
DELETE FROM mkt_posts WHERE created_by = 'plan' AND status IN ('draft', 'ready') AND posted_at IS NULL AND id NOT IN (SELECT content FROM mkt_touch) AND id IN ('d003-pyq-youtube', 'd005-yaad-youtube', 'd006-chai-youtube', 'd006-long-youtube', 'd007-chai-youtube', 'd008-chai-youtube', 'd009-chai-youtube', 'd010-chai-youtube', 'd010-pyq-youtube', 'd011-chai-youtube', 'd012-chai-youtube', 'd012-yaad-youtube', 'd013-chai-youtube', 'd013-long-youtube', 'd014-chai-youtube', 'd015-chai-youtube', 'd016-chai-youtube', 'd017-chai-youtube', 'd017-pyq-youtube', 'd018-chai-youtube', 'd019-chai-youtube', 'd019-yaad-youtube', 'd020-chai-youtube', 'd020-long-youtube', 'd021-chai-youtube', 'd022-chai-youtube', 'd023-chai-youtube', 'd024-chai-youtube', 'd024-pyq-youtube', 'd025-chai-youtube', 'd026-chai-youtube', 'd026-yaad-youtube', 'd027-chai-youtube', 'd027-long-youtube', 'd028-chai-youtube', 'd028-launch-youtube', 'd029-chai-youtube', 'd030-chai-youtube', 'd031-chai-youtube', 'd031-pyq-youtube', 'd032-chai-youtube', 'd033-chai-youtube', 'd033-yaad-youtube', 'd034-chai-youtube', 'd034-long-youtube', 'd035-chai-youtube', 'd036-chai-youtube', 'd037-chai-youtube', 'd038-chai-youtube', 'd038-pyq-youtube', 'd039-chai-youtube', 'd040-chai-youtube', 'd040-yaad-youtube', 'd041-chai-youtube', 'd041-long-youtube', 'd042-chai-youtube', 'd043-chai-youtube', 'd044-chai-youtube', 'd045-chai-youtube', 'd045-pyq-youtube', 'd046-chai-youtube', 'd047-chai-youtube', 'd047-yaad-youtube', 'd048-chai-youtube', 'd048-long-youtube', 'd049-chai-youtube', 'd050-chai-youtube', 'd051-chai-youtube', 'd052-chai-youtube', 'd052-pyq-youtube', 'd053-chai-youtube', 'd053-republic-youtube', 'd054-chai-youtube', 'd054-yaad-youtube', 'd055-chai-youtube', 'd055-long-youtube', 'd056-chai-youtube', 'd057-chai-youtube', 'd058-chai-youtube', 'd059-chai-youtube', 'd059-budget-youtube', 'd060-chai-youtube', 'd061-chai-youtube', 'd061-yaad-youtube', 'd062-chai-youtube', 'd062-long-youtube', 'd063-chai-youtube', 'd064-chai-youtube', 'd065-chai-youtube', 'd066-chai-youtube', 'd066-pyq-youtube', 'd067-chai-youtube', 'd068-chai-youtube', 'd068-yaad-youtube', 'd069-chai-youtube', 'd069-long-youtube', 'd070-chai-youtube', 'd071-chai-youtube', 'd072-chai-youtube', 'd073-chai-youtube', 'd073-pyq-youtube', 'd074-chai-youtube', 'd075-chai-youtube', 'd075-yaad-youtube', 'd076-chai-youtube', 'd076-long-youtube', 'd077-chai-youtube', 'd078-chai-youtube', 'd079-chai-youtube', 'd080-chai-youtube', 'd080-pyq-youtube', 'd081-chai-youtube', 'd082-chai-youtube', 'd082-yaad-youtube', 'd083-chai-youtube', 'd083-long-youtube', 'd084-chai-youtube', 'd085-chai-youtube', 'd086-chai-youtube', 'd087-chai-youtube', 'd087-pyq-youtube', 'd088-chai-youtube', 'd089-chai-youtube', 'd089-yaad-youtube', 'd090-chai-youtube', 'd090-long-youtube', 'd091-chai-youtube', 'd092-chai-youtube', 'd093-chai-youtube', 'd094-chai-youtube', 'd094-pyq-youtube', 'd095-chai-youtube', 'd096-chai-youtube', 'd096-yaad-youtube', 'd097-chai-youtube', 'd097-long-youtube', 'd098-chai-youtube', 'd099-chai-youtube', 'd100-chai-youtube');
-- Explainers that are online, with their video links; free-pick links in full; day numbers from 7 Dec.
UPDATE mkt_posts SET title = 'Prep · X bio and pinned post', body = 'बायो:
UPSC की तैयारी, हिंदी में। हर सुबह 8 बजे आज की चाय: आज की ख़बरें, UPSC की नज़र से। PYQs, नोट्स और रोज़ के 3 सवाल, मुफ़्त।
For teachers: aspiran.in/for-coaching

बायो का लिंक: {link}

पिन की हुई पोस्ट:
पढ़ा हुआ याद कैसे रहे? दोबारा पढ़कर नहीं, याद करके।
Aspiran पर हर दिन: आज की ख़बरें UPSC की नज़र से, पिछले वर्षों के प्रश्न (PYQs), और कल पढ़े हुए से 3 सवाल।
हिंदी और अंग्रेज़ी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd001-bio-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Prep · Instagram bio link', body = 'बायो:
UPSC, हिंदी में 🇮🇳
हर सुबह 8 बजे: आज की चाय (ख़बरें, UPSC की नज़र से)
PYQs · नोट्स · रोज़ 3 सवाल, मुफ़्त ↓

बायो का लिंक (Instagram में ''Links'' में डालिए): {link}', notes = NULL WHERE id = 'd001-bio-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Prep · YouTube channel description and links', body = 'चैनल विवरण:
Aspiran: UPSC की तैयारी, हिंदी और अंग्रेज़ी में।
हर सुबह 8 बजे ''आज की चाय'': दिन की तीन ख़बरें, UPSC की नज़र से, अंत में एक सवाल।
हर मंगलवार एक्सप्लेनर, हर गुरुवार एक लंबा हिंदी वीडियो PYQs के साथ।

मुफ़्त PYQs, नोट्स और रोज़ के सवाल: {link}

(यही लिंक चैनल के ''Links'' में भी डालिए।)', notes = NULL WHERE id = 'd001-bio-youtube' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Prep · Telegram channel description', body = 'चैनल विवरण:
हर सुबह आज की चाय: UPSC के लिए दिन की ख़बरें। दोपहर एक PYQ पोल, रात को उत्तर।
मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}', notes = NULL WHERE id = 'd001-bio-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Prep · WhatsApp Channel description', body = 'चैनल विवरण:
Aspiran: हर सुबह 8 बजे UPSC के लिए आज की ख़बरें, हिंदी में। फ़ॉरवर्ड नहीं, असली तैयारी।
मुफ़्त PYQs और नोट्स: {link}', notes = NULL WHERE id = 'd001-bio-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Prep · LinkedIn page: about and link', body = 'About:
Aspiran helps UPSC aspirants remember what they study: a daily current-affairs video in Hindi, past questions (PYQs) with UPSC''s keys, notes, and three recall questions a day from what they read before. For coaching centres and study libraries, a batch can revise together and teachers see where students slip.

Website link: {link}', notes = NULL WHERE id = 'd001-bio-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Prep · Quora profile', body = 'Profile credential: Aspiran टीम · UPSC हिंदी में (PYQs, करंट अफ़ेयर्स)
Bio: हम UPSC की तैयारी हिंदी और अंग्रेज़ी में आसान बनाते हैं: रोज़ की ख़बरें UPSC की नज़र से, PYQs उत्तर-कुंजी के साथ। यहाँ जवाब हमारी टीम लिखती है, और हर जवाब में यह बताया जाता है।
Website: {link}

एक Space भी बनाइए: ''UPSC हिंदी में: PYQ और करंट अफ़ेयर्स''।', notes = NULL WHERE id = 'd001-bio-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Prep · Reddit profile', body = 'Username: u/aspiran_team (or the closest free one)
About: The team behind Aspiran, a free UPSC study app in Hindi and English. We post as ourselves and say so.
Link: {link}

Before the first post: read r/UPSC and r/UPSCHindi rules, and message the mods to ask what they allow.', notes = NULL WHERE id = 'd001-bio-reddit' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Prep · ShareChat profile', body = 'प्रोफ़ाइल: Aspiran · UPSC हिंदी में
हर सुबह 8 बजे आज की चाय: UPSC की नज़र से आज की ख़बरें। PYQs और नोट्स मुफ़्त: {link}', notes = NULL WHERE id = 'd001-bio-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Prep · Moj profile', body = 'बायो: UPSC हिंदी में ☕ हर सुबह 8 बजे आज की ख़बरें, 90 सेकंड में। मुफ़्त PYQs: {link}', notes = NULL WHERE id = 'd001-bio-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Prep · Facebook profile', body = 'Page name: Aspiran · UPSC हिंदी में
About: हर सुबह 8 बजे आज की चाय: UPSC की नज़र से आज की ख़बरें, हिंदी में। PYQs, नोट्स और रोज़ के सवाल, मुफ़्त।
Website button: {link}

Join 5 active Hindi UPSC groups as the page; read each group''s rules before posting.', notes = NULL WHERE id = 'd001-bio-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Prep · Pinterest profile', body = 'Profile: Aspiran · UPSC हिंदी में
About: UPSC के लिए PYQ कार्ड, नक़्शे और रिवीज़न शीट, हिंदी में।
Website: {link}
Boards: PYQ सोमवार · हफ़्ते की चाय · इतिहास · भूगोल · राजव्यवस्था', notes = NULL WHERE id = 'd001-bio-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Prep · First script as a Hindi X thread', body = 'आज की चाय, 6 दिसंबर: UPSC की नज़र से आज की 3 ख़बरें 🧵

1/ [ख़बर 1: एक लाइन में क्या हुआ]
UPSC के लिए क्यों: [सिलेबस का हिस्सा, जैसे GS2: संघवाद]

2/ [ख़बर 2]
UPSC के लिए क्यों: [...]

3/ [ख़बर 3]
UPSC के लिए क्यों: [...]

4/ आज का सवाल: [एक लाइन का प्रश्न]. जवाब रिप्लाई में लिखिए, सही उत्तर रात 9 बजे।

5/ रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}
कल सुबह 8 बजे फिर।', notes = NULL WHERE id = 'd002-first-script-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Prep · First script as a Telegram post', body = '☕ आज की चाय, 6 दिसंबर

1. [ख़बर 1]: [UPSC के लिए क्यों]
2. [ख़बर 2]: [UPSC के लिए क्यों]
3. [ख़बर 3]: [UPSC के लिए क्यों]

आज का सवाल: [प्रश्न]
(उत्तर रात 9 बजे)

पूरे कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd002-first-script-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Prep · Game launch · X video', body = 'आपने UPSC पास कर लिया। अब 5 दिन ज़िला आपके हाथ में 🎬

पानी का संकट, बाढ़, ज़हरीली शराब, लाइव TV इंटरव्यू। IAS या IPS चुनिए, सही क़ानून याद कीजिए, मास्टरस्ट्रोक लगाइए।

क्या आप एक हफ़्ता टिकेंगे? मुफ़्त खेलिए: {link}
#UPSC #IAS #IPS #UPSCHindi #DistrictDispatch', notes = 'Video: stitch oath.mp4 + flood.mp4 + raid.mp4 + finale.mp4 from aspiran.in/dispatch/video/ (24 s). Add the game''s music-day.mp3 under it.' WHERE id = 'd002-game-launch-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Prep · Game launch · English thread', body = 'We built a free UPSC game 🧵

1/ District Dispatch: you are the new DM (or SP) of Suryapur for 5 days.
2/ Water riots, floods, a missing child, a hooch tragedy. Your teams drive across the map; every choice has a consequence.
3/ Recall the right law in 10 seconds for a masterstroke. Every flashback is a real UPSC topic.
4/ Each evening: a live TV interview. At the end: your ACR grade.

Can you survive the week? {link}', notes = NULL WHERE id = 'd002-game-launch-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Prep · Game launch · Reel', body = 'क्या आप एक हफ़्ता DM टिक पाएँगे? 🎬
शपथ, बाढ़ की रात, हाईवे पर छापा, और सुबह का ACR।

मुफ़्त UPSC गेम: District Dispatch। IAS या IPS चुनिए, 5 दिन ज़िला चलाइए। अपना ग्रेड कमेंट में बताइए 👇
लिंक बायो में।
#UPSC #IAS #IPS #UPSCHindi #DistrictDispatch', notes = 'Reel: the six clips from aspiran.in/dispatch/video/ in order (36 s), captions from the game, music-day.mp3. End card: aspiran.in/dispatch' WHERE id = 'd002-game-launch-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Prep · Game launch · YouTube Short', body = 'शीर्षक: UPSC के बाद पहला हफ़्ता: क्या आप टिकेंगे? | District Dispatch गेम

विवरण: IAS या IPS बनकर 5 दिन एक ज़िला चलाइए। पानी, बाढ़, छापे, TV इंटरव्यू। हर फ़्लैशबैक असली UPSC टॉपिक। मुफ़्त खेलिए: {link}
#UPSC #IAS #IPS #UPSCHindi #DistrictDispatch', notes = 'Video for YouTube (a Short, 24 s): https://aspiran.in/dispatch/video/trailer-vertical.mp4 . Open the link, then save or download the video.' WHERE id = 'd002-game-launch-youtube' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Prep · Game launch · Telegram', body = '🎮 नया: District Dispatch
UPSC के बाद आपका पहला हफ़्ता, एक गेम में। IAS या IPS चुनिए, 5 दिन ज़िला चलाइए, शाम को TV इंटरव्यू, अंत में ACR ग्रेड।

मुफ़्त, फ़ोन पर, हिंदी में: {link}
अपना ग्रेड यहाँ कमेंट कीजिए 👇', notes = NULL WHERE id = 'd002-game-launch-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Prep · Game launch · WhatsApp Channel', body = '🎮 क्या आप एक हफ़्ता DM टिक पाएँगे?
मुफ़्त UPSC गेम District Dispatch: IAS या IPS, 5 दिन, असली UPSC टॉपिक।
{link}
पढ़ाई वाले ग्रुप में भेजिए, देखें किसका ग्रेड सबसे अच्छा आता है।', notes = NULL WHERE id = 'd002-game-launch-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Prep · Game launch · Facebook video', body = 'UPSC पास करने के बाद का पहला हफ़्ता कैसा होता है? खेलकर देखिए 🎬
District Dispatch: मुफ़्त UPSC गेम, हिंदी और इंग्लिश में। {link}
#UPSC #IAS #IPS #UPSCHindi #DistrictDispatch', notes = 'Same video as the X post.' WHERE id = 'd002-game-launch-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Prep · Game launch · LinkedIn', body = 'We made a free strategy game for UPSC aspirants: District Dispatch.

Players pick IAS or IPS and run a fictional district for five days: crises with countdowns, teams on a map, a 10-second recall of the right law for a ''masterstroke'', and an evening interview. It ends with an ACR grade they can share.

Every flashback is a real syllabus topic, so the fun is also revision. Play it on any phone: {link}', notes = NULL WHERE id = 'd002-game-launch-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Prep · Game launch · r/UPSC text post', body = 'Title: We made a free browser game about your first week as a DM/SP (feedback welcome)

Hi all, we''re the Aspiran team (a free UPSC prep app), posting as ourselves. We built District Dispatch: pick IAS or IPS and run a fictional district for 5 days. Crises have consequences that come back later, and each ''flashback'' is a real UPSC topic you recall in 10 seconds.

No sign-up needed, works on phones, English and Hindi. We''d love feedback on what scenarios to add next (IFS and IRS are next if people want them).

{link}', notes = 'Check the subreddit''s self-promotion rule and ask the mods first; flair as Discussion or Resource.' WHERE id = 'd002-game-launch-reddit-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 1 · Quora (हिंदी): मौलिक अधिकार और पाँच रिट', body = 'खोजिए: “UPSC के लिए मौलिक अधिकार और पाँच रिट कैसे तैयार करें” या “मौलिक अधिकार और पाँच रिट UPSC में कितना पूछा जाता है”. ऐसे सवाल चुनिए जिनके 1,000+ views हों और अच्छा जवाब न हो।

जवाब:
मौलिक अधिकार और पाँच रिट पर UPSC का पैटर्न साफ़ है, अगर पिछले वर्षों के प्रश्न साथ रखकर देखें।

1. पहले PYQs देखिए, किताब बाद में। [2-3 प्रश्न, साल के साथ]. इससे पता चलता है कि किस हिस्से पर कितना समय देना है।
2. जो बार-बार आया: [एक लाइन]. जो कभी नहीं आया: [एक लाइन].
3. पढ़ने के बाद दोबारा पढ़िए मत, ख़ुद से पूछिए। अगले दिन 3 सवाल, फिर 3 दिन बाद, फिर एक हफ़्ते बाद। यही चीज़ परीक्षा तक याद रखती है।
4. मेन्स के लिए: [एक प्रश्न] पर 150 शब्द लिखकर देखिए।

इस विषय के सारे PYQs उत्तर-कुंजी के साथ यहाँ एक जगह हैं (मुफ़्त): {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account, and keep the disclosure line. Fill the brackets from the PYQ Monday cards. One link only, at the end.' WHERE id = 'd003-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 1 · PYQ Monday: मौलिक अधिकार · X thread', body = 'UPSC ने “मौलिक अधिकार” पर साल-दर-साल क्या पूछा? 🧵

1/ पिछले वर्षों के प्रश्न (PYQs) एक जगह, हिंदी में। पहले ख़ुद हल कीजिए, फिर उत्तर देखिए। [कार्ड 1-4 की तस्वीरें]

2/ पैटर्न: [कौन-सा हिस्सा बार-बार आया, जैसे ''अनुच्छेद 32 पर 5 बार'']

3/ जो कभी नहीं पूछा गया: [एक लाइन]. वहाँ कम समय दीजिए।

4/ सारे प्रश्न, UPSC की उत्तर-कुंजी के साथ, मुफ़्त: {link}

दोबारा पढ़ने से नहीं, याद करने से याद रहता है।', notes = NULL WHERE id = 'd003-pyq-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 1 · PYQ Monday: मौलिक अधिकार · Telegram', body = '📌 PYQ सोमवार: मौलिक अधिकार

UPSC ने इस पर साल-दर-साल क्या पूछा, एक जगह। पहले ख़ुद हल कीजिए, फिर उत्तर-कुंजी देखिए।
[कार्ड की तस्वीरें]

मुफ़्त, बिना साइन-अप: {link}', notes = NULL WHERE id = 'd003-pyq-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 1 · Free pick: वह राजा, जो ख़ुद पुल बन गया', body = 'वह राजा, जो ख़ुद पुल बन गया 🎬
112 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: How did the troop cross the river?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video: https://app.aspiran.in/media/ca/2002-01/001-monkey-king-bridge.mp4 (English: https://app.aspiran.in/media/ca/2001-01/001-monkey-king-bridge.mp4). Poster: https://app.aspiran.in/media/ca/2001-01/001-monkey-king-bridge.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd003-pick-monkey-king-bridge-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 2 · Explainer 203: The Case That Limits Parliament · YouTube Short', body = 'शीर्षक: The Case That Limits Parliament | आसान भाषा में, UPSC के लिए #shorts

विवरण:
60 सेकंड में बात। पूरा वीडियो, नोट्स और इससे जुड़े PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/203-basic-structure.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd004-explainer-youtube' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 2 · Explainer 203: The Case That Limits Parliament · Reel', body = 'The Case That Limits Parliament: एक मिनट में, आसान भाषा में।
UPSC में यह कैसे पूछा जाता है, वीडियो के अंत में।

पूरा वीडियो: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/203-basic-structure.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd004-explainer-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 2 · Explainer 203: The Case That Limits Parliament · Moj', body = 'The Case That Limits Parliament: एक मिनट में, आसान भाषा में 📚 UPSC के लिए।
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS #UPSCHindi', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/203-basic-structure.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd004-explainer-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 2 · Explainer 203: The Case That Limits Parliament · Josh', body = 'The Case That Limits Parliament: एक मिनट में, UPSC के लिए 📚
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/203-basic-structure.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd004-explainer-josh' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 2 · Explainer 203: The Case That Limits Parliament · X', body = 'आज का एक्सप्लेनर: The Case That Limits Parliament

पहले एक मिनट का वीडियो, फिर पूरा पेज: नोट्स और इससे जुड़े PYQs। मुफ़्त: {link}', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/203-basic-structure.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd004-explainer-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 2 · Free pick: मैं हड़प्पा की मुहर हूँ', body = 'मैं हड़प्पा की मुहर हूँ 🎬
100 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: How was a seal used to protect goods in trade?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video: https://app.aspiran.in/media/ca/2002-01/004-i-am-a-harappan-seal.mp4 (English: https://app.aspiran.in/media/ca/2001-01/004-i-am-a-harappan-seal.mp4). Poster: https://app.aspiran.in/media/ca/2001-01/004-i-am-a-harappan-seal.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd004-pick-i-am-a-harappan-seal-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 3 · Quora (English): how to remember याद है?', body = 'Search for: “How do I remember what I study for UPSC?”, “How to revise current affairs for UPSC”, “Is re-reading NCERTs enough?”. Pick questions with 1,000+ views and weak answers.

Answer:
Most of what we read is gone within a few days. Not because we''re careless: that''s how memory works. Re-reading feels like progress because the page looks familiar, but familiar isn''t the same as being able to recall it in an exam hall.

Two things fix it:
1. Recall, don''t re-read. Close the book and answer three questions on what you just read. The effort of pulling it out is what makes it stay.
2. Space it out. Ask again after a day, then three days, then a week. Each time the gap can grow.

Example with this week''s topic: [3 recall questions on the topic].

For current affairs: one short look each morning, three questions the next day, and a 10-question recap on Sunday.

If you want this done for you, in Hindi or English, it''s free here: {link}

(Disclosure: I''m part of the team behind Aspiran.)', notes = 'Answer as the Aspiran account. Keep the disclosure. One link, at the end.' WHERE id = 'd005-quora-quora-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 3 · Reddit r/UPSC: PYQ pattern, याद है?', body = 'Subreddit: r/UPSC (check the rules first; if self-promotion needs a mod''s OK, ask before posting). Flair: Prelims / Resources.

Title: What UPSC actually asked on “याद है?”, year by year (Prelims + Mains PYQs in one place)

Body:
I put every past question on this topic side by side to see the pattern. Short version:
- Asked most: [the part asked most, with years]
- Asked in Mains: [1-2 questions with years]
- Never asked so far: [one line]
- Trap that keeps coming back: [one line]

How I''d spend time on it: [2 lines]

Full list with UPSC''s answer keys, in English and Hindi (free, no sign-up): {link}

Disclosure: I''m on the team that makes Aspiran. Happy to take corrections on any of the above.', notes = 'Post as yourself on the Aspiran account. Reply to every comment for the first two hours. If a subreddit says no links, post without it.' WHERE id = 'd005-reddit-reddit-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 3 · याद है? (याद है?) · Telegram poll', body = '🤔 याद है?
पिछले हफ़्ते की ख़बरों और “याद है?” से 3 सवाल। पोल में जवाब दीजिए, बिना देखे।

पोल 1: [प्रश्न] (A/B/C/D)
पोल 2: [प्रश्न]
पोल 3: [प्रश्न]

सही उत्तर और कारण रात 9 बजे। और अभ्यास, मुफ़्त: {link}', notes = NULL WHERE id = 'd005-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 3 · याद है? (याद है?) · X poll', body = 'याद है? 🤔 (बिना गूगल किए)
[प्रश्न]

उत्तर और कारण रात 9 बजे, इसी थ्रेड में।
ऐसे और सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd005-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 3 · याद है? (याद है?) · WhatsApp status', body = 'याद है? 🤔
[प्रश्न, एक लाइन में]
जवाब मुझे भेजिए। सही उत्तर शाम को।

रोज़ के 3 सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd005-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 3 · Free pick: वह सम्राट, जिसे युद्ध पर पछतावा हुआ', body = 'वह सम्राट, जिसे युद्ध पर पछतावा हुआ 🎬
99 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: How many years after his anointing did the king conquer Kalinga, according to Rock Edict XIII?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video: https://app.aspiran.in/media/ca/2002-01/006-the-emperor-who-regretted-a-war.mp4 (English: https://app.aspiran.in/media/ca/2001-01/006-the-emperor-who-regretted-a-war.mp4). Poster: https://app.aspiran.in/media/ca/2001-01/006-the-emperor-who-regretted-a-war.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd005-pick-the-emperor-who-regrette-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 4 · आज की चाय, 10 दिसंबर · Reel', body = 'आज की चाय ☕ 10 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd006-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 4 · Today''s Chai, Thu 10 Dec · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd006-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 4 · आज की चाय, 10 दिसंबर · Telegram', body = '☕ आज की चाय, 10 दिसंबर
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd006-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 4 · आज की चाय, 10 दिसंबर · WhatsApp Channel', body = '☕ आज की चाय, 10 दिसंबर
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd006-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 4 · आज की चाय, 10 दिसंबर · ShareChat', body = '☕ आज की चाय, 10 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd006-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 4 · आज की चाय, 10 दिसंबर · Moj', body = 'आज की चाय ☕ 10 दिसंबर · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd006-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 4 · आज की चाय, 10 दिसंबर · Facebook Reel', body = '☕ आज की चाय, 10 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd006-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 4 · Hindi Thursday: मौलिक अधिकार और पाँच रिट · Instagram carousel', body = 'मौलिक अधिकार और पाँच रिट: 8 स्लाइड में पूरी बात 📚
आख़िरी स्लाइड पर UPSC का एक पुराना प्रश्न है: कमेंट में जवाब दीजिए।

पूरा वीडियो YouTube पर, नोट्स: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = NULL WHERE id = 'd006-long-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 4 · Hindi Thursday: मौलिक अधिकार और पाँच रिट · Pinterest pins', body = 'हर स्लाइड एक पिन (बोर्ड: विषय के हिसाब से)।
शीर्षक: मौलिक अधिकार और पाँच रिट | UPSC रिवीज़न कार्ड (हिंदी)
विवरण: मौलिक अधिकार और पाँच रिट की पूरी बात एक कार्ड में, UPSC PYQs के साथ। पूरा वीडियो और नोट्स: {link}', notes = NULL WHERE id = 'd006-long-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 4 · Free pick: वह गाँव, जो घड़े से चुनाव करता था', body = 'वह गाँव, जो घड़े से चुनाव करता था 🎬
104 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: How were the Uttaramerur committee members finally chosen?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video: https://app.aspiran.in/media/ca/2002-01/007-the-village-that-voted-by-pot.mp4 (English: https://app.aspiran.in/media/ca/2001-01/007-the-village-that-voted-by-pot.mp4). Poster: https://app.aspiran.in/media/ca/2001-01/007-the-village-that-voted-by-pot.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd006-pick-the-village-that-voted-b-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 5 · आज की चाय, 11 दिसंबर · Reel', body = 'आज की चाय ☕ 11 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd007-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 5 · Today''s Chai, Fri 11 Dec · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd007-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 5 · आज की चाय, 11 दिसंबर · Telegram', body = '☕ आज की चाय, 11 दिसंबर
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd007-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 5 · आज की चाय, 11 दिसंबर · WhatsApp Channel', body = '☕ आज की चाय, 11 दिसंबर
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd007-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 5 · आज की चाय, 11 दिसंबर · ShareChat', body = '☕ आज की चाय, 11 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd007-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 5 · आज की चाय, 11 दिसंबर · Moj', body = 'आज की चाय ☕ 11 दिसंबर · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd007-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 5 · आज की चाय, 11 दिसंबर · Facebook Reel', body = '☕ आज की चाय, 11 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd007-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 5 · Quora (हिंदी): करंट अफ़ेयर्स कैसे याद रखें', body = 'खोजिए: “UPSC के लिए करंट अफ़ेयर्स कैसे पढ़ें”, “अख़बार पढ़ने में कितना समय दें”, “करंट अफ़ेयर्स याद नहीं रहते”.

जवाब:
करंट अफ़ेयर्स में दिक़्क़त पढ़ने की नहीं, याद रखने की है। रोज़ 2 घंटे अख़बार पढ़कर भी महीने के अंत में ज़्यादा कुछ हाथ नहीं आता।

जो काम करता है:
1. हर ख़बर को सिलेबस से जोड़िए: यह GS के किस हिस्से में बैठती है? नहीं बैठती, तो छोड़िए।
2. रोज़ बस 3 ख़बरें गहराई से, 20 ख़बरें सतह पर नहीं।
3. अगले दिन उन्हीं 3 पर ख़ुद से एक-एक सवाल। रविवार को पूरे हफ़्ते पर 10 सवाल।
4. महीने के अंत में नोट्स नहीं, सवाल दोहराइए।

इस हफ़्ते का उदाहरण: [इस हफ़्ते की एक ख़बर, और उस पर एक प्रश्न].

हम रोज़ सुबह 8 बजे यही करते हैं, हिंदी में, मुफ़्त: {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account and keep the disclosure. Change the example each week.' WHERE id = 'd007-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 5 · For teachers: Fundamental Rights and the five writs · X thread (English)', body = 'For teachers and coaching centres: your batch studied “Fundamental Rights and the five writs”. How much of it will they remember in a month? 🧵

1/ Most of what students read is gone within days. Not carelessness: that is how memory works. Re-reading feels like learning, but it isn''t.

2/ What works is recall, spaced out: close the book, answer, and come back after a day, a few days, a week.

3/ For “Fundamental Rights and the five writs” that means [3 questions a teacher can ask on day 1, day 3 and day 7].

4/ Doing this by hand for a whole batch is a lot of bookkeeping. Aspiran does it in Hindi and English, and the teacher sees which topics the batch is losing.

5/ We''re starting pilots with a few centres and libraries this term: {link}', notes = NULL WHERE id = 'd007-teachers-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 5 · For teachers: Fundamental Rights and the five writs · LinkedIn', body = 'Your students studied “Fundamental Rights and the five writs” last month. Ask them three questions on it today and see what is left.

Most of what we read fades within days. The fix is old and well tested: recall instead of re-reading, and spacing it out.

For a batch of 60, keeping track of who needs which question when is real work. Aspiran does that bookkeeping, in Hindi and English, and shows the teacher where the batch is slipping.

If you run a coaching centre or a study library and want to try it with one batch: {link}', notes = NULL WHERE id = 'd007-teachers-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 5 · Free pick: वह स्तंभ, जिसे ज़ंग नहीं लगा', body = 'वह स्तंभ, जिसे ज़ंग नहीं लगा 🎬
93 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: Who is generally identified as the ''King Chandra'' of the Delhi iron pillar inscription?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video: https://app.aspiran.in/media/ca/2002-01/010-the-pillar-that-hasnt-rusted.mp4 (English: https://app.aspiran.in/media/ca/2001-01/010-the-pillar-that-hasnt-rusted.mp4). Poster: https://app.aspiran.in/media/ca/2001-01/010-the-pillar-that-hasnt-rusted.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd007-pick-the-pillar-that-hasnt-ru-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · आज की चाय, 12 दिसंबर · Reel', body = 'आज की चाय ☕ 12 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd008-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · Today''s Chai, Sat 12 Dec · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd008-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · आज की चाय, 12 दिसंबर · Telegram', body = '☕ आज की चाय, 12 दिसंबर
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd008-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · आज की चाय, 12 दिसंबर · WhatsApp Channel', body = '☕ आज की चाय, 12 दिसंबर
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd008-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · आज की चाय, 12 दिसंबर · ShareChat', body = '☕ आज की चाय, 12 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd008-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · आज की चाय, 12 दिसंबर · Moj', body = 'आज की चाय ☕ 12 दिसंबर · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd008-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · आज की चाय, 12 दिसंबर · Facebook Reel', body = '☕ आज की चाय, 12 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd008-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · हफ़्ते की चाय · WhatsApp forward', body = '☕ हफ़्ते की चाय
इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। रविवार को एक बार पलट लीजिए, सोमवार को याद रहेगा।
[10 कार्ड की तस्वीरें या PDF]

किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd008-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · हफ़्ते की चाय · Telegram', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd008-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · हफ़्ते की चाय · X', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। [4 कार्ड की तस्वीरें]

बाक़ी कार्ड और रोज़ की चाय, मुफ़्त: {link}', notes = NULL WHERE id = 'd008-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · हफ़्ते की चाय · Facebook groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में।
[कार्ड]
रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
बाक़ी कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd008-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · हफ़्ते की चाय · Telegram study groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड या PDF]
काम आए तो सेव कर लीजिए। रोज़ के कार्ड: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd008-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · हफ़्ते की चाय · Pinterest', body = 'हर कार्ड एक पिन (बोर्ड: हफ़्ते की चाय)।
शीर्षक: हफ़्ते की चाय: UPSC करंट अफ़ेयर्स, [तारीख़] वाला हफ़्ता
विवरण: इस हफ़्ते की ख़बरें 10 कार्ड में, हिंदी में। रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd008-week-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · Free pick: सिंह-शीर्ष की लंबी यात्रा', body = 'सिंह-शीर्ष की लंबी यात्रा 🎬
97 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: When was the Sarnath Lion Capital excavated?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video: https://app.aspiran.in/media/ca/2002-02/011-the-lion-capitals-long-journey.mp4 (English: https://app.aspiran.in/media/ca/2001-02/011-the-lion-capitals-long-journey.mp4). Poster: https://app.aspiran.in/media/ca/2001-02/011-the-lion-capitals-long-journey.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd008-pick-the-lion-capitals-long-j-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · Sunday game challenge 1 · x', body = 'इस हफ़्ते का चैलेंज: IPS बनकर बिना एक भी दिल खोए 5 दिन पूरे कीजिए। अपना ग्रेड कमेंट में 👇 {link}
#UPSC #IAS #IPS #UPSCHindi #DistrictDispatch', notes = 'Use a screenshot of the game''s report card or a clip from aspiran.in/dispatch/video/.' WHERE id = 'd008-game-challenge1-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · Sunday game challenge 1 · instagram', body = 'इस हफ़्ते का चैलेंज: IPS बनकर बिना एक भी दिल खोए 5 दिन पूरे कीजिए। अपना ग्रेड कमेंट में 👇 {link}
#UPSC #IAS #IPS #UPSCHindi #DistrictDispatch', notes = 'Use a screenshot of the game''s report card or a clip from aspiran.in/dispatch/video/.' WHERE id = 'd008-game-challenge1-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · Sunday game challenge 1 · telegram', body = 'इस हफ़्ते का चैलेंज: IPS बनकर बिना एक भी दिल खोए 5 दिन पूरे कीजिए। अपना ग्रेड कमेंट में 👇 {link}
#UPSC #IAS #IPS #UPSCHindi #DistrictDispatch', notes = NULL WHERE id = 'd008-game-challenge1-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 7 · आज की चाय, 13 दिसंबर · Reel', body = 'आज की चाय ☕ 13 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd009-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 7 · Today''s Chai, Sun 13 Dec · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd009-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 7 · आज की चाय, 13 दिसंबर · Telegram', body = '☕ आज की चाय, 13 दिसंबर
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd009-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 7 · आज की चाय, 13 दिसंबर · WhatsApp Channel', body = '☕ आज की चाय, 13 दिसंबर
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd009-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 7 · आज की चाय, 13 दिसंबर · ShareChat', body = '☕ आज की चाय, 13 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd009-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 7 · आज की चाय, 13 दिसंबर · Moj', body = 'आज की चाय ☕ 13 दिसंबर · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd009-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 7 · आज की चाय, 13 दिसंबर · Facebook Reel', body = '☕ आज की चाय, 13 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd009-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 7 · रविवार क्विज़ · X', body = 'रविवार क्विज़ 📝 इस हफ़्ते की ख़बरें, 10 सवालों में।
कोई स्कोर नहीं दिखेगा, किसी से तुलना नहीं। बस देखिए क्या याद रहा।

ऐप में, मुफ़्त: {link}', notes = NULL WHERE id = 'd009-quiz-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 7 · रविवार क्विज़ · Telegram', body = '📝 रविवार क्विज़: इस हफ़्ते की ख़बरें, 10 सवाल।
बिना स्कोर, बिना रैंक। जो भूल गए, वह अगले हफ़्ते फिर पूछा जाएगा।

{link}', notes = NULL WHERE id = 'd009-quiz-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 7 · Free pick: अजंता: खोई और मिली गुफाएँ', body = 'अजंता: खोई और मिली गुफाएँ 🎬
105 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: In what year were the Ajanta caves brought to wider attention by John Smith?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video: https://app.aspiran.in/media/ca/2002-02/014-ajanta-caves-lost-and-found.mp4 (English: https://app.aspiran.in/media/ca/2001-02/014-ajanta-caves-lost-and-found.mp4). Poster: https://app.aspiran.in/media/ca/2001-02/014-ajanta-caves-lost-and-found.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd009-pick-ajanta-caves-lost-and-fo-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 8 · आज की चाय, 14 दिसंबर · Reel', body = 'आज की चाय ☕ 14 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd010-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 8 · Today''s Chai, Mon 14 Dec · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd010-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 8 · आज की चाय, 14 दिसंबर · Telegram', body = '☕ आज की चाय, 14 दिसंबर
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd010-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 8 · आज की चाय, 14 दिसंबर · WhatsApp Channel', body = '☕ आज की चाय, 14 दिसंबर
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd010-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 8 · आज की चाय, 14 दिसंबर · ShareChat', body = '☕ आज की चाय, 14 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd010-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 8 · आज की चाय, 14 दिसंबर · Moj', body = 'आज की चाय ☕ 14 दिसंबर · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd010-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 8 · आज की चाय, 14 दिसंबर · Facebook Reel', body = '☕ आज की चाय, 14 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd010-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 8 · Quora (हिंदी): मानसून और भारत की जलवायु', body = 'खोजिए: “UPSC के लिए मानसून और भारत की जलवायु कैसे तैयार करें” या “मानसून और भारत की जलवायु UPSC में कितना पूछा जाता है”. ऐसे सवाल चुनिए जिनके 1,000+ views हों और अच्छा जवाब न हो।

जवाब:
मानसून और भारत की जलवायु पर UPSC का पैटर्न साफ़ है, अगर पिछले वर्षों के प्रश्न साथ रखकर देखें।

1. पहले PYQs देखिए, किताब बाद में। [2-3 प्रश्न, साल के साथ]. इससे पता चलता है कि किस हिस्से पर कितना समय देना है।
2. जो बार-बार आया: [एक लाइन]. जो कभी नहीं आया: [एक लाइन].
3. पढ़ने के बाद दोबारा पढ़िए मत, ख़ुद से पूछिए। अगले दिन 3 सवाल, फिर 3 दिन बाद, फिर एक हफ़्ते बाद। यही चीज़ परीक्षा तक याद रखती है।
4. मेन्स के लिए: [एक प्रश्न] पर 150 शब्द लिखकर देखिए।

इस विषय के सारे PYQs उत्तर-कुंजी के साथ यहाँ एक जगह हैं (मुफ़्त): {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account, and keep the disclosure line. Fill the brackets from the PYQ Monday cards. One link only, at the end.' WHERE id = 'd010-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 8 · PYQ Monday: मानसून और भारत की जलवायु · X thread', body = 'UPSC ने “मानसून और भारत की जलवायु” पर साल-दर-साल क्या पूछा? 🧵

1/ पिछले वर्षों के प्रश्न (PYQs) एक जगह, हिंदी में। पहले ख़ुद हल कीजिए, फिर उत्तर देखिए। [कार्ड 1-4 की तस्वीरें]

2/ पैटर्न: [कौन-सा हिस्सा बार-बार आया, जैसे ''अनुच्छेद 32 पर 5 बार'']

3/ जो कभी नहीं पूछा गया: [एक लाइन]. वहाँ कम समय दीजिए।

4/ सारे प्रश्न, UPSC की उत्तर-कुंजी के साथ, मुफ़्त: {link}

दोबारा पढ़ने से नहीं, याद करने से याद रहता है।', notes = NULL WHERE id = 'd010-pyq-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 8 · PYQ Monday: मानसून और भारत की जलवायु · Telegram', body = '📌 PYQ सोमवार: मानसून और भारत की जलवायु

UPSC ने इस पर साल-दर-साल क्या पूछा, एक जगह। पहले ख़ुद हल कीजिए, फिर उत्तर-कुंजी देखिए।
[कार्ड की तस्वीरें]

मुफ़्त, बिना साइन-अप: {link}', notes = NULL WHERE id = 'd010-pyq-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 8 · PYQ Monday: मानसून और भारत की जलवायु · Reel', body = 'मानसून और भारत की जलवायु: UPSC ने साल-दर-साल क्या पूछा? 📌
सेव कर लीजिए, परीक्षा से पहले काम आएगा।

सारे प्रश्न उत्तर-कुंजी के साथ: बायो में लिंक
#UPSC #PYQ #UPSCHindi', notes = NULL WHERE id = 'd010-pyq-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 8 · Free pick: सावित्रीबाई फुले का पहला स्कूल', body = 'सावित्रीबाई फुले का पहला स्कूल 🎬
96 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: Why did Savitribai carry a spare sari to school?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video: https://app.aspiran.in/media/ca/2002-03/031-savitribai-phules-first-school.mp4 (English: https://app.aspiran.in/media/ca/2001-03/031-savitribai-phules-first-school.mp4). Poster: https://app.aspiran.in/media/ca/2001-03/031-savitribai-phules-first-school.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd010-pick-savitribai-phules-first-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 9 · आज की चाय, 15 दिसंबर · Reel', body = 'आज की चाय ☕ 15 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd011-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 9 · Today''s Chai, Tue 15 Dec · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd011-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 9 · आज की चाय, 15 दिसंबर · Telegram', body = '☕ आज की चाय, 15 दिसंबर
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd011-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 9 · आज की चाय, 15 दिसंबर · WhatsApp Channel', body = '☕ आज की चाय, 15 दिसंबर
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd011-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 9 · आज की चाय, 15 दिसंबर · ShareChat', body = '☕ आज की चाय, 15 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd011-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 9 · आज की चाय, 15 दिसंबर · Moj', body = 'आज की चाय ☕ 15 दिसंबर · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd011-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 9 · आज की चाय, 15 दिसंबर · Facebook Reel', body = '☕ आज की चाय, 15 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd011-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 9 · Explainer 201: Why the Monsoon Comes · YouTube Short', body = 'शीर्षक: Why the Monsoon Comes | आसान भाषा में, UPSC के लिए #shorts

विवरण:
60 सेकंड में बात। पूरा वीडियो, नोट्स और इससे जुड़े PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/201-monsoon-why.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd011-explainer-youtube' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 9 · Explainer 201: Why the Monsoon Comes · Reel', body = 'Why the Monsoon Comes: एक मिनट में, आसान भाषा में।
UPSC में यह कैसे पूछा जाता है, वीडियो के अंत में।

पूरा वीडियो: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/201-monsoon-why.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd011-explainer-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 9 · Explainer 201: Why the Monsoon Comes · Moj', body = 'Why the Monsoon Comes: एक मिनट में, आसान भाषा में 📚 UPSC के लिए।
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS #UPSCHindi', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/201-monsoon-why.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd011-explainer-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 9 · Explainer 201: Why the Monsoon Comes · Josh', body = 'Why the Monsoon Comes: एक मिनट में, UPSC के लिए 📚
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/201-monsoon-why.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd011-explainer-josh' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 9 · Explainer 201: Why the Monsoon Comes · X', body = 'आज का एक्सप्लेनर: Why the Monsoon Comes

पहले एक मिनट का वीडियो, फिर पूरा पेज: नोट्स और इससे जुड़े PYQs। मुफ़्त: {link}', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/201-monsoon-why.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd011-explainer-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 9 · Free pick: दांडी तक चौबीस दिन', body = 'दांडी तक चौबीस दिन 🎬
105 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: What did Gandhi expect would happen on the way to Dandi?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video: https://app.aspiran.in/media/ca/2002-03/034-twenty-four-days-to-dandi.mp4 (English: https://app.aspiran.in/media/ca/2001-03/034-twenty-four-days-to-dandi.mp4). Poster: https://app.aspiran.in/media/ca/2001-03/034-twenty-four-days-to-dandi.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd011-pick-twenty-four-days-to-dand-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 10 · आज की चाय, 16 दिसंबर · Reel', body = 'आज की चाय ☕ 16 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd012-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 10 · Today''s Chai, Wed 16 Dec · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd012-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 10 · आज की चाय, 16 दिसंबर · Telegram', body = '☕ आज की चाय, 16 दिसंबर
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd012-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 10 · आज की चाय, 16 दिसंबर · WhatsApp Channel', body = '☕ आज की चाय, 16 दिसंबर
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd012-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 10 · आज की चाय, 16 दिसंबर · ShareChat', body = '☕ आज की चाय, 16 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd012-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 10 · आज की चाय, 16 दिसंबर · Moj', body = 'आज की चाय ☕ 16 दिसंबर · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd012-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 10 · आज की चाय, 16 दिसंबर · Facebook Reel', body = '☕ आज की चाय, 16 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd012-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 10 · Quora (English): how to remember याद है?', body = 'Search for: “How do I remember what I study for UPSC?”, “How to revise current affairs for UPSC”, “Is re-reading NCERTs enough?”. Pick questions with 1,000+ views and weak answers.

Answer:
Most of what we read is gone within a few days. Not because we''re careless: that''s how memory works. Re-reading feels like progress because the page looks familiar, but familiar isn''t the same as being able to recall it in an exam hall.

Two things fix it:
1. Recall, don''t re-read. Close the book and answer three questions on what you just read. The effort of pulling it out is what makes it stay.
2. Space it out. Ask again after a day, then three days, then a week. Each time the gap can grow.

Example with this week''s topic: [3 recall questions on the topic].

For current affairs: one short look each morning, three questions the next day, and a 10-question recap on Sunday.

If you want this done for you, in Hindi or English, it''s free here: {link}

(Disclosure: I''m part of the team behind Aspiran.)', notes = 'Answer as the Aspiran account. Keep the disclosure. One link, at the end.' WHERE id = 'd012-quora-quora-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 10 · Reddit r/UPSC: PYQ pattern, याद है?', body = 'Subreddit: r/UPSC (check the rules first; if self-promotion needs a mod''s OK, ask before posting). Flair: Prelims / Resources.

Title: What UPSC actually asked on “याद है?”, year by year (Prelims + Mains PYQs in one place)

Body:
I put every past question on this topic side by side to see the pattern. Short version:
- Asked most: [the part asked most, with years]
- Asked in Mains: [1-2 questions with years]
- Never asked so far: [one line]
- Trap that keeps coming back: [one line]

How I''d spend time on it: [2 lines]

Full list with UPSC''s answer keys, in English and Hindi (free, no sign-up): {link}

Disclosure: I''m on the team that makes Aspiran. Happy to take corrections on any of the above.', notes = 'Post as yourself on the Aspiran account. Reply to every comment for the first two hours. If a subreddit says no links, post without it.' WHERE id = 'd012-reddit-reddit-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 10 · याद है? (याद है?) · Telegram poll', body = '🤔 याद है?
पिछले हफ़्ते की ख़बरों और “याद है?” से 3 सवाल। पोल में जवाब दीजिए, बिना देखे।

पोल 1: [प्रश्न] (A/B/C/D)
पोल 2: [प्रश्न]
पोल 3: [प्रश्न]

सही उत्तर और कारण रात 9 बजे। और अभ्यास, मुफ़्त: {link}', notes = NULL WHERE id = 'd012-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 10 · याद है? (याद है?) · X poll', body = 'याद है? 🤔 (बिना गूगल किए)
[प्रश्न]

उत्तर और कारण रात 9 बजे, इसी थ्रेड में।
ऐसे और सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd012-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 10 · याद है? (याद है?) · WhatsApp status', body = 'याद है? 🤔
[प्रश्न, एक लाइन में]
जवाब मुझे भेजिए। सही उत्तर शाम को।

रोज़ के 3 सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd012-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 10 · Free pick: 1942 का गुप्त रेडियो', body = '1942 का गुप्त रेडियो 🎬
94 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: Which movement was under way when the Congress Radio began?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video: https://app.aspiran.in/media/ca/2002-03/036-the-secret-radio-of-1942.mp4 (English: https://app.aspiran.in/media/ca/2001-03/036-the-secret-radio-of-1942.mp4). Poster: https://app.aspiran.in/media/ca/2001-03/036-the-secret-radio-of-1942.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd012-pick-the-secret-radio-of-1942-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 11 · आज की चाय, 17 दिसंबर · Reel', body = 'आज की चाय ☕ 17 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd013-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 11 · Today''s Chai, Thu 17 Dec · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd013-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 11 · आज की चाय, 17 दिसंबर · Telegram', body = '☕ आज की चाय, 17 दिसंबर
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd013-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 11 · आज की चाय, 17 दिसंबर · WhatsApp Channel', body = '☕ आज की चाय, 17 दिसंबर
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd013-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 11 · आज की चाय, 17 दिसंबर · ShareChat', body = '☕ आज की चाय, 17 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd013-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 11 · आज की चाय, 17 दिसंबर · Moj', body = 'आज की चाय ☕ 17 दिसंबर · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd013-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 11 · आज की चाय, 17 दिसंबर · Facebook Reel', body = '☕ आज की चाय, 17 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd013-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 11 · Hindi Thursday: मानसून और भारत की जलवायु · Instagram carousel', body = 'मानसून और भारत की जलवायु: 8 स्लाइड में पूरी बात 📚
आख़िरी स्लाइड पर UPSC का एक पुराना प्रश्न है: कमेंट में जवाब दीजिए।

पूरा वीडियो YouTube पर, नोट्स: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = NULL WHERE id = 'd013-long-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 11 · Hindi Thursday: मानसून और भारत की जलवायु · Pinterest pins', body = 'हर स्लाइड एक पिन (बोर्ड: विषय के हिसाब से)।
शीर्षक: मानसून और भारत की जलवायु | UPSC रिवीज़न कार्ड (हिंदी)
विवरण: मानसून और भारत की जलवायु की पूरी बात एक कार्ड में, UPSC PYQs के साथ। पूरा वीडियो और नोट्स: {link}', notes = NULL WHERE id = 'd013-long-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 11 · Free pick: पाँच सौ से ज़्यादा रियासतें, एक संघ', body = 'पाँच सौ से ज़्यादा रियासतें, एक संघ 🎬
113 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: On which three subjects did states first accede?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video: https://app.aspiran.in/media/ca/2002-04/041-over-550-states-one-union.mp4 (English: https://app.aspiran.in/media/ca/2001-04/041-over-550-states-one-union.mp4). Poster: https://app.aspiran.in/media/ca/2001-04/041-over-550-states-one-union.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd013-pick-over-550-states-one-unio-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 12 · आज की चाय, 18 दिसंबर · Reel', body = 'आज की चाय ☕ 18 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd014-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 12 · Today''s Chai, Fri 18 Dec · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd014-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 12 · आज की चाय, 18 दिसंबर · Telegram', body = '☕ आज की चाय, 18 दिसंबर
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd014-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 12 · आज की चाय, 18 दिसंबर · WhatsApp Channel', body = '☕ आज की चाय, 18 दिसंबर
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd014-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 12 · आज की चाय, 18 दिसंबर · ShareChat', body = '☕ आज की चाय, 18 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd014-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 12 · आज की चाय, 18 दिसंबर · Moj', body = 'आज की चाय ☕ 18 दिसंबर · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd014-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 12 · आज की चाय, 18 दिसंबर · Facebook Reel', body = '☕ आज की चाय, 18 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd014-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 12 · Quora (हिंदी): करंट अफ़ेयर्स कैसे याद रखें', body = 'खोजिए: “UPSC के लिए करंट अफ़ेयर्स कैसे पढ़ें”, “अख़बार पढ़ने में कितना समय दें”, “करंट अफ़ेयर्स याद नहीं रहते”.

जवाब:
करंट अफ़ेयर्स में दिक़्क़त पढ़ने की नहीं, याद रखने की है। रोज़ 2 घंटे अख़बार पढ़कर भी महीने के अंत में ज़्यादा कुछ हाथ नहीं आता।

जो काम करता है:
1. हर ख़बर को सिलेबस से जोड़िए: यह GS के किस हिस्से में बैठती है? नहीं बैठती, तो छोड़िए।
2. रोज़ बस 3 ख़बरें गहराई से, 20 ख़बरें सतह पर नहीं।
3. अगले दिन उन्हीं 3 पर ख़ुद से एक-एक सवाल। रविवार को पूरे हफ़्ते पर 10 सवाल।
4. महीने के अंत में नोट्स नहीं, सवाल दोहराइए।

इस हफ़्ते का उदाहरण: [इस हफ़्ते की एक ख़बर, और उस पर एक प्रश्न].

हम रोज़ सुबह 8 बजे यही करते हैं, हिंदी में, मुफ़्त: {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account and keep the disclosure. Change the example each week.' WHERE id = 'd014-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 12 · For teachers: Monsoon and India''s climate · X thread (English)', body = 'For teachers and coaching centres: your batch studied “Monsoon and India''s climate”. How much of it will they remember in a month? 🧵

1/ Most of what students read is gone within days. Not carelessness: that is how memory works. Re-reading feels like learning, but it isn''t.

2/ What works is recall, spaced out: close the book, answer, and come back after a day, a few days, a week.

3/ For “Monsoon and India''s climate” that means [3 questions a teacher can ask on day 1, day 3 and day 7].

4/ Doing this by hand for a whole batch is a lot of bookkeeping. Aspiran does it in Hindi and English, and the teacher sees which topics the batch is losing.

5/ We''re starting pilots with a few centres and libraries this term: {link}', notes = NULL WHERE id = 'd014-teachers-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 12 · For teachers: Monsoon and India''s climate · LinkedIn', body = 'Your students studied “Monsoon and India''s climate” last month. Ask them three questions on it today and see what is left.

Most of what we read fades within days. The fix is old and well tested: recall instead of re-reading, and spacing it out.

For a batch of 60, keeping track of who needs which question when is real work. Aspiran does that bookkeeping, in Hindi and English, and shows the teacher where the batch is slipping.

If you run a coaching centre or a study library and want to try it with one batch: {link}', notes = NULL WHERE id = 'd014-teachers-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 12 · Free pick: आंबेडकर की तीन चेतावनियाँ', body = 'आंबेडकर की तीन चेतावनियाँ 🎬
95 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: What did Ambedkar call the methods of civil disobedience, non-cooperation and satyagraha where constitutional methods are open?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video: https://app.aspiran.in/media/ca/2002-05/058-ambedkars-three-warnings.mp4 (English: https://app.aspiran.in/media/ca/2001-05/058-ambedkars-three-warnings.mp4). Poster: https://app.aspiran.in/media/ca/2001-05/058-ambedkars-three-warnings.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd014-pick-ambedkars-three-warnings-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · आज की चाय, 19 दिसंबर · Reel', body = 'आज की चाय ☕ 19 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd015-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · Today''s Chai, Sat 19 Dec · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd015-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · आज की चाय, 19 दिसंबर · Telegram', body = '☕ आज की चाय, 19 दिसंबर
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd015-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · आज की चाय, 19 दिसंबर · WhatsApp Channel', body = '☕ आज की चाय, 19 दिसंबर
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd015-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · आज की चाय, 19 दिसंबर · ShareChat', body = '☕ आज की चाय, 19 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd015-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · आज की चाय, 19 दिसंबर · Moj', body = 'आज की चाय ☕ 19 दिसंबर · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd015-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · आज की चाय, 19 दिसंबर · Facebook Reel', body = '☕ आज की चाय, 19 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd015-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · हफ़्ते की चाय · WhatsApp forward', body = '☕ हफ़्ते की चाय
इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। रविवार को एक बार पलट लीजिए, सोमवार को याद रहेगा।
[10 कार्ड की तस्वीरें या PDF]

किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd015-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · हफ़्ते की चाय · Telegram', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd015-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · हफ़्ते की चाय · X', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। [4 कार्ड की तस्वीरें]

बाक़ी कार्ड और रोज़ की चाय, मुफ़्त: {link}', notes = NULL WHERE id = 'd015-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · हफ़्ते की चाय · Facebook groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में।
[कार्ड]
रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
बाक़ी कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd015-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · हफ़्ते की चाय · Telegram study groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड या PDF]
काम आए तो सेव कर लीजिए। रोज़ के कार्ड: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd015-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · हफ़्ते की चाय · Pinterest', body = 'हर कार्ड एक पिन (बोर्ड: हफ़्ते की चाय)।
शीर्षक: हफ़्ते की चाय: UPSC करंट अफ़ेयर्स, [तारीख़] वाला हफ़्ता
विवरण: इस हफ़्ते की ख़बरें 10 कार्ड में, हिंदी में। रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd015-week-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · Free pick: दो पक्ष: एक देश, एक चुनाव', body = 'दो पक्ष: एक देश, एक चुनाव 🎬
101 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: What did Arun say syncing all elections would require?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video: https://app.aspiran.in/media/ca/2002-06/061-two-sides-one-nation-one-election.mp4 (English: https://app.aspiran.in/media/ca/2001-06/061-two-sides-one-nation-one-election.mp4). Poster: https://app.aspiran.in/media/ca/2001-06/061-two-sides-one-nation-one-election.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd015-pick-two-sides-one-nation-one-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · Sunday game challenge 2 · x', body = 'चैलेंज: सिर्फ़ मास्टरस्ट्रोक से कितने केस सुलझा सकते हैं? 10 सेकंड, सही क़ानून। स्कोर बताइए 👇 {link}
#UPSC #IAS #IPS #UPSCHindi #DistrictDispatch', notes = 'Use a screenshot of the game''s report card or a clip from aspiran.in/dispatch/video/.' WHERE id = 'd015-game-challenge2-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · Sunday game challenge 2 · instagram', body = 'चैलेंज: सिर्फ़ मास्टरस्ट्रोक से कितने केस सुलझा सकते हैं? 10 सेकंड, सही क़ानून। स्कोर बताइए 👇 {link}
#UPSC #IAS #IPS #UPSCHindi #DistrictDispatch', notes = 'Use a screenshot of the game''s report card or a clip from aspiran.in/dispatch/video/.' WHERE id = 'd015-game-challenge2-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · Sunday game challenge 2 · telegram', body = 'चैलेंज: सिर्फ़ मास्टरस्ट्रोक से कितने केस सुलझा सकते हैं? 10 सेकंड, सही क़ानून। स्कोर बताइए 👇 {link}
#UPSC #IAS #IPS #UPSCHindi #DistrictDispatch', notes = NULL WHERE id = 'd015-game-challenge2-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 14 · आज की चाय, 20 दिसंबर · Reel', body = 'आज की चाय ☕ 20 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd016-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 14 · Today''s Chai, Sun 20 Dec · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd016-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 14 · आज की चाय, 20 दिसंबर · Telegram', body = '☕ आज की चाय, 20 दिसंबर
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd016-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 14 · आज की चाय, 20 दिसंबर · WhatsApp Channel', body = '☕ आज की चाय, 20 दिसंबर
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd016-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 14 · आज की चाय, 20 दिसंबर · ShareChat', body = '☕ आज की चाय, 20 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd016-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 14 · आज की चाय, 20 दिसंबर · Moj', body = 'आज की चाय ☕ 20 दिसंबर · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd016-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 14 · आज की चाय, 20 दिसंबर · Facebook Reel', body = '☕ आज की चाय, 20 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd016-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 14 · रविवार क्विज़ · X', body = 'रविवार क्विज़ 📝 इस हफ़्ते की ख़बरें, 10 सवालों में।
कोई स्कोर नहीं दिखेगा, किसी से तुलना नहीं। बस देखिए क्या याद रहा।

ऐप में, मुफ़्त: {link}', notes = NULL WHERE id = 'd016-quiz-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 14 · रविवार क्विज़ · Telegram', body = '📝 रविवार क्विज़: इस हफ़्ते की ख़बरें, 10 सवाल।
बिना स्कोर, बिना रैंक। जो भूल गए, वह अगले हफ़्ते फिर पूछा जाएगा।

{link}', notes = NULL WHERE id = 'd016-quiz-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 14 · Free pick: दो पक्ष: समान नागरिक संहिता', body = 'दो पक्ष: समान नागरिक संहिता 🎬
109 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: Why did Arun say Article 44 cannot simply be enforced?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video: https://app.aspiran.in/media/ca/2002-06/062-two-sides-a-uniform-civil-code.mp4 (English: https://app.aspiran.in/media/ca/2001-06/062-two-sides-a-uniform-civil-code.mp4). Poster: https://app.aspiran.in/media/ca/2001-06/062-two-sides-a-uniform-civil-code.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd016-pick-two-sides-a-uniform-civi-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 15 · आज की चाय, 21 दिसंबर · Reel', body = 'आज की चाय ☕ 21 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd017-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 15 · Today''s Chai, Mon 21 Dec · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd017-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 15 · आज की चाय, 21 दिसंबर · Telegram', body = '☕ आज की चाय, 21 दिसंबर
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd017-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 15 · आज की चाय, 21 दिसंबर · WhatsApp Channel', body = '☕ आज की चाय, 21 दिसंबर
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd017-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 15 · आज की चाय, 21 दिसंबर · ShareChat', body = '☕ आज की चाय, 21 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd017-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 15 · आज की चाय, 21 दिसंबर · Moj', body = 'आज की चाय ☕ 21 दिसंबर · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd017-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 15 · आज की चाय, 21 दिसंबर · Facebook Reel', body = '☕ आज की चाय, 21 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd017-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 15 · Quora (हिंदी): महँगाई, RBI और पैसा', body = 'खोजिए: “UPSC के लिए महँगाई, RBI और पैसा कैसे तैयार करें” या “महँगाई, RBI और पैसा UPSC में कितना पूछा जाता है”. ऐसे सवाल चुनिए जिनके 1,000+ views हों और अच्छा जवाब न हो।

जवाब:
महँगाई, RBI और पैसा पर UPSC का पैटर्न साफ़ है, अगर पिछले वर्षों के प्रश्न साथ रखकर देखें।

1. पहले PYQs देखिए, किताब बाद में। [2-3 प्रश्न, साल के साथ]. इससे पता चलता है कि किस हिस्से पर कितना समय देना है।
2. जो बार-बार आया: [एक लाइन]. जो कभी नहीं आया: [एक लाइन].
3. पढ़ने के बाद दोबारा पढ़िए मत, ख़ुद से पूछिए। अगले दिन 3 सवाल, फिर 3 दिन बाद, फिर एक हफ़्ते बाद। यही चीज़ परीक्षा तक याद रखती है।
4. मेन्स के लिए: [एक प्रश्न] पर 150 शब्द लिखकर देखिए।

इस विषय के सारे PYQs उत्तर-कुंजी के साथ यहाँ एक जगह हैं (मुफ़्त): {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account, and keep the disclosure line. Fill the brackets from the PYQ Monday cards. One link only, at the end.' WHERE id = 'd017-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 15 · PYQ Monday: महँगाई, RBI और पैसा · X thread', body = 'UPSC ने “महँगाई, RBI और पैसा” पर साल-दर-साल क्या पूछा? 🧵

1/ पिछले वर्षों के प्रश्न (PYQs) एक जगह, हिंदी में। पहले ख़ुद हल कीजिए, फिर उत्तर देखिए। [कार्ड 1-4 की तस्वीरें]

2/ पैटर्न: [कौन-सा हिस्सा बार-बार आया, जैसे ''अनुच्छेद 32 पर 5 बार'']

3/ जो कभी नहीं पूछा गया: [एक लाइन]. वहाँ कम समय दीजिए।

4/ सारे प्रश्न, UPSC की उत्तर-कुंजी के साथ, मुफ़्त: {link}

दोबारा पढ़ने से नहीं, याद करने से याद रहता है।', notes = NULL WHERE id = 'd017-pyq-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 15 · PYQ Monday: महँगाई, RBI और पैसा · Telegram', body = '📌 PYQ सोमवार: महँगाई, RBI और पैसा

UPSC ने इस पर साल-दर-साल क्या पूछा, एक जगह। पहले ख़ुद हल कीजिए, फिर उत्तर-कुंजी देखिए।
[कार्ड की तस्वीरें]

मुफ़्त, बिना साइन-अप: {link}', notes = NULL WHERE id = 'd017-pyq-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 15 · PYQ Monday: महँगाई, RBI और पैसा · Reel', body = 'महँगाई, RBI और पैसा: UPSC ने साल-दर-साल क्या पूछा? 📌
सेव कर लीजिए, परीक्षा से पहले काम आएगा।

सारे प्रश्न उत्तर-कुंजी के साथ: बायो में लिंक
#UPSC #PYQ #UPSCHindi', notes = NULL WHERE id = 'd017-pyq-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 15 · Free pick: विमान पर सोना', body = 'विमान पर सोना 🎬
94 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: Where was the Reserve Bank''s gold sent in July 1991 as security for a loan?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video: https://app.aspiran.in/media/ca/2002-06/069-gold-on-a-plane.mp4 (English: https://app.aspiran.in/media/ca/2001-06/069-gold-on-a-plane.mp4). Poster: https://app.aspiran.in/media/ca/2001-06/069-gold-on-a-plane.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd017-pick-gold-on-a-plane-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 16 · आज की चाय, 22 दिसंबर · Reel', body = 'आज की चाय ☕ 22 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd018-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 16 · Today''s Chai, Tue 22 Dec · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd018-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 16 · आज की चाय, 22 दिसंबर · Telegram', body = '☕ आज की चाय, 22 दिसंबर
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd018-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 16 · आज की चाय, 22 दिसंबर · WhatsApp Channel', body = '☕ आज की चाय, 22 दिसंबर
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd018-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 16 · आज की चाय, 22 दिसंबर · ShareChat', body = '☕ आज की चाय, 22 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd018-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 16 · आज की चाय, 22 दिसंबर · Moj', body = 'आज की चाय ☕ 22 दिसंबर · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd018-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 16 · आज की चाय, 22 दिसंबर · Facebook Reel', body = '☕ आज की चाय, 22 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd018-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 16 · Explainer 229: The Repo Rate in 60 Seconds · YouTube Short', body = 'शीर्षक: The Repo Rate in 60 Seconds | आसान भाषा में, UPSC के लिए #shorts

विवरण:
60 सेकंड में बात। पूरा वीडियो, नोट्स और इससे जुड़े PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-22/229-repo-rate.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd018-explainer-youtube' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 16 · Explainer 229: The Repo Rate in 60 Seconds · Reel', body = 'The Repo Rate in 60 Seconds: एक मिनट में, आसान भाषा में।
UPSC में यह कैसे पूछा जाता है, वीडियो के अंत में।

पूरा वीडियो: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-22/229-repo-rate.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd018-explainer-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 16 · Explainer 229: The Repo Rate in 60 Seconds · Moj', body = 'The Repo Rate in 60 Seconds: एक मिनट में, आसान भाषा में 📚 UPSC के लिए।
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS #UPSCHindi', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-22/229-repo-rate.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd018-explainer-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 16 · Explainer 229: The Repo Rate in 60 Seconds · Josh', body = 'The Repo Rate in 60 Seconds: एक मिनट में, UPSC के लिए 📚
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-22/229-repo-rate.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd018-explainer-josh' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 16 · Explainer 229: The Repo Rate in 60 Seconds · X', body = 'आज का एक्सप्लेनर: The Repo Rate in 60 Seconds

पहले एक मिनट का वीडियो, फिर पूरा पेज: नोट्स और इससे जुड़े PYQs। मुफ़्त: {link}', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-22/229-repo-rate.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd018-explainer-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 16 · Free pick: एमएसपी: मिथक और तथ्य', body = 'एमएसपी: मिथक और तथ्य 🎬
99 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: Who decides the MSPs after the commission recommends them?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video: https://app.aspiran.in/media/ca/2002-07/071-msp-myths-and-facts.mp4 (English: https://app.aspiran.in/media/ca/2001-07/071-msp-myths-and-facts.mp4). Poster: https://app.aspiran.in/media/ca/2001-07/071-msp-myths-and-facts.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd018-pick-msp-myths-and-facts-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 17 · आज की चाय, 23 दिसंबर · Reel', body = 'आज की चाय ☕ 23 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd019-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 17 · Today''s Chai, Wed 23 Dec · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd019-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 17 · आज की चाय, 23 दिसंबर · Telegram', body = '☕ आज की चाय, 23 दिसंबर
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd019-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 17 · आज की चाय, 23 दिसंबर · WhatsApp Channel', body = '☕ आज की चाय, 23 दिसंबर
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd019-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 17 · आज की चाय, 23 दिसंबर · ShareChat', body = '☕ आज की चाय, 23 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd019-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 17 · आज की चाय, 23 दिसंबर · Moj', body = 'आज की चाय ☕ 23 दिसंबर · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd019-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 17 · आज की चाय, 23 दिसंबर · Facebook Reel', body = '☕ आज की चाय, 23 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd019-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 17 · Quora (English): how to remember याद है?', body = 'Search for: “How do I remember what I study for UPSC?”, “How to revise current affairs for UPSC”, “Is re-reading NCERTs enough?”. Pick questions with 1,000+ views and weak answers.

Answer:
Most of what we read is gone within a few days. Not because we''re careless: that''s how memory works. Re-reading feels like progress because the page looks familiar, but familiar isn''t the same as being able to recall it in an exam hall.

Two things fix it:
1. Recall, don''t re-read. Close the book and answer three questions on what you just read. The effort of pulling it out is what makes it stay.
2. Space it out. Ask again after a day, then three days, then a week. Each time the gap can grow.

Example with this week''s topic: [3 recall questions on the topic].

For current affairs: one short look each morning, three questions the next day, and a 10-question recap on Sunday.

If you want this done for you, in Hindi or English, it''s free here: {link}

(Disclosure: I''m part of the team behind Aspiran.)', notes = 'Answer as the Aspiran account. Keep the disclosure. One link, at the end.' WHERE id = 'd019-quora-quora-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 17 · Reddit r/UPSC: PYQ pattern, याद है?', body = 'Subreddit: r/UPSC (check the rules first; if self-promotion needs a mod''s OK, ask before posting). Flair: Prelims / Resources.

Title: What UPSC actually asked on “याद है?”, year by year (Prelims + Mains PYQs in one place)

Body:
I put every past question on this topic side by side to see the pattern. Short version:
- Asked most: [the part asked most, with years]
- Asked in Mains: [1-2 questions with years]
- Never asked so far: [one line]
- Trap that keeps coming back: [one line]

How I''d spend time on it: [2 lines]

Full list with UPSC''s answer keys, in English and Hindi (free, no sign-up): {link}

Disclosure: I''m on the team that makes Aspiran. Happy to take corrections on any of the above.', notes = 'Post as yourself on the Aspiran account. Reply to every comment for the first two hours. If a subreddit says no links, post without it.' WHERE id = 'd019-reddit-reddit-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 17 · याद है? (याद है?) · Telegram poll', body = '🤔 याद है?
पिछले हफ़्ते की ख़बरों और “याद है?” से 3 सवाल। पोल में जवाब दीजिए, बिना देखे।

पोल 1: [प्रश्न] (A/B/C/D)
पोल 2: [प्रश्न]
पोल 3: [प्रश्न]

सही उत्तर और कारण रात 9 बजे। और अभ्यास, मुफ़्त: {link}', notes = NULL WHERE id = 'd019-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 17 · याद है? (याद है?) · X poll', body = 'याद है? 🤔 (बिना गूगल किए)
[प्रश्न]

उत्तर और कारण रात 9 बजे, इसी थ्रेड में।
ऐसे और सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd019-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 17 · याद है? (याद है?) · WhatsApp status', body = 'याद है? 🤔
[प्रश्न, एक लाइन में]
जवाब मुझे भेजिए। सही उत्तर शाम को।

रोज़ के 3 सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd019-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 17 · Free pick: मैंग्रोव: मिथक या तथ्य?', body = 'मैंग्रोव: मिथक या तथ्य? 🎬
101 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: What do mangroves help to hold back along the coast?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video: https://app.aspiran.in/media/ca/2002-07/075-mangroves-the-sundarbans-shield.mp4 (English: https://app.aspiran.in/media/ca/2001-07/075-mangroves-the-sundarbans-shield.mp4). Poster: https://app.aspiran.in/media/ca/2001-07/075-mangroves-the-sundarbans-shield.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd019-pick-mangroves-the-sundarbans-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 18 · आज की चाय, 24 दिसंबर · Reel', body = 'आज की चाय ☕ 24 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd020-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 18 · Today''s Chai, Thu 24 Dec · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd020-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 18 · आज की चाय, 24 दिसंबर · Telegram', body = '☕ आज की चाय, 24 दिसंबर
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd020-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 18 · आज की चाय, 24 दिसंबर · WhatsApp Channel', body = '☕ आज की चाय, 24 दिसंबर
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd020-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 18 · आज की चाय, 24 दिसंबर · ShareChat', body = '☕ आज की चाय, 24 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd020-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 18 · आज की चाय, 24 दिसंबर · Moj', body = 'आज की चाय ☕ 24 दिसंबर · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd020-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 18 · आज की चाय, 24 दिसंबर · Facebook Reel', body = '☕ आज की चाय, 24 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd020-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 18 · Hindi Thursday: महँगाई, RBI और पैसा · Instagram carousel', body = 'महँगाई, RBI और पैसा: 8 स्लाइड में पूरी बात 📚
आख़िरी स्लाइड पर UPSC का एक पुराना प्रश्न है: कमेंट में जवाब दीजिए।

पूरा वीडियो YouTube पर, नोट्स: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = NULL WHERE id = 'd020-long-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 18 · Hindi Thursday: महँगाई, RBI और पैसा · Pinterest pins', body = 'हर स्लाइड एक पिन (बोर्ड: विषय के हिसाब से)।
शीर्षक: महँगाई, RBI और पैसा | UPSC रिवीज़न कार्ड (हिंदी)
विवरण: महँगाई, RBI और पैसा की पूरी बात एक कार्ड में, UPSC PYQs के साथ। पूरा वीडियो और नोट्स: {link}', notes = NULL WHERE id = 'd020-long-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 18 · Free pick: केस फ़ाइल: रात दो बजे की बाढ़ चेतावनी', body = 'केस फ़ाइल: रात दो बजे की बाढ़ चेतावनी 🎬
104 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: In the case, what did the officer''s sound answer do first with the dam warning?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video: https://app.aspiran.in/media/ca/2002-07/076-case-file-the-flood-warning-at-two-a-m.mp4 (English: https://app.aspiran.in/media/ca/2001-07/076-case-file-the-flood-warning-at-two-a-m.mp4). Poster: https://app.aspiran.in/media/ca/2001-07/076-case-file-the-flood-warning-at-two-a-m.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd020-pick-case-file-the-flood-warn-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 19 · आज की चाय, 25 दिसंबर · Reel', body = 'आज की चाय ☕ 25 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd021-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 19 · Today''s Chai, Fri 25 Dec · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd021-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 19 · आज की चाय, 25 दिसंबर · Telegram', body = '☕ आज की चाय, 25 दिसंबर
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd021-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 19 · आज की चाय, 25 दिसंबर · WhatsApp Channel', body = '☕ आज की चाय, 25 दिसंबर
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd021-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 19 · आज की चाय, 25 दिसंबर · ShareChat', body = '☕ आज की चाय, 25 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd021-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 19 · आज की चाय, 25 दिसंबर · Moj', body = 'आज की चाय ☕ 25 दिसंबर · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd021-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 19 · आज की चाय, 25 दिसंबर · Facebook Reel', body = '☕ आज की चाय, 25 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd021-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 19 · Quora (हिंदी): करंट अफ़ेयर्स कैसे याद रखें', body = 'खोजिए: “UPSC के लिए करंट अफ़ेयर्स कैसे पढ़ें”, “अख़बार पढ़ने में कितना समय दें”, “करंट अफ़ेयर्स याद नहीं रहते”.

जवाब:
करंट अफ़ेयर्स में दिक़्क़त पढ़ने की नहीं, याद रखने की है। रोज़ 2 घंटे अख़बार पढ़कर भी महीने के अंत में ज़्यादा कुछ हाथ नहीं आता।

जो काम करता है:
1. हर ख़बर को सिलेबस से जोड़िए: यह GS के किस हिस्से में बैठती है? नहीं बैठती, तो छोड़िए।
2. रोज़ बस 3 ख़बरें गहराई से, 20 ख़बरें सतह पर नहीं।
3. अगले दिन उन्हीं 3 पर ख़ुद से एक-एक सवाल। रविवार को पूरे हफ़्ते पर 10 सवाल।
4. महीने के अंत में नोट्स नहीं, सवाल दोहराइए।

इस हफ़्ते का उदाहरण: [इस हफ़्ते की एक ख़बर, और उस पर एक प्रश्न].

हम रोज़ सुबह 8 बजे यही करते हैं, हिंदी में, मुफ़्त: {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account and keep the disclosure. Change the example each week.' WHERE id = 'd021-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 19 · For teachers: Inflation, the RBI and money · X thread (English)', body = 'For teachers and coaching centres: your batch studied “Inflation, the RBI and money”. How much of it will they remember in a month? 🧵

1/ Most of what students read is gone within days. Not carelessness: that is how memory works. Re-reading feels like learning, but it isn''t.

2/ What works is recall, spaced out: close the book, answer, and come back after a day, a few days, a week.

3/ For “Inflation, the RBI and money” that means [3 questions a teacher can ask on day 1, day 3 and day 7].

4/ Doing this by hand for a whole batch is a lot of bookkeeping. Aspiran does it in Hindi and English, and the teacher sees which topics the batch is losing.

5/ We''re starting pilots with a few centres and libraries this term: {link}', notes = NULL WHERE id = 'd021-teachers-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 19 · For teachers: Inflation, the RBI and money · LinkedIn', body = 'Your students studied “Inflation, the RBI and money” last month. Ask them three questions on it today and see what is left.

Most of what we read fades within days. The fix is old and well tested: recall instead of re-reading, and spacing it out.

For a batch of 60, keeping track of who needs which question when is real work. Aspiran does that bookkeeping, in Hindi and English, and shows the teacher where the batch is slipping.

If you run a coaching centre or a study library and want to try it with one batch: {link}', notes = NULL WHERE id = 'd021-teachers-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 19 · Free pick: केस फ़ाइल: तोहफ़े की टोकरी', body = 'केस फ़ाइल: तोहफ़े की टोकरी 🎬
108 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: Why is the contractor''s basket a problem for Anita?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video: https://app.aspiran.in/media/ca/2002-08/082-case-file-the-gift-basket.mp4 (English: https://app.aspiran.in/media/ca/2001-08/082-case-file-the-gift-basket.mp4). Poster: https://app.aspiran.in/media/ca/2001-08/082-case-file-the-gift-basket.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd021-pick-case-file-the-gift-baske-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · आज की चाय, 26 दिसंबर · Reel', body = 'आज की चाय ☕ 26 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd022-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · Today''s Chai, Sat 26 Dec · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd022-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · आज की चाय, 26 दिसंबर · Telegram', body = '☕ आज की चाय, 26 दिसंबर
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd022-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · आज की चाय, 26 दिसंबर · WhatsApp Channel', body = '☕ आज की चाय, 26 दिसंबर
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd022-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · आज की चाय, 26 दिसंबर · ShareChat', body = '☕ आज की चाय, 26 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd022-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · आज की चाय, 26 दिसंबर · Moj', body = 'आज की चाय ☕ 26 दिसंबर · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd022-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · आज की चाय, 26 दिसंबर · Facebook Reel', body = '☕ आज की चाय, 26 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd022-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · हफ़्ते की चाय · WhatsApp forward', body = '☕ हफ़्ते की चाय
इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। रविवार को एक बार पलट लीजिए, सोमवार को याद रहेगा।
[10 कार्ड की तस्वीरें या PDF]

किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd022-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · हफ़्ते की चाय · Telegram', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd022-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · हफ़्ते की चाय · X', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। [4 कार्ड की तस्वीरें]

बाक़ी कार्ड और रोज़ की चाय, मुफ़्त: {link}', notes = NULL WHERE id = 'd022-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · हफ़्ते की चाय · Facebook groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में।
[कार्ड]
रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
बाक़ी कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd022-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · हफ़्ते की चाय · Telegram study groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड या PDF]
काम आए तो सेव कर लीजिए। रोज़ के कार्ड: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd022-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · हफ़्ते की चाय · Pinterest', body = 'हर कार्ड एक पिन (बोर्ड: हफ़्ते की चाय)।
शीर्षक: हफ़्ते की चाय: UPSC करंट अफ़ेयर्स, [तारीख़] वाला हफ़्ता
विवरण: इस हफ़्ते की ख़बरें 10 कार्ड में, हिंदी में। रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd022-week-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · Free pick: शिकागो, 1893', body = 'शिकागो, 1893 🎬
103 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: On which date did Vivekananda give his "Response to Welcome" in Chicago?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video: https://app.aspiran.in/media/ca/2002-08/087-chicago-1893.mp4 (English: https://app.aspiran.in/media/ca/2001-08/087-chicago-1893.mp4). Poster: https://app.aspiran.in/media/ca/2001-08/087-chicago-1893.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd022-pick-chicago-1893-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · Sunday game challenge 3 · x', body = 'चैलेंज: A+ ग्रेड। अब तक कितनों ने पाया? आप ट्राई कीजिए, स्क्रीनशॉट शेयर कीजिए 👇 {link}
#UPSC #IAS #IPS #UPSCHindi #DistrictDispatch', notes = 'Use a screenshot of the game''s report card or a clip from aspiran.in/dispatch/video/.' WHERE id = 'd022-game-challenge3-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · Sunday game challenge 3 · instagram', body = 'चैलेंज: A+ ग्रेड। अब तक कितनों ने पाया? आप ट्राई कीजिए, स्क्रीनशॉट शेयर कीजिए 👇 {link}
#UPSC #IAS #IPS #UPSCHindi #DistrictDispatch', notes = 'Use a screenshot of the game''s report card or a clip from aspiran.in/dispatch/video/.' WHERE id = 'd022-game-challenge3-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · Sunday game challenge 3 · telegram', body = 'चैलेंज: A+ ग्रेड। अब तक कितनों ने पाया? आप ट्राई कीजिए, स्क्रीनशॉट शेयर कीजिए 👇 {link}
#UPSC #IAS #IPS #UPSCHindi #DistrictDispatch', notes = NULL WHERE id = 'd022-game-challenge3-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 21 · आज की चाय, 27 दिसंबर · Reel', body = 'आज की चाय ☕ 27 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd023-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 21 · Today''s Chai, Sun 27 Dec · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd023-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 21 · आज की चाय, 27 दिसंबर · Telegram', body = '☕ आज की चाय, 27 दिसंबर
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd023-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 21 · आज की चाय, 27 दिसंबर · WhatsApp Channel', body = '☕ आज की चाय, 27 दिसंबर
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd023-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 21 · आज की चाय, 27 दिसंबर · ShareChat', body = '☕ आज की चाय, 27 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd023-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 21 · आज की चाय, 27 दिसंबर · Moj', body = 'आज की चाय ☕ 27 दिसंबर · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd023-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 21 · आज की चाय, 27 दिसंबर · Facebook Reel', body = '☕ आज की चाय, 27 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd023-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 21 · रविवार क्विज़ · X', body = 'रविवार क्विज़ 📝 इस हफ़्ते की ख़बरें, 10 सवालों में।
कोई स्कोर नहीं दिखेगा, किसी से तुलना नहीं। बस देखिए क्या याद रहा।

ऐप में, मुफ़्त: {link}', notes = NULL WHERE id = 'd023-quiz-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 21 · रविवार क्विज़ · Telegram', body = '📝 रविवार क्विज़: इस हफ़्ते की ख़बरें, 10 सवाल।
बिना स्कोर, बिना रैंक। जो भूल गए, वह अगले हफ़्ते फिर पूछा जाएगा।

{link}', notes = NULL WHERE id = 'd023-quiz-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 21 · Free pick: ', body = ' 🎬
39 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: A wetland is in the news as a new Ramsar site. Which static fact is most worth checking?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video:  (English: https://app.aspiran.in/media/ca/2000-01/01-ca-to-static.mp4). Poster: https://app.aspiran.in/media/ca/2000-01/01-ca-to-static.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd023-pick-minute-2000-01-1-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 22 · आज की चाय, 28 दिसंबर · Reel', body = 'आज की चाय ☕ 28 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd024-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 22 · Today''s Chai, Mon 28 Dec · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd024-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 22 · आज की चाय, 28 दिसंबर · Telegram', body = '☕ आज की चाय, 28 दिसंबर
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd024-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 22 · आज की चाय, 28 दिसंबर · WhatsApp Channel', body = '☕ आज की चाय, 28 दिसंबर
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd024-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 22 · आज की चाय, 28 दिसंबर · ShareChat', body = '☕ आज की चाय, 28 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd024-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 22 · आज की चाय, 28 दिसंबर · Moj', body = 'आज की चाय ☕ 28 दिसंबर · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd024-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 22 · आज की चाय, 28 दिसंबर · Facebook Reel', body = '☕ आज की चाय, 28 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd024-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 22 · Quora (हिंदी): टाइगर रिज़र्व और रामसर साइट', body = 'खोजिए: “UPSC के लिए टाइगर रिज़र्व और रामसर साइट कैसे तैयार करें” या “टाइगर रिज़र्व और रामसर साइट UPSC में कितना पूछा जाता है”. ऐसे सवाल चुनिए जिनके 1,000+ views हों और अच्छा जवाब न हो।

जवाब:
टाइगर रिज़र्व और रामसर साइट पर UPSC का पैटर्न साफ़ है, अगर पिछले वर्षों के प्रश्न साथ रखकर देखें।

1. पहले PYQs देखिए, किताब बाद में। [2-3 प्रश्न, साल के साथ]. इससे पता चलता है कि किस हिस्से पर कितना समय देना है।
2. जो बार-बार आया: [एक लाइन]. जो कभी नहीं आया: [एक लाइन].
3. पढ़ने के बाद दोबारा पढ़िए मत, ख़ुद से पूछिए। अगले दिन 3 सवाल, फिर 3 दिन बाद, फिर एक हफ़्ते बाद। यही चीज़ परीक्षा तक याद रखती है।
4. मेन्स के लिए: [एक प्रश्न] पर 150 शब्द लिखकर देखिए।

इस विषय के सारे PYQs उत्तर-कुंजी के साथ यहाँ एक जगह हैं (मुफ़्त): {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account, and keep the disclosure line. Fill the brackets from the PYQ Monday cards. One link only, at the end.' WHERE id = 'd024-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 22 · PYQ Monday: टाइगर रिज़र्व और रामसर साइट · X thread', body = 'UPSC ने “टाइगर रिज़र्व और रामसर साइट” पर साल-दर-साल क्या पूछा? 🧵

1/ पिछले वर्षों के प्रश्न (PYQs) एक जगह, हिंदी में। पहले ख़ुद हल कीजिए, फिर उत्तर देखिए। [कार्ड 1-4 की तस्वीरें]

2/ पैटर्न: [कौन-सा हिस्सा बार-बार आया, जैसे ''अनुच्छेद 32 पर 5 बार'']

3/ जो कभी नहीं पूछा गया: [एक लाइन]. वहाँ कम समय दीजिए।

4/ सारे प्रश्न, UPSC की उत्तर-कुंजी के साथ, मुफ़्त: {link}

दोबारा पढ़ने से नहीं, याद करने से याद रहता है।', notes = NULL WHERE id = 'd024-pyq-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 22 · PYQ Monday: टाइगर रिज़र्व और रामसर साइट · Telegram', body = '📌 PYQ सोमवार: टाइगर रिज़र्व और रामसर साइट

UPSC ने इस पर साल-दर-साल क्या पूछा, एक जगह। पहले ख़ुद हल कीजिए, फिर उत्तर-कुंजी देखिए।
[कार्ड की तस्वीरें]

मुफ़्त, बिना साइन-अप: {link}', notes = NULL WHERE id = 'd024-pyq-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 22 · PYQ Monday: टाइगर रिज़र्व और रामसर साइट · Reel', body = 'टाइगर रिज़र्व और रामसर साइट: UPSC ने साल-दर-साल क्या पूछा? 📌
सेव कर लीजिए, परीक्षा से पहले काम आएगा।

सारे प्रश्न उत्तर-कुंजी के साथ: बायो में लिंक
#UPSC #PYQ #UPSCHindi', notes = NULL WHERE id = 'd024-pyq-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 22 · Free pick: ', body = ' 🎬
38 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: The Ramsar Convention is about:
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video:  (English: https://app.aspiran.in/media/ca/2000-01/06-ramsar.mp4). Poster: https://app.aspiran.in/media/ca/2000-01/06-ramsar.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd024-pick-minute-2000-01-6-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 23 · आज की चाय, 29 दिसंबर · Reel', body = 'आज की चाय ☕ 29 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd025-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 23 · Today''s Chai, Tue 29 Dec · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd025-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 23 · आज की चाय, 29 दिसंबर · Telegram', body = '☕ आज की चाय, 29 दिसंबर
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd025-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 23 · आज की चाय, 29 दिसंबर · WhatsApp Channel', body = '☕ आज की चाय, 29 दिसंबर
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd025-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 23 · आज की चाय, 29 दिसंबर · ShareChat', body = '☕ आज की चाय, 29 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd025-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 23 · आज की चाय, 29 दिसंबर · Moj', body = 'आज की चाय ☕ 29 दिसंबर · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd025-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 23 · आज की चाय, 29 दिसंबर · Facebook Reel', body = '☕ आज की चाय, 29 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd025-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 23 · Explainer 209: Why Corals Turn White · YouTube Short', body = 'शीर्षक: Why Corals Turn White | आसान भाषा में, UPSC के लिए #shorts

विवरण:
60 सेकंड में बात। पूरा वीडियो, नोट्स और इससे जुड़े PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/209-why-corals-turn-white.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd025-explainer-youtube' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 23 · Explainer 209: Why Corals Turn White · Reel', body = 'Why Corals Turn White: एक मिनट में, आसान भाषा में।
UPSC में यह कैसे पूछा जाता है, वीडियो के अंत में।

पूरा वीडियो: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/209-why-corals-turn-white.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd025-explainer-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 23 · Explainer 209: Why Corals Turn White · Moj', body = 'Why Corals Turn White: एक मिनट में, आसान भाषा में 📚 UPSC के लिए।
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS #UPSCHindi', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/209-why-corals-turn-white.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd025-explainer-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 23 · Explainer 209: Why Corals Turn White · Josh', body = 'Why Corals Turn White: एक मिनट में, UPSC के लिए 📚
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/209-why-corals-turn-white.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd025-explainer-josh' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 23 · Explainer 209: Why Corals Turn White · X', body = 'आज का एक्सप्लेनर: Why Corals Turn White

पहले एक मिनट का वीडियो, फिर पूरा पेज: नोट्स और इससे जुड़े PYQs। मुफ़्त: {link}', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/209-why-corals-turn-white.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd025-explainer-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 23 · Free pick: ', body = ' 🎬
38 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: What is the angle between the hands at 9:00?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video:  (English: https://app.aspiran.in/media/ca/2000-01/11-clock-angle.mp4). Poster: https://app.aspiran.in/media/ca/2000-01/11-clock-angle.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd025-pick-minute-2000-01-11-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 24 · आज की चाय, 30 दिसंबर · Reel', body = 'आज की चाय ☕ 30 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd026-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 24 · Today''s Chai, Wed 30 Dec · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd026-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 24 · आज की चाय, 30 दिसंबर · Telegram', body = '☕ आज की चाय, 30 दिसंबर
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd026-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 24 · आज की चाय, 30 दिसंबर · WhatsApp Channel', body = '☕ आज की चाय, 30 दिसंबर
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd026-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 24 · आज की चाय, 30 दिसंबर · ShareChat', body = '☕ आज की चाय, 30 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd026-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 24 · आज की चाय, 30 दिसंबर · Moj', body = 'आज की चाय ☕ 30 दिसंबर · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd026-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 24 · आज की चाय, 30 दिसंबर · Facebook Reel', body = '☕ आज की चाय, 30 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd026-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 24 · Quora (English): how to remember याद है?', body = 'Search for: “How do I remember what I study for UPSC?”, “How to revise current affairs for UPSC”, “Is re-reading NCERTs enough?”. Pick questions with 1,000+ views and weak answers.

Answer:
Most of what we read is gone within a few days. Not because we''re careless: that''s how memory works. Re-reading feels like progress because the page looks familiar, but familiar isn''t the same as being able to recall it in an exam hall.

Two things fix it:
1. Recall, don''t re-read. Close the book and answer three questions on what you just read. The effort of pulling it out is what makes it stay.
2. Space it out. Ask again after a day, then three days, then a week. Each time the gap can grow.

Example with this week''s topic: [3 recall questions on the topic].

For current affairs: one short look each morning, three questions the next day, and a 10-question recap on Sunday.

If you want this done for you, in Hindi or English, it''s free here: {link}

(Disclosure: I''m part of the team behind Aspiran.)', notes = 'Answer as the Aspiran account. Keep the disclosure. One link, at the end.' WHERE id = 'd026-quora-quora-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 24 · Reddit r/UPSC: PYQ pattern, याद है?', body = 'Subreddit: r/UPSC (check the rules first; if self-promotion needs a mod''s OK, ask before posting). Flair: Prelims / Resources.

Title: What UPSC actually asked on “याद है?”, year by year (Prelims + Mains PYQs in one place)

Body:
I put every past question on this topic side by side to see the pattern. Short version:
- Asked most: [the part asked most, with years]
- Asked in Mains: [1-2 questions with years]
- Never asked so far: [one line]
- Trap that keeps coming back: [one line]

How I''d spend time on it: [2 lines]

Full list with UPSC''s answer keys, in English and Hindi (free, no sign-up): {link}

Disclosure: I''m on the team that makes Aspiran. Happy to take corrections on any of the above.', notes = 'Post as yourself on the Aspiran account. Reply to every comment for the first two hours. If a subreddit says no links, post without it.' WHERE id = 'd026-reddit-reddit-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 24 · याद है? (याद है?) · Telegram poll', body = '🤔 याद है?
पिछले हफ़्ते की ख़बरों और “याद है?” से 3 सवाल। पोल में जवाब दीजिए, बिना देखे।

पोल 1: [प्रश्न] (A/B/C/D)
पोल 2: [प्रश्न]
पोल 3: [प्रश्न]

सही उत्तर और कारण रात 9 बजे। और अभ्यास, मुफ़्त: {link}', notes = NULL WHERE id = 'd026-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 24 · याद है? (याद है?) · X poll', body = 'याद है? 🤔 (बिना गूगल किए)
[प्रश्न]

उत्तर और कारण रात 9 बजे, इसी थ्रेड में।
ऐसे और सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd026-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 24 · याद है? (याद है?) · WhatsApp status', body = 'याद है? 🤔
[प्रश्न, एक लाइन में]
जवाब मुझे भेजिए। सही उत्तर शाम को।

रोज़ के 3 सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd026-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 24 · Free pick: ', body = ' 🎬
48 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: Why did Gandhi call off the Non-Cooperation Movement?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video:  (English: https://app.aspiran.in/media/ca/2000-02/16-gandhi-mass-movements.mp4). Poster: https://app.aspiran.in/media/ca/2000-02/16-gandhi-mass-movements.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd026-pick-minute-2000-02-16-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 25 · आज की चाय, 31 दिसंबर · Reel', body = 'आज की चाय ☕ 31 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd027-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 25 · Today''s Chai, Thu 31 Dec · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd027-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 25 · आज की चाय, 31 दिसंबर · Telegram', body = '☕ आज की चाय, 31 दिसंबर
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd027-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 25 · आज की चाय, 31 दिसंबर · WhatsApp Channel', body = '☕ आज की चाय, 31 दिसंबर
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd027-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 25 · आज की चाय, 31 दिसंबर · ShareChat', body = '☕ आज की चाय, 31 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd027-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 25 · आज की चाय, 31 दिसंबर · Moj', body = 'आज की चाय ☕ 31 दिसंबर · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd027-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 25 · आज की चाय, 31 दिसंबर · Facebook Reel', body = '☕ आज की चाय, 31 दिसंबर
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd027-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 25 · Hindi Thursday: टाइगर रिज़र्व और रामसर साइट · Instagram carousel', body = 'टाइगर रिज़र्व और रामसर साइट: 8 स्लाइड में पूरी बात 📚
आख़िरी स्लाइड पर UPSC का एक पुराना प्रश्न है: कमेंट में जवाब दीजिए।

पूरा वीडियो YouTube पर, नोट्स: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = NULL WHERE id = 'd027-long-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 25 · Hindi Thursday: टाइगर रिज़र्व और रामसर साइट · Pinterest pins', body = 'हर स्लाइड एक पिन (बोर्ड: विषय के हिसाब से)।
शीर्षक: टाइगर रिज़र्व और रामसर साइट | UPSC रिवीज़न कार्ड (हिंदी)
विवरण: टाइगर रिज़र्व और रामसर साइट की पूरी बात एक कार्ड में, UPSC PYQs के साथ। पूरा वीडियो और नोट्स: {link}', notes = NULL WHERE id = 'd027-long-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 25 · Free pick: ', body = ' 🎬
40 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: Sugar mills are usually located near cane fields because sugarcane:
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video:  (English: https://app.aspiran.in/media/ca/2000-02/21-industry-location.mp4). Poster: https://app.aspiran.in/media/ca/2000-02/21-industry-location.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd027-pick-minute-2000-02-21-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 26 · आज की चाय, 1 जनवरी · Reel', body = 'आज की चाय ☕ 1 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd028-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 26 · Today''s Chai, Fri 1 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd028-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 26 · आज की चाय, 1 जनवरी · Telegram', body = '☕ आज की चाय, 1 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd028-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 26 · आज की चाय, 1 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 1 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd028-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 26 · आज की चाय, 1 जनवरी · ShareChat', body = '☕ आज की चाय, 1 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd028-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 26 · आज की चाय, 1 जनवरी · Moj', body = 'आज की चाय ☕ 1 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd028-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 26 · आज की चाय, 1 जनवरी · Facebook Reel', body = '☕ आज की चाय, 1 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd028-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 26 · Quora (हिंदी): करंट अफ़ेयर्स कैसे याद रखें', body = 'खोजिए: “UPSC के लिए करंट अफ़ेयर्स कैसे पढ़ें”, “अख़बार पढ़ने में कितना समय दें”, “करंट अफ़ेयर्स याद नहीं रहते”.

जवाब:
करंट अफ़ेयर्स में दिक़्क़त पढ़ने की नहीं, याद रखने की है। रोज़ 2 घंटे अख़बार पढ़कर भी महीने के अंत में ज़्यादा कुछ हाथ नहीं आता।

जो काम करता है:
1. हर ख़बर को सिलेबस से जोड़िए: यह GS के किस हिस्से में बैठती है? नहीं बैठती, तो छोड़िए।
2. रोज़ बस 3 ख़बरें गहराई से, 20 ख़बरें सतह पर नहीं।
3. अगले दिन उन्हीं 3 पर ख़ुद से एक-एक सवाल। रविवार को पूरे हफ़्ते पर 10 सवाल।
4. महीने के अंत में नोट्स नहीं, सवाल दोहराइए।

इस हफ़्ते का उदाहरण: [इस हफ़्ते की एक ख़बर, और उस पर एक प्रश्न].

हम रोज़ सुबह 8 बजे यही करते हैं, हिंदी में, मुफ़्त: {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account and keep the disclosure. Change the example each week.' WHERE id = 'd028-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 26 · 1 January launch · x', body = 'नया साल, नई आदत ☕
हर सुबह 8 बजे, आज की ख़बर, UPSC की नज़र से। 90 सेकंड, अंत में एक सवाल।
[ट्रेलर]

आज से रोज़: {link}', notes = 'Pin it.' WHERE id = 'd028-launch-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 26 · 1 January launch · x (English)', body = 'Every morning at 8: the day''s news for UPSC, in 90 seconds, with one question at the end. In Hindi, with an English cut here on X.
[trailer]

{link}', notes = 'Pin it.' WHERE id = 'd028-launch-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 26 · 1 January launch · instagram', body = 'नया साल, नई आदत ☕ हर सुबह 8 बजे आज की चाय: UPSC की नज़र से आज की ख़बर।
फ़ॉलो कीजिए, कल सुबह से रोज़। लिंक बायो में।
#UPSC #UPSCHindi', notes = 'Pin it.' WHERE id = 'd028-launch-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 26 · 1 January launch · telegram', body = '☕ नया साल, रोज़ की चाय
आज से हर सुबह 8 बजे: आज की 3 ख़बरें, UPSC की नज़र से, 90 सेकंड में, अंत में एक सवाल।
[ट्रेलर]

इस चैनल को पिन कर लीजिए, और एक दोस्त को भेजिए: {link}', notes = 'Pin it.' WHERE id = 'd028-launch-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 26 · 1 January launch · whatsapp', body = '☕ नया साल, नई आदत
हर सुबह 8 बजे: आज की ख़बर, UPSC की नज़र से। 90 सेकंड, हिंदी में।
[ट्रेलर]

पढ़ने वाले दोस्तों को भेजिए 🙏 {link}', notes = 'Pin it.' WHERE id = 'd028-launch-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 26 · Free pick: ', body = ' 🎬
48 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: The NJAC was struck down in:
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video:  (English: https://app.aspiran.in/media/ca/2000-03/26-collegium.mp4). Poster: https://app.aspiran.in/media/ca/2000-03/26-collegium.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd028-pick-minute-2000-03-26-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · आज की चाय, 2 जनवरी · Reel', body = 'आज की चाय ☕ 2 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd029-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · Today''s Chai, Sat 2 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd029-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · आज की चाय, 2 जनवरी · Telegram', body = '☕ आज की चाय, 2 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd029-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · आज की चाय, 2 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 2 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd029-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · आज की चाय, 2 जनवरी · ShareChat', body = '☕ आज की चाय, 2 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd029-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · आज की चाय, 2 जनवरी · Moj', body = 'आज की चाय ☕ 2 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd029-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · आज की चाय, 2 जनवरी · Facebook Reel', body = '☕ आज की चाय, 2 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd029-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · हफ़्ते की चाय · WhatsApp forward', body = '☕ हफ़्ते की चाय
इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। रविवार को एक बार पलट लीजिए, सोमवार को याद रहेगा।
[10 कार्ड की तस्वीरें या PDF]

किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd029-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · हफ़्ते की चाय · Telegram', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd029-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · हफ़्ते की चाय · X', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। [4 कार्ड की तस्वीरें]

बाक़ी कार्ड और रोज़ की चाय, मुफ़्त: {link}', notes = NULL WHERE id = 'd029-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · हफ़्ते की चाय · Facebook groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में।
[कार्ड]
रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
बाक़ी कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd029-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · हफ़्ते की चाय · Telegram study groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड या PDF]
काम आए तो सेव कर लीजिए। रोज़ के कार्ड: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd029-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · हफ़्ते की चाय · Pinterest', body = 'हर कार्ड एक पिन (बोर्ड: हफ़्ते की चाय)।
शीर्षक: हफ़्ते की चाय: UPSC करंट अफ़ेयर्स, [तारीख़] वाला हफ़्ता
विवरण: इस हफ़्ते की ख़बरें 10 कार्ड में, हिंदी में। रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd029-week-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · Free pick: ', body = ' 🎬
42 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: Panchsheel was first set out in an agreement between India and:
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video:  (English: https://app.aspiran.in/media/ca/2000-03/31-panchsheel.mp4). Poster: https://app.aspiran.in/media/ca/2000-03/31-panchsheel.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd029-pick-minute-2000-03-31-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · Sunday game challenge 4 · x', body = 'आपने कौन सी सेवा चुनी, IAS या IPS? और अगली कौन सी चाहिए: IFS, IRS या IFoS? गेम में वोट कीजिए 👇 {link}
#UPSC #IAS #IPS #UPSCHindi #DistrictDispatch', notes = 'Use a screenshot of the game''s report card or a clip from aspiran.in/dispatch/video/.' WHERE id = 'd029-game-challenge4-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · Sunday game challenge 4 · instagram', body = 'आपने कौन सी सेवा चुनी, IAS या IPS? और अगली कौन सी चाहिए: IFS, IRS या IFoS? गेम में वोट कीजिए 👇 {link}
#UPSC #IAS #IPS #UPSCHindi #DistrictDispatch', notes = 'Use a screenshot of the game''s report card or a clip from aspiran.in/dispatch/video/.' WHERE id = 'd029-game-challenge4-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · Sunday game challenge 4 · telegram', body = 'आपने कौन सी सेवा चुनी, IAS या IPS? और अगली कौन सी चाहिए: IFS, IRS या IFoS? गेम में वोट कीजिए 👇 {link}
#UPSC #IAS #IPS #UPSCHindi #DistrictDispatch', notes = NULL WHERE id = 'd029-game-challenge4-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 28 · आज की चाय, 3 जनवरी · Reel', body = 'आज की चाय ☕ 3 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd030-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 28 · Today''s Chai, Sun 3 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd030-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 28 · आज की चाय, 3 जनवरी · Telegram', body = '☕ आज की चाय, 3 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd030-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 28 · आज की चाय, 3 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 3 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd030-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 28 · आज की चाय, 3 जनवरी · ShareChat', body = '☕ आज की चाय, 3 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd030-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 28 · आज की चाय, 3 जनवरी · Moj', body = 'आज की चाय ☕ 3 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd030-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 28 · आज की चाय, 3 जनवरी · Facebook Reel', body = '☕ आज की चाय, 3 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd030-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 28 · रविवार क्विज़ · X', body = 'रविवार क्विज़ 📝 इस हफ़्ते की ख़बरें, 10 सवालों में।
कोई स्कोर नहीं दिखेगा, किसी से तुलना नहीं। बस देखिए क्या याद रहा।

ऐप में, मुफ़्त: {link}', notes = NULL WHERE id = 'd030-quiz-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 28 · रविवार क्विज़ · Telegram', body = '📝 रविवार क्विज़: इस हफ़्ते की ख़बरें, 10 सवाल।
बिना स्कोर, बिना रैंक। जो भूल गए, वह अगले हफ़्ते फिर पूछा जाएगा।

{link}', notes = NULL WHERE id = 'd030-quiz-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 28 · Free pick: ', body = ' 🎬
41 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: MSP is recommended by:
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video:  (English: https://app.aspiran.in/media/ca/2000-04/36-msp.mp4). Poster: https://app.aspiran.in/media/ca/2000-04/36-msp.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd030-pick-minute-2000-04-36-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 29 · आज की चाय, 4 जनवरी · Reel', body = 'आज की चाय ☕ 4 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd031-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 29 · Today''s Chai, Mon 4 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd031-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 29 · आज की चाय, 4 जनवरी · Telegram', body = '☕ आज की चाय, 4 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd031-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 29 · आज की चाय, 4 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 4 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd031-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 29 · आज की चाय, 4 जनवरी · ShareChat', body = '☕ आज की चाय, 4 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd031-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 29 · आज की चाय, 4 जनवरी · Moj', body = 'आज की चाय ☕ 4 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd031-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 29 · आज की चाय, 4 जनवरी · Facebook Reel', body = '☕ आज की चाय, 4 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd031-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 29 · Quora (हिंदी): अंतरिक्ष मिशन: चंद्रयान से आदित्य-L1', body = 'खोजिए: “UPSC के लिए अंतरिक्ष मिशन: चंद्रयान से आदित्य-L1 कैसे तैयार करें” या “अंतरिक्ष मिशन: चंद्रयान से आदित्य-L1 UPSC में कितना पूछा जाता है”. ऐसे सवाल चुनिए जिनके 1,000+ views हों और अच्छा जवाब न हो।

जवाब:
अंतरिक्ष मिशन: चंद्रयान से आदित्य-L1 पर UPSC का पैटर्न साफ़ है, अगर पिछले वर्षों के प्रश्न साथ रखकर देखें।

1. पहले PYQs देखिए, किताब बाद में। [2-3 प्रश्न, साल के साथ]. इससे पता चलता है कि किस हिस्से पर कितना समय देना है।
2. जो बार-बार आया: [एक लाइन]. जो कभी नहीं आया: [एक लाइन].
3. पढ़ने के बाद दोबारा पढ़िए मत, ख़ुद से पूछिए। अगले दिन 3 सवाल, फिर 3 दिन बाद, फिर एक हफ़्ते बाद। यही चीज़ परीक्षा तक याद रखती है।
4. मेन्स के लिए: [एक प्रश्न] पर 150 शब्द लिखकर देखिए।

इस विषय के सारे PYQs उत्तर-कुंजी के साथ यहाँ एक जगह हैं (मुफ़्त): {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account, and keep the disclosure line. Fill the brackets from the PYQ Monday cards. One link only, at the end.' WHERE id = 'd031-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 29 · PYQ Monday: अंतरिक्ष मिशन: चंद्रयान से आदित्य-L1 · X thread', body = 'UPSC ने “अंतरिक्ष मिशन: चंद्रयान से आदित्य-L1” पर साल-दर-साल क्या पूछा? 🧵

1/ पिछले वर्षों के प्रश्न (PYQs) एक जगह, हिंदी में। पहले ख़ुद हल कीजिए, फिर उत्तर देखिए। [कार्ड 1-4 की तस्वीरें]

2/ पैटर्न: [कौन-सा हिस्सा बार-बार आया, जैसे ''अनुच्छेद 32 पर 5 बार'']

3/ जो कभी नहीं पूछा गया: [एक लाइन]. वहाँ कम समय दीजिए।

4/ सारे प्रश्न, UPSC की उत्तर-कुंजी के साथ, मुफ़्त: {link}

दोबारा पढ़ने से नहीं, याद करने से याद रहता है।', notes = NULL WHERE id = 'd031-pyq-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 29 · PYQ Monday: अंतरिक्ष मिशन: चंद्रयान से आदित्य-L1 · Telegram', body = '📌 PYQ सोमवार: अंतरिक्ष मिशन: चंद्रयान से आदित्य-L1

UPSC ने इस पर साल-दर-साल क्या पूछा, एक जगह। पहले ख़ुद हल कीजिए, फिर उत्तर-कुंजी देखिए।
[कार्ड की तस्वीरें]

मुफ़्त, बिना साइन-अप: {link}', notes = NULL WHERE id = 'd031-pyq-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 29 · PYQ Monday: अंतरिक्ष मिशन: चंद्रयान से आदित्य-L1 · Reel', body = 'अंतरिक्ष मिशन: चंद्रयान से आदित्य-L1: UPSC ने साल-दर-साल क्या पूछा? 📌
सेव कर लीजिए, परीक्षा से पहले काम आएगा।

सारे प्रश्न उत्तर-कुंजी के साथ: बायो में लिंक
#UPSC #PYQ #UPSCHindi', notes = NULL WHERE id = 'd031-pyq-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 29 · Free pick: ', body = ' 🎬
39 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: Which stage hides the money''s origin through many transactions?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video:  (English: https://app.aspiran.in/media/ca/2000-04/41-money-laundering.mp4). Poster: https://app.aspiran.in/media/ca/2000-04/41-money-laundering.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd031-pick-minute-2000-04-41-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 30 · आज की चाय, 5 जनवरी · Reel', body = 'आज की चाय ☕ 5 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd032-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 30 · Today''s Chai, Tue 5 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd032-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 30 · आज की चाय, 5 जनवरी · Telegram', body = '☕ आज की चाय, 5 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd032-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 30 · आज की चाय, 5 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 5 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd032-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 30 · आज की चाय, 5 जनवरी · ShareChat', body = '☕ आज की चाय, 5 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd032-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 30 · आज की चाय, 5 जनवरी · Moj', body = 'आज की चाय ☕ 5 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd032-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 30 · आज की चाय, 5 जनवरी · Facebook Reel', body = '☕ आज की चाय, 5 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd032-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 30 · Explainer 202: Chandrayaan-3 in 60 Seconds · YouTube Short', body = 'शीर्षक: Chandrayaan-3 in 60 Seconds | आसान भाषा में, UPSC के लिए #shorts

विवरण:
60 सेकंड में बात। पूरा वीडियो, नोट्स और इससे जुड़े PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/202-chandrayaan-3.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd032-explainer-youtube' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 30 · Explainer 202: Chandrayaan-3 in 60 Seconds · Reel', body = 'Chandrayaan-3 in 60 Seconds: एक मिनट में, आसान भाषा में।
UPSC में यह कैसे पूछा जाता है, वीडियो के अंत में।

पूरा वीडियो: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/202-chandrayaan-3.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd032-explainer-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 30 · Explainer 202: Chandrayaan-3 in 60 Seconds · Moj', body = 'Chandrayaan-3 in 60 Seconds: एक मिनट में, आसान भाषा में 📚 UPSC के लिए।
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS #UPSCHindi', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/202-chandrayaan-3.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd032-explainer-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 30 · Explainer 202: Chandrayaan-3 in 60 Seconds · Josh', body = 'Chandrayaan-3 in 60 Seconds: एक मिनट में, UPSC के लिए 📚
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/202-chandrayaan-3.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd032-explainer-josh' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 30 · Explainer 202: Chandrayaan-3 in 60 Seconds · X', body = 'आज का एक्सप्लेनर: Chandrayaan-3 in 60 Seconds

पहले एक मिनट का वीडियो, फिर पूरा पेज: नोट्स और इससे जुड़े PYQs। मुफ़्त: {link}', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/202-chandrayaan-3.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd032-explainer-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 30 · Free pick: ', body = ' 🎬
36 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: The Nolan Principles were first set out in:
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video:  (English: https://app.aspiran.in/media/ca/2000-05/46-nolan-principles.mp4). Poster: https://app.aspiran.in/media/ca/2000-05/46-nolan-principles.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd032-pick-minute-2000-05-46-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 31 · आज की चाय, 6 जनवरी · Reel', body = 'आज की चाय ☕ 6 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd033-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 31 · Today''s Chai, Wed 6 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd033-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 31 · आज की चाय, 6 जनवरी · Telegram', body = '☕ आज की चाय, 6 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd033-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 31 · आज की चाय, 6 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 6 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd033-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 31 · आज की चाय, 6 जनवरी · ShareChat', body = '☕ आज की चाय, 6 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd033-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 31 · आज की चाय, 6 जनवरी · Moj', body = 'आज की चाय ☕ 6 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd033-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 31 · आज की चाय, 6 जनवरी · Facebook Reel', body = '☕ आज की चाय, 6 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd033-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 31 · Quora (English): how to remember याद है?', body = 'Search for: “How do I remember what I study for UPSC?”, “How to revise current affairs for UPSC”, “Is re-reading NCERTs enough?”. Pick questions with 1,000+ views and weak answers.

Answer:
Most of what we read is gone within a few days. Not because we''re careless: that''s how memory works. Re-reading feels like progress because the page looks familiar, but familiar isn''t the same as being able to recall it in an exam hall.

Two things fix it:
1. Recall, don''t re-read. Close the book and answer three questions on what you just read. The effort of pulling it out is what makes it stay.
2. Space it out. Ask again after a day, then three days, then a week. Each time the gap can grow.

Example with this week''s topic: [3 recall questions on the topic].

For current affairs: one short look each morning, three questions the next day, and a 10-question recap on Sunday.

If you want this done for you, in Hindi or English, it''s free here: {link}

(Disclosure: I''m part of the team behind Aspiran.)', notes = 'Answer as the Aspiran account. Keep the disclosure. One link, at the end.' WHERE id = 'd033-quora-quora-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 31 · Reddit r/UPSC: PYQ pattern, याद है?', body = 'Subreddit: r/UPSC (check the rules first; if self-promotion needs a mod''s OK, ask before posting). Flair: Prelims / Resources.

Title: What UPSC actually asked on “याद है?”, year by year (Prelims + Mains PYQs in one place)

Body:
I put every past question on this topic side by side to see the pattern. Short version:
- Asked most: [the part asked most, with years]
- Asked in Mains: [1-2 questions with years]
- Never asked so far: [one line]
- Trap that keeps coming back: [one line]

How I''d spend time on it: [2 lines]

Full list with UPSC''s answer keys, in English and Hindi (free, no sign-up): {link}

Disclosure: I''m on the team that makes Aspiran. Happy to take corrections on any of the above.', notes = 'Post as yourself on the Aspiran account. Reply to every comment for the first two hours. If a subreddit says no links, post without it.' WHERE id = 'd033-reddit-reddit-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 31 · याद है? (याद है?) · Telegram poll', body = '🤔 याद है?
पिछले हफ़्ते की ख़बरों और “याद है?” से 3 सवाल। पोल में जवाब दीजिए, बिना देखे।

पोल 1: [प्रश्न] (A/B/C/D)
पोल 2: [प्रश्न]
पोल 3: [प्रश्न]

सही उत्तर और कारण रात 9 बजे। और अभ्यास, मुफ़्त: {link}', notes = NULL WHERE id = 'd033-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 31 · याद है? (याद है?) · X poll', body = 'याद है? 🤔 (बिना गूगल किए)
[प्रश्न]

उत्तर और कारण रात 9 बजे, इसी थ्रेड में।
ऐसे और सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd033-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 31 · याद है? (याद है?) · WhatsApp status', body = 'याद है? 🤔
[प्रश्न, एक लाइन में]
जवाब मुझे भेजिए। सही उत्तर शाम को।

रोज़ के 3 सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd033-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 31 · Free pick: ', body = ' 🎬
38 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: Microliths are typical of the:
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video:  (English: https://app.aspiran.in/media/ca/2000-11/179-bhimbetka-mehrgarh.mp4). Poster: https://app.aspiran.in/media/ca/2000-11/179-bhimbetka-mehrgarh.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd033-pick-minute-2000-11-179-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 32 · आज की चाय, 7 जनवरी · Reel', body = 'आज की चाय ☕ 7 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd034-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 32 · Today''s Chai, Thu 7 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd034-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 32 · आज की चाय, 7 जनवरी · Telegram', body = '☕ आज की चाय, 7 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd034-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 32 · आज की चाय, 7 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 7 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd034-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 32 · आज की चाय, 7 जनवरी · ShareChat', body = '☕ आज की चाय, 7 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd034-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 32 · आज की चाय, 7 जनवरी · Moj', body = 'आज की चाय ☕ 7 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd034-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 32 · आज की चाय, 7 जनवरी · Facebook Reel', body = '☕ आज की चाय, 7 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd034-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 32 · Hindi Thursday: अंतरिक्ष मिशन: चंद्रयान से आदित्य-L1 · Instagram carousel', body = 'अंतरिक्ष मिशन: चंद्रयान से आदित्य-L1: 8 स्लाइड में पूरी बात 📚
आख़िरी स्लाइड पर UPSC का एक पुराना प्रश्न है: कमेंट में जवाब दीजिए।

पूरा वीडियो YouTube पर, नोट्स: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = NULL WHERE id = 'd034-long-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 32 · Hindi Thursday: अंतरिक्ष मिशन: चंद्रयान से आदित्य-L1 · Pinterest pins', body = 'हर स्लाइड एक पिन (बोर्ड: विषय के हिसाब से)।
शीर्षक: अंतरिक्ष मिशन: चंद्रयान से आदित्य-L1 | UPSC रिवीज़न कार्ड (हिंदी)
विवरण: अंतरिक्ष मिशन: चंद्रयान से आदित्य-L1 की पूरी बात एक कार्ड में, UPSC PYQs के साथ। पूरा वीडियो और नोट्स: {link}', notes = NULL WHERE id = 'd034-long-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 32 · Free pick: ', body = ' 🎬
37 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: Ashoka describes his remorse over Kalinga in:
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video:  (English: https://app.aspiran.in/media/ca/2000-11/184-ashoka-dhamma.mp4). Poster: https://app.aspiran.in/media/ca/2000-11/184-ashoka-dhamma.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd034-pick-minute-2000-11-184-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 33 · आज की चाय, 8 जनवरी · Reel', body = 'आज की चाय ☕ 8 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd035-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 33 · Today''s Chai, Fri 8 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd035-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 33 · आज की चाय, 8 जनवरी · Telegram', body = '☕ आज की चाय, 8 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd035-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 33 · आज की चाय, 8 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 8 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd035-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 33 · आज की चाय, 8 जनवरी · ShareChat', body = '☕ आज की चाय, 8 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd035-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 33 · आज की चाय, 8 जनवरी · Moj', body = 'आज की चाय ☕ 8 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd035-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 33 · आज की चाय, 8 जनवरी · Facebook Reel', body = '☕ आज की चाय, 8 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd035-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 33 · Quora (हिंदी): करंट अफ़ेयर्स कैसे याद रखें', body = 'खोजिए: “UPSC के लिए करंट अफ़ेयर्स कैसे पढ़ें”, “अख़बार पढ़ने में कितना समय दें”, “करंट अफ़ेयर्स याद नहीं रहते”.

जवाब:
करंट अफ़ेयर्स में दिक़्क़त पढ़ने की नहीं, याद रखने की है। रोज़ 2 घंटे अख़बार पढ़कर भी महीने के अंत में ज़्यादा कुछ हाथ नहीं आता।

जो काम करता है:
1. हर ख़बर को सिलेबस से जोड़िए: यह GS के किस हिस्से में बैठती है? नहीं बैठती, तो छोड़िए।
2. रोज़ बस 3 ख़बरें गहराई से, 20 ख़बरें सतह पर नहीं।
3. अगले दिन उन्हीं 3 पर ख़ुद से एक-एक सवाल। रविवार को पूरे हफ़्ते पर 10 सवाल।
4. महीने के अंत में नोट्स नहीं, सवाल दोहराइए।

इस हफ़्ते का उदाहरण: [इस हफ़्ते की एक ख़बर, और उस पर एक प्रश्न].

हम रोज़ सुबह 8 बजे यही करते हैं, हिंदी में, मुफ़्त: {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account and keep the disclosure. Change the example each week.' WHERE id = 'd035-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 33 · For teachers: Space missions, Chandrayaan to Aditya-L1 · X thread (English)', body = 'For teachers and coaching centres: your batch studied “Space missions, Chandrayaan to Aditya-L1”. How much of it will they remember in a month? 🧵

1/ Most of what students read is gone within days. Not carelessness: that is how memory works. Re-reading feels like learning, but it isn''t.

2/ What works is recall, spaced out: close the book, answer, and come back after a day, a few days, a week.

3/ For “Space missions, Chandrayaan to Aditya-L1” that means [3 questions a teacher can ask on day 1, day 3 and day 7].

4/ Doing this by hand for a whole batch is a lot of bookkeeping. Aspiran does it in Hindi and English, and the teacher sees which topics the batch is losing.

5/ We''re starting pilots with a few centres and libraries this term: {link}', notes = NULL WHERE id = 'd035-teachers-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 33 · For teachers: Space missions, Chandrayaan to Aditya-L1 · LinkedIn', body = 'Your students studied “Space missions, Chandrayaan to Aditya-L1” last month. Ask them three questions on it today and see what is left.

Most of what we read fades within days. The fix is old and well tested: recall instead of re-reading, and spacing it out.

For a batch of 60, keeping track of who needs which question when is real work. Aspiran does that bookkeeping, in Hindi and English, and shows the teacher where the batch is slipping.

If you run a coaching centre or a study library and want to try it with one batch: {link}', notes = NULL WHERE id = 'd035-teachers-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 33 · Free pick: ', body = ' 🎬
33 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: Ajanta''s murals mainly show:
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video:  (English: https://app.aspiran.in/media/ca/2000-11/189-ajanta.mp4). Poster: https://app.aspiran.in/media/ca/2000-11/189-ajanta.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd035-pick-minute-2000-11-189-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · आज की चाय, 9 जनवरी · Reel', body = 'आज की चाय ☕ 9 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd036-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · Today''s Chai, Sat 9 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd036-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · आज की चाय, 9 जनवरी · Telegram', body = '☕ आज की चाय, 9 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd036-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · आज की चाय, 9 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 9 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd036-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · आज की चाय, 9 जनवरी · ShareChat', body = '☕ आज की चाय, 9 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd036-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · आज की चाय, 9 जनवरी · Moj', body = 'आज की चाय ☕ 9 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd036-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · आज की चाय, 9 जनवरी · Facebook Reel', body = '☕ आज की चाय, 9 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd036-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · हफ़्ते की चाय · WhatsApp forward', body = '☕ हफ़्ते की चाय
इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। रविवार को एक बार पलट लीजिए, सोमवार को याद रहेगा।
[10 कार्ड की तस्वीरें या PDF]

किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd036-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · हफ़्ते की चाय · Telegram', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd036-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · हफ़्ते की चाय · X', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। [4 कार्ड की तस्वीरें]

बाक़ी कार्ड और रोज़ की चाय, मुफ़्त: {link}', notes = NULL WHERE id = 'd036-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · हफ़्ते की चाय · Facebook groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में।
[कार्ड]
रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
बाक़ी कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd036-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · हफ़्ते की चाय · Telegram study groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड या PDF]
काम आए तो सेव कर लीजिए। रोज़ के कार्ड: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd036-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · हफ़्ते की चाय · Pinterest', body = 'हर कार्ड एक पिन (बोर्ड: हफ़्ते की चाय)।
शीर्षक: हफ़्ते की चाय: UPSC करंट अफ़ेयर्स, [तारीख़] वाला हफ़्ता
विवरण: इस हफ़्ते की ख़बरें 10 कार्ड में, हिंदी में। रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd036-week-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · Free pick: ', body = ' 🎬
31 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: Nizamuddin Auliya belonged to the:
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video:  (English: https://app.aspiran.in/media/ca/2000-11/194-sufis-khusrau.mp4). Poster: https://app.aspiran.in/media/ca/2000-11/194-sufis-khusrau.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd036-pick-minute-2000-11-194-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 35 · आज की चाय, 10 जनवरी · Reel', body = 'आज की चाय ☕ 10 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd037-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 35 · Today''s Chai, Sun 10 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd037-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 35 · आज की चाय, 10 जनवरी · Telegram', body = '☕ आज की चाय, 10 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd037-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 35 · आज की चाय, 10 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 10 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd037-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 35 · आज की चाय, 10 जनवरी · ShareChat', body = '☕ आज की चाय, 10 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd037-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 35 · आज की चाय, 10 जनवरी · Moj', body = 'आज की चाय ☕ 10 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd037-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 35 · आज की चाय, 10 जनवरी · Facebook Reel', body = '☕ आज की चाय, 10 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd037-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 35 · रविवार क्विज़ · X', body = 'रविवार क्विज़ 📝 इस हफ़्ते की ख़बरें, 10 सवालों में।
कोई स्कोर नहीं दिखेगा, किसी से तुलना नहीं। बस देखिए क्या याद रहा।

ऐप में, मुफ़्त: {link}', notes = NULL WHERE id = 'd037-quiz-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 35 · रविवार क्विज़ · Telegram', body = '📝 रविवार क्विज़: इस हफ़्ते की ख़बरें, 10 सवाल।
बिना स्कोर, बिना रैंक। जो भूल गए, वह अगले हफ़्ते फिर पूछा जाएगा।

{link}', notes = NULL WHERE id = 'd037-quiz-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 35 · Free pick: ', body = ' 🎬
37 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: The English East India Company received its charter in:
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video:  (English: https://app.aspiran.in/media/ca/2000-11/199-european-companies.mp4). Poster: https://app.aspiran.in/media/ca/2000-11/199-european-companies.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd037-pick-minute-2000-11-199-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 36 · आज की चाय, 11 जनवरी · Reel', body = 'आज की चाय ☕ 11 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd038-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 36 · Today''s Chai, Mon 11 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd038-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 36 · आज की चाय, 11 जनवरी · Telegram', body = '☕ आज की चाय, 11 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd038-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 36 · आज की चाय, 11 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 11 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd038-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 36 · आज की चाय, 11 जनवरी · ShareChat', body = '☕ आज की चाय, 11 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd038-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 36 · आज की चाय, 11 जनवरी · Moj', body = 'आज की चाय ☕ 11 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd038-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 36 · आज की चाय, 11 जनवरी · Facebook Reel', body = '☕ आज की चाय, 11 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd038-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 36 · Quora (हिंदी): आधुनिक इतिहास: 1905 से 1947', body = 'खोजिए: “UPSC के लिए आधुनिक इतिहास: 1905 से 1947 कैसे तैयार करें” या “आधुनिक इतिहास: 1905 से 1947 UPSC में कितना पूछा जाता है”. ऐसे सवाल चुनिए जिनके 1,000+ views हों और अच्छा जवाब न हो।

जवाब:
आधुनिक इतिहास: 1905 से 1947 पर UPSC का पैटर्न साफ़ है, अगर पिछले वर्षों के प्रश्न साथ रखकर देखें।

1. पहले PYQs देखिए, किताब बाद में। [2-3 प्रश्न, साल के साथ]. इससे पता चलता है कि किस हिस्से पर कितना समय देना है।
2. जो बार-बार आया: [एक लाइन]. जो कभी नहीं आया: [एक लाइन].
3. पढ़ने के बाद दोबारा पढ़िए मत, ख़ुद से पूछिए। अगले दिन 3 सवाल, फिर 3 दिन बाद, फिर एक हफ़्ते बाद। यही चीज़ परीक्षा तक याद रखती है।
4. मेन्स के लिए: [एक प्रश्न] पर 150 शब्द लिखकर देखिए।

इस विषय के सारे PYQs उत्तर-कुंजी के साथ यहाँ एक जगह हैं (मुफ़्त): {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account, and keep the disclosure line. Fill the brackets from the PYQ Monday cards. One link only, at the end.' WHERE id = 'd038-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 36 · PYQ Monday: आधुनिक इतिहास: 1905 से 1947 · X thread', body = 'UPSC ने “आधुनिक इतिहास: 1905 से 1947” पर साल-दर-साल क्या पूछा? 🧵

1/ पिछले वर्षों के प्रश्न (PYQs) एक जगह, हिंदी में। पहले ख़ुद हल कीजिए, फिर उत्तर देखिए। [कार्ड 1-4 की तस्वीरें]

2/ पैटर्न: [कौन-सा हिस्सा बार-बार आया, जैसे ''अनुच्छेद 32 पर 5 बार'']

3/ जो कभी नहीं पूछा गया: [एक लाइन]. वहाँ कम समय दीजिए।

4/ सारे प्रश्न, UPSC की उत्तर-कुंजी के साथ, मुफ़्त: {link}

दोबारा पढ़ने से नहीं, याद करने से याद रहता है।', notes = NULL WHERE id = 'd038-pyq-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 36 · PYQ Monday: आधुनिक इतिहास: 1905 से 1947 · Telegram', body = '📌 PYQ सोमवार: आधुनिक इतिहास: 1905 से 1947

UPSC ने इस पर साल-दर-साल क्या पूछा, एक जगह। पहले ख़ुद हल कीजिए, फिर उत्तर-कुंजी देखिए।
[कार्ड की तस्वीरें]

मुफ़्त, बिना साइन-अप: {link}', notes = NULL WHERE id = 'd038-pyq-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 36 · PYQ Monday: आधुनिक इतिहास: 1905 से 1947 · Reel', body = 'आधुनिक इतिहास: 1905 से 1947: UPSC ने साल-दर-साल क्या पूछा? 📌
सेव कर लीजिए, परीक्षा से पहले काम आएगा।

सारे प्रश्न उत्तर-कुंजी के साथ: बायो में लिंक
#UPSC #PYQ #UPSCHindi', notes = NULL WHERE id = 'd038-pyq-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 36 · Free pick: ', body = ' 🎬
40 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: Who was the first Governor-General of Bengal under the Regulating Act?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video:  (English: https://app.aspiran.in/media/ca/2000-12/204-regulating-act.mp4). Poster: https://app.aspiran.in/media/ca/2000-12/204-regulating-act.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd038-pick-minute-2000-12-204-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 37 · आज की चाय, 12 जनवरी · Reel', body = 'आज की चाय ☕ 12 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd039-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 37 · Today''s Chai, Tue 12 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd039-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 37 · आज की चाय, 12 जनवरी · Telegram', body = '☕ आज की चाय, 12 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd039-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 37 · आज की चाय, 12 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 12 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd039-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 37 · आज की चाय, 12 जनवरी · ShareChat', body = '☕ आज की चाय, 12 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd039-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 37 · आज की चाय, 12 जनवरी · Moj', body = 'आज की चाय ☕ 12 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd039-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 37 · आज की चाय, 12 जनवरी · Facebook Reel', body = '☕ आज की चाय, 12 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd039-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 37 · Explainer 219: How UPI Moves Money in Seconds · YouTube Short', body = 'शीर्षक: How UPI Moves Money in Seconds | आसान भाषा में, UPSC के लिए #shorts

विवरण:
60 सेकंड में बात। पूरा वीडियो, नोट्स और इससे जुड़े PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-21/219-how-upi-moves-money.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd039-explainer-youtube' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 37 · Explainer 219: How UPI Moves Money in Seconds · Reel', body = 'How UPI Moves Money in Seconds: एक मिनट में, आसान भाषा में।
UPSC में यह कैसे पूछा जाता है, वीडियो के अंत में।

पूरा वीडियो: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-21/219-how-upi-moves-money.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd039-explainer-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 37 · Explainer 219: How UPI Moves Money in Seconds · Moj', body = 'How UPI Moves Money in Seconds: एक मिनट में, आसान भाषा में 📚 UPSC के लिए।
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS #UPSCHindi', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-21/219-how-upi-moves-money.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd039-explainer-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 37 · Explainer 219: How UPI Moves Money in Seconds · Josh', body = 'How UPI Moves Money in Seconds: एक मिनट में, UPSC के लिए 📚
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-21/219-how-upi-moves-money.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd039-explainer-josh' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 37 · Explainer 219: How UPI Moves Money in Seconds · X', body = 'आज का एक्सप्लेनर: How UPI Moves Money in Seconds

पहले एक मिनट का वीडियो, फिर पूरा पेज: नोट्स और इससे जुड़े PYQs। मुफ़्त: {link}', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-21/219-how-upi-moves-money.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd039-explainer-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 37 · Free pick: ', body = ' 🎬
43 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: The Ilbert Bill (1883) concerned:
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video:  (English: https://app.aspiran.in/media/ca/2000-12/209-lytton-ilbert.mp4). Poster: https://app.aspiran.in/media/ca/2000-12/209-lytton-ilbert.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd039-pick-minute-2000-12-209-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 38 · आज की चाय, 13 जनवरी · Reel', body = 'आज की चाय ☕ 13 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd040-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 38 · Today''s Chai, Wed 13 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd040-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 38 · आज की चाय, 13 जनवरी · Telegram', body = '☕ आज की चाय, 13 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd040-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 38 · आज की चाय, 13 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 13 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd040-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 38 · आज की चाय, 13 जनवरी · ShareChat', body = '☕ आज की चाय, 13 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd040-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 38 · आज की चाय, 13 जनवरी · Moj', body = 'आज की चाय ☕ 13 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd040-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 38 · आज की चाय, 13 जनवरी · Facebook Reel', body = '☕ आज की चाय, 13 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd040-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 38 · Quora (English): how to remember याद है?', body = 'Search for: “How do I remember what I study for UPSC?”, “How to revise current affairs for UPSC”, “Is re-reading NCERTs enough?”. Pick questions with 1,000+ views and weak answers.

Answer:
Most of what we read is gone within a few days. Not because we''re careless: that''s how memory works. Re-reading feels like progress because the page looks familiar, but familiar isn''t the same as being able to recall it in an exam hall.

Two things fix it:
1. Recall, don''t re-read. Close the book and answer three questions on what you just read. The effort of pulling it out is what makes it stay.
2. Space it out. Ask again after a day, then three days, then a week. Each time the gap can grow.

Example with this week''s topic: [3 recall questions on the topic].

For current affairs: one short look each morning, three questions the next day, and a 10-question recap on Sunday.

If you want this done for you, in Hindi or English, it''s free here: {link}

(Disclosure: I''m part of the team behind Aspiran.)', notes = 'Answer as the Aspiran account. Keep the disclosure. One link, at the end.' WHERE id = 'd040-quora-quora-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 38 · Reddit r/UPSC: PYQ pattern, याद है?', body = 'Subreddit: r/UPSC (check the rules first; if self-promotion needs a mod''s OK, ask before posting). Flair: Prelims / Resources.

Title: What UPSC actually asked on “याद है?”, year by year (Prelims + Mains PYQs in one place)

Body:
I put every past question on this topic side by side to see the pattern. Short version:
- Asked most: [the part asked most, with years]
- Asked in Mains: [1-2 questions with years]
- Never asked so far: [one line]
- Trap that keeps coming back: [one line]

How I''d spend time on it: [2 lines]

Full list with UPSC''s answer keys, in English and Hindi (free, no sign-up): {link}

Disclosure: I''m on the team that makes Aspiran. Happy to take corrections on any of the above.', notes = 'Post as yourself on the Aspiran account. Reply to every comment for the first two hours. If a subreddit says no links, post without it.' WHERE id = 'd040-reddit-reddit-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 38 · याद है? (याद है?) · Telegram poll', body = '🤔 याद है?
पिछले हफ़्ते की ख़बरों और “याद है?” से 3 सवाल। पोल में जवाब दीजिए, बिना देखे।

पोल 1: [प्रश्न] (A/B/C/D)
पोल 2: [प्रश्न]
पोल 3: [प्रश्न]

सही उत्तर और कारण रात 9 बजे। और अभ्यास, मुफ़्त: {link}', notes = NULL WHERE id = 'd040-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 38 · याद है? (याद है?) · X poll', body = 'याद है? 🤔 (बिना गूगल किए)
[प्रश्न]

उत्तर और कारण रात 9 बजे, इसी थ्रेड में।
ऐसे और सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd040-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 38 · याद है? (याद है?) · WhatsApp status', body = 'याद है? 🤔
[प्रश्न, एक लाइन में]
जवाब मुझे भेजिए। सही उत्तर शाम को।

रोज़ के 3 सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd040-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 38 · Free pick: ', body = ' 🎬
40 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: Which three subjects did the Instrument of Accession first cover?
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video:  (English: https://app.aspiran.in/media/ca/2000-12/214-princely-integration.mp4). Poster: https://app.aspiran.in/media/ca/2000-12/214-princely-integration.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd040-pick-minute-2000-12-214-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 39 · आज की चाय, 14 जनवरी · Reel', body = 'आज की चाय ☕ 14 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd041-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 39 · Today''s Chai, Thu 14 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd041-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 39 · आज की चाय, 14 जनवरी · Telegram', body = '☕ आज की चाय, 14 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd041-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 39 · आज की चाय, 14 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 14 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd041-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 39 · आज की चाय, 14 जनवरी · ShareChat', body = '☕ आज की चाय, 14 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd041-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 39 · आज की चाय, 14 जनवरी · Moj', body = 'आज की चाय ☕ 14 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd041-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 39 · आज की चाय, 14 जनवरी · Facebook Reel', body = '☕ आज की चाय, 14 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd041-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 39 · Hindi Thursday: आधुनिक इतिहास: 1905 से 1947 · Instagram carousel', body = 'आधुनिक इतिहास: 1905 से 1947: 8 स्लाइड में पूरी बात 📚
आख़िरी स्लाइड पर UPSC का एक पुराना प्रश्न है: कमेंट में जवाब दीजिए।

पूरा वीडियो YouTube पर, नोट्स: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = NULL WHERE id = 'd041-long-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 39 · Hindi Thursday: आधुनिक इतिहास: 1905 से 1947 · Pinterest pins', body = 'हर स्लाइड एक पिन (बोर्ड: विषय के हिसाब से)।
शीर्षक: आधुनिक इतिहास: 1905 से 1947 | UPSC रिवीज़न कार्ड (हिंदी)
विवरण: आधुनिक इतिहास: 1905 से 1947 की पूरी बात एक कार्ड में, UPSC PYQs के साथ। पूरा वीडियो और नोट्स: {link}', notes = NULL WHERE id = 'd041-long-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 39 · Free pick: ', body = ' 🎬
34 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: James Watt is known for:
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video:  (English: https://app.aspiran.in/media/ca/2000-12/219-industrial-revolution.mp4). Poster: https://app.aspiran.in/media/ca/2000-12/219-industrial-revolution.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd041-pick-minute-2000-12-219-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 40 · आज की चाय, 15 जनवरी · Reel', body = 'आज की चाय ☕ 15 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd042-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 40 · Today''s Chai, Fri 15 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd042-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 40 · आज की चाय, 15 जनवरी · Telegram', body = '☕ आज की चाय, 15 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd042-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 40 · आज की चाय, 15 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 15 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd042-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 40 · आज की चाय, 15 जनवरी · ShareChat', body = '☕ आज की चाय, 15 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd042-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 40 · आज की चाय, 15 जनवरी · Moj', body = 'आज की चाय ☕ 15 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd042-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 40 · आज की चाय, 15 जनवरी · Facebook Reel', body = '☕ आज की चाय, 15 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd042-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 40 · Quora (हिंदी): करंट अफ़ेयर्स कैसे याद रखें', body = 'खोजिए: “UPSC के लिए करंट अफ़ेयर्स कैसे पढ़ें”, “अख़बार पढ़ने में कितना समय दें”, “करंट अफ़ेयर्स याद नहीं रहते”.

जवाब:
करंट अफ़ेयर्स में दिक़्क़त पढ़ने की नहीं, याद रखने की है। रोज़ 2 घंटे अख़बार पढ़कर भी महीने के अंत में ज़्यादा कुछ हाथ नहीं आता।

जो काम करता है:
1. हर ख़बर को सिलेबस से जोड़िए: यह GS के किस हिस्से में बैठती है? नहीं बैठती, तो छोड़िए।
2. रोज़ बस 3 ख़बरें गहराई से, 20 ख़बरें सतह पर नहीं।
3. अगले दिन उन्हीं 3 पर ख़ुद से एक-एक सवाल। रविवार को पूरे हफ़्ते पर 10 सवाल।
4. महीने के अंत में नोट्स नहीं, सवाल दोहराइए।

इस हफ़्ते का उदाहरण: [इस हफ़्ते की एक ख़बर, और उस पर एक प्रश्न].

हम रोज़ सुबह 8 बजे यही करते हैं, हिंदी में, मुफ़्त: {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account and keep the disclosure. Change the example each week.' WHERE id = 'd042-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 40 · For teachers: Modern history, 1905 to 1947 · X thread (English)', body = 'For teachers and coaching centres: your batch studied “Modern history, 1905 to 1947”. How much of it will they remember in a month? 🧵

1/ Most of what students read is gone within days. Not carelessness: that is how memory works. Re-reading feels like learning, but it isn''t.

2/ What works is recall, spaced out: close the book, answer, and come back after a day, a few days, a week.

3/ For “Modern history, 1905 to 1947” that means [3 questions a teacher can ask on day 1, day 3 and day 7].

4/ Doing this by hand for a whole batch is a lot of bookkeeping. Aspiran does it in Hindi and English, and the teacher sees which topics the batch is losing.

5/ We''re starting pilots with a few centres and libraries this term: {link}', notes = NULL WHERE id = 'd042-teachers-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 40 · For teachers: Modern history, 1905 to 1947 · LinkedIn', body = 'Your students studied “Modern history, 1905 to 1947” last month. Ask them three questions on it today and see what is left.

Most of what we read fades within days. The fix is old and well tested: recall instead of re-reading, and spacing it out.

For a batch of 60, keeping track of who needs which question when is real work. Aspiran does that bookkeeping, in Hindi and English, and shows the teacher where the batch is slipping.

If you run a coaching centre or a study library and want to try it with one batch: {link}', notes = NULL WHERE id = 'd042-teachers-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 40 · Free pick: ', body = ' 🎬
34 सेकंड की कहानी, UPSC के एक टॉपिक पर।

सवाल: NATO was founded in:
(जवाब कमेंट में। पूरा वीडियो हिंदी और अंग्रेज़ी में, मुफ़्त: बायो में लिंक)
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video:  (English: https://app.aspiran.in/media/ca/2000-12/224-cold-war-blocs.mp4). Poster: https://app.aspiran.in/media/ca/2000-12/224-cold-war-blocs.jpg. Translate the question to Hindi if you post the Hindi cut. For YouTube, X or Facebook, use "Same post elsewhere" so each gets its own link.' WHERE id = 'd042-pick-minute-2000-12-224-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · आज की चाय, 16 जनवरी · Reel', body = 'आज की चाय ☕ 16 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd043-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · Today''s Chai, Sat 16 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd043-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · आज की चाय, 16 जनवरी · Telegram', body = '☕ आज की चाय, 16 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd043-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · आज की चाय, 16 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 16 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd043-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · आज की चाय, 16 जनवरी · ShareChat', body = '☕ आज की चाय, 16 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd043-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · आज की चाय, 16 जनवरी · Moj', body = 'आज की चाय ☕ 16 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd043-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · आज की चाय, 16 जनवरी · Facebook Reel', body = '☕ आज की चाय, 16 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd043-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · हफ़्ते की चाय · WhatsApp forward', body = '☕ हफ़्ते की चाय
इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। रविवार को एक बार पलट लीजिए, सोमवार को याद रहेगा।
[10 कार्ड की तस्वीरें या PDF]

किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd043-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · हफ़्ते की चाय · Telegram', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd043-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · हफ़्ते की चाय · X', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। [4 कार्ड की तस्वीरें]

बाक़ी कार्ड और रोज़ की चाय, मुफ़्त: {link}', notes = NULL WHERE id = 'd043-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · हफ़्ते की चाय · Facebook groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में।
[कार्ड]
रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
बाक़ी कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd043-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · हफ़्ते की चाय · Telegram study groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड या PDF]
काम आए तो सेव कर लीजिए। रोज़ के कार्ड: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd043-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · हफ़्ते की चाय · Pinterest', body = 'हर कार्ड एक पिन (बोर्ड: हफ़्ते की चाय)।
शीर्षक: हफ़्ते की चाय: UPSC करंट अफ़ेयर्स, [तारीख़] वाला हफ़्ता
विवरण: इस हफ़्ते की ख़बरें 10 कार्ड में, हिंदी में। रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd043-week-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · Not alone: पाँच मेज़ें', body = 'पाँच मेज़ें
कुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।

तैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍
ऐसी और छोटी फ़िल्में: बायो में लिंक
#UPSC #UPSCHindi #NotAlone', notes = 'Files: https://aspiran.in/media/not-alone/01-five-desks.hi.mp4 (English: https://aspiran.in/media/not-alone/01-five-desks.en.mp4) (English title: Five desks). Music only, no voice.' WHERE id = 'd043-notalone-five-desks-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 42 · आज की चाय, 17 जनवरी · Reel', body = 'आज की चाय ☕ 17 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd044-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 42 · Today''s Chai, Sun 17 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd044-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 42 · आज की चाय, 17 जनवरी · Telegram', body = '☕ आज की चाय, 17 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd044-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 42 · आज की चाय, 17 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 17 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd044-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 42 · आज की चाय, 17 जनवरी · ShareChat', body = '☕ आज की चाय, 17 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd044-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 42 · आज की चाय, 17 जनवरी · Moj', body = 'आज की चाय ☕ 17 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd044-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 42 · आज की चाय, 17 जनवरी · Facebook Reel', body = '☕ आज की चाय, 17 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd044-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 42 · रविवार क्विज़ · X', body = 'रविवार क्विज़ 📝 इस हफ़्ते की ख़बरें, 10 सवालों में।
कोई स्कोर नहीं दिखेगा, किसी से तुलना नहीं। बस देखिए क्या याद रहा।

ऐप में, मुफ़्त: {link}', notes = NULL WHERE id = 'd044-quiz-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 42 · रविवार क्विज़ · Telegram', body = '📝 रविवार क्विज़: इस हफ़्ते की ख़बरें, 10 सवाल।
बिना स्कोर, बिना रैंक। जो भूल गए, वह अगले हफ़्ते फिर पूछा जाएगा।

{link}', notes = NULL WHERE id = 'd044-quiz-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 42 · Not alone: अकेले हैं, तन्हा नहीं', body = 'अकेले हैं, तन्हा नहीं
कुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।

तैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍
ऐसी और छोटी फ़िल्में: बायो में लिंक
#UPSC #UPSCHindi #NotAlone', notes = 'Files: https://aspiran.in/media/not-alone/15-lonely-room.hi.mp4 (English: https://aspiran.in/media/not-alone/15-lonely-room.en.mp4) (English title: Alone is not lonely). Music only, no voice.' WHERE id = 'd044-notalone-lonely-room-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 43 · आज की चाय, 18 जनवरी · Reel', body = 'आज की चाय ☕ 18 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd045-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 43 · Today''s Chai, Mon 18 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd045-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 43 · आज की चाय, 18 जनवरी · Telegram', body = '☕ आज की चाय, 18 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd045-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 43 · आज की चाय, 18 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 18 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd045-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 43 · आज की चाय, 18 जनवरी · ShareChat', body = '☕ आज की चाय, 18 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd045-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 43 · आज की चाय, 18 जनवरी · Moj', body = 'आज की चाय ☕ 18 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd045-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 43 · आज की चाय, 18 जनवरी · Facebook Reel', body = '☕ आज की चाय, 18 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd045-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 43 · Quora (हिंदी): प्रस्तावना और मूल ढाँचा', body = 'खोजिए: “UPSC के लिए प्रस्तावना और मूल ढाँचा कैसे तैयार करें” या “प्रस्तावना और मूल ढाँचा UPSC में कितना पूछा जाता है”. ऐसे सवाल चुनिए जिनके 1,000+ views हों और अच्छा जवाब न हो।

जवाब:
प्रस्तावना और मूल ढाँचा पर UPSC का पैटर्न साफ़ है, अगर पिछले वर्षों के प्रश्न साथ रखकर देखें।

1. पहले PYQs देखिए, किताब बाद में। [2-3 प्रश्न, साल के साथ]. इससे पता चलता है कि किस हिस्से पर कितना समय देना है।
2. जो बार-बार आया: [एक लाइन]. जो कभी नहीं आया: [एक लाइन].
3. पढ़ने के बाद दोबारा पढ़िए मत, ख़ुद से पूछिए। अगले दिन 3 सवाल, फिर 3 दिन बाद, फिर एक हफ़्ते बाद। यही चीज़ परीक्षा तक याद रखती है।
4. मेन्स के लिए: [एक प्रश्न] पर 150 शब्द लिखकर देखिए।

इस विषय के सारे PYQs उत्तर-कुंजी के साथ यहाँ एक जगह हैं (मुफ़्त): {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account, and keep the disclosure line. Fill the brackets from the PYQ Monday cards. One link only, at the end.' WHERE id = 'd045-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 43 · PYQ Monday: प्रस्तावना और मूल ढाँचा · X thread', body = 'UPSC ने “प्रस्तावना और मूल ढाँचा” पर साल-दर-साल क्या पूछा? 🧵

1/ पिछले वर्षों के प्रश्न (PYQs) एक जगह, हिंदी में। पहले ख़ुद हल कीजिए, फिर उत्तर देखिए। [कार्ड 1-4 की तस्वीरें]

2/ पैटर्न: [कौन-सा हिस्सा बार-बार आया, जैसे ''अनुच्छेद 32 पर 5 बार'']

3/ जो कभी नहीं पूछा गया: [एक लाइन]. वहाँ कम समय दीजिए।

4/ सारे प्रश्न, UPSC की उत्तर-कुंजी के साथ, मुफ़्त: {link}

दोबारा पढ़ने से नहीं, याद करने से याद रहता है।', notes = NULL WHERE id = 'd045-pyq-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 43 · PYQ Monday: प्रस्तावना और मूल ढाँचा · Telegram', body = '📌 PYQ सोमवार: प्रस्तावना और मूल ढाँचा

UPSC ने इस पर साल-दर-साल क्या पूछा, एक जगह। पहले ख़ुद हल कीजिए, फिर उत्तर-कुंजी देखिए।
[कार्ड की तस्वीरें]

मुफ़्त, बिना साइन-अप: {link}', notes = NULL WHERE id = 'd045-pyq-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 43 · PYQ Monday: प्रस्तावना और मूल ढाँचा · Reel', body = 'प्रस्तावना और मूल ढाँचा: UPSC ने साल-दर-साल क्या पूछा? 📌
सेव कर लीजिए, परीक्षा से पहले काम आएगा।

सारे प्रश्न उत्तर-कुंजी के साथ: बायो में लिंक
#UPSC #PYQ #UPSCHindi', notes = NULL WHERE id = 'd045-pyq-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 43 · Not alone: एक बिंदु', body = 'एक बिंदु
कुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।

तैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍
ऐसी और छोटी फ़िल्में: बायो में लिंक
#UPSC #UPSCHindi #NotAlone', notes = 'Files: https://aspiran.in/media/not-alone/02-one-dot.hi.mp4 (English: https://aspiran.in/media/not-alone/02-one-dot.en.mp4) (English title: One dot). Music only, no voice.' WHERE id = 'd045-notalone-one-dot-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 44 · आज की चाय, 19 जनवरी · Reel', body = 'आज की चाय ☕ 19 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd046-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 44 · Today''s Chai, Tue 19 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd046-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 44 · आज की चाय, 19 जनवरी · Telegram', body = '☕ आज की चाय, 19 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd046-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 44 · आज की चाय, 19 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 19 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd046-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 44 · आज की चाय, 19 जनवरी · ShareChat', body = '☕ आज की चाय, 19 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd046-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 44 · आज की चाय, 19 जनवरी · Moj', body = 'आज की चाय ☕ 19 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd046-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 44 · आज की चाय, 19 जनवरी · Facebook Reel', body = '☕ आज की चाय, 19 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd046-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 44 · Explainer 230: How GST Taxes Only the Value Added · YouTube Short', body = 'शीर्षक: How GST Taxes Only the Value Added | आसान भाषा में, UPSC के लिए #shorts

विवरण:
60 सेकंड में बात। पूरा वीडियो, नोट्स और इससे जुड़े PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-22/230-how-gst-works.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd046-explainer-youtube' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 44 · Explainer 230: How GST Taxes Only the Value Added · Reel', body = 'How GST Taxes Only the Value Added: एक मिनट में, आसान भाषा में।
UPSC में यह कैसे पूछा जाता है, वीडियो के अंत में।

पूरा वीडियो: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-22/230-how-gst-works.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd046-explainer-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 44 · Explainer 230: How GST Taxes Only the Value Added · Moj', body = 'How GST Taxes Only the Value Added: एक मिनट में, आसान भाषा में 📚 UPSC के लिए।
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS #UPSCHindi', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-22/230-how-gst-works.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd046-explainer-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 44 · Explainer 230: How GST Taxes Only the Value Added · Josh', body = 'How GST Taxes Only the Value Added: एक मिनट में, UPSC के लिए 📚
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-22/230-how-gst-works.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd046-explainer-josh' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 44 · Explainer 230: How GST Taxes Only the Value Added · X', body = 'आज का एक्सप्लेनर: How GST Taxes Only the Value Added

पहले एक मिनट का वीडियो, फिर पूरा पेज: नोट्स और इससे जुड़े PYQs। मुफ़्त: {link}', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-22/230-how-gst-works.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd046-explainer-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 44 · Not alone: खाना खाया?', body = 'खाना खाया?
कुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।

तैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍
ऐसी और छोटी फ़िल्में: बायो में लिंक
#UPSC #UPSCHindi #NotAlone', notes = 'Files: https://aspiran.in/media/not-alone/08-khana-khaya.hi.mp4 (English: https://aspiran.in/media/not-alone/08-khana-khaya.en.mp4) (English title: Khana khaya?). Music only, no voice.' WHERE id = 'd046-notalone-khana-khaya-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 45 · आज की चाय, 20 जनवरी · Reel', body = 'आज की चाय ☕ 20 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd047-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 45 · Today''s Chai, Wed 20 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd047-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 45 · आज की चाय, 20 जनवरी · Telegram', body = '☕ आज की चाय, 20 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd047-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 45 · आज की चाय, 20 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 20 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd047-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 45 · आज की चाय, 20 जनवरी · ShareChat', body = '☕ आज की चाय, 20 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd047-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 45 · आज की चाय, 20 जनवरी · Moj', body = 'आज की चाय ☕ 20 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd047-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 45 · आज की चाय, 20 जनवरी · Facebook Reel', body = '☕ आज की चाय, 20 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd047-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 45 · Quora (English): how to remember याद है?', body = 'Search for: “How do I remember what I study for UPSC?”, “How to revise current affairs for UPSC”, “Is re-reading NCERTs enough?”. Pick questions with 1,000+ views and weak answers.

Answer:
Most of what we read is gone within a few days. Not because we''re careless: that''s how memory works. Re-reading feels like progress because the page looks familiar, but familiar isn''t the same as being able to recall it in an exam hall.

Two things fix it:
1. Recall, don''t re-read. Close the book and answer three questions on what you just read. The effort of pulling it out is what makes it stay.
2. Space it out. Ask again after a day, then three days, then a week. Each time the gap can grow.

Example with this week''s topic: [3 recall questions on the topic].

For current affairs: one short look each morning, three questions the next day, and a 10-question recap on Sunday.

If you want this done for you, in Hindi or English, it''s free here: {link}

(Disclosure: I''m part of the team behind Aspiran.)', notes = 'Answer as the Aspiran account. Keep the disclosure. One link, at the end.' WHERE id = 'd047-quora-quora-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 45 · Reddit r/UPSC: PYQ pattern, याद है?', body = 'Subreddit: r/UPSC (check the rules first; if self-promotion needs a mod''s OK, ask before posting). Flair: Prelims / Resources.

Title: What UPSC actually asked on “याद है?”, year by year (Prelims + Mains PYQs in one place)

Body:
I put every past question on this topic side by side to see the pattern. Short version:
- Asked most: [the part asked most, with years]
- Asked in Mains: [1-2 questions with years]
- Never asked so far: [one line]
- Trap that keeps coming back: [one line]

How I''d spend time on it: [2 lines]

Full list with UPSC''s answer keys, in English and Hindi (free, no sign-up): {link}

Disclosure: I''m on the team that makes Aspiran. Happy to take corrections on any of the above.', notes = 'Post as yourself on the Aspiran account. Reply to every comment for the first two hours. If a subreddit says no links, post without it.' WHERE id = 'd047-reddit-reddit-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 45 · याद है? (याद है?) · Telegram poll', body = '🤔 याद है?
पिछले हफ़्ते की ख़बरों और “याद है?” से 3 सवाल। पोल में जवाब दीजिए, बिना देखे।

पोल 1: [प्रश्न] (A/B/C/D)
पोल 2: [प्रश्न]
पोल 3: [प्रश्न]

सही उत्तर और कारण रात 9 बजे। और अभ्यास, मुफ़्त: {link}', notes = NULL WHERE id = 'd047-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 45 · याद है? (याद है?) · X poll', body = 'याद है? 🤔 (बिना गूगल किए)
[प्रश्न]

उत्तर और कारण रात 9 बजे, इसी थ्रेड में।
ऐसे और सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd047-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 45 · याद है? (याद है?) · WhatsApp status', body = 'याद है? 🤔
[प्रश्न, एक लाइन में]
जवाब मुझे भेजिए। सही उत्तर शाम को।

रोज़ के 3 सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd047-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 45 · Not alone: भूलने का ग्राफ़', body = 'भूलने का ग्राफ़
कुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।

तैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍
ऐसी और छोटी फ़िल्में: बायो में लिंक
#UPSC #UPSCHindi #NotAlone', notes = 'Files: https://aspiran.in/media/not-alone/05-forgetting-curve.hi.mp4 (English: https://aspiran.in/media/not-alone/05-forgetting-curve.en.mp4) (English title: The forgetting curve). Music only, no voice.' WHERE id = 'd047-notalone-forgetting-curve-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 46 · आज की चाय, 21 जनवरी · Reel', body = 'आज की चाय ☕ 21 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd048-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 46 · Today''s Chai, Thu 21 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd048-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 46 · आज की चाय, 21 जनवरी · Telegram', body = '☕ आज की चाय, 21 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd048-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 46 · आज की चाय, 21 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 21 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd048-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 46 · आज की चाय, 21 जनवरी · ShareChat', body = '☕ आज की चाय, 21 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd048-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 46 · आज की चाय, 21 जनवरी · Moj', body = 'आज की चाय ☕ 21 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd048-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 46 · आज की चाय, 21 जनवरी · Facebook Reel', body = '☕ आज की चाय, 21 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd048-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 46 · Hindi Thursday: प्रस्तावना और मूल ढाँचा · Instagram carousel', body = 'प्रस्तावना और मूल ढाँचा: 8 स्लाइड में पूरी बात 📚
आख़िरी स्लाइड पर UPSC का एक पुराना प्रश्न है: कमेंट में जवाब दीजिए।

पूरा वीडियो YouTube पर, नोट्स: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = NULL WHERE id = 'd048-long-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 46 · Hindi Thursday: प्रस्तावना और मूल ढाँचा · Pinterest pins', body = 'हर स्लाइड एक पिन (बोर्ड: विषय के हिसाब से)।
शीर्षक: प्रस्तावना और मूल ढाँचा | UPSC रिवीज़न कार्ड (हिंदी)
विवरण: प्रस्तावना और मूल ढाँचा की पूरी बात एक कार्ड में, UPSC PYQs के साथ। पूरा वीडियो और नोट्स: {link}', notes = NULL WHERE id = 'd048-long-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 46 · Not alone: चार नंबर', body = 'चार नंबर
कुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।

तैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍
ऐसी और छोटी फ़िल्में: बायो में लिंक
#UPSC #UPSCHindi #NotAlone', notes = 'Files: https://aspiran.in/media/not-alone/04-four-marks.hi.mp4 (English: https://aspiran.in/media/not-alone/04-four-marks.en.mp4) (English title: Four marks). Music only, no voice.' WHERE id = 'd048-notalone-four-marks-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 47 · आज की चाय, 22 जनवरी · Reel', body = 'आज की चाय ☕ 22 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd049-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 47 · Today''s Chai, Fri 22 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd049-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 47 · आज की चाय, 22 जनवरी · Telegram', body = '☕ आज की चाय, 22 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd049-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 47 · आज की चाय, 22 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 22 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd049-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 47 · आज की चाय, 22 जनवरी · ShareChat', body = '☕ आज की चाय, 22 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd049-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 47 · आज की चाय, 22 जनवरी · Moj', body = 'आज की चाय ☕ 22 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd049-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 47 · आज की चाय, 22 जनवरी · Facebook Reel', body = '☕ आज की चाय, 22 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd049-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 47 · Quora (हिंदी): करंट अफ़ेयर्स कैसे याद रखें', body = 'खोजिए: “UPSC के लिए करंट अफ़ेयर्स कैसे पढ़ें”, “अख़बार पढ़ने में कितना समय दें”, “करंट अफ़ेयर्स याद नहीं रहते”.

जवाब:
करंट अफ़ेयर्स में दिक़्क़त पढ़ने की नहीं, याद रखने की है। रोज़ 2 घंटे अख़बार पढ़कर भी महीने के अंत में ज़्यादा कुछ हाथ नहीं आता।

जो काम करता है:
1. हर ख़बर को सिलेबस से जोड़िए: यह GS के किस हिस्से में बैठती है? नहीं बैठती, तो छोड़िए।
2. रोज़ बस 3 ख़बरें गहराई से, 20 ख़बरें सतह पर नहीं।
3. अगले दिन उन्हीं 3 पर ख़ुद से एक-एक सवाल। रविवार को पूरे हफ़्ते पर 10 सवाल।
4. महीने के अंत में नोट्स नहीं, सवाल दोहराइए।

इस हफ़्ते का उदाहरण: [इस हफ़्ते की एक ख़बर, और उस पर एक प्रश्न].

हम रोज़ सुबह 8 बजे यही करते हैं, हिंदी में, मुफ़्त: {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account and keep the disclosure. Change the example each week.' WHERE id = 'd049-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 47 · For teachers: The Preamble and basic structure · X thread (English)', body = 'For teachers and coaching centres: your batch studied “The Preamble and basic structure”. How much of it will they remember in a month? 🧵

1/ Most of what students read is gone within days. Not carelessness: that is how memory works. Re-reading feels like learning, but it isn''t.

2/ What works is recall, spaced out: close the book, answer, and come back after a day, a few days, a week.

3/ For “The Preamble and basic structure” that means [3 questions a teacher can ask on day 1, day 3 and day 7].

4/ Doing this by hand for a whole batch is a lot of bookkeeping. Aspiran does it in Hindi and English, and the teacher sees which topics the batch is losing.

5/ We''re starting pilots with a few centres and libraries this term: {link}', notes = NULL WHERE id = 'd049-teachers-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 47 · For teachers: The Preamble and basic structure · LinkedIn', body = 'Your students studied “The Preamble and basic structure” last month. Ask them three questions on it today and see what is left.

Most of what we read fades within days. The fix is old and well tested: recall instead of re-reading, and spacing it out.

For a batch of 60, keeping track of who needs which question when is real work. Aspiran does that bookkeeping, in Hindi and English, and shows the teacher where the batch is slipping.

If you run a coaching centre or a study library and want to try it with one batch: {link}', notes = NULL WHERE id = 'd049-teachers-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 47 · Not alone: उसके लिए पढ़िए', body = 'उसके लिए पढ़िए
कुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।

तैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍
ऐसी और छोटी फ़िल्में: बायो में लिंक
#UPSC #UPSCHindi #NotAlone', notes = 'Files: https://aspiran.in/media/not-alone/03-study-for-her.hi.mp4 (English: https://aspiran.in/media/not-alone/03-study-for-her.en.mp4) (English title: Study for her). Music only, no voice.' WHERE id = 'd049-notalone-study-for-her-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · आज की चाय, 23 जनवरी · Reel', body = 'आज की चाय ☕ 23 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd050-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · Today''s Chai, Sat 23 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd050-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · आज की चाय, 23 जनवरी · Telegram', body = '☕ आज की चाय, 23 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd050-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · आज की चाय, 23 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 23 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd050-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · आज की चाय, 23 जनवरी · ShareChat', body = '☕ आज की चाय, 23 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd050-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · आज की चाय, 23 जनवरी · Moj', body = 'आज की चाय ☕ 23 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd050-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · आज की चाय, 23 जनवरी · Facebook Reel', body = '☕ आज की चाय, 23 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd050-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · हफ़्ते की चाय · WhatsApp forward', body = '☕ हफ़्ते की चाय
इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। रविवार को एक बार पलट लीजिए, सोमवार को याद रहेगा।
[10 कार्ड की तस्वीरें या PDF]

किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd050-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · हफ़्ते की चाय · Telegram', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd050-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · हफ़्ते की चाय · X', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। [4 कार्ड की तस्वीरें]

बाक़ी कार्ड और रोज़ की चाय, मुफ़्त: {link}', notes = NULL WHERE id = 'd050-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · हफ़्ते की चाय · Facebook groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में।
[कार्ड]
रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
बाक़ी कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd050-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · हफ़्ते की चाय · Telegram study groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड या PDF]
काम आए तो सेव कर लीजिए। रोज़ के कार्ड: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd050-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · हफ़्ते की चाय · Pinterest', body = 'हर कार्ड एक पिन (बोर्ड: हफ़्ते की चाय)।
शीर्षक: हफ़्ते की चाय: UPSC करंट अफ़ेयर्स, [तारीख़] वाला हफ़्ता
विवरण: इस हफ़्ते की ख़बरें 10 कार्ड में, हिंदी में। रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd050-week-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · Not alone: उनका चैप्टर 20, आपका चैप्टर 3', body = 'उनका चैप्टर 20, आपका चैप्टर 3
कुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।

तैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍
ऐसी और छोटी फ़िल्में: बायो में लिंक
#UPSC #UPSCHindi #NotAlone', notes = 'Files: https://aspiran.in/media/not-alone/07-chapter-three.hi.mp4 (English: https://aspiran.in/media/not-alone/07-chapter-three.en.mp4) (English title: Their chapter 20, your chapter 3). Music only, no voice.' WHERE id = 'd050-notalone-chapter-three-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 49 · आज की चाय, 24 जनवरी · Reel', body = 'आज की चाय ☕ 24 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd051-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 49 · Today''s Chai, Sun 24 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd051-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 49 · आज की चाय, 24 जनवरी · Telegram', body = '☕ आज की चाय, 24 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd051-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 49 · आज की चाय, 24 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 24 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd051-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 49 · आज की चाय, 24 जनवरी · ShareChat', body = '☕ आज की चाय, 24 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd051-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 49 · आज की चाय, 24 जनवरी · Moj', body = 'आज की चाय ☕ 24 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd051-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 49 · आज की चाय, 24 जनवरी · Facebook Reel', body = '☕ आज की चाय, 24 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd051-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 49 · रविवार क्विज़ · X', body = 'रविवार क्विज़ 📝 इस हफ़्ते की ख़बरें, 10 सवालों में।
कोई स्कोर नहीं दिखेगा, किसी से तुलना नहीं। बस देखिए क्या याद रहा।

ऐप में, मुफ़्त: {link}', notes = NULL WHERE id = 'd051-quiz-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 49 · रविवार क्विज़ · Telegram', body = '📝 रविवार क्विज़: इस हफ़्ते की ख़बरें, 10 सवाल।
बिना स्कोर, बिना रैंक। जो भूल गए, वह अगले हफ़्ते फिर पूछा जाएगा।

{link}', notes = NULL WHERE id = 'd051-quiz-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 49 · Not alone: एक प्रतिशत', body = 'एक प्रतिशत
कुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।

तैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍
ऐसी और छोटी फ़िल्में: बायो में लिंक
#UPSC #UPSCHindi #NotAlone', notes = 'Files: https://aspiran.in/media/not-alone/06-one-percent.hi.mp4 (English: https://aspiran.in/media/not-alone/06-one-percent.en.mp4) (English title: One percent). Music only, no voice.' WHERE id = 'd051-notalone-one-percent-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 50 · आज की चाय, 25 जनवरी · Reel', body = 'आज की चाय ☕ 25 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd052-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 50 · Today''s Chai, Mon 25 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd052-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 50 · आज की चाय, 25 जनवरी · Telegram', body = '☕ आज की चाय, 25 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd052-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 50 · आज की चाय, 25 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 25 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd052-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 50 · आज की चाय, 25 जनवरी · ShareChat', body = '☕ आज की चाय, 25 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd052-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 50 · आज की चाय, 25 जनवरी · Moj', body = 'आज की चाय ☕ 25 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd052-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 50 · आज की चाय, 25 जनवरी · Facebook Reel', body = '☕ आज की चाय, 25 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd052-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 50 · Quora (हिंदी): बजट के शब्द: राजकोषीय घाटा, GST, वित्त आयोग', body = 'खोजिए: “UPSC के लिए बजट के शब्द: राजकोषीय घाटा, GST, वित्त आयोग कैसे तैयार करें” या “बजट के शब्द: राजकोषीय घाटा, GST, वित्त आयोग UPSC में कितना पूछा जाता है”. ऐसे सवाल चुनिए जिनके 1,000+ views हों और अच्छा जवाब न हो।

जवाब:
बजट के शब्द: राजकोषीय घाटा, GST, वित्त आयोग पर UPSC का पैटर्न साफ़ है, अगर पिछले वर्षों के प्रश्न साथ रखकर देखें।

1. पहले PYQs देखिए, किताब बाद में। [2-3 प्रश्न, साल के साथ]. इससे पता चलता है कि किस हिस्से पर कितना समय देना है।
2. जो बार-बार आया: [एक लाइन]. जो कभी नहीं आया: [एक लाइन].
3. पढ़ने के बाद दोबारा पढ़िए मत, ख़ुद से पूछिए। अगले दिन 3 सवाल, फिर 3 दिन बाद, फिर एक हफ़्ते बाद। यही चीज़ परीक्षा तक याद रखती है।
4. मेन्स के लिए: [एक प्रश्न] पर 150 शब्द लिखकर देखिए।

इस विषय के सारे PYQs उत्तर-कुंजी के साथ यहाँ एक जगह हैं (मुफ़्त): {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account, and keep the disclosure line. Fill the brackets from the PYQ Monday cards. One link only, at the end.' WHERE id = 'd052-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 50 · PYQ Monday: बजट के शब्द: राजकोषीय घाटा, GST, वित्त आयोग · X thread', body = 'UPSC ने “बजट के शब्द: राजकोषीय घाटा, GST, वित्त आयोग” पर साल-दर-साल क्या पूछा? 🧵

1/ पिछले वर्षों के प्रश्न (PYQs) एक जगह, हिंदी में। पहले ख़ुद हल कीजिए, फिर उत्तर देखिए। [कार्ड 1-4 की तस्वीरें]

2/ पैटर्न: [कौन-सा हिस्सा बार-बार आया, जैसे ''अनुच्छेद 32 पर 5 बार'']

3/ जो कभी नहीं पूछा गया: [एक लाइन]. वहाँ कम समय दीजिए।

4/ सारे प्रश्न, UPSC की उत्तर-कुंजी के साथ, मुफ़्त: {link}

दोबारा पढ़ने से नहीं, याद करने से याद रहता है।', notes = NULL WHERE id = 'd052-pyq-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 50 · PYQ Monday: बजट के शब्द: राजकोषीय घाटा, GST, वित्त आयोग · Telegram', body = '📌 PYQ सोमवार: बजट के शब्द: राजकोषीय घाटा, GST, वित्त आयोग

UPSC ने इस पर साल-दर-साल क्या पूछा, एक जगह। पहले ख़ुद हल कीजिए, फिर उत्तर-कुंजी देखिए।
[कार्ड की तस्वीरें]

मुफ़्त, बिना साइन-अप: {link}', notes = NULL WHERE id = 'd052-pyq-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 50 · PYQ Monday: बजट के शब्द: राजकोषीय घाटा, GST, वित्त आयोग · Reel', body = 'बजट के शब्द: राजकोषीय घाटा, GST, वित्त आयोग: UPSC ने साल-दर-साल क्या पूछा? 📌
सेव कर लीजिए, परीक्षा से पहले काम आएगा।

सारे प्रश्न उत्तर-कुंजी के साथ: बायो में लिंक
#UPSC #PYQ #UPSCHindi', notes = NULL WHERE id = 'd052-pyq-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 50 · Not alone: भिन्न्न', body = 'भिन्न्न
कुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।

तैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍
ऐसी और छोटी फ़िल्में: बायो में लिंक
#UPSC #UPSCHindi #NotAlone', notes = 'Files: https://aspiran.in/media/not-alone/09-buzz.hi.mp4 (English: https://aspiran.in/media/not-alone/09-buzz.en.mp4) (English title: Bzzz). Music only, no voice.' WHERE id = 'd052-notalone-buzz-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 51 · आज की चाय, 26 जनवरी · Reel', body = 'आज की चाय ☕ 26 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd053-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 51 · Today''s Chai, Tue 26 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd053-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 51 · आज की चाय, 26 जनवरी · Telegram', body = '☕ आज की चाय, 26 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd053-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 51 · आज की चाय, 26 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 26 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd053-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 51 · आज की चाय, 26 जनवरी · ShareChat', body = '☕ आज की चाय, 26 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd053-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 51 · आज की चाय, 26 जनवरी · Moj', body = 'आज की चाय ☕ 26 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd053-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 51 · आज की चाय, 26 जनवरी · Facebook Reel', body = '☕ आज की चाय, 26 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd053-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 51 · गणतंत्र दिवस · X', body = 'गणतंत्र दिवस पर प्रस्तावना, शब्द-दर-शब्द 🇮🇳
''संप्रभु'' से ''बंधुता'' तक, हर शब्द का अर्थ, और UPSC ने इनमें से क्या-क्या पूछा।
[वीडियो]

{link}', notes = NULL WHERE id = 'd053-republic-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 51 · गणतंत्र दिवस · Telegram', body = '🇮🇳 गणतंत्र दिवस की शुभकामनाएँ।
आज: प्रस्तावना, शब्द-दर-शब्द, और UPSC ने इस पर क्या पूछा।
[वीडियो]

{link}', notes = NULL WHERE id = 'd053-republic-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 51 · Not alone: नौ मिनट', body = 'नौ मिनट
कुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।

तैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍
ऐसी और छोटी फ़िल्में: बायो में लिंक
#UPSC #UPSCHindi #NotAlone', notes = 'Files: https://aspiran.in/media/not-alone/10-nine-minutes.hi.mp4 (English: https://aspiran.in/media/not-alone/10-nine-minutes.en.mp4) (English title: Nine minutes). Music only, no voice.' WHERE id = 'd053-notalone-nine-minutes-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 52 · आज की चाय, 27 जनवरी · Reel', body = 'आज की चाय ☕ 27 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd054-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 52 · Today''s Chai, Wed 27 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd054-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 52 · आज की चाय, 27 जनवरी · Telegram', body = '☕ आज की चाय, 27 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd054-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 52 · आज की चाय, 27 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 27 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd054-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 52 · आज की चाय, 27 जनवरी · ShareChat', body = '☕ आज की चाय, 27 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd054-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 52 · आज की चाय, 27 जनवरी · Moj', body = 'आज की चाय ☕ 27 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd054-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 52 · आज की चाय, 27 जनवरी · Facebook Reel', body = '☕ आज की चाय, 27 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd054-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 52 · Quora (English): how to remember याद है?', body = 'Search for: “How do I remember what I study for UPSC?”, “How to revise current affairs for UPSC”, “Is re-reading NCERTs enough?”. Pick questions with 1,000+ views and weak answers.

Answer:
Most of what we read is gone within a few days. Not because we''re careless: that''s how memory works. Re-reading feels like progress because the page looks familiar, but familiar isn''t the same as being able to recall it in an exam hall.

Two things fix it:
1. Recall, don''t re-read. Close the book and answer three questions on what you just read. The effort of pulling it out is what makes it stay.
2. Space it out. Ask again after a day, then three days, then a week. Each time the gap can grow.

Example with this week''s topic: [3 recall questions on the topic].

For current affairs: one short look each morning, three questions the next day, and a 10-question recap on Sunday.

If you want this done for you, in Hindi or English, it''s free here: {link}

(Disclosure: I''m part of the team behind Aspiran.)', notes = 'Answer as the Aspiran account. Keep the disclosure. One link, at the end.' WHERE id = 'd054-quora-quora-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 52 · Reddit r/UPSC: PYQ pattern, याद है?', body = 'Subreddit: r/UPSC (check the rules first; if self-promotion needs a mod''s OK, ask before posting). Flair: Prelims / Resources.

Title: What UPSC actually asked on “याद है?”, year by year (Prelims + Mains PYQs in one place)

Body:
I put every past question on this topic side by side to see the pattern. Short version:
- Asked most: [the part asked most, with years]
- Asked in Mains: [1-2 questions with years]
- Never asked so far: [one line]
- Trap that keeps coming back: [one line]

How I''d spend time on it: [2 lines]

Full list with UPSC''s answer keys, in English and Hindi (free, no sign-up): {link}

Disclosure: I''m on the team that makes Aspiran. Happy to take corrections on any of the above.', notes = 'Post as yourself on the Aspiran account. Reply to every comment for the first two hours. If a subreddit says no links, post without it.' WHERE id = 'd054-reddit-reddit-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 52 · याद है? (याद है?) · Telegram poll', body = '🤔 याद है?
पिछले हफ़्ते की ख़बरों और “याद है?” से 3 सवाल। पोल में जवाब दीजिए, बिना देखे।

पोल 1: [प्रश्न] (A/B/C/D)
पोल 2: [प्रश्न]
पोल 3: [प्रश्न]

सही उत्तर और कारण रात 9 बजे। और अभ्यास, मुफ़्त: {link}', notes = NULL WHERE id = 'd054-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 52 · याद है? (याद है?) · X poll', body = 'याद है? 🤔 (बिना गूगल किए)
[प्रश्न]

उत्तर और कारण रात 9 बजे, इसी थ्रेड में।
ऐसे और सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd054-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 52 · याद है? (याद है?) · WhatsApp status', body = 'याद है? 🤔
[प्रश्न, एक लाइन में]
जवाब मुझे भेजिए। सही उत्तर शाम को।

रोज़ के 3 सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd054-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 52 · Not alone: "नहीं पता, सर"', body = '"नहीं पता, सर"
कुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।

तैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍
ऐसी और छोटी फ़िल्में: बायो में लिंक
#UPSC #UPSCHindi #NotAlone', notes = 'Files: https://aspiran.in/media/not-alone/11-i-dont-know.hi.mp4 (English: https://aspiran.in/media/not-alone/11-i-dont-know.en.mp4) (English title: "I don''t know, sir"). Music only, no voice.' WHERE id = 'd054-notalone-i-dont-know-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 53 · आज की चाय, 28 जनवरी · Reel', body = 'आज की चाय ☕ 28 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd055-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 53 · Today''s Chai, Thu 28 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd055-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 53 · आज की चाय, 28 जनवरी · Telegram', body = '☕ आज की चाय, 28 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd055-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 53 · आज की चाय, 28 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 28 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd055-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 53 · आज की चाय, 28 जनवरी · ShareChat', body = '☕ आज की चाय, 28 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd055-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 53 · आज की चाय, 28 जनवरी · Moj', body = 'आज की चाय ☕ 28 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd055-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 53 · आज की चाय, 28 जनवरी · Facebook Reel', body = '☕ आज की चाय, 28 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd055-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 53 · Hindi Thursday: बजट के शब्द: राजकोषीय घाटा, GST, वित्त आयोग · Instagram carousel', body = 'बजट के शब्द: राजकोषीय घाटा, GST, वित्त आयोग: 8 स्लाइड में पूरी बात 📚
आख़िरी स्लाइड पर UPSC का एक पुराना प्रश्न है: कमेंट में जवाब दीजिए।

पूरा वीडियो YouTube पर, नोट्स: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = NULL WHERE id = 'd055-long-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 53 · Hindi Thursday: बजट के शब्द: राजकोषीय घाटा, GST, वित्त आयोग · Pinterest pins', body = 'हर स्लाइड एक पिन (बोर्ड: विषय के हिसाब से)।
शीर्षक: बजट के शब्द: राजकोषीय घाटा, GST, वित्त आयोग | UPSC रिवीज़न कार्ड (हिंदी)
विवरण: बजट के शब्द: राजकोषीय घाटा, GST, वित्त आयोग की पूरी बात एक कार्ड में, UPSC PYQs के साथ। पूरा वीडियो और नोट्स: {link}', notes = NULL WHERE id = 'd055-long-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 53 · Not alone: नींद भी सिलेबस में है', body = 'नींद भी सिलेबस में है
कुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।

तैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍
ऐसी और छोटी फ़िल्में: बायो में लिंक
#UPSC #UPSCHindi #NotAlone', notes = 'Files: https://aspiran.in/media/not-alone/12-sleep.hi.mp4 (English: https://aspiran.in/media/not-alone/12-sleep.en.mp4) (English title: Sleep is on the syllabus). Music only, no voice.' WHERE id = 'd055-notalone-sleep-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 54 · आज की चाय, 29 जनवरी · Reel', body = 'आज की चाय ☕ 29 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd056-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 54 · Today''s Chai, Fri 29 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd056-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 54 · आज की चाय, 29 जनवरी · Telegram', body = '☕ आज की चाय, 29 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd056-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 54 · आज की चाय, 29 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 29 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd056-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 54 · आज की चाय, 29 जनवरी · ShareChat', body = '☕ आज की चाय, 29 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd056-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 54 · आज की चाय, 29 जनवरी · Moj', body = 'आज की चाय ☕ 29 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd056-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 54 · आज की चाय, 29 जनवरी · Facebook Reel', body = '☕ आज की चाय, 29 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd056-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 54 · Quora (हिंदी): करंट अफ़ेयर्स कैसे याद रखें', body = 'खोजिए: “UPSC के लिए करंट अफ़ेयर्स कैसे पढ़ें”, “अख़बार पढ़ने में कितना समय दें”, “करंट अफ़ेयर्स याद नहीं रहते”.

जवाब:
करंट अफ़ेयर्स में दिक़्क़त पढ़ने की नहीं, याद रखने की है। रोज़ 2 घंटे अख़बार पढ़कर भी महीने के अंत में ज़्यादा कुछ हाथ नहीं आता।

जो काम करता है:
1. हर ख़बर को सिलेबस से जोड़िए: यह GS के किस हिस्से में बैठती है? नहीं बैठती, तो छोड़िए।
2. रोज़ बस 3 ख़बरें गहराई से, 20 ख़बरें सतह पर नहीं।
3. अगले दिन उन्हीं 3 पर ख़ुद से एक-एक सवाल। रविवार को पूरे हफ़्ते पर 10 सवाल।
4. महीने के अंत में नोट्स नहीं, सवाल दोहराइए।

इस हफ़्ते का उदाहरण: [इस हफ़्ते की एक ख़बर, और उस पर एक प्रश्न].

हम रोज़ सुबह 8 बजे यही करते हैं, हिंदी में, मुफ़्त: {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account and keep the disclosure. Change the example each week.' WHERE id = 'd056-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 54 · For teachers: Budget words: fiscal deficit, GST, Finance Commission · X thread (English)', body = 'For teachers and coaching centres: your batch studied “Budget words: fiscal deficit, GST, Finance Commission”. How much of it will they remember in a month? 🧵

1/ Most of what students read is gone within days. Not carelessness: that is how memory works. Re-reading feels like learning, but it isn''t.

2/ What works is recall, spaced out: close the book, answer, and come back after a day, a few days, a week.

3/ For “Budget words: fiscal deficit, GST, Finance Commission” that means [3 questions a teacher can ask on day 1, day 3 and day 7].

4/ Doing this by hand for a whole batch is a lot of bookkeeping. Aspiran does it in Hindi and English, and the teacher sees which topics the batch is losing.

5/ We''re starting pilots with a few centres and libraries this term: {link}', notes = NULL WHERE id = 'd056-teachers-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 54 · For teachers: Budget words: fiscal deficit, GST, Finance Commission · LinkedIn', body = 'Your students studied “Budget words: fiscal deficit, GST, Finance Commission” last month. Ask them three questions on it today and see what is left.

Most of what we read fades within days. The fix is old and well tested: recall instead of re-reading, and spacing it out.

For a batch of 60, keeping track of who needs which question when is real work. Aspiran does that bookkeeping, in Hindi and English, and shows the teacher where the batch is slipping.

If you run a coaching centre or a study library and want to try it with one batch: {link}', notes = NULL WHERE id = 'd056-teachers-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 54 · Not alone: दो बार मत छोड़िए', body = 'दो बार मत छोड़िए
कुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।

तैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍
ऐसी और छोटी फ़िल्में: बायो में लिंक
#UPSC #UPSCHindi #NotAlone', notes = 'Files: https://aspiran.in/media/not-alone/13-never-miss-twice.hi.mp4 (English: https://aspiran.in/media/not-alone/13-never-miss-twice.en.mp4) (English title: Never miss twice). Music only, no voice.' WHERE id = 'd056-notalone-never-miss-twice-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · आज की चाय, 30 जनवरी · Reel', body = 'आज की चाय ☕ 30 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd057-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · Today''s Chai, Sat 30 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd057-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · आज की चाय, 30 जनवरी · Telegram', body = '☕ आज की चाय, 30 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd057-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · आज की चाय, 30 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 30 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd057-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · आज की चाय, 30 जनवरी · ShareChat', body = '☕ आज की चाय, 30 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd057-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · आज की चाय, 30 जनवरी · Moj', body = 'आज की चाय ☕ 30 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd057-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · आज की चाय, 30 जनवरी · Facebook Reel', body = '☕ आज की चाय, 30 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd057-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · हफ़्ते की चाय · WhatsApp forward', body = '☕ हफ़्ते की चाय
इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। रविवार को एक बार पलट लीजिए, सोमवार को याद रहेगा।
[10 कार्ड की तस्वीरें या PDF]

किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd057-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · हफ़्ते की चाय · Telegram', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd057-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · हफ़्ते की चाय · X', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। [4 कार्ड की तस्वीरें]

बाक़ी कार्ड और रोज़ की चाय, मुफ़्त: {link}', notes = NULL WHERE id = 'd057-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · हफ़्ते की चाय · Facebook groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में।
[कार्ड]
रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
बाक़ी कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd057-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · हफ़्ते की चाय · Telegram study groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड या PDF]
काम आए तो सेव कर लीजिए। रोज़ के कार्ड: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd057-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · हफ़्ते की चाय · Pinterest', body = 'हर कार्ड एक पिन (बोर्ड: हफ़्ते की चाय)।
शीर्षक: हफ़्ते की चाय: UPSC करंट अफ़ेयर्स, [तारीख़] वाला हफ़्ता
विवरण: इस हफ़्ते की ख़बरें 10 कार्ड में, हिंदी में। रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd057-week-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · Not alone: दूसरा अटेम्प्ट', body = 'दूसरा अटेम्प्ट
कुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।

तैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍
ऐसी और छोटी फ़िल्में: बायो में लिंक
#UPSC #UPSCHindi #NotAlone', notes = 'Files: https://aspiran.in/media/not-alone/14-attempt-two.hi.mp4 (English: https://aspiran.in/media/not-alone/14-attempt-two.en.mp4) (English title: Attempt two). Music only, no voice.' WHERE id = 'd057-notalone-attempt-two-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 56 · आज की चाय, 31 जनवरी · Reel', body = 'आज की चाय ☕ 31 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd058-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 56 · Today''s Chai, Sun 31 Jan · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd058-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 56 · आज की चाय, 31 जनवरी · Telegram', body = '☕ आज की चाय, 31 जनवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd058-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 56 · आज की चाय, 31 जनवरी · WhatsApp Channel', body = '☕ आज की चाय, 31 जनवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd058-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 56 · आज की चाय, 31 जनवरी · ShareChat', body = '☕ आज की चाय, 31 जनवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd058-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 56 · आज की चाय, 31 जनवरी · Moj', body = 'आज की चाय ☕ 31 जनवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd058-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 56 · आज की चाय, 31 जनवरी · Facebook Reel', body = '☕ आज की चाय, 31 जनवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd058-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 56 · रविवार क्विज़ · X', body = 'रविवार क्विज़ 📝 इस हफ़्ते की ख़बरें, 10 सवालों में।
कोई स्कोर नहीं दिखेगा, किसी से तुलना नहीं। बस देखिए क्या याद रहा।

ऐप में, मुफ़्त: {link}', notes = NULL WHERE id = 'd058-quiz-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 56 · रविवार क्विज़ · Telegram', body = '📝 रविवार क्विज़: इस हफ़्ते की ख़बरें, 10 सवाल।
बिना स्कोर, बिना रैंक। जो भूल गए, वह अगले हफ़्ते फिर पूछा जाएगा।

{link}', notes = NULL WHERE id = 'd058-quiz-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 56 · Not alone: सिलेबस, लाइव', body = 'सिलेबस, लाइव
कुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।

तैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍
ऐसी और छोटी फ़िल्में: बायो में लिंक
#UPSC #UPSCHindi #NotAlone', notes = 'Files: https://aspiran.in/media/not-alone/16-newspaper.hi.mp4 (English: https://aspiran.in/media/not-alone/16-newspaper.en.mp4) (English title: The syllabus, happening live). Music only, no voice.' WHERE id = 'd058-notalone-newspaper-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 57 · आज की चाय, 1 फ़रवरी · Reel', body = 'आज की चाय ☕ 1 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd059-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 57 · Today''s Chai, Mon 1 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd059-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 57 · आज की चाय, 1 फ़रवरी · Telegram', body = '☕ आज की चाय, 1 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd059-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 57 · आज की चाय, 1 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 1 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd059-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 57 · आज की चाय, 1 फ़रवरी · ShareChat', body = '☕ आज की चाय, 1 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd059-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 57 · आज की चाय, 1 फ़रवरी · Moj', body = 'आज की चाय ☕ 1 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd059-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 57 · आज की चाय, 1 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 1 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd059-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 57 · Quora (हिंदी): बजट 10 कार्ड में। मई में भी याद।', body = 'खोजिए: “UPSC के लिए बजट 10 कार्ड में। मई में भी याद। कैसे तैयार करें” या “बजट 10 कार्ड में। मई में भी याद। UPSC में कितना पूछा जाता है”. ऐसे सवाल चुनिए जिनके 1,000+ views हों और अच्छा जवाब न हो।

जवाब:
बजट 10 कार्ड में। मई में भी याद। पर UPSC का पैटर्न साफ़ है, अगर पिछले वर्षों के प्रश्न साथ रखकर देखें।

1. पहले PYQs देखिए, किताब बाद में। [2-3 प्रश्न, साल के साथ]. इससे पता चलता है कि किस हिस्से पर कितना समय देना है।
2. जो बार-बार आया: [एक लाइन]. जो कभी नहीं आया: [एक लाइन].
3. पढ़ने के बाद दोबारा पढ़िए मत, ख़ुद से पूछिए। अगले दिन 3 सवाल, फिर 3 दिन बाद, फिर एक हफ़्ते बाद। यही चीज़ परीक्षा तक याद रखती है।
4. मेन्स के लिए: [एक प्रश्न] पर 150 शब्द लिखकर देखिए।

इस विषय के सारे PYQs उत्तर-कुंजी के साथ यहाँ एक जगह हैं (मुफ़्त): {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account, and keep the disclosure line. Fill the brackets from the PYQ Monday cards. One link only, at the end.' WHERE id = 'd059-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 57 · बजट 2027 · live Hindi thread', body = 'बजट 2027, लाइव, UPSC की नज़र से 🧵
हर बड़ी घोषणा, और वह सिलेबस में कहाँ बैठती है।

1/ राजकोषीय घाटा: [लक्ष्य] (पिछला: [ ])
2/ [घोषणा]: GS3 · [विषय]
3/ [घोषणा]
...
शाम को पूरा बजट 10 कार्ड में: {link}', notes = NULL WHERE id = 'd059-budget-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 57 · Budget 2027 · thread for teachers (English)', body = 'Budget 2027 for your UPSC batch, in one thread 🧵
The numbers students will be asked about, and where each sits in GS3.

1/ Fiscal deficit: [target]
2/ [announcement]
...
The whole budget in 10 revision cards, Hindi and English: {link}', notes = NULL WHERE id = 'd059-budget-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 57 · Not alone: सबसे सस्ती ग़लतियाँ', body = 'सबसे सस्ती ग़लतियाँ
कुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।

तैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍
ऐसी और छोटी फ़िल्में: बायो में लिंक
#UPSC #UPSCHindi #NotAlone', notes = 'Files: https://aspiran.in/media/not-alone/17-mock-fear.hi.mp4 (English: https://aspiran.in/media/not-alone/17-mock-fear.en.mp4) (English title: The cheapest mistakes). Music only, no voice.' WHERE id = 'd059-notalone-mock-fear-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 58 · आज की चाय, 2 फ़रवरी · Reel', body = 'आज की चाय ☕ 2 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd060-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 58 · Today''s Chai, Tue 2 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd060-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 58 · आज की चाय, 2 फ़रवरी · Telegram', body = '☕ आज की चाय, 2 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd060-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 58 · आज की चाय, 2 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 2 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd060-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 58 · आज की चाय, 2 फ़रवरी · ShareChat', body = '☕ आज की चाय, 2 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd060-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 58 · आज की चाय, 2 फ़रवरी · Moj', body = 'आज की चाय ☕ 2 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd060-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 58 · आज की चाय, 2 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 2 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd060-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 58 · Explainer 260: Wetlands: Nature''s Kidneys · YouTube Short', body = 'शीर्षक: Wetlands: Nature''s Kidneys | आसान भाषा में, UPSC के लिए #shorts

विवरण:
60 सेकंड में बात। पूरा वीडियो, नोट्स और इससे जुड़े PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-25/260-wetlands-kidneys.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd060-explainer-youtube' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 58 · Explainer 260: Wetlands: Nature''s Kidneys · Reel', body = 'Wetlands: Nature''s Kidneys: एक मिनट में, आसान भाषा में।
UPSC में यह कैसे पूछा जाता है, वीडियो के अंत में।

पूरा वीडियो: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-25/260-wetlands-kidneys.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd060-explainer-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 58 · Explainer 260: Wetlands: Nature''s Kidneys · Moj', body = 'Wetlands: Nature''s Kidneys: एक मिनट में, आसान भाषा में 📚 UPSC के लिए।
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS #UPSCHindi', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-25/260-wetlands-kidneys.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd060-explainer-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 58 · Explainer 260: Wetlands: Nature''s Kidneys · Josh', body = 'Wetlands: Nature''s Kidneys: एक मिनट में, UPSC के लिए 📚
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-25/260-wetlands-kidneys.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd060-explainer-josh' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 58 · Explainer 260: Wetlands: Nature''s Kidneys · X', body = 'आज का एक्सप्लेनर: Wetlands: Nature''s Kidneys

पहले एक मिनट का वीडियो, फिर पूरा पेज: नोट्स और इससे जुड़े PYQs। मुफ़्त: {link}', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-25/260-wetlands-kidneys.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd060-explainer-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 58 · Not alone: आज बस एक टॉपिक', body = 'आज बस एक टॉपिक
कुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।

तैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍
ऐसी और छोटी फ़िल्में: बायो में लिंक
#UPSC #UPSCHindi #NotAlone', notes = 'Files: https://aspiran.in/media/not-alone/18-one-topic-today.hi.mp4 (English: https://aspiran.in/media/not-alone/18-one-topic-today.en.mp4) (English title: One topic today). Music only, no voice.' WHERE id = 'd060-notalone-one-topic-today-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 59 · आज की चाय, 3 फ़रवरी · Reel', body = 'आज की चाय ☕ 3 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd061-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 59 · Today''s Chai, Wed 3 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd061-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 59 · आज की चाय, 3 फ़रवरी · Telegram', body = '☕ आज की चाय, 3 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd061-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 59 · आज की चाय, 3 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 3 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd061-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 59 · आज की चाय, 3 फ़रवरी · ShareChat', body = '☕ आज की चाय, 3 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd061-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 59 · आज की चाय, 3 फ़रवरी · Moj', body = 'आज की चाय ☕ 3 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd061-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 59 · आज की चाय, 3 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 3 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd061-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 59 · Quora (English): how to remember याद है?', body = 'Search for: “How do I remember what I study for UPSC?”, “How to revise current affairs for UPSC”, “Is re-reading NCERTs enough?”. Pick questions with 1,000+ views and weak answers.

Answer:
Most of what we read is gone within a few days. Not because we''re careless: that''s how memory works. Re-reading feels like progress because the page looks familiar, but familiar isn''t the same as being able to recall it in an exam hall.

Two things fix it:
1. Recall, don''t re-read. Close the book and answer three questions on what you just read. The effort of pulling it out is what makes it stay.
2. Space it out. Ask again after a day, then three days, then a week. Each time the gap can grow.

Example with this week''s topic: [3 recall questions on the topic].

For current affairs: one short look each morning, three questions the next day, and a 10-question recap on Sunday.

If you want this done for you, in Hindi or English, it''s free here: {link}

(Disclosure: I''m part of the team behind Aspiran.)', notes = 'Answer as the Aspiran account. Keep the disclosure. One link, at the end.' WHERE id = 'd061-quora-quora-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 59 · Reddit r/UPSC: PYQ pattern, याद है?', body = 'Subreddit: r/UPSC (check the rules first; if self-promotion needs a mod''s OK, ask before posting). Flair: Prelims / Resources.

Title: What UPSC actually asked on “याद है?”, year by year (Prelims + Mains PYQs in one place)

Body:
I put every past question on this topic side by side to see the pattern. Short version:
- Asked most: [the part asked most, with years]
- Asked in Mains: [1-2 questions with years]
- Never asked so far: [one line]
- Trap that keeps coming back: [one line]

How I''d spend time on it: [2 lines]

Full list with UPSC''s answer keys, in English and Hindi (free, no sign-up): {link}

Disclosure: I''m on the team that makes Aspiran. Happy to take corrections on any of the above.', notes = 'Post as yourself on the Aspiran account. Reply to every comment for the first two hours. If a subreddit says no links, post without it.' WHERE id = 'd061-reddit-reddit-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 59 · याद है? (याद है?) · Telegram poll', body = '🤔 याद है?
पिछले हफ़्ते की ख़बरों और “याद है?” से 3 सवाल। पोल में जवाब दीजिए, बिना देखे।

पोल 1: [प्रश्न] (A/B/C/D)
पोल 2: [प्रश्न]
पोल 3: [प्रश्न]

सही उत्तर और कारण रात 9 बजे। और अभ्यास, मुफ़्त: {link}', notes = NULL WHERE id = 'd061-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 59 · याद है? (याद है?) · X poll', body = 'याद है? 🤔 (बिना गूगल किए)
[प्रश्न]

उत्तर और कारण रात 9 बजे, इसी थ्रेड में।
ऐसे और सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd061-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 59 · याद है? (याद है?) · WhatsApp status', body = 'याद है? 🤔
[प्रश्न, एक लाइन में]
जवाब मुझे भेजिए। सही उत्तर शाम को।

रोज़ के 3 सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd061-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 59 · Not alone: रैंक एक दिन की है', body = 'रैंक एक दिन की है
कुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।

तैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍
ऐसी और छोटी फ़िल्में: बायो में लिंक
#UPSC #UPSCHindi #NotAlone', notes = 'Files: https://aspiran.in/media/not-alone/19-thirty-years.hi.mp4 (English: https://aspiran.in/media/not-alone/19-thirty-years.en.mp4) (English title: Rank is a day). Music only, no voice.' WHERE id = 'd061-notalone-thirty-years-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 60 · आज की चाय, 4 फ़रवरी · Reel', body = 'आज की चाय ☕ 4 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd062-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 60 · Today''s Chai, Thu 4 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd062-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 60 · आज की चाय, 4 फ़रवरी · Telegram', body = '☕ आज की चाय, 4 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd062-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 60 · आज की चाय, 4 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 4 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd062-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 60 · आज की चाय, 4 फ़रवरी · ShareChat', body = '☕ आज की चाय, 4 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd062-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 60 · आज की चाय, 4 फ़रवरी · Moj', body = 'आज की चाय ☕ 4 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd062-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 60 · आज की चाय, 4 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 4 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd062-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 60 · Hindi Thursday: वेटलैंड, ओज़ोन और जलवायु संधियाँ · Instagram carousel', body = 'वेटलैंड, ओज़ोन और जलवायु संधियाँ: 8 स्लाइड में पूरी बात 📚
आख़िरी स्लाइड पर UPSC का एक पुराना प्रश्न है: कमेंट में जवाब दीजिए।

पूरा वीडियो YouTube पर, नोट्स: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = NULL WHERE id = 'd062-long-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 60 · Hindi Thursday: वेटलैंड, ओज़ोन और जलवायु संधियाँ · Pinterest pins', body = 'हर स्लाइड एक पिन (बोर्ड: विषय के हिसाब से)।
शीर्षक: वेटलैंड, ओज़ोन और जलवायु संधियाँ | UPSC रिवीज़न कार्ड (हिंदी)
विवरण: वेटलैंड, ओज़ोन और जलवायु संधियाँ की पूरी बात एक कार्ड में, UPSC PYQs के साथ। पूरा वीडियो और नोट्स: {link}', notes = NULL WHERE id = 'd062-long-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 60 · Not alone: जब कोई नहीं देख रहा', body = 'जब कोई नहीं देख रहा
कुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।

तैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍
ऐसी और छोटी फ़िल्में: बायो में लिंक
#UPSC #UPSCHindi #NotAlone', notes = 'Files: https://aspiran.in/media/not-alone/20-no-one-checking.hi.mp4 (English: https://aspiran.in/media/not-alone/20-no-one-checking.en.mp4) (English title: When no one is checking). Music only, no voice.' WHERE id = 'd062-notalone-no-one-checking-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 61 · आज की चाय, 5 फ़रवरी · Reel', body = 'आज की चाय ☕ 5 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd063-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 61 · Today''s Chai, Fri 5 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd063-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 61 · आज की चाय, 5 फ़रवरी · Telegram', body = '☕ आज की चाय, 5 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd063-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 61 · आज की चाय, 5 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 5 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd063-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 61 · आज की चाय, 5 फ़रवरी · ShareChat', body = '☕ आज की चाय, 5 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd063-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 61 · आज की चाय, 5 फ़रवरी · Moj', body = 'आज की चाय ☕ 5 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd063-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 61 · आज की चाय, 5 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 5 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd063-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 61 · Quora (हिंदी): करंट अफ़ेयर्स कैसे याद रखें', body = 'खोजिए: “UPSC के लिए करंट अफ़ेयर्स कैसे पढ़ें”, “अख़बार पढ़ने में कितना समय दें”, “करंट अफ़ेयर्स याद नहीं रहते”.

जवाब:
करंट अफ़ेयर्स में दिक़्क़त पढ़ने की नहीं, याद रखने की है। रोज़ 2 घंटे अख़बार पढ़कर भी महीने के अंत में ज़्यादा कुछ हाथ नहीं आता।

जो काम करता है:
1. हर ख़बर को सिलेबस से जोड़िए: यह GS के किस हिस्से में बैठती है? नहीं बैठती, तो छोड़िए।
2. रोज़ बस 3 ख़बरें गहराई से, 20 ख़बरें सतह पर नहीं।
3. अगले दिन उन्हीं 3 पर ख़ुद से एक-एक सवाल। रविवार को पूरे हफ़्ते पर 10 सवाल।
4. महीने के अंत में नोट्स नहीं, सवाल दोहराइए।

इस हफ़्ते का उदाहरण: [इस हफ़्ते की एक ख़बर, और उस पर एक प्रश्न].

हम रोज़ सुबह 8 बजे यही करते हैं, हिंदी में, मुफ़्त: {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account and keep the disclosure. Change the example each week.' WHERE id = 'd063-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 61 · For teachers: Wetlands, ozone and climate treaties · X thread (English)', body = 'For teachers and coaching centres: your batch studied “Wetlands, ozone and climate treaties”. How much of it will they remember in a month? 🧵

1/ Most of what students read is gone within days. Not carelessness: that is how memory works. Re-reading feels like learning, but it isn''t.

2/ What works is recall, spaced out: close the book, answer, and come back after a day, a few days, a week.

3/ For “Wetlands, ozone and climate treaties” that means [3 questions a teacher can ask on day 1, day 3 and day 7].

4/ Doing this by hand for a whole batch is a lot of bookkeeping. Aspiran does it in Hindi and English, and the teacher sees which topics the batch is losing.

5/ We''re starting pilots with a few centres and libraries this term: {link}', notes = NULL WHERE id = 'd063-teachers-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 61 · For teachers: Wetlands, ozone and climate treaties · LinkedIn', body = 'Your students studied “Wetlands, ozone and climate treaties” last month. Ask them three questions on it today and see what is left.

Most of what we read fades within days. The fix is old and well tested: recall instead of re-reading, and spacing it out.

For a batch of 60, keeping track of who needs which question when is real work. Aspiran does that bookkeeping, in Hindi and English, and shows the teacher where the batch is slipping.

If you run a coaching centre or a study library and want to try it with one batch: {link}', notes = NULL WHERE id = 'd063-teachers-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 61 · Not alone: प्लान B धोखा नहीं', body = 'प्लान B धोखा नहीं
कुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।

तैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍
ऐसी और छोटी फ़िल्में: बायो में लिंक
#UPSC #UPSCHindi #NotAlone', notes = 'Files: https://aspiran.in/media/not-alone/21-plan-b.hi.mp4 (English: https://aspiran.in/media/not-alone/21-plan-b.en.mp4) (English title: Plan B is not betrayal). Music only, no voice.' WHERE id = 'd063-notalone-plan-b-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · आज की चाय, 6 फ़रवरी · Reel', body = 'आज की चाय ☕ 6 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd064-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · Today''s Chai, Sat 6 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd064-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · आज की चाय, 6 फ़रवरी · Telegram', body = '☕ आज की चाय, 6 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd064-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · आज की चाय, 6 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 6 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd064-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · आज की चाय, 6 फ़रवरी · ShareChat', body = '☕ आज की चाय, 6 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd064-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · आज की चाय, 6 फ़रवरी · Moj', body = 'आज की चाय ☕ 6 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd064-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · आज की चाय, 6 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 6 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd064-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · हफ़्ते की चाय · WhatsApp forward', body = '☕ हफ़्ते की चाय
इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। रविवार को एक बार पलट लीजिए, सोमवार को याद रहेगा।
[10 कार्ड की तस्वीरें या PDF]

किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd064-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · हफ़्ते की चाय · Telegram', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd064-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · हफ़्ते की चाय · X', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। [4 कार्ड की तस्वीरें]

बाक़ी कार्ड और रोज़ की चाय, मुफ़्त: {link}', notes = NULL WHERE id = 'd064-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · हफ़्ते की चाय · Facebook groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में।
[कार्ड]
रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
बाक़ी कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd064-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · हफ़्ते की चाय · Telegram study groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड या PDF]
काम आए तो सेव कर लीजिए। रोज़ के कार्ड: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd064-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · हफ़्ते की चाय · Pinterest', body = 'हर कार्ड एक पिन (बोर्ड: हफ़्ते की चाय)।
शीर्षक: हफ़्ते की चाय: UPSC करंट अफ़ेयर्स, [तारीख़] वाला हफ़्ता
विवरण: इस हफ़्ते की ख़बरें 10 कार्ड में, हिंदी में। रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd064-week-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · Not alone: पचास किताबें या पाँच', body = 'पचास किताबें या पाँच
कुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।

तैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍
ऐसी और छोटी फ़िल्में: बायो में लिंक
#UPSC #UPSCHindi #NotAlone', notes = 'Files: https://aspiran.in/media/not-alone/22-five-books.hi.mp4 (English: https://aspiran.in/media/not-alone/22-five-books.en.mp4) (English title: Fifty books or five). Music only, no voice.' WHERE id = 'd064-notalone-five-books-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 63 · आज की चाय, 7 फ़रवरी · Reel', body = 'आज की चाय ☕ 7 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd065-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 63 · Today''s Chai, Sun 7 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd065-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 63 · आज की चाय, 7 फ़रवरी · Telegram', body = '☕ आज की चाय, 7 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd065-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 63 · आज की चाय, 7 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 7 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd065-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 63 · आज की चाय, 7 फ़रवरी · ShareChat', body = '☕ आज की चाय, 7 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd065-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 63 · आज की चाय, 7 फ़रवरी · Moj', body = 'आज की चाय ☕ 7 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd065-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 63 · आज की चाय, 7 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 7 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd065-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 63 · रविवार क्विज़ · X', body = 'रविवार क्विज़ 📝 इस हफ़्ते की ख़बरें, 10 सवालों में।
कोई स्कोर नहीं दिखेगा, किसी से तुलना नहीं। बस देखिए क्या याद रहा।

ऐप में, मुफ़्त: {link}', notes = NULL WHERE id = 'd065-quiz-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 63 · रविवार क्विज़ · Telegram', body = '📝 रविवार क्विज़: इस हफ़्ते की ख़बरें, 10 सवाल।
बिना स्कोर, बिना रैंक। जो भूल गए, वह अगले हफ़्ते फिर पूछा जाएगा।

{link}', notes = NULL WHERE id = 'd065-quiz-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 63 · Not alone: प्रीलिम्स से पहले की रात', body = 'प्रीलिम्स से पहले की रात
कुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।

तैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍
ऐसी और छोटी फ़िल्में: बायो में लिंक
#UPSC #UPSCHindi #NotAlone', notes = 'Files: https://aspiran.in/media/not-alone/23-night-before.hi.mp4 (English: https://aspiran.in/media/not-alone/23-night-before.en.mp4) (English title: The night before Prelims). Music only, no voice.' WHERE id = 'd065-notalone-night-before-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 64 · आज की चाय, 8 फ़रवरी · Reel', body = 'आज की चाय ☕ 8 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd066-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 64 · Today''s Chai, Mon 8 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd066-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 64 · आज की चाय, 8 फ़रवरी · Telegram', body = '☕ आज की चाय, 8 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd066-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 64 · आज की चाय, 8 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 8 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd066-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 64 · आज की चाय, 8 फ़रवरी · ShareChat', body = '☕ आज की चाय, 8 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd066-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 64 · आज की चाय, 8 फ़रवरी · Moj', body = 'आज की चाय ☕ 8 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd066-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 64 · आज की चाय, 8 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 8 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd066-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 64 · Quora (हिंदी): संसद और राष्ट्रपति', body = 'खोजिए: “UPSC के लिए संसद और राष्ट्रपति कैसे तैयार करें” या “संसद और राष्ट्रपति UPSC में कितना पूछा जाता है”. ऐसे सवाल चुनिए जिनके 1,000+ views हों और अच्छा जवाब न हो।

जवाब:
संसद और राष्ट्रपति पर UPSC का पैटर्न साफ़ है, अगर पिछले वर्षों के प्रश्न साथ रखकर देखें।

1. पहले PYQs देखिए, किताब बाद में। [2-3 प्रश्न, साल के साथ]. इससे पता चलता है कि किस हिस्से पर कितना समय देना है।
2. जो बार-बार आया: [एक लाइन]. जो कभी नहीं आया: [एक लाइन].
3. पढ़ने के बाद दोबारा पढ़िए मत, ख़ुद से पूछिए। अगले दिन 3 सवाल, फिर 3 दिन बाद, फिर एक हफ़्ते बाद। यही चीज़ परीक्षा तक याद रखती है।
4. मेन्स के लिए: [एक प्रश्न] पर 150 शब्द लिखकर देखिए।

इस विषय के सारे PYQs उत्तर-कुंजी के साथ यहाँ एक जगह हैं (मुफ़्त): {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account, and keep the disclosure line. Fill the brackets from the PYQ Monday cards. One link only, at the end.' WHERE id = 'd066-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 64 · PYQ Monday: संसद और राष्ट्रपति · X thread', body = 'UPSC ने “संसद और राष्ट्रपति” पर साल-दर-साल क्या पूछा? 🧵

1/ पिछले वर्षों के प्रश्न (PYQs) एक जगह, हिंदी में। पहले ख़ुद हल कीजिए, फिर उत्तर देखिए। [कार्ड 1-4 की तस्वीरें]

2/ पैटर्न: [कौन-सा हिस्सा बार-बार आया, जैसे ''अनुच्छेद 32 पर 5 बार'']

3/ जो कभी नहीं पूछा गया: [एक लाइन]. वहाँ कम समय दीजिए।

4/ सारे प्रश्न, UPSC की उत्तर-कुंजी के साथ, मुफ़्त: {link}

दोबारा पढ़ने से नहीं, याद करने से याद रहता है।', notes = NULL WHERE id = 'd066-pyq-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 64 · PYQ Monday: संसद और राष्ट्रपति · Telegram', body = '📌 PYQ सोमवार: संसद और राष्ट्रपति

UPSC ने इस पर साल-दर-साल क्या पूछा, एक जगह। पहले ख़ुद हल कीजिए, फिर उत्तर-कुंजी देखिए।
[कार्ड की तस्वीरें]

मुफ़्त, बिना साइन-अप: {link}', notes = NULL WHERE id = 'd066-pyq-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 64 · PYQ Monday: संसद और राष्ट्रपति · Reel', body = 'संसद और राष्ट्रपति: UPSC ने साल-दर-साल क्या पूछा? 📌
सेव कर लीजिए, परीक्षा से पहले काम आएगा।

सारे प्रश्न उत्तर-कुंजी के साथ: बायो में लिंक
#UPSC #PYQ #UPSCHindi', notes = NULL WHERE id = 'd066-pyq-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 64 · Not alone: आपकी भाषा कमज़ोरी नहीं', body = 'आपकी भाषा कमज़ोरी नहीं
कुछ दिन मुश्किल होते हैं। यह उन्हीं दिनों के लिए है।

तैयारी अकेले होती है, पर आप अकेले नहीं हैं। 🤍
ऐसी और छोटी फ़िल्में: बायो में लिंक
#UPSC #UPSCHindi #NotAlone', notes = 'Files: https://aspiran.in/media/not-alone/24-your-language.hi.mp4 (English: https://aspiran.in/media/not-alone/24-your-language.en.mp4) (English title: Your language is not a weakness). Music only, no voice.' WHERE id = 'd066-notalone-your-language-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 65 · आज की चाय, 9 फ़रवरी · Reel', body = 'आज की चाय ☕ 9 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd067-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 65 · Today''s Chai, Tue 9 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd067-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 65 · आज की चाय, 9 फ़रवरी · Telegram', body = '☕ आज की चाय, 9 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd067-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 65 · आज की चाय, 9 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 9 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd067-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 65 · आज की चाय, 9 फ़रवरी · ShareChat', body = '☕ आज की चाय, 9 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd067-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 65 · आज की चाय, 9 फ़रवरी · Moj', body = 'आज की चाय ☕ 9 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd067-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 65 · आज की चाय, 9 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 9 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd067-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 65 · Explainer 231: The Fiscal Deficit, Explained · YouTube Short', body = 'शीर्षक: The Fiscal Deficit, Explained | आसान भाषा में, UPSC के लिए #shorts

विवरण:
60 सेकंड में बात। पूरा वीडियो, नोट्स और इससे जुड़े PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-23/231-fiscal-deficit.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd067-explainer-youtube' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 65 · Explainer 231: The Fiscal Deficit, Explained · Reel', body = 'The Fiscal Deficit, Explained: एक मिनट में, आसान भाषा में।
UPSC में यह कैसे पूछा जाता है, वीडियो के अंत में।

पूरा वीडियो: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-23/231-fiscal-deficit.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd067-explainer-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 65 · Explainer 231: The Fiscal Deficit, Explained · Moj', body = 'The Fiscal Deficit, Explained: एक मिनट में, आसान भाषा में 📚 UPSC के लिए।
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS #UPSCHindi', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-23/231-fiscal-deficit.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd067-explainer-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 65 · Explainer 231: The Fiscal Deficit, Explained · Josh', body = 'The Fiscal Deficit, Explained: एक मिनट में, UPSC के लिए 📚
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-23/231-fiscal-deficit.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd067-explainer-josh' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 65 · Explainer 231: The Fiscal Deficit, Explained · X', body = 'आज का एक्सप्लेनर: The Fiscal Deficit, Explained

पहले एक मिनट का वीडियो, फिर पूरा पेज: नोट्स और इससे जुड़े PYQs। मुफ़्त: {link}', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-23/231-fiscal-deficit.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd067-explainer-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 66 · आज की चाय, 10 फ़रवरी · Reel', body = 'आज की चाय ☕ 10 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd068-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 66 · Today''s Chai, Wed 10 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd068-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 66 · आज की चाय, 10 फ़रवरी · Telegram', body = '☕ आज की चाय, 10 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd068-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 66 · आज की चाय, 10 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 10 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd068-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 66 · आज की चाय, 10 फ़रवरी · ShareChat', body = '☕ आज की चाय, 10 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd068-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 66 · आज की चाय, 10 फ़रवरी · Moj', body = 'आज की चाय ☕ 10 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd068-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 66 · आज की चाय, 10 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 10 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd068-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 66 · Quora (English): how to remember याद है?', body = 'Search for: “How do I remember what I study for UPSC?”, “How to revise current affairs for UPSC”, “Is re-reading NCERTs enough?”. Pick questions with 1,000+ views and weak answers.

Answer:
Most of what we read is gone within a few days. Not because we''re careless: that''s how memory works. Re-reading feels like progress because the page looks familiar, but familiar isn''t the same as being able to recall it in an exam hall.

Two things fix it:
1. Recall, don''t re-read. Close the book and answer three questions on what you just read. The effort of pulling it out is what makes it stay.
2. Space it out. Ask again after a day, then three days, then a week. Each time the gap can grow.

Example with this week''s topic: [3 recall questions on the topic].

For current affairs: one short look each morning, three questions the next day, and a 10-question recap on Sunday.

If you want this done for you, in Hindi or English, it''s free here: {link}

(Disclosure: I''m part of the team behind Aspiran.)', notes = 'Answer as the Aspiran account. Keep the disclosure. One link, at the end.' WHERE id = 'd068-quora-quora-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 66 · Reddit r/UPSC: PYQ pattern, याद है?', body = 'Subreddit: r/UPSC (check the rules first; if self-promotion needs a mod''s OK, ask before posting). Flair: Prelims / Resources.

Title: What UPSC actually asked on “याद है?”, year by year (Prelims + Mains PYQs in one place)

Body:
I put every past question on this topic side by side to see the pattern. Short version:
- Asked most: [the part asked most, with years]
- Asked in Mains: [1-2 questions with years]
- Never asked so far: [one line]
- Trap that keeps coming back: [one line]

How I''d spend time on it: [2 lines]

Full list with UPSC''s answer keys, in English and Hindi (free, no sign-up): {link}

Disclosure: I''m on the team that makes Aspiran. Happy to take corrections on any of the above.', notes = 'Post as yourself on the Aspiran account. Reply to every comment for the first two hours. If a subreddit says no links, post without it.' WHERE id = 'd068-reddit-reddit-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 66 · याद है? (याद है?) · Telegram poll', body = '🤔 याद है?
पिछले हफ़्ते की ख़बरों और “याद है?” से 3 सवाल। पोल में जवाब दीजिए, बिना देखे।

पोल 1: [प्रश्न] (A/B/C/D)
पोल 2: [प्रश्न]
पोल 3: [प्रश्न]

सही उत्तर और कारण रात 9 बजे। और अभ्यास, मुफ़्त: {link}', notes = NULL WHERE id = 'd068-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 66 · याद है? (याद है?) · X poll', body = 'याद है? 🤔 (बिना गूगल किए)
[प्रश्न]

उत्तर और कारण रात 9 बजे, इसी थ्रेड में।
ऐसे और सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd068-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 66 · याद है? (याद है?) · WhatsApp status', body = 'याद है? 🤔
[प्रश्न, एक लाइन में]
जवाब मुझे भेजिए। सही उत्तर शाम को।

रोज़ के 3 सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd068-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 67 · आज की चाय, 11 फ़रवरी · Reel', body = 'आज की चाय ☕ 11 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd069-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 67 · Today''s Chai, Thu 11 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd069-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 67 · आज की चाय, 11 फ़रवरी · Telegram', body = '☕ आज की चाय, 11 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd069-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 67 · आज की चाय, 11 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 11 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd069-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 67 · आज की चाय, 11 फ़रवरी · ShareChat', body = '☕ आज की चाय, 11 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd069-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 67 · आज की चाय, 11 फ़रवरी · Moj', body = 'आज की चाय ☕ 11 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd069-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 67 · आज की चाय, 11 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 11 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd069-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 67 · Hindi Thursday: संसद और राष्ट्रपति · Instagram carousel', body = 'संसद और राष्ट्रपति: 8 स्लाइड में पूरी बात 📚
आख़िरी स्लाइड पर UPSC का एक पुराना प्रश्न है: कमेंट में जवाब दीजिए।

पूरा वीडियो YouTube पर, नोट्स: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = NULL WHERE id = 'd069-long-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 67 · Hindi Thursday: संसद और राष्ट्रपति · Pinterest pins', body = 'हर स्लाइड एक पिन (बोर्ड: विषय के हिसाब से)।
शीर्षक: संसद और राष्ट्रपति | UPSC रिवीज़न कार्ड (हिंदी)
विवरण: संसद और राष्ट्रपति की पूरी बात एक कार्ड में, UPSC PYQs के साथ। पूरा वीडियो और नोट्स: {link}', notes = NULL WHERE id = 'd069-long-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 68 · आज की चाय, 12 फ़रवरी · Reel', body = 'आज की चाय ☕ 12 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd070-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 68 · Today''s Chai, Fri 12 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd070-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 68 · आज की चाय, 12 फ़रवरी · Telegram', body = '☕ आज की चाय, 12 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd070-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 68 · आज की चाय, 12 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 12 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd070-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 68 · आज की चाय, 12 फ़रवरी · ShareChat', body = '☕ आज की चाय, 12 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd070-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 68 · आज की चाय, 12 फ़रवरी · Moj', body = 'आज की चाय ☕ 12 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd070-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 68 · आज की चाय, 12 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 12 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd070-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 68 · Quora (हिंदी): करंट अफ़ेयर्स कैसे याद रखें', body = 'खोजिए: “UPSC के लिए करंट अफ़ेयर्स कैसे पढ़ें”, “अख़बार पढ़ने में कितना समय दें”, “करंट अफ़ेयर्स याद नहीं रहते”.

जवाब:
करंट अफ़ेयर्स में दिक़्क़त पढ़ने की नहीं, याद रखने की है। रोज़ 2 घंटे अख़बार पढ़कर भी महीने के अंत में ज़्यादा कुछ हाथ नहीं आता।

जो काम करता है:
1. हर ख़बर को सिलेबस से जोड़िए: यह GS के किस हिस्से में बैठती है? नहीं बैठती, तो छोड़िए।
2. रोज़ बस 3 ख़बरें गहराई से, 20 ख़बरें सतह पर नहीं।
3. अगले दिन उन्हीं 3 पर ख़ुद से एक-एक सवाल। रविवार को पूरे हफ़्ते पर 10 सवाल।
4. महीने के अंत में नोट्स नहीं, सवाल दोहराइए।

इस हफ़्ते का उदाहरण: [इस हफ़्ते की एक ख़बर, और उस पर एक प्रश्न].

हम रोज़ सुबह 8 बजे यही करते हैं, हिंदी में, मुफ़्त: {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account and keep the disclosure. Change the example each week.' WHERE id = 'd070-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 68 · For teachers: Parliament and the President · X thread (English)', body = 'For teachers and coaching centres: your batch studied “Parliament and the President”. How much of it will they remember in a month? 🧵

1/ Most of what students read is gone within days. Not carelessness: that is how memory works. Re-reading feels like learning, but it isn''t.

2/ What works is recall, spaced out: close the book, answer, and come back after a day, a few days, a week.

3/ For “Parliament and the President” that means [3 questions a teacher can ask on day 1, day 3 and day 7].

4/ Doing this by hand for a whole batch is a lot of bookkeeping. Aspiran does it in Hindi and English, and the teacher sees which topics the batch is losing.

5/ We''re starting pilots with a few centres and libraries this term: {link}', notes = NULL WHERE id = 'd070-teachers-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 68 · For teachers: Parliament and the President · LinkedIn', body = 'Your students studied “Parliament and the President” last month. Ask them three questions on it today and see what is left.

Most of what we read fades within days. The fix is old and well tested: recall instead of re-reading, and spacing it out.

For a batch of 60, keeping track of who needs which question when is real work. Aspiran does that bookkeeping, in Hindi and English, and shows the teacher where the batch is slipping.

If you run a coaching centre or a study library and want to try it with one batch: {link}', notes = NULL WHERE id = 'd070-teachers-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 69 · आज की चाय, 13 फ़रवरी · Reel', body = 'आज की चाय ☕ 13 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd071-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 69 · Today''s Chai, Sat 13 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd071-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 69 · आज की चाय, 13 फ़रवरी · Telegram', body = '☕ आज की चाय, 13 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd071-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 69 · आज की चाय, 13 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 13 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd071-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 69 · आज की चाय, 13 फ़रवरी · ShareChat', body = '☕ आज की चाय, 13 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd071-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 69 · आज की चाय, 13 फ़रवरी · Moj', body = 'आज की चाय ☕ 13 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd071-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 69 · आज की चाय, 13 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 13 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd071-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 69 · हफ़्ते की चाय · WhatsApp forward', body = '☕ हफ़्ते की चाय
इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। रविवार को एक बार पलट लीजिए, सोमवार को याद रहेगा।
[10 कार्ड की तस्वीरें या PDF]

किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd071-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 69 · हफ़्ते की चाय · Telegram', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd071-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 69 · हफ़्ते की चाय · X', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। [4 कार्ड की तस्वीरें]

बाक़ी कार्ड और रोज़ की चाय, मुफ़्त: {link}', notes = NULL WHERE id = 'd071-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 69 · हफ़्ते की चाय · Facebook groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में।
[कार्ड]
रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
बाक़ी कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd071-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 69 · हफ़्ते की चाय · Telegram study groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड या PDF]
काम आए तो सेव कर लीजिए। रोज़ के कार्ड: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd071-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 69 · हफ़्ते की चाय · Pinterest', body = 'हर कार्ड एक पिन (बोर्ड: हफ़्ते की चाय)।
शीर्षक: हफ़्ते की चाय: UPSC करंट अफ़ेयर्स, [तारीख़] वाला हफ़्ता
विवरण: इस हफ़्ते की ख़बरें 10 कार्ड में, हिंदी में। रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd071-week-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 70 · आज की चाय, 14 फ़रवरी · Reel', body = 'आज की चाय ☕ 14 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd072-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 70 · Today''s Chai, Sun 14 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd072-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 70 · आज की चाय, 14 फ़रवरी · Telegram', body = '☕ आज की चाय, 14 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd072-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 70 · आज की चाय, 14 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 14 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd072-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 70 · आज की चाय, 14 फ़रवरी · ShareChat', body = '☕ आज की चाय, 14 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd072-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 70 · आज की चाय, 14 फ़रवरी · Moj', body = 'आज की चाय ☕ 14 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd072-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 70 · आज की चाय, 14 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 14 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd072-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 70 · रविवार क्विज़ · X', body = 'रविवार क्विज़ 📝 इस हफ़्ते की ख़बरें, 10 सवालों में।
कोई स्कोर नहीं दिखेगा, किसी से तुलना नहीं। बस देखिए क्या याद रहा।

ऐप में, मुफ़्त: {link}', notes = NULL WHERE id = 'd072-quiz-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 70 · रविवार क्विज़ · Telegram', body = '📝 रविवार क्विज़: इस हफ़्ते की ख़बरें, 10 सवाल।
बिना स्कोर, बिना रैंक। जो भूल गए, वह अगले हफ़्ते फिर पूछा जाएगा।

{link}', notes = NULL WHERE id = 'd072-quiz-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 71 · आज की चाय, 15 फ़रवरी · Reel', body = 'आज की चाय ☕ 15 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd073-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 71 · Today''s Chai, Mon 15 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd073-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 71 · आज की चाय, 15 फ़रवरी · Telegram', body = '☕ आज की चाय, 15 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd073-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 71 · आज की चाय, 15 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 15 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd073-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 71 · आज की चाय, 15 फ़रवरी · ShareChat', body = '☕ आज की चाय, 15 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd073-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 71 · आज की चाय, 15 फ़रवरी · Moj', body = 'आज की चाय ☕ 15 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd073-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 71 · आज की चाय, 15 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 15 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd073-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 71 · Quora (हिंदी): मंदिर स्थापत्य: नागर और द्रविड़', body = 'खोजिए: “UPSC के लिए मंदिर स्थापत्य: नागर और द्रविड़ कैसे तैयार करें” या “मंदिर स्थापत्य: नागर और द्रविड़ UPSC में कितना पूछा जाता है”. ऐसे सवाल चुनिए जिनके 1,000+ views हों और अच्छा जवाब न हो।

जवाब:
मंदिर स्थापत्य: नागर और द्रविड़ पर UPSC का पैटर्न साफ़ है, अगर पिछले वर्षों के प्रश्न साथ रखकर देखें।

1. पहले PYQs देखिए, किताब बाद में। [2-3 प्रश्न, साल के साथ]. इससे पता चलता है कि किस हिस्से पर कितना समय देना है।
2. जो बार-बार आया: [एक लाइन]. जो कभी नहीं आया: [एक लाइन].
3. पढ़ने के बाद दोबारा पढ़िए मत, ख़ुद से पूछिए। अगले दिन 3 सवाल, फिर 3 दिन बाद, फिर एक हफ़्ते बाद। यही चीज़ परीक्षा तक याद रखती है।
4. मेन्स के लिए: [एक प्रश्न] पर 150 शब्द लिखकर देखिए।

इस विषय के सारे PYQs उत्तर-कुंजी के साथ यहाँ एक जगह हैं (मुफ़्त): {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account, and keep the disclosure line. Fill the brackets from the PYQ Monday cards. One link only, at the end.' WHERE id = 'd073-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 71 · PYQ Monday: मंदिर स्थापत्य: नागर और द्रविड़ · X thread', body = 'UPSC ने “मंदिर स्थापत्य: नागर और द्रविड़” पर साल-दर-साल क्या पूछा? 🧵

1/ पिछले वर्षों के प्रश्न (PYQs) एक जगह, हिंदी में। पहले ख़ुद हल कीजिए, फिर उत्तर देखिए। [कार्ड 1-4 की तस्वीरें]

2/ पैटर्न: [कौन-सा हिस्सा बार-बार आया, जैसे ''अनुच्छेद 32 पर 5 बार'']

3/ जो कभी नहीं पूछा गया: [एक लाइन]. वहाँ कम समय दीजिए।

4/ सारे प्रश्न, UPSC की उत्तर-कुंजी के साथ, मुफ़्त: {link}

दोबारा पढ़ने से नहीं, याद करने से याद रहता है।', notes = NULL WHERE id = 'd073-pyq-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 71 · PYQ Monday: मंदिर स्थापत्य: नागर और द्रविड़ · Telegram', body = '📌 PYQ सोमवार: मंदिर स्थापत्य: नागर और द्रविड़

UPSC ने इस पर साल-दर-साल क्या पूछा, एक जगह। पहले ख़ुद हल कीजिए, फिर उत्तर-कुंजी देखिए।
[कार्ड की तस्वीरें]

मुफ़्त, बिना साइन-अप: {link}', notes = NULL WHERE id = 'd073-pyq-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 71 · PYQ Monday: मंदिर स्थापत्य: नागर और द्रविड़ · Reel', body = 'मंदिर स्थापत्य: नागर और द्रविड़: UPSC ने साल-दर-साल क्या पूछा? 📌
सेव कर लीजिए, परीक्षा से पहले काम आएगा।

सारे प्रश्न उत्तर-कुंजी के साथ: बायो में लिंक
#UPSC #PYQ #UPSCHindi', notes = NULL WHERE id = 'd073-pyq-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 72 · आज की चाय, 16 फ़रवरी · Reel', body = 'आज की चाय ☕ 16 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd074-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 72 · Today''s Chai, Tue 16 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd074-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 72 · आज की चाय, 16 फ़रवरी · Telegram', body = '☕ आज की चाय, 16 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd074-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 72 · आज की चाय, 16 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 16 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd074-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 72 · आज की चाय, 16 फ़रवरी · ShareChat', body = '☕ आज की चाय, 16 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd074-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 72 · आज की चाय, 16 फ़रवरी · Moj', body = 'आज की चाय ☕ 16 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd074-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 72 · आज की चाय, 16 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 16 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd074-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 72 · Explainer 251: How Fold Mountains Form · YouTube Short', body = 'शीर्षक: How Fold Mountains Form | आसान भाषा में, UPSC के लिए #shorts

विवरण:
60 सेकंड में बात। पूरा वीडियो, नोट्स और इससे जुड़े PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-25/251-fold-mountains.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd074-explainer-youtube' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 72 · Explainer 251: How Fold Mountains Form · Reel', body = 'How Fold Mountains Form: एक मिनट में, आसान भाषा में।
UPSC में यह कैसे पूछा जाता है, वीडियो के अंत में।

पूरा वीडियो: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-25/251-fold-mountains.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd074-explainer-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 72 · Explainer 251: How Fold Mountains Form · Moj', body = 'How Fold Mountains Form: एक मिनट में, आसान भाषा में 📚 UPSC के लिए।
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS #UPSCHindi', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-25/251-fold-mountains.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd074-explainer-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 72 · Explainer 251: How Fold Mountains Form · Josh', body = 'How Fold Mountains Form: एक मिनट में, UPSC के लिए 📚
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-25/251-fold-mountains.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd074-explainer-josh' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 72 · Explainer 251: How Fold Mountains Form · X', body = 'आज का एक्सप्लेनर: How Fold Mountains Form

पहले एक मिनट का वीडियो, फिर पूरा पेज: नोट्स और इससे जुड़े PYQs। मुफ़्त: {link}', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-25/251-fold-mountains.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd074-explainer-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 73 · आज की चाय, 17 फ़रवरी · Reel', body = 'आज की चाय ☕ 17 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd075-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 73 · Today''s Chai, Wed 17 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd075-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 73 · आज की चाय, 17 फ़रवरी · Telegram', body = '☕ आज की चाय, 17 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd075-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 73 · आज की चाय, 17 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 17 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd075-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 73 · आज की चाय, 17 फ़रवरी · ShareChat', body = '☕ आज की चाय, 17 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd075-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 73 · आज की चाय, 17 फ़रवरी · Moj', body = 'आज की चाय ☕ 17 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd075-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 73 · आज की चाय, 17 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 17 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd075-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 73 · Quora (English): how to remember याद है?', body = 'Search for: “How do I remember what I study for UPSC?”, “How to revise current affairs for UPSC”, “Is re-reading NCERTs enough?”. Pick questions with 1,000+ views and weak answers.

Answer:
Most of what we read is gone within a few days. Not because we''re careless: that''s how memory works. Re-reading feels like progress because the page looks familiar, but familiar isn''t the same as being able to recall it in an exam hall.

Two things fix it:
1. Recall, don''t re-read. Close the book and answer three questions on what you just read. The effort of pulling it out is what makes it stay.
2. Space it out. Ask again after a day, then three days, then a week. Each time the gap can grow.

Example with this week''s topic: [3 recall questions on the topic].

For current affairs: one short look each morning, three questions the next day, and a 10-question recap on Sunday.

If you want this done for you, in Hindi or English, it''s free here: {link}

(Disclosure: I''m part of the team behind Aspiran.)', notes = 'Answer as the Aspiran account. Keep the disclosure. One link, at the end.' WHERE id = 'd075-quora-quora-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 73 · Reddit r/UPSC: PYQ pattern, याद है?', body = 'Subreddit: r/UPSC (check the rules first; if self-promotion needs a mod''s OK, ask before posting). Flair: Prelims / Resources.

Title: What UPSC actually asked on “याद है?”, year by year (Prelims + Mains PYQs in one place)

Body:
I put every past question on this topic side by side to see the pattern. Short version:
- Asked most: [the part asked most, with years]
- Asked in Mains: [1-2 questions with years]
- Never asked so far: [one line]
- Trap that keeps coming back: [one line]

How I''d spend time on it: [2 lines]

Full list with UPSC''s answer keys, in English and Hindi (free, no sign-up): {link}

Disclosure: I''m on the team that makes Aspiran. Happy to take corrections on any of the above.', notes = 'Post as yourself on the Aspiran account. Reply to every comment for the first two hours. If a subreddit says no links, post without it.' WHERE id = 'd075-reddit-reddit-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 73 · याद है? (याद है?) · Telegram poll', body = '🤔 याद है?
पिछले हफ़्ते की ख़बरों और “याद है?” से 3 सवाल। पोल में जवाब दीजिए, बिना देखे।

पोल 1: [प्रश्न] (A/B/C/D)
पोल 2: [प्रश्न]
पोल 3: [प्रश्न]

सही उत्तर और कारण रात 9 बजे। और अभ्यास, मुफ़्त: {link}', notes = NULL WHERE id = 'd075-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 73 · याद है? (याद है?) · X poll', body = 'याद है? 🤔 (बिना गूगल किए)
[प्रश्न]

उत्तर और कारण रात 9 बजे, इसी थ्रेड में।
ऐसे और सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd075-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 73 · याद है? (याद है?) · WhatsApp status', body = 'याद है? 🤔
[प्रश्न, एक लाइन में]
जवाब मुझे भेजिए। सही उत्तर शाम को।

रोज़ के 3 सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd075-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 74 · आज की चाय, 18 फ़रवरी · Reel', body = 'आज की चाय ☕ 18 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd076-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 74 · Today''s Chai, Thu 18 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd076-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 74 · आज की चाय, 18 फ़रवरी · Telegram', body = '☕ आज की चाय, 18 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd076-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 74 · आज की चाय, 18 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 18 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd076-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 74 · आज की चाय, 18 फ़रवरी · ShareChat', body = '☕ आज की चाय, 18 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd076-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 74 · आज की चाय, 18 फ़रवरी · Moj', body = 'आज की चाय ☕ 18 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd076-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 74 · आज की चाय, 18 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 18 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd076-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 74 · Hindi Thursday: मंदिर स्थापत्य: नागर और द्रविड़ · Instagram carousel', body = 'मंदिर स्थापत्य: नागर और द्रविड़: 8 स्लाइड में पूरी बात 📚
आख़िरी स्लाइड पर UPSC का एक पुराना प्रश्न है: कमेंट में जवाब दीजिए।

पूरा वीडियो YouTube पर, नोट्स: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = NULL WHERE id = 'd076-long-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 74 · Hindi Thursday: मंदिर स्थापत्य: नागर और द्रविड़ · Pinterest pins', body = 'हर स्लाइड एक पिन (बोर्ड: विषय के हिसाब से)।
शीर्षक: मंदिर स्थापत्य: नागर और द्रविड़ | UPSC रिवीज़न कार्ड (हिंदी)
विवरण: मंदिर स्थापत्य: नागर और द्रविड़ की पूरी बात एक कार्ड में, UPSC PYQs के साथ। पूरा वीडियो और नोट्स: {link}', notes = NULL WHERE id = 'd076-long-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 75 · आज की चाय, 19 फ़रवरी · Reel', body = 'आज की चाय ☕ 19 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd077-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 75 · Today''s Chai, Fri 19 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd077-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 75 · आज की चाय, 19 फ़रवरी · Telegram', body = '☕ आज की चाय, 19 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd077-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 75 · आज की चाय, 19 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 19 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd077-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 75 · आज की चाय, 19 फ़रवरी · ShareChat', body = '☕ आज की चाय, 19 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd077-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 75 · आज की चाय, 19 फ़रवरी · Moj', body = 'आज की चाय ☕ 19 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd077-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 75 · आज की चाय, 19 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 19 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd077-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 75 · Quora (हिंदी): करंट अफ़ेयर्स कैसे याद रखें', body = 'खोजिए: “UPSC के लिए करंट अफ़ेयर्स कैसे पढ़ें”, “अख़बार पढ़ने में कितना समय दें”, “करंट अफ़ेयर्स याद नहीं रहते”.

जवाब:
करंट अफ़ेयर्स में दिक़्क़त पढ़ने की नहीं, याद रखने की है। रोज़ 2 घंटे अख़बार पढ़कर भी महीने के अंत में ज़्यादा कुछ हाथ नहीं आता।

जो काम करता है:
1. हर ख़बर को सिलेबस से जोड़िए: यह GS के किस हिस्से में बैठती है? नहीं बैठती, तो छोड़िए।
2. रोज़ बस 3 ख़बरें गहराई से, 20 ख़बरें सतह पर नहीं।
3. अगले दिन उन्हीं 3 पर ख़ुद से एक-एक सवाल। रविवार को पूरे हफ़्ते पर 10 सवाल।
4. महीने के अंत में नोट्स नहीं, सवाल दोहराइए।

इस हफ़्ते का उदाहरण: [इस हफ़्ते की एक ख़बर, और उस पर एक प्रश्न].

हम रोज़ सुबह 8 बजे यही करते हैं, हिंदी में, मुफ़्त: {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account and keep the disclosure. Change the example each week.' WHERE id = 'd077-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 75 · For teachers: Temple architecture: Nagara and Dravida · X thread (English)', body = 'For teachers and coaching centres: your batch studied “Temple architecture: Nagara and Dravida”. How much of it will they remember in a month? 🧵

1/ Most of what students read is gone within days. Not carelessness: that is how memory works. Re-reading feels like learning, but it isn''t.

2/ What works is recall, spaced out: close the book, answer, and come back after a day, a few days, a week.

3/ For “Temple architecture: Nagara and Dravida” that means [3 questions a teacher can ask on day 1, day 3 and day 7].

4/ Doing this by hand for a whole batch is a lot of bookkeeping. Aspiran does it in Hindi and English, and the teacher sees which topics the batch is losing.

5/ We''re starting pilots with a few centres and libraries this term: {link}', notes = NULL WHERE id = 'd077-teachers-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 75 · For teachers: Temple architecture: Nagara and Dravida · LinkedIn', body = 'Your students studied “Temple architecture: Nagara and Dravida” last month. Ask them three questions on it today and see what is left.

Most of what we read fades within days. The fix is old and well tested: recall instead of re-reading, and spacing it out.

For a batch of 60, keeping track of who needs which question when is real work. Aspiran does that bookkeeping, in Hindi and English, and shows the teacher where the batch is slipping.

If you run a coaching centre or a study library and want to try it with one batch: {link}', notes = NULL WHERE id = 'd077-teachers-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 76 · आज की चाय, 20 फ़रवरी · Reel', body = 'आज की चाय ☕ 20 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd078-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 76 · Today''s Chai, Sat 20 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd078-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 76 · आज की चाय, 20 फ़रवरी · Telegram', body = '☕ आज की चाय, 20 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd078-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 76 · आज की चाय, 20 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 20 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd078-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 76 · आज की चाय, 20 फ़रवरी · ShareChat', body = '☕ आज की चाय, 20 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd078-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 76 · आज की चाय, 20 फ़रवरी · Moj', body = 'आज की चाय ☕ 20 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd078-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 76 · आज की चाय, 20 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 20 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd078-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 76 · हफ़्ते की चाय · WhatsApp forward', body = '☕ हफ़्ते की चाय
इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। रविवार को एक बार पलट लीजिए, सोमवार को याद रहेगा।
[10 कार्ड की तस्वीरें या PDF]

किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd078-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 76 · हफ़्ते की चाय · Telegram', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd078-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 76 · हफ़्ते की चाय · X', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। [4 कार्ड की तस्वीरें]

बाक़ी कार्ड और रोज़ की चाय, मुफ़्त: {link}', notes = NULL WHERE id = 'd078-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 76 · हफ़्ते की चाय · Facebook groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में।
[कार्ड]
रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
बाक़ी कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd078-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 76 · हफ़्ते की चाय · Telegram study groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड या PDF]
काम आए तो सेव कर लीजिए। रोज़ के कार्ड: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd078-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 76 · हफ़्ते की चाय · Pinterest', body = 'हर कार्ड एक पिन (बोर्ड: हफ़्ते की चाय)।
शीर्षक: हफ़्ते की चाय: UPSC करंट अफ़ेयर्स, [तारीख़] वाला हफ़्ता
विवरण: इस हफ़्ते की ख़बरें 10 कार्ड में, हिंदी में। रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd078-week-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 77 · आज की चाय, 21 फ़रवरी · Reel', body = 'आज की चाय ☕ 21 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd079-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 77 · Today''s Chai, Sun 21 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd079-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 77 · आज की चाय, 21 फ़रवरी · Telegram', body = '☕ आज की चाय, 21 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd079-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 77 · आज की चाय, 21 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 21 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd079-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 77 · आज की चाय, 21 फ़रवरी · ShareChat', body = '☕ आज की चाय, 21 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd079-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 77 · आज की चाय, 21 फ़रवरी · Moj', body = 'आज की चाय ☕ 21 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd079-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 77 · आज की चाय, 21 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 21 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd079-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 77 · रविवार क्विज़ · X', body = 'रविवार क्विज़ 📝 इस हफ़्ते की ख़बरें, 10 सवालों में।
कोई स्कोर नहीं दिखेगा, किसी से तुलना नहीं। बस देखिए क्या याद रहा।

ऐप में, मुफ़्त: {link}', notes = NULL WHERE id = 'd079-quiz-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 77 · रविवार क्विज़ · Telegram', body = '📝 रविवार क्विज़: इस हफ़्ते की ख़बरें, 10 सवाल।
बिना स्कोर, बिना रैंक। जो भूल गए, वह अगले हफ़्ते फिर पूछा जाएगा।

{link}', notes = NULL WHERE id = 'd079-quiz-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 78 · आज की चाय, 22 फ़रवरी · Reel', body = 'आज की चाय ☕ 22 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd080-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 78 · Today''s Chai, Mon 22 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd080-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 78 · आज की चाय, 22 फ़रवरी · Telegram', body = '☕ आज की चाय, 22 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd080-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 78 · आज की चाय, 22 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 22 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd080-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 78 · आज की चाय, 22 फ़रवरी · ShareChat', body = '☕ आज की चाय, 22 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd080-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 78 · आज की चाय, 22 फ़रवरी · Moj', body = 'आज की चाय ☕ 22 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd080-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 78 · आज की चाय, 22 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 22 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd080-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 78 · Quora (हिंदी): ख़बरों में विज्ञान: mRNA, CRISPR, AMR', body = 'खोजिए: “UPSC के लिए ख़बरों में विज्ञान: mRNA, CRISPR, AMR कैसे तैयार करें” या “ख़बरों में विज्ञान: mRNA, CRISPR, AMR UPSC में कितना पूछा जाता है”. ऐसे सवाल चुनिए जिनके 1,000+ views हों और अच्छा जवाब न हो।

जवाब:
ख़बरों में विज्ञान: mRNA, CRISPR, AMR पर UPSC का पैटर्न साफ़ है, अगर पिछले वर्षों के प्रश्न साथ रखकर देखें।

1. पहले PYQs देखिए, किताब बाद में। [2-3 प्रश्न, साल के साथ]. इससे पता चलता है कि किस हिस्से पर कितना समय देना है।
2. जो बार-बार आया: [एक लाइन]. जो कभी नहीं आया: [एक लाइन].
3. पढ़ने के बाद दोबारा पढ़िए मत, ख़ुद से पूछिए। अगले दिन 3 सवाल, फिर 3 दिन बाद, फिर एक हफ़्ते बाद। यही चीज़ परीक्षा तक याद रखती है।
4. मेन्स के लिए: [एक प्रश्न] पर 150 शब्द लिखकर देखिए।

इस विषय के सारे PYQs उत्तर-कुंजी के साथ यहाँ एक जगह हैं (मुफ़्त): {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account, and keep the disclosure line. Fill the brackets from the PYQ Monday cards. One link only, at the end.' WHERE id = 'd080-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 78 · PYQ Monday: ख़बरों में विज्ञान: mRNA, CRISPR, AMR · X thread', body = 'UPSC ने “ख़बरों में विज्ञान: mRNA, CRISPR, AMR” पर साल-दर-साल क्या पूछा? 🧵

1/ पिछले वर्षों के प्रश्न (PYQs) एक जगह, हिंदी में। पहले ख़ुद हल कीजिए, फिर उत्तर देखिए। [कार्ड 1-4 की तस्वीरें]

2/ पैटर्न: [कौन-सा हिस्सा बार-बार आया, जैसे ''अनुच्छेद 32 पर 5 बार'']

3/ जो कभी नहीं पूछा गया: [एक लाइन]. वहाँ कम समय दीजिए।

4/ सारे प्रश्न, UPSC की उत्तर-कुंजी के साथ, मुफ़्त: {link}

दोबारा पढ़ने से नहीं, याद करने से याद रहता है।', notes = NULL WHERE id = 'd080-pyq-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 78 · PYQ Monday: ख़बरों में विज्ञान: mRNA, CRISPR, AMR · Telegram', body = '📌 PYQ सोमवार: ख़बरों में विज्ञान: mRNA, CRISPR, AMR

UPSC ने इस पर साल-दर-साल क्या पूछा, एक जगह। पहले ख़ुद हल कीजिए, फिर उत्तर-कुंजी देखिए।
[कार्ड की तस्वीरें]

मुफ़्त, बिना साइन-अप: {link}', notes = NULL WHERE id = 'd080-pyq-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 78 · PYQ Monday: ख़बरों में विज्ञान: mRNA, CRISPR, AMR · Reel', body = 'ख़बरों में विज्ञान: mRNA, CRISPR, AMR: UPSC ने साल-दर-साल क्या पूछा? 📌
सेव कर लीजिए, परीक्षा से पहले काम आएगा।

सारे प्रश्न उत्तर-कुंजी के साथ: बायो में लिंक
#UPSC #PYQ #UPSCHindi', notes = NULL WHERE id = 'd080-pyq-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 79 · आज की चाय, 23 फ़रवरी · Reel', body = 'आज की चाय ☕ 23 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd081-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 79 · Today''s Chai, Tue 23 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd081-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 79 · आज की चाय, 23 फ़रवरी · Telegram', body = '☕ आज की चाय, 23 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd081-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 79 · आज की चाय, 23 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 23 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd081-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 79 · आज की चाय, 23 फ़रवरी · ShareChat', body = '☕ आज की चाय, 23 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd081-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 79 · आज की चाय, 23 फ़रवरी · Moj', body = 'आज की चाय ☕ 23 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd081-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 79 · आज की चाय, 23 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 23 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd081-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 79 · Explainer 267: CRISPR: Editing Genes · YouTube Short', body = 'शीर्षक: CRISPR: Editing Genes | आसान भाषा में, UPSC के लिए #shorts

विवरण:
60 सेकंड में बात। पूरा वीडियो, नोट्स और इससे जुड़े PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-26/267-crispr.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd081-explainer-youtube' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 79 · Explainer 267: CRISPR: Editing Genes · Reel', body = 'CRISPR: Editing Genes: एक मिनट में, आसान भाषा में।
UPSC में यह कैसे पूछा जाता है, वीडियो के अंत में।

पूरा वीडियो: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-26/267-crispr.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd081-explainer-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 79 · Explainer 267: CRISPR: Editing Genes · Moj', body = 'CRISPR: Editing Genes: एक मिनट में, आसान भाषा में 📚 UPSC के लिए।
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS #UPSCHindi', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-26/267-crispr.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd081-explainer-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 79 · Explainer 267: CRISPR: Editing Genes · Josh', body = 'CRISPR: Editing Genes: एक मिनट में, UPSC के लिए 📚
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-26/267-crispr.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd081-explainer-josh' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 79 · Explainer 267: CRISPR: Editing Genes · X', body = 'आज का एक्सप्लेनर: CRISPR: Editing Genes

पहले एक मिनट का वीडियो, फिर पूरा पेज: नोट्स और इससे जुड़े PYQs। मुफ़्त: {link}', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-26/267-crispr.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd081-explainer-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 80 · आज की चाय, 24 फ़रवरी · Reel', body = 'आज की चाय ☕ 24 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd082-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 80 · Today''s Chai, Wed 24 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd082-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 80 · आज की चाय, 24 फ़रवरी · Telegram', body = '☕ आज की चाय, 24 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd082-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 80 · आज की चाय, 24 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 24 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd082-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 80 · आज की चाय, 24 फ़रवरी · ShareChat', body = '☕ आज की चाय, 24 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd082-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 80 · आज की चाय, 24 फ़रवरी · Moj', body = 'आज की चाय ☕ 24 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd082-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 80 · आज की चाय, 24 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 24 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd082-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 80 · Quora (English): how to remember याद है?', body = 'Search for: “How do I remember what I study for UPSC?”, “How to revise current affairs for UPSC”, “Is re-reading NCERTs enough?”. Pick questions with 1,000+ views and weak answers.

Answer:
Most of what we read is gone within a few days. Not because we''re careless: that''s how memory works. Re-reading feels like progress because the page looks familiar, but familiar isn''t the same as being able to recall it in an exam hall.

Two things fix it:
1. Recall, don''t re-read. Close the book and answer three questions on what you just read. The effort of pulling it out is what makes it stay.
2. Space it out. Ask again after a day, then three days, then a week. Each time the gap can grow.

Example with this week''s topic: [3 recall questions on the topic].

For current affairs: one short look each morning, three questions the next day, and a 10-question recap on Sunday.

If you want this done for you, in Hindi or English, it''s free here: {link}

(Disclosure: I''m part of the team behind Aspiran.)', notes = 'Answer as the Aspiran account. Keep the disclosure. One link, at the end.' WHERE id = 'd082-quora-quora-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 80 · Reddit r/UPSC: PYQ pattern, याद है?', body = 'Subreddit: r/UPSC (check the rules first; if self-promotion needs a mod''s OK, ask before posting). Flair: Prelims / Resources.

Title: What UPSC actually asked on “याद है?”, year by year (Prelims + Mains PYQs in one place)

Body:
I put every past question on this topic side by side to see the pattern. Short version:
- Asked most: [the part asked most, with years]
- Asked in Mains: [1-2 questions with years]
- Never asked so far: [one line]
- Trap that keeps coming back: [one line]

How I''d spend time on it: [2 lines]

Full list with UPSC''s answer keys, in English and Hindi (free, no sign-up): {link}

Disclosure: I''m on the team that makes Aspiran. Happy to take corrections on any of the above.', notes = 'Post as yourself on the Aspiran account. Reply to every comment for the first two hours. If a subreddit says no links, post without it.' WHERE id = 'd082-reddit-reddit-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 80 · याद है? (याद है?) · Telegram poll', body = '🤔 याद है?
पिछले हफ़्ते की ख़बरों और “याद है?” से 3 सवाल। पोल में जवाब दीजिए, बिना देखे।

पोल 1: [प्रश्न] (A/B/C/D)
पोल 2: [प्रश्न]
पोल 3: [प्रश्न]

सही उत्तर और कारण रात 9 बजे। और अभ्यास, मुफ़्त: {link}', notes = NULL WHERE id = 'd082-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 80 · याद है? (याद है?) · X poll', body = 'याद है? 🤔 (बिना गूगल किए)
[प्रश्न]

उत्तर और कारण रात 9 बजे, इसी थ्रेड में।
ऐसे और सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd082-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 80 · याद है? (याद है?) · WhatsApp status', body = 'याद है? 🤔
[प्रश्न, एक लाइन में]
जवाब मुझे भेजिए। सही उत्तर शाम को।

रोज़ के 3 सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd082-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 81 · आज की चाय, 25 फ़रवरी · Reel', body = 'आज की चाय ☕ 25 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd083-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 81 · Today''s Chai, Thu 25 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd083-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 81 · आज की चाय, 25 फ़रवरी · Telegram', body = '☕ आज की चाय, 25 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd083-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 81 · आज की चाय, 25 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 25 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd083-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 81 · आज की चाय, 25 फ़रवरी · ShareChat', body = '☕ आज की चाय, 25 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd083-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 81 · आज की चाय, 25 फ़रवरी · Moj', body = 'आज की चाय ☕ 25 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd083-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 81 · आज की चाय, 25 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 25 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd083-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 81 · Hindi Thursday: ख़बरों में विज्ञान: mRNA, CRISPR, AMR · Instagram carousel', body = 'ख़बरों में विज्ञान: mRNA, CRISPR, AMR: 8 स्लाइड में पूरी बात 📚
आख़िरी स्लाइड पर UPSC का एक पुराना प्रश्न है: कमेंट में जवाब दीजिए।

पूरा वीडियो YouTube पर, नोट्स: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = NULL WHERE id = 'd083-long-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 81 · Hindi Thursday: ख़बरों में विज्ञान: mRNA, CRISPR, AMR · Pinterest pins', body = 'हर स्लाइड एक पिन (बोर्ड: विषय के हिसाब से)।
शीर्षक: ख़बरों में विज्ञान: mRNA, CRISPR, AMR | UPSC रिवीज़न कार्ड (हिंदी)
विवरण: ख़बरों में विज्ञान: mRNA, CRISPR, AMR की पूरी बात एक कार्ड में, UPSC PYQs के साथ। पूरा वीडियो और नोट्स: {link}', notes = NULL WHERE id = 'd083-long-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 82 · आज की चाय, 26 फ़रवरी · Reel', body = 'आज की चाय ☕ 26 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd084-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 82 · Today''s Chai, Fri 26 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd084-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 82 · आज की चाय, 26 फ़रवरी · Telegram', body = '☕ आज की चाय, 26 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd084-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 82 · आज की चाय, 26 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 26 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd084-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 82 · आज की चाय, 26 फ़रवरी · ShareChat', body = '☕ आज की चाय, 26 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd084-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 82 · आज की चाय, 26 फ़रवरी · Moj', body = 'आज की चाय ☕ 26 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd084-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 82 · आज की चाय, 26 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 26 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd084-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 82 · Quora (हिंदी): करंट अफ़ेयर्स कैसे याद रखें', body = 'खोजिए: “UPSC के लिए करंट अफ़ेयर्स कैसे पढ़ें”, “अख़बार पढ़ने में कितना समय दें”, “करंट अफ़ेयर्स याद नहीं रहते”.

जवाब:
करंट अफ़ेयर्स में दिक़्क़त पढ़ने की नहीं, याद रखने की है। रोज़ 2 घंटे अख़बार पढ़कर भी महीने के अंत में ज़्यादा कुछ हाथ नहीं आता।

जो काम करता है:
1. हर ख़बर को सिलेबस से जोड़िए: यह GS के किस हिस्से में बैठती है? नहीं बैठती, तो छोड़िए।
2. रोज़ बस 3 ख़बरें गहराई से, 20 ख़बरें सतह पर नहीं।
3. अगले दिन उन्हीं 3 पर ख़ुद से एक-एक सवाल। रविवार को पूरे हफ़्ते पर 10 सवाल।
4. महीने के अंत में नोट्स नहीं, सवाल दोहराइए।

इस हफ़्ते का उदाहरण: [इस हफ़्ते की एक ख़बर, और उस पर एक प्रश्न].

हम रोज़ सुबह 8 बजे यही करते हैं, हिंदी में, मुफ़्त: {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account and keep the disclosure. Change the example each week.' WHERE id = 'd084-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 82 · For teachers: Science in the news: mRNA, CRISPR, AMR · X thread (English)', body = 'For teachers and coaching centres: your batch studied “Science in the news: mRNA, CRISPR, AMR”. How much of it will they remember in a month? 🧵

1/ Most of what students read is gone within days. Not carelessness: that is how memory works. Re-reading feels like learning, but it isn''t.

2/ What works is recall, spaced out: close the book, answer, and come back after a day, a few days, a week.

3/ For “Science in the news: mRNA, CRISPR, AMR” that means [3 questions a teacher can ask on day 1, day 3 and day 7].

4/ Doing this by hand for a whole batch is a lot of bookkeeping. Aspiran does it in Hindi and English, and the teacher sees which topics the batch is losing.

5/ We''re starting pilots with a few centres and libraries this term: {link}', notes = NULL WHERE id = 'd084-teachers-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 82 · For teachers: Science in the news: mRNA, CRISPR, AMR · LinkedIn', body = 'Your students studied “Science in the news: mRNA, CRISPR, AMR” last month. Ask them three questions on it today and see what is left.

Most of what we read fades within days. The fix is old and well tested: recall instead of re-reading, and spacing it out.

For a batch of 60, keeping track of who needs which question when is real work. Aspiran does that bookkeeping, in Hindi and English, and shows the teacher where the batch is slipping.

If you run a coaching centre or a study library and want to try it with one batch: {link}', notes = NULL WHERE id = 'd084-teachers-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 83 · आज की चाय, 27 फ़रवरी · Reel', body = 'आज की चाय ☕ 27 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd085-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 83 · Today''s Chai, Sat 27 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd085-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 83 · आज की चाय, 27 फ़रवरी · Telegram', body = '☕ आज की चाय, 27 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd085-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 83 · आज की चाय, 27 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 27 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd085-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 83 · आज की चाय, 27 फ़रवरी · ShareChat', body = '☕ आज की चाय, 27 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd085-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 83 · आज की चाय, 27 फ़रवरी · Moj', body = 'आज की चाय ☕ 27 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd085-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 83 · आज की चाय, 27 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 27 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd085-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 83 · हफ़्ते की चाय · WhatsApp forward', body = '☕ हफ़्ते की चाय
इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। रविवार को एक बार पलट लीजिए, सोमवार को याद रहेगा।
[10 कार्ड की तस्वीरें या PDF]

किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd085-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 83 · हफ़्ते की चाय · Telegram', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd085-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 83 · हफ़्ते की चाय · X', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। [4 कार्ड की तस्वीरें]

बाक़ी कार्ड और रोज़ की चाय, मुफ़्त: {link}', notes = NULL WHERE id = 'd085-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 83 · हफ़्ते की चाय · Facebook groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में।
[कार्ड]
रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
बाक़ी कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd085-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 83 · हफ़्ते की चाय · Telegram study groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड या PDF]
काम आए तो सेव कर लीजिए। रोज़ के कार्ड: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd085-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 83 · हफ़्ते की चाय · Pinterest', body = 'हर कार्ड एक पिन (बोर्ड: हफ़्ते की चाय)।
शीर्षक: हफ़्ते की चाय: UPSC करंट अफ़ेयर्स, [तारीख़] वाला हफ़्ता
विवरण: इस हफ़्ते की ख़बरें 10 कार्ड में, हिंदी में। रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd085-week-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 84 · आज की चाय, 28 फ़रवरी · Reel', body = 'आज की चाय ☕ 28 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd086-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 84 · Today''s Chai, Sun 28 Feb · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd086-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 84 · आज की चाय, 28 फ़रवरी · Telegram', body = '☕ आज की चाय, 28 फ़रवरी
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd086-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 84 · आज की चाय, 28 फ़रवरी · WhatsApp Channel', body = '☕ आज की चाय, 28 फ़रवरी
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd086-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 84 · आज की चाय, 28 फ़रवरी · ShareChat', body = '☕ आज की चाय, 28 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd086-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 84 · आज की चाय, 28 फ़रवरी · Moj', body = 'आज की चाय ☕ 28 फ़रवरी · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd086-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 84 · आज की चाय, 28 फ़रवरी · Facebook Reel', body = '☕ आज की चाय, 28 फ़रवरी
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd086-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 84 · रविवार क्विज़ · X', body = 'रविवार क्विज़ 📝 इस हफ़्ते की ख़बरें, 10 सवालों में।
कोई स्कोर नहीं दिखेगा, किसी से तुलना नहीं। बस देखिए क्या याद रहा।

ऐप में, मुफ़्त: {link}', notes = NULL WHERE id = 'd086-quiz-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 84 · रविवार क्विज़ · Telegram', body = '📝 रविवार क्विज़: इस हफ़्ते की ख़बरें, 10 सवाल।
बिना स्कोर, बिना रैंक। जो भूल गए, वह अगले हफ़्ते फिर पूछा जाएगा।

{link}', notes = NULL WHERE id = 'd086-quiz-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 85 · आज की चाय, 1 मार्च · Reel', body = 'आज की चाय ☕ 1 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd087-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 85 · Today''s Chai, Mon 1 Mar · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd087-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 85 · आज की चाय, 1 मार्च · Telegram', body = '☕ आज की चाय, 1 मार्च
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd087-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 85 · आज की चाय, 1 मार्च · WhatsApp Channel', body = '☕ आज की चाय, 1 मार्च
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd087-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 85 · आज की चाय, 1 मार्च · ShareChat', body = '☕ आज की चाय, 1 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd087-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 85 · आज की चाय, 1 मार्च · Moj', body = 'आज की चाय ☕ 1 मार्च · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd087-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 85 · आज की चाय, 1 मार्च · Facebook Reel', body = '☕ आज की चाय, 1 मार्च
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd087-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 85 · Quora (हिंदी): GDP और चालू खाता', body = 'खोजिए: “UPSC के लिए GDP और चालू खाता कैसे तैयार करें” या “GDP और चालू खाता UPSC में कितना पूछा जाता है”. ऐसे सवाल चुनिए जिनके 1,000+ views हों और अच्छा जवाब न हो।

जवाब:
GDP और चालू खाता पर UPSC का पैटर्न साफ़ है, अगर पिछले वर्षों के प्रश्न साथ रखकर देखें।

1. पहले PYQs देखिए, किताब बाद में। [2-3 प्रश्न, साल के साथ]. इससे पता चलता है कि किस हिस्से पर कितना समय देना है।
2. जो बार-बार आया: [एक लाइन]. जो कभी नहीं आया: [एक लाइन].
3. पढ़ने के बाद दोबारा पढ़िए मत, ख़ुद से पूछिए। अगले दिन 3 सवाल, फिर 3 दिन बाद, फिर एक हफ़्ते बाद। यही चीज़ परीक्षा तक याद रखती है।
4. मेन्स के लिए: [एक प्रश्न] पर 150 शब्द लिखकर देखिए।

इस विषय के सारे PYQs उत्तर-कुंजी के साथ यहाँ एक जगह हैं (मुफ़्त): {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account, and keep the disclosure line. Fill the brackets from the PYQ Monday cards. One link only, at the end.' WHERE id = 'd087-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 85 · PYQ Monday: GDP और चालू खाता · X thread', body = 'UPSC ने “GDP और चालू खाता” पर साल-दर-साल क्या पूछा? 🧵

1/ पिछले वर्षों के प्रश्न (PYQs) एक जगह, हिंदी में। पहले ख़ुद हल कीजिए, फिर उत्तर देखिए। [कार्ड 1-4 की तस्वीरें]

2/ पैटर्न: [कौन-सा हिस्सा बार-बार आया, जैसे ''अनुच्छेद 32 पर 5 बार'']

3/ जो कभी नहीं पूछा गया: [एक लाइन]. वहाँ कम समय दीजिए।

4/ सारे प्रश्न, UPSC की उत्तर-कुंजी के साथ, मुफ़्त: {link}

दोबारा पढ़ने से नहीं, याद करने से याद रहता है।', notes = NULL WHERE id = 'd087-pyq-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 85 · PYQ Monday: GDP और चालू खाता · Telegram', body = '📌 PYQ सोमवार: GDP और चालू खाता

UPSC ने इस पर साल-दर-साल क्या पूछा, एक जगह। पहले ख़ुद हल कीजिए, फिर उत्तर-कुंजी देखिए।
[कार्ड की तस्वीरें]

मुफ़्त, बिना साइन-अप: {link}', notes = NULL WHERE id = 'd087-pyq-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 85 · PYQ Monday: GDP और चालू खाता · Reel', body = 'GDP और चालू खाता: UPSC ने साल-दर-साल क्या पूछा? 📌
सेव कर लीजिए, परीक्षा से पहले काम आएगा।

सारे प्रश्न उत्तर-कुंजी के साथ: बायो में लिंक
#UPSC #PYQ #UPSCHindi', notes = NULL WHERE id = 'd087-pyq-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 86 · आज की चाय, 2 मार्च · Reel', body = 'आज की चाय ☕ 2 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd088-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 86 · Today''s Chai, Tue 2 Mar · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd088-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 86 · आज की चाय, 2 मार्च · Telegram', body = '☕ आज की चाय, 2 मार्च
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd088-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 86 · आज की चाय, 2 मार्च · WhatsApp Channel', body = '☕ आज की चाय, 2 मार्च
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd088-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 86 · आज की चाय, 2 मार्च · ShareChat', body = '☕ आज की चाय, 2 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd088-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 86 · आज की चाय, 2 मार्च · Moj', body = 'आज की चाय ☕ 2 मार्च · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd088-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 86 · आज की चाय, 2 मार्च · Facebook Reel', body = '☕ आज की चाय, 2 मार्च
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd088-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 86 · Explainer 204: El Niño and India''s Rain · YouTube Short', body = 'शीर्षक: El Niño and India''s Rain | आसान भाषा में, UPSC के लिए #shorts

विवरण:
60 सेकंड में बात। पूरा वीडियो, नोट्स और इससे जुड़े PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/204-el-nino-india-rain.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd088-explainer-youtube' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 86 · Explainer 204: El Niño and India''s Rain · Reel', body = 'El Niño and India''s Rain: एक मिनट में, आसान भाषा में।
UPSC में यह कैसे पूछा जाता है, वीडियो के अंत में।

पूरा वीडियो: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/204-el-nino-india-rain.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd088-explainer-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 86 · Explainer 204: El Niño and India''s Rain · Moj', body = 'El Niño and India''s Rain: एक मिनट में, आसान भाषा में 📚 UPSC के लिए।
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS #UPSCHindi', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/204-el-nino-india-rain.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd088-explainer-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 86 · Explainer 204: El Niño and India''s Rain · Josh', body = 'El Niño and India''s Rain: एक मिनट में, UPSC के लिए 📚
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/204-el-nino-india-rain.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd088-explainer-josh' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 86 · Explainer 204: El Niño and India''s Rain · X', body = 'आज का एक्सप्लेनर: El Niño and India''s Rain

पहले एक मिनट का वीडियो, फिर पूरा पेज: नोट्स और इससे जुड़े PYQs। मुफ़्त: {link}', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-20/204-el-nino-india-rain.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd088-explainer-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 87 · आज की चाय, 3 मार्च · Reel', body = 'आज की चाय ☕ 3 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd089-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 87 · Today''s Chai, Wed 3 Mar · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd089-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 87 · आज की चाय, 3 मार्च · Telegram', body = '☕ आज की चाय, 3 मार्च
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd089-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 87 · आज की चाय, 3 मार्च · WhatsApp Channel', body = '☕ आज की चाय, 3 मार्च
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd089-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 87 · आज की चाय, 3 मार्च · ShareChat', body = '☕ आज की चाय, 3 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd089-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 87 · आज की चाय, 3 मार्च · Moj', body = 'आज की चाय ☕ 3 मार्च · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd089-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 87 · आज की चाय, 3 मार्च · Facebook Reel', body = '☕ आज की चाय, 3 मार्च
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd089-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 87 · Quora (English): how to remember याद है?', body = 'Search for: “How do I remember what I study for UPSC?”, “How to revise current affairs for UPSC”, “Is re-reading NCERTs enough?”. Pick questions with 1,000+ views and weak answers.

Answer:
Most of what we read is gone within a few days. Not because we''re careless: that''s how memory works. Re-reading feels like progress because the page looks familiar, but familiar isn''t the same as being able to recall it in an exam hall.

Two things fix it:
1. Recall, don''t re-read. Close the book and answer three questions on what you just read. The effort of pulling it out is what makes it stay.
2. Space it out. Ask again after a day, then three days, then a week. Each time the gap can grow.

Example with this week''s topic: [3 recall questions on the topic].

For current affairs: one short look each morning, three questions the next day, and a 10-question recap on Sunday.

If you want this done for you, in Hindi or English, it''s free here: {link}

(Disclosure: I''m part of the team behind Aspiran.)', notes = 'Answer as the Aspiran account. Keep the disclosure. One link, at the end.' WHERE id = 'd089-quora-quora-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 87 · Reddit r/UPSC: PYQ pattern, याद है?', body = 'Subreddit: r/UPSC (check the rules first; if self-promotion needs a mod''s OK, ask before posting). Flair: Prelims / Resources.

Title: What UPSC actually asked on “याद है?”, year by year (Prelims + Mains PYQs in one place)

Body:
I put every past question on this topic side by side to see the pattern. Short version:
- Asked most: [the part asked most, with years]
- Asked in Mains: [1-2 questions with years]
- Never asked so far: [one line]
- Trap that keeps coming back: [one line]

How I''d spend time on it: [2 lines]

Full list with UPSC''s answer keys, in English and Hindi (free, no sign-up): {link}

Disclosure: I''m on the team that makes Aspiran. Happy to take corrections on any of the above.', notes = 'Post as yourself on the Aspiran account. Reply to every comment for the first two hours. If a subreddit says no links, post without it.' WHERE id = 'd089-reddit-reddit-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 87 · याद है? (याद है?) · Telegram poll', body = '🤔 याद है?
पिछले हफ़्ते की ख़बरों और “याद है?” से 3 सवाल। पोल में जवाब दीजिए, बिना देखे।

पोल 1: [प्रश्न] (A/B/C/D)
पोल 2: [प्रश्न]
पोल 3: [प्रश्न]

सही उत्तर और कारण रात 9 बजे। और अभ्यास, मुफ़्त: {link}', notes = NULL WHERE id = 'd089-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 87 · याद है? (याद है?) · X poll', body = 'याद है? 🤔 (बिना गूगल किए)
[प्रश्न]

उत्तर और कारण रात 9 बजे, इसी थ्रेड में।
ऐसे और सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd089-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 87 · याद है? (याद है?) · WhatsApp status', body = 'याद है? 🤔
[प्रश्न, एक लाइन में]
जवाब मुझे भेजिए। सही उत्तर शाम को।

रोज़ के 3 सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd089-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 88 · आज की चाय, 4 मार्च · Reel', body = 'आज की चाय ☕ 4 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd090-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 88 · Today''s Chai, Thu 4 Mar · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd090-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 88 · आज की चाय, 4 मार्च · Telegram', body = '☕ आज की चाय, 4 मार्च
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd090-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 88 · आज की चाय, 4 मार्च · WhatsApp Channel', body = '☕ आज की चाय, 4 मार्च
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd090-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 88 · आज की चाय, 4 मार्च · ShareChat', body = '☕ आज की चाय, 4 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd090-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 88 · आज की चाय, 4 मार्च · Moj', body = 'आज की चाय ☕ 4 मार्च · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd090-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 88 · आज की चाय, 4 मार्च · Facebook Reel', body = '☕ आज की चाय, 4 मार्च
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd090-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 88 · Hindi Thursday: GDP और चालू खाता · Instagram carousel', body = 'GDP और चालू खाता: 8 स्लाइड में पूरी बात 📚
आख़िरी स्लाइड पर UPSC का एक पुराना प्रश्न है: कमेंट में जवाब दीजिए।

पूरा वीडियो YouTube पर, नोट्स: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = NULL WHERE id = 'd090-long-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 88 · Hindi Thursday: GDP और चालू खाता · Pinterest pins', body = 'हर स्लाइड एक पिन (बोर्ड: विषय के हिसाब से)।
शीर्षक: GDP और चालू खाता | UPSC रिवीज़न कार्ड (हिंदी)
विवरण: GDP और चालू खाता की पूरी बात एक कार्ड में, UPSC PYQs के साथ। पूरा वीडियो और नोट्स: {link}', notes = NULL WHERE id = 'd090-long-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 89 · आज की चाय, 5 मार्च · Reel', body = 'आज की चाय ☕ 5 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd091-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 89 · Today''s Chai, Fri 5 Mar · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd091-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 89 · आज की चाय, 5 मार्च · Telegram', body = '☕ आज की चाय, 5 मार्च
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd091-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 89 · आज की चाय, 5 मार्च · WhatsApp Channel', body = '☕ आज की चाय, 5 मार्च
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd091-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 89 · आज की चाय, 5 मार्च · ShareChat', body = '☕ आज की चाय, 5 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd091-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 89 · आज की चाय, 5 मार्च · Moj', body = 'आज की चाय ☕ 5 मार्च · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd091-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 89 · आज की चाय, 5 मार्च · Facebook Reel', body = '☕ आज की चाय, 5 मार्च
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd091-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 89 · Quora (हिंदी): करंट अफ़ेयर्स कैसे याद रखें', body = 'खोजिए: “UPSC के लिए करंट अफ़ेयर्स कैसे पढ़ें”, “अख़बार पढ़ने में कितना समय दें”, “करंट अफ़ेयर्स याद नहीं रहते”.

जवाब:
करंट अफ़ेयर्स में दिक़्क़त पढ़ने की नहीं, याद रखने की है। रोज़ 2 घंटे अख़बार पढ़कर भी महीने के अंत में ज़्यादा कुछ हाथ नहीं आता।

जो काम करता है:
1. हर ख़बर को सिलेबस से जोड़िए: यह GS के किस हिस्से में बैठती है? नहीं बैठती, तो छोड़िए।
2. रोज़ बस 3 ख़बरें गहराई से, 20 ख़बरें सतह पर नहीं।
3. अगले दिन उन्हीं 3 पर ख़ुद से एक-एक सवाल। रविवार को पूरे हफ़्ते पर 10 सवाल।
4. महीने के अंत में नोट्स नहीं, सवाल दोहराइए।

इस हफ़्ते का उदाहरण: [इस हफ़्ते की एक ख़बर, और उस पर एक प्रश्न].

हम रोज़ सुबह 8 बजे यही करते हैं, हिंदी में, मुफ़्त: {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account and keep the disclosure. Change the example each week.' WHERE id = 'd091-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 89 · For teachers: GDP and the current account · X thread (English)', body = 'For teachers and coaching centres: your batch studied “GDP and the current account”. How much of it will they remember in a month? 🧵

1/ Most of what students read is gone within days. Not carelessness: that is how memory works. Re-reading feels like learning, but it isn''t.

2/ What works is recall, spaced out: close the book, answer, and come back after a day, a few days, a week.

3/ For “GDP and the current account” that means [3 questions a teacher can ask on day 1, day 3 and day 7].

4/ Doing this by hand for a whole batch is a lot of bookkeeping. Aspiran does it in Hindi and English, and the teacher sees which topics the batch is losing.

5/ We''re starting pilots with a few centres and libraries this term: {link}', notes = NULL WHERE id = 'd091-teachers-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 89 · For teachers: GDP and the current account · LinkedIn', body = 'Your students studied “GDP and the current account” last month. Ask them three questions on it today and see what is left.

Most of what we read fades within days. The fix is old and well tested: recall instead of re-reading, and spacing it out.

For a batch of 60, keeping track of who needs which question when is real work. Aspiran does that bookkeeping, in Hindi and English, and shows the teacher where the batch is slipping.

If you run a coaching centre or a study library and want to try it with one batch: {link}', notes = NULL WHERE id = 'd091-teachers-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 90 · आज की चाय, 6 मार्च · Reel', body = 'आज की चाय ☕ 6 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd092-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 90 · Today''s Chai, Sat 6 Mar · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd092-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 90 · आज की चाय, 6 मार्च · Telegram', body = '☕ आज की चाय, 6 मार्च
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd092-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 90 · आज की चाय, 6 मार्च · WhatsApp Channel', body = '☕ आज की चाय, 6 मार्च
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd092-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 90 · आज की चाय, 6 मार्च · ShareChat', body = '☕ आज की चाय, 6 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd092-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 90 · आज की चाय, 6 मार्च · Moj', body = 'आज की चाय ☕ 6 मार्च · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd092-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 90 · आज की चाय, 6 मार्च · Facebook Reel', body = '☕ आज की चाय, 6 मार्च
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd092-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 90 · हफ़्ते की चाय · WhatsApp forward', body = '☕ हफ़्ते की चाय
इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। रविवार को एक बार पलट लीजिए, सोमवार को याद रहेगा।
[10 कार्ड की तस्वीरें या PDF]

किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd092-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 90 · हफ़्ते की चाय · Telegram', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd092-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 90 · हफ़्ते की चाय · X', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। [4 कार्ड की तस्वीरें]

बाक़ी कार्ड और रोज़ की चाय, मुफ़्त: {link}', notes = NULL WHERE id = 'd092-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 90 · हफ़्ते की चाय · Facebook groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में।
[कार्ड]
रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
बाक़ी कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd092-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 90 · हफ़्ते की चाय · Telegram study groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड या PDF]
काम आए तो सेव कर लीजिए। रोज़ के कार्ड: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd092-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 90 · हफ़्ते की चाय · Pinterest', body = 'हर कार्ड एक पिन (बोर्ड: हफ़्ते की चाय)।
शीर्षक: हफ़्ते की चाय: UPSC करंट अफ़ेयर्स, [तारीख़] वाला हफ़्ता
विवरण: इस हफ़्ते की ख़बरें 10 कार्ड में, हिंदी में। रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd092-week-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 91 · आज की चाय, 7 मार्च · Reel', body = 'आज की चाय ☕ 7 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd093-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 91 · Today''s Chai, Sun 7 Mar · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd093-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 91 · आज की चाय, 7 मार्च · Telegram', body = '☕ आज की चाय, 7 मार्च
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd093-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 91 · आज की चाय, 7 मार्च · WhatsApp Channel', body = '☕ आज की चाय, 7 मार्च
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd093-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 91 · आज की चाय, 7 मार्च · ShareChat', body = '☕ आज की चाय, 7 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd093-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 91 · आज की चाय, 7 मार्च · Moj', body = 'आज की चाय ☕ 7 मार्च · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd093-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 91 · आज की चाय, 7 मार्च · Facebook Reel', body = '☕ आज की चाय, 7 मार्च
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd093-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 91 · रविवार क्विज़ · X', body = 'रविवार क्विज़ 📝 इस हफ़्ते की ख़बरें, 10 सवालों में।
कोई स्कोर नहीं दिखेगा, किसी से तुलना नहीं। बस देखिए क्या याद रहा।

ऐप में, मुफ़्त: {link}', notes = NULL WHERE id = 'd093-quiz-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 91 · रविवार क्विज़ · Telegram', body = '📝 रविवार क्विज़: इस हफ़्ते की ख़बरें, 10 सवाल।
बिना स्कोर, बिना रैंक। जो भूल गए, वह अगले हफ़्ते फिर पूछा जाएगा।

{link}', notes = NULL WHERE id = 'd093-quiz-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 92 · आज की चाय, 8 मार्च · Reel', body = 'आज की चाय ☕ 8 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd094-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 92 · Today''s Chai, Mon 8 Mar · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd094-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 92 · आज की चाय, 8 मार्च · Telegram', body = '☕ आज की चाय, 8 मार्च
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd094-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 92 · आज की चाय, 8 मार्च · WhatsApp Channel', body = '☕ आज की चाय, 8 मार्च
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd094-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 92 · आज की चाय, 8 मार्च · ShareChat', body = '☕ आज की चाय, 8 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd094-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 92 · आज की चाय, 8 मार्च · Moj', body = 'आज की चाय ☕ 8 मार्च · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd094-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 92 · आज की चाय, 8 मार्च · Facebook Reel', body = '☕ आज की चाय, 8 मार्च
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd094-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 92 · Quora (हिंदी): समुद्री धाराएँ, चक्रवात और सुनामी', body = 'खोजिए: “UPSC के लिए समुद्री धाराएँ, चक्रवात और सुनामी कैसे तैयार करें” या “समुद्री धाराएँ, चक्रवात और सुनामी UPSC में कितना पूछा जाता है”. ऐसे सवाल चुनिए जिनके 1,000+ views हों और अच्छा जवाब न हो।

जवाब:
समुद्री धाराएँ, चक्रवात और सुनामी पर UPSC का पैटर्न साफ़ है, अगर पिछले वर्षों के प्रश्न साथ रखकर देखें।

1. पहले PYQs देखिए, किताब बाद में। [2-3 प्रश्न, साल के साथ]. इससे पता चलता है कि किस हिस्से पर कितना समय देना है।
2. जो बार-बार आया: [एक लाइन]. जो कभी नहीं आया: [एक लाइन].
3. पढ़ने के बाद दोबारा पढ़िए मत, ख़ुद से पूछिए। अगले दिन 3 सवाल, फिर 3 दिन बाद, फिर एक हफ़्ते बाद। यही चीज़ परीक्षा तक याद रखती है।
4. मेन्स के लिए: [एक प्रश्न] पर 150 शब्द लिखकर देखिए।

इस विषय के सारे PYQs उत्तर-कुंजी के साथ यहाँ एक जगह हैं (मुफ़्त): {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account, and keep the disclosure line. Fill the brackets from the PYQ Monday cards. One link only, at the end.' WHERE id = 'd094-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 92 · PYQ Monday: समुद्री धाराएँ, चक्रवात और सुनामी · X thread', body = 'UPSC ने “समुद्री धाराएँ, चक्रवात और सुनामी” पर साल-दर-साल क्या पूछा? 🧵

1/ पिछले वर्षों के प्रश्न (PYQs) एक जगह, हिंदी में। पहले ख़ुद हल कीजिए, फिर उत्तर देखिए। [कार्ड 1-4 की तस्वीरें]

2/ पैटर्न: [कौन-सा हिस्सा बार-बार आया, जैसे ''अनुच्छेद 32 पर 5 बार'']

3/ जो कभी नहीं पूछा गया: [एक लाइन]. वहाँ कम समय दीजिए।

4/ सारे प्रश्न, UPSC की उत्तर-कुंजी के साथ, मुफ़्त: {link}

दोबारा पढ़ने से नहीं, याद करने से याद रहता है।', notes = NULL WHERE id = 'd094-pyq-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 92 · PYQ Monday: समुद्री धाराएँ, चक्रवात और सुनामी · Telegram', body = '📌 PYQ सोमवार: समुद्री धाराएँ, चक्रवात और सुनामी

UPSC ने इस पर साल-दर-साल क्या पूछा, एक जगह। पहले ख़ुद हल कीजिए, फिर उत्तर-कुंजी देखिए।
[कार्ड की तस्वीरें]

मुफ़्त, बिना साइन-अप: {link}', notes = NULL WHERE id = 'd094-pyq-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 92 · PYQ Monday: समुद्री धाराएँ, चक्रवात और सुनामी · Reel', body = 'समुद्री धाराएँ, चक्रवात और सुनामी: UPSC ने साल-दर-साल क्या पूछा? 📌
सेव कर लीजिए, परीक्षा से पहले काम आएगा।

सारे प्रश्न उत्तर-कुंजी के साथ: बायो में लिंक
#UPSC #PYQ #UPSCHindi', notes = NULL WHERE id = 'd094-pyq-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 93 · आज की चाय, 9 मार्च · Reel', body = 'आज की चाय ☕ 9 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd095-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 93 · Today''s Chai, Tue 9 Mar · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd095-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 93 · आज की चाय, 9 मार्च · Telegram', body = '☕ आज की चाय, 9 मार्च
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd095-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 93 · आज की चाय, 9 मार्च · WhatsApp Channel', body = '☕ आज की चाय, 9 मार्च
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd095-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 93 · आज की चाय, 9 मार्च · ShareChat', body = '☕ आज की चाय, 9 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd095-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 93 · आज की चाय, 9 मार्च · Moj', body = 'आज की चाय ☕ 9 मार्च · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd095-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 93 · आज की चाय, 9 मार्च · Facebook Reel', body = '☕ आज की चाय, 9 मार्च
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd095-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 93 · Explainer 252: Ocean Currents in 60 Seconds · YouTube Short', body = 'शीर्षक: Ocean Currents in 60 Seconds | आसान भाषा में, UPSC के लिए #shorts

विवरण:
60 सेकंड में बात। पूरा वीडियो, नोट्स और इससे जुड़े PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-25/252-ocean-currents.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd095-explainer-youtube' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 93 · Explainer 252: Ocean Currents in 60 Seconds · Reel', body = 'Ocean Currents in 60 Seconds: एक मिनट में, आसान भाषा में।
UPSC में यह कैसे पूछा जाता है, वीडियो के अंत में।

पूरा वीडियो: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-25/252-ocean-currents.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd095-explainer-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 93 · Explainer 252: Ocean Currents in 60 Seconds · Moj', body = 'Ocean Currents in 60 Seconds: एक मिनट में, आसान भाषा में 📚 UPSC के लिए।
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS #UPSCHindi', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-25/252-ocean-currents.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd095-explainer-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 93 · Explainer 252: Ocean Currents in 60 Seconds · Josh', body = 'Ocean Currents in 60 Seconds: एक मिनट में, UPSC के लिए 📚
पूरा वीडियो: प्रोफ़ाइल का लिंक
#UPSC #IAS', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-25/252-ocean-currents.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd095-explainer-josh' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 93 · Explainer 252: Ocean Currents in 60 Seconds · X', body = 'आज का एक्सप्लेनर: Ocean Currents in 60 Seconds

पहले एक मिनट का वीडियो, फिर पूरा पेज: नोट्स और इससे जुड़े PYQs। मुफ़्त: {link}', notes = 'Video (English, about a minute): https://app.aspiran.in/media/ca/2001-25/252-ocean-currents.mp4 . Open the link, then save or download the video. No Hindi cut of this one yet.' WHERE id = 'd095-explainer-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 94 · आज की चाय, 10 मार्च · Reel', body = 'आज की चाय ☕ 10 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd096-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 94 · Today''s Chai, Wed 10 Mar · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd096-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 94 · आज की चाय, 10 मार्च · Telegram', body = '☕ आज की चाय, 10 मार्च
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd096-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 94 · आज की चाय, 10 मार्च · WhatsApp Channel', body = '☕ आज की चाय, 10 मार्च
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd096-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 94 · आज की चाय, 10 मार्च · ShareChat', body = '☕ आज की चाय, 10 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd096-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 94 · आज की चाय, 10 मार्च · Moj', body = 'आज की चाय ☕ 10 मार्च · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd096-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 94 · आज की चाय, 10 मार्च · Facebook Reel', body = '☕ आज की चाय, 10 मार्च
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd096-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 94 · Quora (English): how to remember याद है?', body = 'Search for: “How do I remember what I study for UPSC?”, “How to revise current affairs for UPSC”, “Is re-reading NCERTs enough?”. Pick questions with 1,000+ views and weak answers.

Answer:
Most of what we read is gone within a few days. Not because we''re careless: that''s how memory works. Re-reading feels like progress because the page looks familiar, but familiar isn''t the same as being able to recall it in an exam hall.

Two things fix it:
1. Recall, don''t re-read. Close the book and answer three questions on what you just read. The effort of pulling it out is what makes it stay.
2. Space it out. Ask again after a day, then three days, then a week. Each time the gap can grow.

Example with this week''s topic: [3 recall questions on the topic].

For current affairs: one short look each morning, three questions the next day, and a 10-question recap on Sunday.

If you want this done for you, in Hindi or English, it''s free here: {link}

(Disclosure: I''m part of the team behind Aspiran.)', notes = 'Answer as the Aspiran account. Keep the disclosure. One link, at the end.' WHERE id = 'd096-quora-quora-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 94 · Reddit r/UPSC: PYQ pattern, याद है?', body = 'Subreddit: r/UPSC (check the rules first; if self-promotion needs a mod''s OK, ask before posting). Flair: Prelims / Resources.

Title: What UPSC actually asked on “याद है?”, year by year (Prelims + Mains PYQs in one place)

Body:
I put every past question on this topic side by side to see the pattern. Short version:
- Asked most: [the part asked most, with years]
- Asked in Mains: [1-2 questions with years]
- Never asked so far: [one line]
- Trap that keeps coming back: [one line]

How I''d spend time on it: [2 lines]

Full list with UPSC''s answer keys, in English and Hindi (free, no sign-up): {link}

Disclosure: I''m on the team that makes Aspiran. Happy to take corrections on any of the above.', notes = 'Post as yourself on the Aspiran account. Reply to every comment for the first two hours. If a subreddit says no links, post without it.' WHERE id = 'd096-reddit-reddit-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 94 · याद है? (याद है?) · Telegram poll', body = '🤔 याद है?
पिछले हफ़्ते की ख़बरों और “याद है?” से 3 सवाल। पोल में जवाब दीजिए, बिना देखे।

पोल 1: [प्रश्न] (A/B/C/D)
पोल 2: [प्रश्न]
पोल 3: [प्रश्न]

सही उत्तर और कारण रात 9 बजे। और अभ्यास, मुफ़्त: {link}', notes = NULL WHERE id = 'd096-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 94 · याद है? (याद है?) · X poll', body = 'याद है? 🤔 (बिना गूगल किए)
[प्रश्न]

उत्तर और कारण रात 9 बजे, इसी थ्रेड में।
ऐसे और सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd096-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 94 · याद है? (याद है?) · WhatsApp status', body = 'याद है? 🤔
[प्रश्न, एक लाइन में]
जवाब मुझे भेजिए। सही उत्तर शाम को।

रोज़ के 3 सवाल, मुफ़्त: {link}', notes = NULL WHERE id = 'd096-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 95 · आज की चाय, 11 मार्च · Reel', body = 'आज की चाय ☕ 11 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd097-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 95 · Today''s Chai, Thu 11 Mar · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd097-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 95 · आज की चाय, 11 मार्च · Telegram', body = '☕ आज की चाय, 11 मार्च
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd097-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 95 · आज की चाय, 11 मार्च · WhatsApp Channel', body = '☕ आज की चाय, 11 मार्च
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd097-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 95 · आज की चाय, 11 मार्च · ShareChat', body = '☕ आज की चाय, 11 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd097-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 95 · आज की चाय, 11 मार्च · Moj', body = 'आज की चाय ☕ 11 मार्च · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd097-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 95 · आज की चाय, 11 मार्च · Facebook Reel', body = '☕ आज की चाय, 11 मार्च
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd097-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 95 · Hindi Thursday: समुद्री धाराएँ, चक्रवात और सुनामी · Instagram carousel', body = 'समुद्री धाराएँ, चक्रवात और सुनामी: 8 स्लाइड में पूरी बात 📚
आख़िरी स्लाइड पर UPSC का एक पुराना प्रश्न है: कमेंट में जवाब दीजिए।

पूरा वीडियो YouTube पर, नोट्स: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = NULL WHERE id = 'd097-long-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 95 · Hindi Thursday: समुद्री धाराएँ, चक्रवात और सुनामी · Pinterest pins', body = 'हर स्लाइड एक पिन (बोर्ड: विषय के हिसाब से)।
शीर्षक: समुद्री धाराएँ, चक्रवात और सुनामी | UPSC रिवीज़न कार्ड (हिंदी)
विवरण: समुद्री धाराएँ, चक्रवात और सुनामी की पूरी बात एक कार्ड में, UPSC PYQs के साथ। पूरा वीडियो और नोट्स: {link}', notes = NULL WHERE id = 'd097-long-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 96 · आज की चाय, 12 मार्च · Reel', body = 'आज की चाय ☕ 12 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd098-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 96 · Today''s Chai, Fri 12 Mar · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd098-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 96 · आज की चाय, 12 मार्च · Telegram', body = '☕ आज की चाय, 12 मार्च
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd098-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 96 · आज की चाय, 12 मार्च · WhatsApp Channel', body = '☕ आज की चाय, 12 मार्च
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd098-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 96 · आज की चाय, 12 मार्च · ShareChat', body = '☕ आज की चाय, 12 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd098-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 96 · आज की चाय, 12 मार्च · Moj', body = 'आज की चाय ☕ 12 मार्च · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd098-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 96 · आज की चाय, 12 मार्च · Facebook Reel', body = '☕ आज की चाय, 12 मार्च
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd098-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 96 · Quora (हिंदी): करंट अफ़ेयर्स कैसे याद रखें', body = 'खोजिए: “UPSC के लिए करंट अफ़ेयर्स कैसे पढ़ें”, “अख़बार पढ़ने में कितना समय दें”, “करंट अफ़ेयर्स याद नहीं रहते”.

जवाब:
करंट अफ़ेयर्स में दिक़्क़त पढ़ने की नहीं, याद रखने की है। रोज़ 2 घंटे अख़बार पढ़कर भी महीने के अंत में ज़्यादा कुछ हाथ नहीं आता।

जो काम करता है:
1. हर ख़बर को सिलेबस से जोड़िए: यह GS के किस हिस्से में बैठती है? नहीं बैठती, तो छोड़िए।
2. रोज़ बस 3 ख़बरें गहराई से, 20 ख़बरें सतह पर नहीं।
3. अगले दिन उन्हीं 3 पर ख़ुद से एक-एक सवाल। रविवार को पूरे हफ़्ते पर 10 सवाल।
4. महीने के अंत में नोट्स नहीं, सवाल दोहराइए।

इस हफ़्ते का उदाहरण: [इस हफ़्ते की एक ख़बर, और उस पर एक प्रश्न].

हम रोज़ सुबह 8 बजे यही करते हैं, हिंदी में, मुफ़्त: {link}

(खुलासा: यह जवाब Aspiran की टीम से है।)', notes = 'Answer as the Aspiran account and keep the disclosure. Change the example each week.' WHERE id = 'd098-quora-quora' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 96 · For teachers: Ocean currents, cyclones and tsunamis · X thread (English)', body = 'For teachers and coaching centres: your batch studied “Ocean currents, cyclones and tsunamis”. How much of it will they remember in a month? 🧵

1/ Most of what students read is gone within days. Not carelessness: that is how memory works. Re-reading feels like learning, but it isn''t.

2/ What works is recall, spaced out: close the book, answer, and come back after a day, a few days, a week.

3/ For “Ocean currents, cyclones and tsunamis” that means [3 questions a teacher can ask on day 1, day 3 and day 7].

4/ Doing this by hand for a whole batch is a lot of bookkeeping. Aspiran does it in Hindi and English, and the teacher sees which topics the batch is losing.

5/ We''re starting pilots with a few centres and libraries this term: {link}', notes = NULL WHERE id = 'd098-teachers-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 96 · For teachers: Ocean currents, cyclones and tsunamis · LinkedIn', body = 'Your students studied “Ocean currents, cyclones and tsunamis” last month. Ask them three questions on it today and see what is left.

Most of what we read fades within days. The fix is old and well tested: recall instead of re-reading, and spacing it out.

For a batch of 60, keeping track of who needs which question when is real work. Aspiran does that bookkeeping, in Hindi and English, and shows the teacher where the batch is slipping.

If you run a coaching centre or a study library and want to try it with one batch: {link}', notes = NULL WHERE id = 'd098-teachers-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 97 · आज की चाय, 13 मार्च · Reel', body = 'आज की चाय ☕ 13 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd099-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 97 · Today''s Chai, Sat 13 Mar · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd099-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 97 · आज की चाय, 13 मार्च · Telegram', body = '☕ आज की चाय, 13 मार्च
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd099-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 97 · आज की चाय, 13 मार्च · WhatsApp Channel', body = '☕ आज की चाय, 13 मार्च
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd099-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 97 · आज की चाय, 13 मार्च · ShareChat', body = '☕ आज की चाय, 13 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd099-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 97 · आज की चाय, 13 मार्च · Moj', body = 'आज की चाय ☕ 13 मार्च · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd099-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 97 · आज की चाय, 13 मार्च · Facebook Reel', body = '☕ आज की चाय, 13 मार्च
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd099-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 97 · हफ़्ते की चाय · WhatsApp forward', body = '☕ हफ़्ते की चाय
इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। रविवार को एक बार पलट लीजिए, सोमवार को याद रहेगा।
[10 कार्ड की तस्वीरें या PDF]

किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd099-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 97 · हफ़्ते की चाय · Telegram', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd099-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 97 · हफ़्ते की चाय · X', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में। [4 कार्ड की तस्वीरें]

बाक़ी कार्ड और रोज़ की चाय, मुफ़्त: {link}', notes = NULL WHERE id = 'd099-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 97 · हफ़्ते की चाय · Facebook groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में, हिंदी में।
[कार्ड]
रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
बाक़ी कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd099-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 97 · हफ़्ते की चाय · Telegram study groups', body = '☕ हफ़्ते की चाय: इस हफ़्ते की 21 ख़बरें, 10 कार्ड में।
[कार्ड या PDF]
काम आए तो सेव कर लीजिए। रोज़ के कार्ड: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd099-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 97 · हफ़्ते की चाय · Pinterest', body = 'हर कार्ड एक पिन (बोर्ड: हफ़्ते की चाय)।
शीर्षक: हफ़्ते की चाय: UPSC करंट अफ़ेयर्स, [तारीख़] वाला हफ़्ता
विवरण: इस हफ़्ते की ख़बरें 10 कार्ड में, हिंदी में। रोज़ के कार्ड: {link}', notes = NULL WHERE id = 'd099-week-pinterest' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 98 · आज की चाय, 14 मार्च · Reel', body = 'आज की चाय ☕ 14 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल है: कमेंट में जवाब दीजिए।

रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Instagram captions don''t make links clickable: the bio link (setup) counts these. Put {link} in the first comment if you like.' WHERE id = 'd100-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 98 · Today''s Chai, Sun 14 Mar · X video (English cut)', body = 'Today''s three stories for UPSC, in 90 seconds:
1. [story 1]
2. [story 2]
3. [story 3]
Quiz at the end. Every morning at 8.

Daily current-affairs cards, free: {link}', notes = NULL WHERE id = 'd100-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 98 · आज की चाय, 14 मार्च · Telegram', body = '☕ आज की चाय, 14 मार्च
[वीडियो यहाँ]

1. [ख़बर 1]
2. [ख़बर 2]
3. [ख़बर 3]

सवाल वीडियो के अंत में। रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd100-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 98 · आज की चाय, 14 मार्च · WhatsApp Channel', body = '☕ आज की चाय, 14 मार्च
[वीडियो]
UPSC की नज़र से आज की 3 ख़बरें, अंत में एक सवाल।

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd100-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 98 · आज की चाय, 14 मार्च · ShareChat', body = '☕ आज की चाय, 14 मार्च
UPSC की नज़र से आज की 3 ख़बरें, 90 सेकंड में। अंत में सवाल: कमेंट में जवाब दीजिए।
रोज़ के कार्ड, मुफ़्त: {link}
#UPSC #IAS #करंटअफ़ेयर्स #सरकारीनौकरी', notes = NULL WHERE id = 'd100-chai-sharechat' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 98 · आज की चाय, 14 मार्च · Moj', body = 'आज की चाय ☕ 14 मार्च · UPSC की 3 ख़बरें, 90 सेकंड में। सवाल अंत में!
प्रोफ़ाइल के लिंक पर रोज़ के कार्ड।
#UPSC #IAS #करंटअफ़ेयर्स', notes = 'Moj captions don''t make links clickable: the profile link (setup) counts these.' WHERE id = 'd100-chai-moj' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 98 · आज की चाय, 14 मार्च · Facebook Reel', body = '☕ आज की चाय, 14 मार्च
UPSC की नज़र से आज की 3 ख़बरें। अंत में एक सवाल है, जवाब कमेंट में।

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = NULL WHERE id = 'd100-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 98 · रविवार क्विज़ · X', body = 'रविवार क्विज़ 📝 इस हफ़्ते की ख़बरें, 10 सवालों में।
कोई स्कोर नहीं दिखेगा, किसी से तुलना नहीं। बस देखिए क्या याद रहा।

ऐप में, मुफ़्त: {link}', notes = NULL WHERE id = 'd100-quiz-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 98 · रविवार क्विज़ · Telegram', body = '📝 रविवार क्विज़: इस हफ़्ते की ख़बरें, 10 सवाल।
बिना स्कोर, बिना रैंक। जो भूल गए, वह अगले हफ़्ते फिर पूछा जाएगा।

{link}', notes = NULL WHERE id = 'd100-quiz-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
-- New posts: daily LinkedIn, free pick as the daily YouTube Short, videos to record.
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d006-pick-the-village-that-voted-b-youtube', 'free-picks', 6, 'Day 4 · YouTube Short: वह गाँव, जो घड़े से चुनाव करता था', 'youtube', 'short', 'hi', 'शीर्षक: वह गाँव, जो घड़े से चुनाव करता था | UPSC #shorts

विवरण:
वह गाँव, जो घड़े से चुनाव करता था। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/the-village-that-voted-by-pot/', '2026-12-10', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2002-01/007-the-village-that-voted-by-pot.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d007-pick-the-pillar-that-hasnt-ru-youtube', 'free-picks', 7, 'Day 5 · YouTube Short: वह स्तंभ, जिसे ज़ंग नहीं लगा', 'youtube', 'short', 'hi', 'शीर्षक: वह स्तंभ, जिसे ज़ंग नहीं लगा | UPSC #shorts

विवरण:
वह स्तंभ, जिसे ज़ंग नहीं लगा। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/the-pillar-that-hasnt-rusted/', '2026-12-11', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2002-01/010-the-pillar-that-hasnt-rusted.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d008-pick-the-lion-capitals-long-j-youtube', 'free-picks', 8, 'Day 6 · YouTube Short: सिंह-शीर्ष की लंबी यात्रा', 'youtube', 'short', 'hi', 'शीर्षक: सिंह-शीर्ष की लंबी यात्रा | UPSC #shorts

विवरण:
सिंह-शीर्ष की लंबी यात्रा। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/the-lion-capitals-long-journey/', '2026-12-12', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2002-02/011-the-lion-capitals-long-journey.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d009-pick-ajanta-caves-lost-and-fo-youtube', 'free-picks', 9, 'Day 7 · YouTube Short: अजंता: खोई और मिली गुफाएँ', 'youtube', 'short', 'hi', 'शीर्षक: अजंता: खोई और मिली गुफाएँ | UPSC #shorts

विवरण:
अजंता: खोई और मिली गुफाएँ। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/ajanta-caves-lost-and-found/', '2026-12-13', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2002-02/014-ajanta-caves-lost-and-found.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d010-pick-savitribai-phules-first-youtube', 'free-picks', 10, 'Day 8 · YouTube Short: सावित्रीबाई फुले का पहला स्कूल', 'youtube', 'short', 'hi', 'शीर्षक: सावित्रीबाई फुले का पहला स्कूल | UPSC #shorts

विवरण:
सावित्रीबाई फुले का पहला स्कूल। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/savitribai-phules-first-school/', '2026-12-14', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2002-03/031-savitribai-phules-first-school.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d011-pick-twenty-four-days-to-dand-youtube', 'free-picks', 11, 'Day 9 · YouTube Short: दांडी तक चौबीस दिन', 'youtube', 'short', 'hi', 'शीर्षक: दांडी तक चौबीस दिन | UPSC #shorts

विवरण:
दांडी तक चौबीस दिन। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/twenty-four-days-to-dandi/', '2026-12-15', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2002-03/034-twenty-four-days-to-dandi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d012-pick-the-secret-radio-of-1942-youtube', 'free-picks', 12, 'Day 10 · YouTube Short: 1942 का गुप्त रेडियो', 'youtube', 'short', 'hi', 'शीर्षक: 1942 का गुप्त रेडियो | UPSC #shorts

विवरण:
1942 का गुप्त रेडियो। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/the-secret-radio-of-1942/', '2026-12-16', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2002-03/036-the-secret-radio-of-1942.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d013-pick-over-550-states-one-unio-youtube', 'free-picks', 13, 'Day 11 · YouTube Short: पाँच सौ से ज़्यादा रियासतें, एक संघ', 'youtube', 'short', 'hi', 'शीर्षक: पाँच सौ से ज़्यादा रियासतें, एक संघ | UPSC #shorts

विवरण:
पाँच सौ से ज़्यादा रियासतें, एक संघ। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/over-550-states-one-union/', '2026-12-17', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2002-04/041-over-550-states-one-union.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d014-pick-ambedkars-three-warnings-youtube', 'free-picks', 14, 'Day 12 · YouTube Short: आंबेडकर की तीन चेतावनियाँ', 'youtube', 'short', 'hi', 'शीर्षक: आंबेडकर की तीन चेतावनियाँ | UPSC #shorts

विवरण:
आंबेडकर की तीन चेतावनियाँ। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/ambedkars-three-warnings/', '2026-12-18', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2002-05/058-ambedkars-three-warnings.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d015-pick-two-sides-one-nation-one-youtube', 'free-picks', 15, 'Day 13 · YouTube Short: दो पक्ष: एक देश, एक चुनाव', 'youtube', 'short', 'hi', 'शीर्षक: दो पक्ष: एक देश, एक चुनाव | UPSC #shorts

विवरण:
दो पक्ष: एक देश, एक चुनाव। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/two-sides-one-nation-one-election/', '2026-12-19', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2002-06/061-two-sides-one-nation-one-election.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d016-pick-two-sides-a-uniform-civi-youtube', 'free-picks', 16, 'Day 14 · YouTube Short: दो पक्ष: समान नागरिक संहिता', 'youtube', 'short', 'hi', 'शीर्षक: दो पक्ष: समान नागरिक संहिता | UPSC #shorts

विवरण:
दो पक्ष: समान नागरिक संहिता। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/two-sides-a-uniform-civil-code/', '2026-12-20', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2002-06/062-two-sides-a-uniform-civil-code.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d017-pick-gold-on-a-plane-youtube', 'free-picks', 17, 'Day 15 · YouTube Short: विमान पर सोना', 'youtube', 'short', 'hi', 'शीर्षक: विमान पर सोना | UPSC #shorts

विवरण:
विमान पर सोना। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/gold-on-a-plane/', '2026-12-21', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2002-06/069-gold-on-a-plane.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d018-pick-msp-myths-and-facts-youtube', 'free-picks', 18, 'Day 16 · YouTube Short: एमएसपी: मिथक और तथ्य', 'youtube', 'short', 'hi', 'शीर्षक: एमएसपी: मिथक और तथ्य | UPSC #shorts

विवरण:
एमएसपी: मिथक और तथ्य। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/msp-myths-and-facts/', '2026-12-22', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2002-07/071-msp-myths-and-facts.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d019-pick-mangroves-the-sundarbans-youtube', 'free-picks', 19, 'Day 17 · YouTube Short: मैंग्रोव: मिथक या तथ्य?', 'youtube', 'short', 'hi', 'शीर्षक: मैंग्रोव: मिथक या तथ्य? | UPSC #shorts

विवरण:
मैंग्रोव: मिथक या तथ्य?। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/mangroves-the-sundarbans-shield/', '2026-12-23', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2002-07/075-mangroves-the-sundarbans-shield.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d020-pick-case-file-the-flood-warn-youtube', 'free-picks', 20, 'Day 18 · YouTube Short: केस फ़ाइल: रात दो बजे की बाढ़ चेतावनी', 'youtube', 'short', 'hi', 'शीर्षक: केस फ़ाइल: रात दो बजे की बाढ़ चेतावनी | UPSC #shorts

विवरण:
केस फ़ाइल: रात दो बजे की बाढ़ चेतावनी। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/case-file-the-flood-warning-at-two-a-m/', '2026-12-24', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2002-07/076-case-file-the-flood-warning-at-two-a-m.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d021-pick-case-file-the-gift-baske-youtube', 'free-picks', 21, 'Day 19 · YouTube Short: केस फ़ाइल: तोहफ़े की टोकरी', 'youtube', 'short', 'hi', 'शीर्षक: केस फ़ाइल: तोहफ़े की टोकरी | UPSC #shorts

विवरण:
केस फ़ाइल: तोहफ़े की टोकरी। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/case-file-the-gift-basket/', '2026-12-25', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2002-08/082-case-file-the-gift-basket.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d022-pick-chicago-1893-youtube', 'free-picks', 22, 'Day 20 · YouTube Short: शिकागो, 1893', 'youtube', 'short', 'hi', 'शीर्षक: शिकागो, 1893 | UPSC #shorts

विवरण:
शिकागो, 1893। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/chicago-1893/', '2026-12-26', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2002-08/087-chicago-1893.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d023-pick-minute-2000-01-1-youtube', 'free-picks', 23, 'Day 21 · YouTube Short: ', 'youtube', 'short', 'hi', 'शीर्षक:  | UPSC #shorts

विवरण:
। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/minute-2000-01-1/', '2026-12-27', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2000-01/01-ca-to-static.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d024-pick-minute-2000-01-6-youtube', 'free-picks', 24, 'Day 22 · YouTube Short: ', 'youtube', 'short', 'hi', 'शीर्षक:  | UPSC #shorts

विवरण:
। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/minute-2000-01-6/', '2026-12-28', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2000-01/06-ramsar.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d025-pick-minute-2000-01-11-youtube', 'free-picks', 25, 'Day 23 · YouTube Short: ', 'youtube', 'short', 'hi', 'शीर्षक:  | UPSC #shorts

विवरण:
। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/minute-2000-01-11/', '2026-12-29', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2000-01/11-clock-angle.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d026-pick-minute-2000-02-16-youtube', 'free-picks', 26, 'Day 24 · YouTube Short: ', 'youtube', 'short', 'hi', 'शीर्षक:  | UPSC #shorts

विवरण:
। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/minute-2000-02-16/', '2026-12-30', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2000-02/16-gandhi-mass-movements.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d027-pick-minute-2000-02-21-youtube', 'free-picks', 27, 'Day 25 · YouTube Short: ', 'youtube', 'short', 'hi', 'शीर्षक:  | UPSC #shorts

विवरण:
। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/minute-2000-02-21/', '2026-12-31', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2000-02/21-industry-location.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d028-pick-minute-2000-03-26-youtube', 'free-picks', 28, 'Day 26 · YouTube Short: ', 'youtube', 'short', 'hi', 'शीर्षक:  | UPSC #shorts

विवरण:
। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/minute-2000-03-26/', '2027-01-01', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2000-03/26-collegium.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d029-pick-minute-2000-03-31-youtube', 'free-picks', 29, 'Day 27 · YouTube Short: ', 'youtube', 'short', 'hi', 'शीर्षक:  | UPSC #shorts

विवरण:
। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/minute-2000-03-31/', '2027-01-02', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2000-03/31-panchsheel.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d030-pick-minute-2000-04-36-youtube', 'free-picks', 30, 'Day 28 · YouTube Short: ', 'youtube', 'short', 'hi', 'शीर्षक:  | UPSC #shorts

विवरण:
। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/minute-2000-04-36/', '2027-01-03', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2000-04/36-msp.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d031-pick-minute-2000-04-41-youtube', 'free-picks', 31, 'Day 29 · YouTube Short: ', 'youtube', 'short', 'hi', 'शीर्षक:  | UPSC #shorts

विवरण:
। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/minute-2000-04-41/', '2027-01-04', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2000-04/41-money-laundering.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d032-pick-minute-2000-05-46-youtube', 'free-picks', 32, 'Day 30 · YouTube Short: ', 'youtube', 'short', 'hi', 'शीर्षक:  | UPSC #shorts

विवरण:
। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/minute-2000-05-46/', '2027-01-05', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2000-05/46-nolan-principles.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d033-pick-minute-2000-11-179-youtube', 'free-picks', 33, 'Day 31 · YouTube Short: ', 'youtube', 'short', 'hi', 'शीर्षक:  | UPSC #shorts

विवरण:
। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/minute-2000-11-179/', '2027-01-06', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2000-11/179-bhimbetka-mehrgarh.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d034-pick-minute-2000-11-184-youtube', 'free-picks', 34, 'Day 32 · YouTube Short: ', 'youtube', 'short', 'hi', 'शीर्षक:  | UPSC #shorts

विवरण:
। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/minute-2000-11-184/', '2027-01-07', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2000-11/184-ashoka-dhamma.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d035-pick-minute-2000-11-189-youtube', 'free-picks', 35, 'Day 33 · YouTube Short: ', 'youtube', 'short', 'hi', 'शीर्षक:  | UPSC #shorts

विवरण:
। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/minute-2000-11-189/', '2027-01-08', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2000-11/189-ajanta.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d036-pick-minute-2000-11-194-youtube', 'free-picks', 36, 'Day 34 · YouTube Short: ', 'youtube', 'short', 'hi', 'शीर्षक:  | UPSC #shorts

विवरण:
। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/minute-2000-11-194/', '2027-01-09', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2000-11/194-sufis-khusrau.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d037-pick-minute-2000-11-199-youtube', 'free-picks', 37, 'Day 35 · YouTube Short: ', 'youtube', 'short', 'hi', 'शीर्षक:  | UPSC #shorts

विवरण:
। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/minute-2000-11-199/', '2027-01-10', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2000-11/199-european-companies.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d038-pick-minute-2000-12-204-youtube', 'free-picks', 38, 'Day 36 · YouTube Short: ', 'youtube', 'short', 'hi', 'शीर्षक:  | UPSC #shorts

विवरण:
। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/minute-2000-12-204/', '2027-01-11', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2000-12/204-regulating-act.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d039-pick-minute-2000-12-209-youtube', 'free-picks', 39, 'Day 37 · YouTube Short: ', 'youtube', 'short', 'hi', 'शीर्षक:  | UPSC #shorts

विवरण:
। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/minute-2000-12-209/', '2027-01-12', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2000-12/209-lytton-ilbert.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d040-pick-minute-2000-12-214-youtube', 'free-picks', 40, 'Day 38 · YouTube Short: ', 'youtube', 'short', 'hi', 'शीर्षक:  | UPSC #shorts

विवरण:
। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/minute-2000-12-214/', '2027-01-13', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2000-12/214-princely-integration.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d041-pick-minute-2000-12-219-youtube', 'free-picks', 41, 'Day 39 · YouTube Short: ', 'youtube', 'short', 'hi', 'शीर्षक:  | UPSC #shorts

विवरण:
। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/minute-2000-12-219/', '2027-01-14', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2000-12/219-industrial-revolution.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d042-pick-minute-2000-12-224-youtube', 'free-picks', 42, 'Day 40 · YouTube Short: ', 'youtube', 'short', 'hi', 'शीर्षक:  | UPSC #shorts

विवरण:
। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/binge/minute-2000-12-224/', '2027-01-15', 'draft', 'Video for YouTube: https://app.aspiran.in/media/ca/2000-12/224-cold-war-blocs.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d043-notalone-five-desks-youtube', 'free-picks', 43, 'Day 41 · YouTube Short (not alone): पाँच मेज़ें', 'youtube', 'short', 'hi', 'शीर्षक: पाँच मेज़ें | UPSC #shorts

विवरण:
पाँच मेज़ें। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/#not-alone', '2027-01-16', 'draft', 'Video for YouTube: https://aspiran.in/media/not-alone/01-five-desks.hi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d044-notalone-lonely-room-youtube', 'free-picks', 44, 'Day 42 · YouTube Short (not alone): अकेले हैं, तन्हा नहीं', 'youtube', 'short', 'hi', 'शीर्षक: अकेले हैं, तन्हा नहीं | UPSC #shorts

विवरण:
अकेले हैं, तन्हा नहीं। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/#not-alone', '2027-01-17', 'draft', 'Video for YouTube: https://aspiran.in/media/not-alone/15-lonely-room.hi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d045-notalone-one-dot-youtube', 'free-picks', 45, 'Day 43 · YouTube Short (not alone): एक बिंदु', 'youtube', 'short', 'hi', 'शीर्षक: एक बिंदु | UPSC #shorts

विवरण:
एक बिंदु। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/#not-alone', '2027-01-18', 'draft', 'Video for YouTube: https://aspiran.in/media/not-alone/02-one-dot.hi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d046-notalone-khana-khaya-youtube', 'free-picks', 46, 'Day 44 · YouTube Short (not alone): खाना खाया?', 'youtube', 'short', 'hi', 'शीर्षक: खाना खाया? | UPSC #shorts

विवरण:
खाना खाया?। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/#not-alone', '2027-01-19', 'draft', 'Video for YouTube: https://aspiran.in/media/not-alone/08-khana-khaya.hi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d047-notalone-forgetting-curve-youtube', 'free-picks', 47, 'Day 45 · YouTube Short (not alone): भूलने का ग्राफ़', 'youtube', 'short', 'hi', 'शीर्षक: भूलने का ग्राफ़ | UPSC #shorts

विवरण:
भूलने का ग्राफ़। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/#not-alone', '2027-01-20', 'draft', 'Video for YouTube: https://aspiran.in/media/not-alone/05-forgetting-curve.hi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d048-notalone-four-marks-youtube', 'free-picks', 48, 'Day 46 · YouTube Short (not alone): चार नंबर', 'youtube', 'short', 'hi', 'शीर्षक: चार नंबर | UPSC #shorts

विवरण:
चार नंबर। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/#not-alone', '2027-01-21', 'draft', 'Video for YouTube: https://aspiran.in/media/not-alone/04-four-marks.hi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d049-notalone-study-for-her-youtube', 'free-picks', 49, 'Day 47 · YouTube Short (not alone): उसके लिए पढ़िए', 'youtube', 'short', 'hi', 'शीर्षक: उसके लिए पढ़िए | UPSC #shorts

विवरण:
उसके लिए पढ़िए। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/#not-alone', '2027-01-22', 'draft', 'Video for YouTube: https://aspiran.in/media/not-alone/03-study-for-her.hi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d050-notalone-chapter-three-youtube', 'free-picks', 50, 'Day 48 · YouTube Short (not alone): उनका चैप्टर 20, आपका चैप्टर 3', 'youtube', 'short', 'hi', 'शीर्षक: उनका चैप्टर 20, आपका चैप्टर 3 | UPSC #shorts

विवरण:
उनका चैप्टर 20, आपका चैप्टर 3। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/#not-alone', '2027-01-23', 'draft', 'Video for YouTube: https://aspiran.in/media/not-alone/07-chapter-three.hi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d051-notalone-one-percent-youtube', 'free-picks', 51, 'Day 49 · YouTube Short (not alone): एक प्रतिशत', 'youtube', 'short', 'hi', 'शीर्षक: एक प्रतिशत | UPSC #shorts

विवरण:
एक प्रतिशत। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/#not-alone', '2027-01-24', 'draft', 'Video for YouTube: https://aspiran.in/media/not-alone/06-one-percent.hi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d052-notalone-buzz-youtube', 'free-picks', 52, 'Day 50 · YouTube Short (not alone): भिन्न्न', 'youtube', 'short', 'hi', 'शीर्षक: भिन्न्न | UPSC #shorts

विवरण:
भिन्न्न। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/#not-alone', '2027-01-25', 'draft', 'Video for YouTube: https://aspiran.in/media/not-alone/09-buzz.hi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d053-notalone-nine-minutes-youtube', 'free-picks', 53, 'Day 51 · YouTube Short (not alone): नौ मिनट', 'youtube', 'short', 'hi', 'शीर्षक: नौ मिनट | UPSC #shorts

विवरण:
नौ मिनट। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/#not-alone', '2027-01-26', 'draft', 'Video for YouTube: https://aspiran.in/media/not-alone/10-nine-minutes.hi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d054-notalone-i-dont-know-youtube', 'free-picks', 54, 'Day 52 · YouTube Short (not alone): "नहीं पता, सर"', 'youtube', 'short', 'hi', 'शीर्षक: "नहीं पता, सर" | UPSC #shorts

विवरण:
"नहीं पता, सर"। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/#not-alone', '2027-01-27', 'draft', 'Video for YouTube: https://aspiran.in/media/not-alone/11-i-dont-know.hi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d055-notalone-sleep-youtube', 'free-picks', 55, 'Day 53 · YouTube Short (not alone): नींद भी सिलेबस में है', 'youtube', 'short', 'hi', 'शीर्षक: नींद भी सिलेबस में है | UPSC #shorts

विवरण:
नींद भी सिलेबस में है। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/#not-alone', '2027-01-28', 'draft', 'Video for YouTube: https://aspiran.in/media/not-alone/12-sleep.hi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d056-notalone-never-miss-twice-youtube', 'free-picks', 56, 'Day 54 · YouTube Short (not alone): दो बार मत छोड़िए', 'youtube', 'short', 'hi', 'शीर्षक: दो बार मत छोड़िए | UPSC #shorts

विवरण:
दो बार मत छोड़िए। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/#not-alone', '2027-01-29', 'draft', 'Video for YouTube: https://aspiran.in/media/not-alone/13-never-miss-twice.hi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d057-notalone-attempt-two-youtube', 'free-picks', 57, 'Day 55 · YouTube Short (not alone): दूसरा अटेम्प्ट', 'youtube', 'short', 'hi', 'शीर्षक: दूसरा अटेम्प्ट | UPSC #shorts

विवरण:
दूसरा अटेम्प्ट। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/#not-alone', '2027-01-30', 'draft', 'Video for YouTube: https://aspiran.in/media/not-alone/14-attempt-two.hi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d058-notalone-newspaper-youtube', 'free-picks', 58, 'Day 56 · YouTube Short (not alone): सिलेबस, लाइव', 'youtube', 'short', 'hi', 'शीर्षक: सिलेबस, लाइव | UPSC #shorts

विवरण:
सिलेबस, लाइव। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/#not-alone', '2027-01-31', 'draft', 'Video for YouTube: https://aspiran.in/media/not-alone/16-newspaper.hi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d059-notalone-mock-fear-youtube', 'free-picks', 59, 'Day 57 · YouTube Short (not alone): सबसे सस्ती ग़लतियाँ', 'youtube', 'short', 'hi', 'शीर्षक: सबसे सस्ती ग़लतियाँ | UPSC #shorts

विवरण:
सबसे सस्ती ग़लतियाँ। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/#not-alone', '2027-02-01', 'draft', 'Video for YouTube: https://aspiran.in/media/not-alone/17-mock-fear.hi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d060-notalone-one-topic-today-youtube', 'free-picks', 60, 'Day 58 · YouTube Short (not alone): आज बस एक टॉपिक', 'youtube', 'short', 'hi', 'शीर्षक: आज बस एक टॉपिक | UPSC #shorts

विवरण:
आज बस एक टॉपिक। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/#not-alone', '2027-02-02', 'draft', 'Video for YouTube: https://aspiran.in/media/not-alone/18-one-topic-today.hi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d061-notalone-thirty-years-youtube', 'free-picks', 61, 'Day 59 · YouTube Short (not alone): रैंक एक दिन की है', 'youtube', 'short', 'hi', 'शीर्षक: रैंक एक दिन की है | UPSC #shorts

विवरण:
रैंक एक दिन की है। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/#not-alone', '2027-02-03', 'draft', 'Video for YouTube: https://aspiran.in/media/not-alone/19-thirty-years.hi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d062-notalone-no-one-checking-youtube', 'free-picks', 62, 'Day 60 · YouTube Short (not alone): जब कोई नहीं देख रहा', 'youtube', 'short', 'hi', 'शीर्षक: जब कोई नहीं देख रहा | UPSC #shorts

विवरण:
जब कोई नहीं देख रहा। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/#not-alone', '2027-02-04', 'draft', 'Video for YouTube: https://aspiran.in/media/not-alone/20-no-one-checking.hi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d063-notalone-plan-b-youtube', 'free-picks', 63, 'Day 61 · YouTube Short (not alone): प्लान B धोखा नहीं', 'youtube', 'short', 'hi', 'शीर्षक: प्लान B धोखा नहीं | UPSC #shorts

विवरण:
प्लान B धोखा नहीं। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/#not-alone', '2027-02-05', 'draft', 'Video for YouTube: https://aspiran.in/media/not-alone/21-plan-b.hi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d064-notalone-five-books-youtube', 'free-picks', 64, 'Day 62 · YouTube Short (not alone): पचास किताबें या पाँच', 'youtube', 'short', 'hi', 'शीर्षक: पचास किताबें या पाँच | UPSC #shorts

विवरण:
पचास किताबें या पाँच। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/#not-alone', '2027-02-06', 'draft', 'Video for YouTube: https://aspiran.in/media/not-alone/22-five-books.hi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d065-notalone-night-before-youtube', 'free-picks', 65, 'Day 63 · YouTube Short (not alone): प्रीलिम्स से पहले की रात', 'youtube', 'short', 'hi', 'शीर्षक: प्रीलिम्स से पहले की रात | UPSC #shorts

विवरण:
प्रीलिम्स से पहले की रात। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/#not-alone', '2027-02-07', 'draft', 'Video for YouTube: https://aspiran.in/media/not-alone/23-night-before.hi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d066-notalone-your-language-youtube', 'free-picks', 66, 'Day 64 · YouTube Short (not alone): आपकी भाषा कमज़ोरी नहीं', 'youtube', 'short', 'hi', 'शीर्षक: आपकी भाषा कमज़ोरी नहीं | UPSC #shorts

विवरण:
आपकी भाषा कमज़ोरी नहीं। एक छोटी कहानी, UPSC के एक टॉपिक पर।
पूरा वीडियो, नोट्स और PYQs, मुफ़्त: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/#not-alone', '2027-02-08', 'draft', 'Video for YouTube: https://aspiran.in/media/not-alone/24-your-language.hi.mp4 . Open the link, then save or download the video. Upload it as a Short (it''s vertical and under 3 minutes).', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d006-chai-linkedin', 'aaj-ki-chai', 6, 'Day 4 · 3 stories for UPSC, Thu 10 Dec · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Thu 10 Dec):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2026-12-10', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d008-chai-linkedin', 'aaj-ki-chai', 8, 'Day 6 · 3 stories for UPSC, Sat 12 Dec · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sat 12 Dec):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2026-12-12', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d009-chai-linkedin', 'aaj-ki-chai', 9, 'Day 7 · 3 stories for UPSC, Sun 13 Dec · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sun 13 Dec):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2026-12-13', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d010-chai-linkedin', 'aaj-ki-chai', 10, 'Day 8 · 3 stories for UPSC, Mon 14 Dec · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Mon 14 Dec):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2026-12-14', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d011-chai-linkedin', 'aaj-ki-chai', 11, 'Day 9 · 3 stories for UPSC, Tue 15 Dec · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Tue 15 Dec):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2026-12-15', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d012-chai-linkedin', 'aaj-ki-chai', 12, 'Day 10 · 3 stories for UPSC, Wed 16 Dec · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Wed 16 Dec):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2026-12-16', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d013-chai-linkedin', 'aaj-ki-chai', 13, 'Day 11 · 3 stories for UPSC, Thu 17 Dec · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Thu 17 Dec):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2026-12-17', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d015-chai-linkedin', 'aaj-ki-chai', 15, 'Day 13 · 3 stories for UPSC, Sat 19 Dec · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sat 19 Dec):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2026-12-19', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d016-chai-linkedin', 'aaj-ki-chai', 16, 'Day 14 · 3 stories for UPSC, Sun 20 Dec · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sun 20 Dec):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2026-12-20', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d017-chai-linkedin', 'aaj-ki-chai', 17, 'Day 15 · 3 stories for UPSC, Mon 21 Dec · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Mon 21 Dec):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2026-12-21', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d018-chai-linkedin', 'aaj-ki-chai', 18, 'Day 16 · 3 stories for UPSC, Tue 22 Dec · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Tue 22 Dec):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2026-12-22', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d019-chai-linkedin', 'aaj-ki-chai', 19, 'Day 17 · 3 stories for UPSC, Wed 23 Dec · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Wed 23 Dec):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2026-12-23', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d020-chai-linkedin', 'aaj-ki-chai', 20, 'Day 18 · 3 stories for UPSC, Thu 24 Dec · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Thu 24 Dec):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2026-12-24', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d022-chai-linkedin', 'aaj-ki-chai', 22, 'Day 20 · 3 stories for UPSC, Sat 26 Dec · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sat 26 Dec):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2026-12-26', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d023-chai-linkedin', 'aaj-ki-chai', 23, 'Day 21 · 3 stories for UPSC, Sun 27 Dec · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sun 27 Dec):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2026-12-27', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d024-chai-linkedin', 'aaj-ki-chai', 24, 'Day 22 · 3 stories for UPSC, Mon 28 Dec · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Mon 28 Dec):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2026-12-28', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d025-chai-linkedin', 'aaj-ki-chai', 25, 'Day 23 · 3 stories for UPSC, Tue 29 Dec · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Tue 29 Dec):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2026-12-29', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d026-chai-linkedin', 'aaj-ki-chai', 26, 'Day 24 · 3 stories for UPSC, Wed 30 Dec · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Wed 30 Dec):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2026-12-30', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d027-chai-linkedin', 'aaj-ki-chai', 27, 'Day 25 · 3 stories for UPSC, Thu 31 Dec · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Thu 31 Dec):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2026-12-31', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d028-chai-linkedin', 'aaj-ki-chai', 28, 'Day 26 · 3 stories for UPSC, Fri 1 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Fri 1 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-01', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d029-chai-linkedin', 'aaj-ki-chai', 29, 'Day 27 · 3 stories for UPSC, Sat 2 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sat 2 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-02', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d030-chai-linkedin', 'aaj-ki-chai', 30, 'Day 28 · 3 stories for UPSC, Sun 3 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sun 3 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-03', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d031-chai-linkedin', 'aaj-ki-chai', 31, 'Day 29 · 3 stories for UPSC, Mon 4 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Mon 4 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-04', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d032-chai-linkedin', 'aaj-ki-chai', 32, 'Day 30 · 3 stories for UPSC, Tue 5 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Tue 5 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-05', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d033-chai-linkedin', 'aaj-ki-chai', 33, 'Day 31 · 3 stories for UPSC, Wed 6 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Wed 6 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-06', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d034-chai-linkedin', 'aaj-ki-chai', 34, 'Day 32 · 3 stories for UPSC, Thu 7 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Thu 7 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-07', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d036-chai-linkedin', 'aaj-ki-chai', 36, 'Day 34 · 3 stories for UPSC, Sat 9 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sat 9 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-09', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d037-chai-linkedin', 'aaj-ki-chai', 37, 'Day 35 · 3 stories for UPSC, Sun 10 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sun 10 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-10', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d038-chai-linkedin', 'aaj-ki-chai', 38, 'Day 36 · 3 stories for UPSC, Mon 11 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Mon 11 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-11', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d039-chai-linkedin', 'aaj-ki-chai', 39, 'Day 37 · 3 stories for UPSC, Tue 12 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Tue 12 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-12', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d040-chai-linkedin', 'aaj-ki-chai', 40, 'Day 38 · 3 stories for UPSC, Wed 13 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Wed 13 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-13', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d041-chai-linkedin', 'aaj-ki-chai', 41, 'Day 39 · 3 stories for UPSC, Thu 14 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Thu 14 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-14', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d043-chai-linkedin', 'aaj-ki-chai', 43, 'Day 41 · 3 stories for UPSC, Sat 16 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sat 16 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-16', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d044-chai-linkedin', 'aaj-ki-chai', 44, 'Day 42 · 3 stories for UPSC, Sun 17 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sun 17 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-17', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d045-chai-linkedin', 'aaj-ki-chai', 45, 'Day 43 · 3 stories for UPSC, Mon 18 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Mon 18 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-18', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d046-chai-linkedin', 'aaj-ki-chai', 46, 'Day 44 · 3 stories for UPSC, Tue 19 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Tue 19 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-19', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d047-chai-linkedin', 'aaj-ki-chai', 47, 'Day 45 · 3 stories for UPSC, Wed 20 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Wed 20 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-20', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d048-chai-linkedin', 'aaj-ki-chai', 48, 'Day 46 · 3 stories for UPSC, Thu 21 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Thu 21 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-21', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d050-chai-linkedin', 'aaj-ki-chai', 50, 'Day 48 · 3 stories for UPSC, Sat 23 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sat 23 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-23', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d051-chai-linkedin', 'aaj-ki-chai', 51, 'Day 49 · 3 stories for UPSC, Sun 24 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sun 24 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-24', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d052-chai-linkedin', 'aaj-ki-chai', 52, 'Day 50 · 3 stories for UPSC, Mon 25 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Mon 25 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-25', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d053-chai-linkedin', 'aaj-ki-chai', 53, 'Day 51 · 3 stories for UPSC, Tue 26 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Tue 26 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-26', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d054-chai-linkedin', 'aaj-ki-chai', 54, 'Day 52 · 3 stories for UPSC, Wed 27 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Wed 27 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-27', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d055-chai-linkedin', 'aaj-ki-chai', 55, 'Day 53 · 3 stories for UPSC, Thu 28 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Thu 28 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-28', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d057-chai-linkedin', 'aaj-ki-chai', 57, 'Day 55 · 3 stories for UPSC, Sat 30 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sat 30 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-30', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d058-chai-linkedin', 'aaj-ki-chai', 58, 'Day 56 · 3 stories for UPSC, Sun 31 Jan · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sun 31 Jan):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-01-31', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d059-chai-linkedin', 'aaj-ki-chai', 59, 'Day 57 · 3 stories for UPSC, Mon 1 Feb · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Mon 1 Feb):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-02-01', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d060-chai-linkedin', 'aaj-ki-chai', 60, 'Day 58 · 3 stories for UPSC, Tue 2 Feb · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Tue 2 Feb):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-02-02', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d061-chai-linkedin', 'aaj-ki-chai', 61, 'Day 59 · 3 stories for UPSC, Wed 3 Feb · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Wed 3 Feb):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-02-03', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d062-chai-linkedin', 'aaj-ki-chai', 62, 'Day 60 · 3 stories for UPSC, Thu 4 Feb · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Thu 4 Feb):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-02-04', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d064-chai-linkedin', 'aaj-ki-chai', 64, 'Day 62 · 3 stories for UPSC, Sat 6 Feb · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sat 6 Feb):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-02-06', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d065-chai-linkedin', 'aaj-ki-chai', 65, 'Day 63 · 3 stories for UPSC, Sun 7 Feb · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sun 7 Feb):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-02-07', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d066-chai-linkedin', 'aaj-ki-chai', 66, 'Day 64 · 3 stories for UPSC, Mon 8 Feb · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Mon 8 Feb):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-02-08', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d067-chai-linkedin', 'aaj-ki-chai', 67, 'Day 65 · 3 stories for UPSC, Tue 9 Feb · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Tue 9 Feb):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-02-09', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d068-chai-linkedin', 'aaj-ki-chai', 68, 'Day 66 · 3 stories for UPSC, Wed 10 Feb · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Wed 10 Feb):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-02-10', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d069-chai-linkedin', 'aaj-ki-chai', 69, 'Day 67 · 3 stories for UPSC, Thu 11 Feb · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Thu 11 Feb):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-02-11', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d071-chai-linkedin', 'aaj-ki-chai', 71, 'Day 69 · 3 stories for UPSC, Sat 13 Feb · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sat 13 Feb):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-02-13', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d072-chai-linkedin', 'aaj-ki-chai', 72, 'Day 70 · 3 stories for UPSC, Sun 14 Feb · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sun 14 Feb):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-02-14', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d073-chai-linkedin', 'aaj-ki-chai', 73, 'Day 71 · 3 stories for UPSC, Mon 15 Feb · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Mon 15 Feb):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-02-15', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d074-chai-linkedin', 'aaj-ki-chai', 74, 'Day 72 · 3 stories for UPSC, Tue 16 Feb · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Tue 16 Feb):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-02-16', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d075-chai-linkedin', 'aaj-ki-chai', 75, 'Day 73 · 3 stories for UPSC, Wed 17 Feb · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Wed 17 Feb):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-02-17', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d076-chai-linkedin', 'aaj-ki-chai', 76, 'Day 74 · 3 stories for UPSC, Thu 18 Feb · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Thu 18 Feb):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-02-18', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d078-chai-linkedin', 'aaj-ki-chai', 78, 'Day 76 · 3 stories for UPSC, Sat 20 Feb · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sat 20 Feb):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-02-20', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d079-chai-linkedin', 'aaj-ki-chai', 79, 'Day 77 · 3 stories for UPSC, Sun 21 Feb · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sun 21 Feb):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-02-21', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d080-chai-linkedin', 'aaj-ki-chai', 80, 'Day 78 · 3 stories for UPSC, Mon 22 Feb · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Mon 22 Feb):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-02-22', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d081-chai-linkedin', 'aaj-ki-chai', 81, 'Day 79 · 3 stories for UPSC, Tue 23 Feb · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Tue 23 Feb):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-02-23', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d082-chai-linkedin', 'aaj-ki-chai', 82, 'Day 80 · 3 stories for UPSC, Wed 24 Feb · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Wed 24 Feb):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-02-24', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d083-chai-linkedin', 'aaj-ki-chai', 83, 'Day 81 · 3 stories for UPSC, Thu 25 Feb · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Thu 25 Feb):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-02-25', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d085-chai-linkedin', 'aaj-ki-chai', 85, 'Day 83 · 3 stories for UPSC, Sat 27 Feb · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sat 27 Feb):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-02-27', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d086-chai-linkedin', 'aaj-ki-chai', 86, 'Day 84 · 3 stories for UPSC, Sun 28 Feb · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sun 28 Feb):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-02-28', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d087-chai-linkedin', 'aaj-ki-chai', 87, 'Day 85 · 3 stories for UPSC, Mon 1 Mar · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Mon 1 Mar):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-03-01', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d088-chai-linkedin', 'aaj-ki-chai', 88, 'Day 86 · 3 stories for UPSC, Tue 2 Mar · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Tue 2 Mar):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-03-02', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d089-chai-linkedin', 'aaj-ki-chai', 89, 'Day 87 · 3 stories for UPSC, Wed 3 Mar · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Wed 3 Mar):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-03-03', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d090-chai-linkedin', 'aaj-ki-chai', 90, 'Day 88 · 3 stories for UPSC, Thu 4 Mar · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Thu 4 Mar):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-03-04', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d092-chai-linkedin', 'aaj-ki-chai', 92, 'Day 90 · 3 stories for UPSC, Sat 6 Mar · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sat 6 Mar):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-03-06', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d093-chai-linkedin', 'aaj-ki-chai', 93, 'Day 91 · 3 stories for UPSC, Sun 7 Mar · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sun 7 Mar):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-03-07', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d094-chai-linkedin', 'aaj-ki-chai', 94, 'Day 92 · 3 stories for UPSC, Mon 8 Mar · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Mon 8 Mar):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-03-08', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d095-chai-linkedin', 'aaj-ki-chai', 95, 'Day 93 · 3 stories for UPSC, Tue 9 Mar · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Tue 9 Mar):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-03-09', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d096-chai-linkedin', 'aaj-ki-chai', 96, 'Day 94 · 3 stories for UPSC, Wed 10 Mar · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Wed 10 Mar):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-03-10', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d097-chai-linkedin', 'aaj-ki-chai', 97, 'Day 95 · 3 stories for UPSC, Thu 11 Mar · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Thu 11 Mar):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-03-11', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d099-chai-linkedin', 'aaj-ki-chai', 99, 'Day 97 · 3 stories for UPSC, Sat 13 Mar · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sat 13 Mar):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-03-13', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d100-chai-linkedin', 'aaj-ki-chai', 100, 'Day 98 · 3 stories for UPSC, Sun 14 Mar · LinkedIn', 'linkedin', 'post', 'en', 'Three stories from today''s news that matter for UPSC (Sun 14 Mar):

1. [story 1]
2. [story 2]
3. [story 3]

Why each one matters for Prelims and Mains, with a question to test yourself, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', 'https://aspiran.in/current-affairs/', '2027-03-14', 'draft', 'The three stories fill in from the day''s published Chai (6 am). Add the Image button''s picture if you like.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d007-rec-hello-youtube', 'on-camera', 7, 'Day 5 · Record: Aspiran क्या है? 45 सेकंड में · YouTube Short', 'youtube', 'short', 'hi', 'शीर्षक: Aspiran क्या है? 45 सेकंड में | UPSC हिंदी #shorts

विवरण:
पढ़ा हुआ याद कैसे रहे? | Aspiran: मुफ़्त, हिंदी + English
मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/', '2026-12-11', 'draft', 'Record first (phone upright, 9:16, 45-60 s).

Shots: चेहरा कैमरे पर, फ़ोन खड़ा (9:16)। बीच में 10 सेकंड का स्क्रीन रिकॉर्ड: ऐप का Today पेज।

Script:
[हुक] UPSC की तैयारी में सबसे बड़ी दिक़्क़त पढ़ना नहीं है। पढ़ा हुआ याद रखना है।

नमस्ते, मैं [आपका नाम], Aspiran से।

Aspiran एक मुफ़्त ऐप है, हिंदी और अंग्रेज़ी में। हर सुबह आज की चाय: दिन की ख़बरें UPSC की नज़र से। पिछले वर्षों के प्रश्न, UPSC की उत्तर-कुंजी के साथ। और रोज़ तीन सवाल, उसी से जो आपने पहले पढ़ा था, ताकि वो परीक्षा तक याद रहे।

[स्क्रीन: Today पेज, नीचे स्क्रॉल]

कोई टाइमर नहीं, कोई रैंक की दौड़ नहीं। बस रोज़ थोड़ा, और याद रहे।

लिंक बायो में है। कल सुबह की चाय पर मिलते हैं।

On screen: पढ़ा हुआ याद कैसे रहे? | Aspiran: मुफ़्त, हिंदी + English', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d007-rec-hello-instagram', 'on-camera', 7, 'Day 5 · Record: Aspiran क्या है? 45 सेकंड में · Reel', 'instagram', 'reel', 'hi', 'Aspiran क्या है? 45 सेकंड में 🎥
पढ़ा हुआ याद कैसे रहे? | Aspiran: मुफ़्त, हिंदी + English

लिंक बायो में।
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/', '2026-12-11', 'draft', 'The same video you record for today''s YouTube Short (What is Aspiran, in 45 seconds). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d007-rec-hello-facebook', 'on-camera', 7, 'Day 5 · Record: Aspiran क्या है? 45 सेकंड में · Facebook Reel', 'facebook', 'reel', 'hi', 'Aspiran क्या है? 45 सेकंड में
पढ़ा हुआ याद कैसे रहे? | Aspiran: मुफ़्त, हिंदी + English

मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}', 'https://aspiran.in/hi/', '2026-12-11', 'draft', 'The same video you record for today''s YouTube Short (What is Aspiran, in 45 seconds). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d007-rec-hello-x', 'on-camera', 7, 'Day 5 · Record: Aspiran क्या है? 45 सेकंड में · X video', 'x', 'video', 'hi', 'Aspiran क्या है? 45 सेकंड में 🎥
पढ़ा हुआ याद कैसे रहे? | Aspiran: मुफ़्त, हिंदी + English

मुफ़्त: {link}', 'https://aspiran.in/hi/', '2026-12-11', 'draft', 'The same video you record for today''s YouTube Short (What is Aspiran, in 45 seconds). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d010-rec-recall-youtube', 'on-camera', 10, 'Day 8 · Record: दोबारा पढ़ना बंद कीजिए · YouTube Short', 'youtube', 'short', 'hi', 'शीर्षक: दोबारा पढ़ना बंद कीजिए | UPSC हिंदी #shorts

विवरण:
दोबारा पढ़ना ≠ याद रहना | पढ़ो → किताब बंद → 3 सवाल
मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/', '2026-12-14', 'draft', 'Record first (phone upright, 9:16, 45-60 s).

Shots: चेहरा कैमरे पर। हाथ में एक किताब, ''बंद कीजिए'' पर किताब बंद करें।

Script:
[हुक] आप NCERT तीसरी बार पढ़ रहे हैं? रुकिए।

दोबारा पढ़ने में सब जाना-पहचाना लगता है, इसलिए लगता है कि याद है। पर परीक्षा में पन्ना सामने नहीं होता।

तरीका आसान है। एक अध्याय पढ़िए, फिर किताब बंद कीजिए [किताब बंद]। और ख़ुद से तीन सवाल पूछिए। जो नहीं आया, बस वही दोबारा देखिए।

अगले दिन वही तीन सवाल। फिर तीन दिन बाद। फिर एक हफ़्ते बाद।

याद करने की मेहनत ही चीज़ को टिकाती है।

Aspiran यही सवाल आपको रोज़ अपने-आप देता है, मुफ़्त। लिंक बायो में।

On screen: दोबारा पढ़ना ≠ याद रहना | पढ़ो → किताब बंद → 3 सवाल', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d010-rec-recall-instagram', 'on-camera', 10, 'Day 8 · Record: दोबारा पढ़ना बंद कीजिए · Reel', 'instagram', 'reel', 'hi', 'दोबारा पढ़ना बंद कीजिए 🎥
दोबारा पढ़ना ≠ याद रहना | पढ़ो → किताब बंद → 3 सवाल

लिंक बायो में।
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/', '2026-12-14', 'draft', 'The same video you record for today''s YouTube Short (Stop re-reading). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d010-rec-recall-facebook', 'on-camera', 10, 'Day 8 · Record: दोबारा पढ़ना बंद कीजिए · Facebook Reel', 'facebook', 'reel', 'hi', 'दोबारा पढ़ना बंद कीजिए
दोबारा पढ़ना ≠ याद रहना | पढ़ो → किताब बंद → 3 सवाल

मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}', 'https://aspiran.in/hi/', '2026-12-14', 'draft', 'The same video you record for today''s YouTube Short (Stop re-reading). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d010-rec-recall-x', 'on-camera', 10, 'Day 8 · Record: दोबारा पढ़ना बंद कीजिए · X video', 'x', 'video', 'hi', 'दोबारा पढ़ना बंद कीजिए 🎥
दोबारा पढ़ना ≠ याद रहना | पढ़ो → किताब बंद → 3 सवाल

मुफ़्त: {link}', 'https://aspiran.in/hi/', '2026-12-14', 'draft', 'The same video you record for today''s YouTube Short (Stop re-reading). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d012-rec-pyq-first-youtube', 'on-camera', 12, 'Day 10 · Record: PYQ पहले, किताब बाद में · YouTube Short', 'youtube', 'short', 'hi', 'शीर्षक: PYQ पहले, किताब बाद में | UPSC हिंदी #shorts

विवरण:
पहले PYQ, फिर किताब | क्या बार-बार आया? क्या कभी नहीं?
मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/', '2026-12-16', 'draft', 'Record first (phone upright, 9:16, 45-60 s).

Shots: चेहरा कैमरे पर। बीच में स्क्रीन रिकॉर्ड: aspiran.in/hi/pyq/ पर किसी एक विषय के प्रश्न।

Script:
[हुक] नया विषय शुरू करने से पहले एक काम कीजिए: पहले देखिए UPSC ने उस पर पूछा क्या है।

पिछले दस साल के प्रश्न एक जगह रखिए। आपको तीन चीज़ें दिखेंगी। कौन-सा हिस्सा बार-बार आता है। कौन-सा कभी नहीं आया। और कौन-सा जाल हर बार बिछाया जाता है।

[स्क्रीन: PYQ पेज, एक प्रश्न और उसका उत्तर]

अब किताब खोलिए। अब आपको पता है कि किस पन्ने पर कितना समय देना है।

सारे PYQs, UPSC की उत्तर-कुंजी के साथ, हिंदी में, मुफ़्त: लिंक बायो में।

On screen: पहले PYQ, फिर किताब | क्या बार-बार आया? क्या कभी नहीं?', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d012-rec-pyq-first-instagram', 'on-camera', 12, 'Day 10 · Record: PYQ पहले, किताब बाद में · Reel', 'instagram', 'reel', 'hi', 'PYQ पहले, किताब बाद में 🎥
पहले PYQ, फिर किताब | क्या बार-बार आया? क्या कभी नहीं?

लिंक बायो में।
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/', '2026-12-16', 'draft', 'The same video you record for today''s YouTube Short (PYQs first, the book after). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d012-rec-pyq-first-facebook', 'on-camera', 12, 'Day 10 · Record: PYQ पहले, किताब बाद में · Facebook Reel', 'facebook', 'reel', 'hi', 'PYQ पहले, किताब बाद में
पहले PYQ, फिर किताब | क्या बार-बार आया? क्या कभी नहीं?

मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}', 'https://aspiran.in/hi/', '2026-12-16', 'draft', 'The same video you record for today''s YouTube Short (PYQs first, the book after). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d012-rec-pyq-first-x', 'on-camera', 12, 'Day 10 · Record: PYQ पहले, किताब बाद में · X video', 'x', 'video', 'hi', 'PYQ पहले, किताब बाद में 🎥
पहले PYQ, फिर किताब | क्या बार-बार आया? क्या कभी नहीं?

मुफ़्त: {link}', 'https://aspiran.in/hi/', '2026-12-16', 'draft', 'The same video you record for today''s YouTube Short (PYQs first, the book after). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d014-rec-morning-ca-youtube', 'on-camera', 14, 'Day 12 · Record: करंट अफ़ेयर्स: सुबह के 10 मिनट · YouTube Short', 'youtube', 'short', 'hi', 'शीर्षक: करंट अफ़ेयर्स: सुबह के 10 मिनट | UPSC हिंदी #shorts

विवरण:
सुबह 10 मिनट | 3 ख़बरें → अगले दिन 3 सवाल → रविवार 10 सवाल
मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/', '2026-12-18', 'draft', 'Record first (phone upright, 9:16, 45-60 s).

Shots: सुबह की रोशनी, हाथ में चाय का कप। बीच में स्क्रीन रिकॉर्ड: ऐप में आज की चाय।

Script:
[हुक] रोज़ अख़बार में दो घंटे जाते हैं? UPSC को उसमें से बस थोड़ा चाहिए।

मेरा तरीका: सुबह दस मिनट। आज की तीन ख़बरें, और हर ख़बर के साथ एक सवाल: यह सिलेबस में कहाँ बैठती है?

[स्क्रीन: आज की चाय का एक कार्ड]

अगले दिन उन्हीं ख़बरों से तीन सवाल। और रविवार को पूरे हफ़्ते के दस सवाल।

बस इतना। ख़बर पढ़ना काम नहीं है, ख़बर याद रखना काम है।

Aspiran पर आज की चाय हर सुबह 6 बजे तैयार होती है, मुफ़्त। लिंक बायो में।

On screen: सुबह 10 मिनट | 3 ख़बरें → अगले दिन 3 सवाल → रविवार 10 सवाल', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d014-rec-morning-ca-instagram', 'on-camera', 14, 'Day 12 · Record: करंट अफ़ेयर्स: सुबह के 10 मिनट · Reel', 'instagram', 'reel', 'hi', 'करंट अफ़ेयर्स: सुबह के 10 मिनट 🎥
सुबह 10 मिनट | 3 ख़बरें → अगले दिन 3 सवाल → रविवार 10 सवाल

लिंक बायो में।
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/', '2026-12-18', 'draft', 'The same video you record for today''s YouTube Short (Current affairs in 10 morning minutes). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d014-rec-morning-ca-facebook', 'on-camera', 14, 'Day 12 · Record: करंट अफ़ेयर्स: सुबह के 10 मिनट · Facebook Reel', 'facebook', 'reel', 'hi', 'करंट अफ़ेयर्स: सुबह के 10 मिनट
सुबह 10 मिनट | 3 ख़बरें → अगले दिन 3 सवाल → रविवार 10 सवाल

मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}', 'https://aspiran.in/hi/', '2026-12-18', 'draft', 'The same video you record for today''s YouTube Short (Current affairs in 10 morning minutes). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d014-rec-morning-ca-x', 'on-camera', 14, 'Day 12 · Record: करंट अफ़ेयर्स: सुबह के 10 मिनट · X video', 'x', 'video', 'hi', 'करंट अफ़ेयर्स: सुबह के 10 मिनट 🎥
सुबह 10 मिनट | 3 ख़बरें → अगले दिन 3 सवाल → रविवार 10 सवाल

मुफ़्त: {link}', 'https://aspiran.in/hi/', '2026-12-18', 'draft', 'The same video you record for today''s YouTube Short (Current affairs in 10 morning minutes). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d017-rec-chai-demo-youtube', 'on-camera', 17, 'Day 15 · Record: आज की चाय कैसे पढ़ें (ऐप में) · YouTube Short', 'youtube', 'short', 'hi', 'शीर्षक: आज की चाय कैसे पढ़ें (ऐप में) | UPSC हिंदी #shorts

विवरण:
आज की चाय: ऐप में 2 मिनट
मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/', '2026-12-21', 'draft', 'Record first (phone upright, 9:16, 45-60 s).

Shots: पूरा स्क्रीन रिकॉर्ड (फ़ोन), आपकी आवाज़ ऊपर से। अंत में 3 सेकंड चेहरा।

Script:
[हुक] चलिए, आज की चाय साथ में पढ़ते हैं। दो मिनट से कम।

[ऐप खोलिए: Today] सबसे ऊपर आज की चाय। हर कार्ड एक ख़बर है।

[एक कार्ड खोलिए] ऊपर क्या हुआ, फिर UPSC के लिए क्यों ज़रूरी है, और सिलेबस का कौन-सा हिस्सा।

[नीचे स्क्रॉल] कुछ कार्ड पर एक छोटा सवाल है। जवाब दीजिए, ग़लत हो तो भी ठीक है।

[अगले दिन का स्क्रीन, अगर हो] कल यही ख़बरें आपसे सवाल बनकर मिलेंगी।

[चेहरा] बस इतना। रोज़ सुबह, मुफ़्त। लिंक बायो में।

On screen: आज की चाय: ऐप में 2 मिनट', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d017-rec-chai-demo-instagram', 'on-camera', 17, 'Day 15 · Record: आज की चाय कैसे पढ़ें (ऐप में) · Reel', 'instagram', 'reel', 'hi', 'आज की चाय कैसे पढ़ें (ऐप में) 🎥
आज की चाय: ऐप में 2 मिनट

लिंक बायो में।
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/', '2026-12-21', 'draft', 'The same video you record for today''s YouTube Short (How to read today''s Chai in the app). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d017-rec-chai-demo-facebook', 'on-camera', 17, 'Day 15 · Record: आज की चाय कैसे पढ़ें (ऐप में) · Facebook Reel', 'facebook', 'reel', 'hi', 'आज की चाय कैसे पढ़ें (ऐप में)
आज की चाय: ऐप में 2 मिनट

मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}', 'https://aspiran.in/hi/', '2026-12-21', 'draft', 'The same video you record for today''s YouTube Short (How to read today''s Chai in the app). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d017-rec-chai-demo-x', 'on-camera', 17, 'Day 15 · Record: आज की चाय कैसे पढ़ें (ऐप में) · X video', 'x', 'video', 'hi', 'आज की चाय कैसे पढ़ें (ऐप में) 🎥
आज की चाय: ऐप में 2 मिनट

मुफ़्त: {link}', 'https://aspiran.in/hi/', '2026-12-21', 'draft', 'The same video you record for today''s YouTube Short (How to read today''s Chai in the app). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d019-rec-hindi-medium-youtube', 'on-camera', 19, 'Day 17 · Record: हिंदी माध्यम से UPSC: सबसे बड़ी दिक़्क़त · YouTube Short', 'youtube', 'short', 'hi', 'शीर्षक: हिंदी माध्यम से UPSC: सबसे बड़ी दिक़्क़त | UPSC हिंदी #shorts

विवरण:
हिंदी माध्यम: 3 बातें | PYQ हिंदी में · शब्दावली · रोज़ लिखना
मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/', '2026-12-23', 'draft', 'Record first (phone upright, 9:16, 45-60 s).

Shots: चेहरा कैमरे पर, शांत जगह।

Script:
[हुक] हिंदी माध्यम से UPSC मुश्किल नहीं है। अच्छी सामग्री ढूँढना मुश्किल है।

ज़्यादातर चीज़ें पहले अंग्रेज़ी में आती हैं, हिंदी में बाद में, या आधी-अधूरी। और अनुवाद में कई बार मतलब बदल जाता है।

इसलिए तीन बातें। एक, UPSC के प्रश्न हिंदी में ही पढ़िए, उसी भाषा में जिसमें परीक्षा देंगे। दो, शब्दावली की अपनी एक छोटी सूची बनाइए: अनुच्छेद, रिट, संघवाद। तीन, रोज़ थोड़ा लिखिए, हिंदी में।

हमने Aspiran इसी के लिए बनाया: ख़बरें, PYQs और नोट्स, हिंदी और अंग्रेज़ी दोनों में, एक साथ। मुफ़्त। लिंक बायो में।

On screen: हिंदी माध्यम: 3 बातें | PYQ हिंदी में · शब्दावली · रोज़ लिखना', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d019-rec-hindi-medium-instagram', 'on-camera', 19, 'Day 17 · Record: हिंदी माध्यम से UPSC: सबसे बड़ी दिक़्क़त · Reel', 'instagram', 'reel', 'hi', 'हिंदी माध्यम से UPSC: सबसे बड़ी दिक़्क़त 🎥
हिंदी माध्यम: 3 बातें | PYQ हिंदी में · शब्दावली · रोज़ लिखना

लिंक बायो में।
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/', '2026-12-23', 'draft', 'The same video you record for today''s YouTube Short (UPSC in Hindi medium: the real problem). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d019-rec-hindi-medium-facebook', 'on-camera', 19, 'Day 17 · Record: हिंदी माध्यम से UPSC: सबसे बड़ी दिक़्क़त · Facebook Reel', 'facebook', 'reel', 'hi', 'हिंदी माध्यम से UPSC: सबसे बड़ी दिक़्क़त
हिंदी माध्यम: 3 बातें | PYQ हिंदी में · शब्दावली · रोज़ लिखना

मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}', 'https://aspiran.in/hi/', '2026-12-23', 'draft', 'The same video you record for today''s YouTube Short (UPSC in Hindi medium: the real problem). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d019-rec-hindi-medium-x', 'on-camera', 19, 'Day 17 · Record: हिंदी माध्यम से UPSC: सबसे बड़ी दिक़्क़त · X video', 'x', 'video', 'hi', 'हिंदी माध्यम से UPSC: सबसे बड़ी दिक़्क़त 🎥
हिंदी माध्यम: 3 बातें | PYQ हिंदी में · शब्दावली · रोज़ लिखना

मुफ़्त: {link}', 'https://aspiran.in/hi/', '2026-12-23', 'draft', 'The same video you record for today''s YouTube Short (UPSC in Hindi medium: the real problem). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d021-rec-three-questions-youtube', 'on-camera', 21, 'Day 19 · Record: रोज़ 3 सवाल: सबसे छोटी आदत · YouTube Short', 'youtube', 'short', 'hi', 'शीर्षक: रोज़ 3 सवाल: सबसे छोटी आदत | UPSC हिंदी #shorts

विवरण:
रोज़ 3 सवाल · 1 मिनट
मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/', '2026-12-25', 'draft', 'Record first (phone upright, 9:16, 45-60 s).

Shots: चेहरा कैमरे पर। बीच में स्क्रीन रिकॉर्ड: ऐप में रोज़ के तीन सवाल।

Script:
[हुक] UPSC की सबसे छोटी आदत, जो सबसे ज़्यादा काम आती है: रोज़ तीन सवाल।

नया पढ़ने से पहले, पुराने से तीन सवाल। एक मिनट लगता है।

[स्क्रीन: तीन सवाल, एक का जवाब]

जो सही गया, वो कुछ दिन बाद फिर आएगा। जो ग़लत गया, वो कल ही फिर आएगा।

कोई स्कोर नहीं, कोई रैंक नहीं। बस याद।

Aspiran ये तीन सवाल आपके पढ़े हुए से अपने-आप बनाता है, मुफ़्त। लिंक बायो में।

On screen: रोज़ 3 सवाल · 1 मिनट', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d021-rec-three-questions-instagram', 'on-camera', 21, 'Day 19 · Record: रोज़ 3 सवाल: सबसे छोटी आदत · Reel', 'instagram', 'reel', 'hi', 'रोज़ 3 सवाल: सबसे छोटी आदत 🎥
रोज़ 3 सवाल · 1 मिनट

लिंक बायो में।
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/', '2026-12-25', 'draft', 'The same video you record for today''s YouTube Short (Three questions a day). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d021-rec-three-questions-facebook', 'on-camera', 21, 'Day 19 · Record: रोज़ 3 सवाल: सबसे छोटी आदत · Facebook Reel', 'facebook', 'reel', 'hi', 'रोज़ 3 सवाल: सबसे छोटी आदत
रोज़ 3 सवाल · 1 मिनट

मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}', 'https://aspiran.in/hi/', '2026-12-25', 'draft', 'The same video you record for today''s YouTube Short (Three questions a day). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d021-rec-three-questions-x', 'on-camera', 21, 'Day 19 · Record: रोज़ 3 सवाल: सबसे छोटी आदत · X video', 'x', 'video', 'hi', 'रोज़ 3 सवाल: सबसे छोटी आदत 🎥
रोज़ 3 सवाल · 1 मिनट

मुफ़्त: {link}', 'https://aspiran.in/hi/', '2026-12-25', 'draft', 'The same video you record for today''s YouTube Short (Three questions a day). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d024-rec-dm-game-youtube', 'on-camera', 24, 'Day 22 · Record: एक हफ़्ते के लिए DM बनिए · YouTube Short', 'youtube', 'short', 'hi', 'शीर्षक: एक हफ़्ते के लिए DM बनिए | UPSC हिंदी #shorts

विवरण:
DM बनिए, 5 दिन के लिए | मुफ़्त गेम: aspiran.in/dispatch
मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/', '2026-12-28', 'draft', 'Record first (phone upright, 9:16, 45-60 s).

Shots: स्क्रीन रिकॉर्ड: aspiran.in/dispatch (IAS या IPS चुनिए, एक संकट, फ़्लैशबैक सवाल)। शुरू और अंत में चेहरा।

Script:
[हुक] अगर कल सुबह आप किसी ज़िले के DM बन जाएँ, तो पहला फ़ैसला क्या होगा?

[स्क्रीन: गेम खुलता है, IAS चुनिए] District Dispatch एक मुफ़्त गेम है। पाँच दिन, एक ज़िला। पानी की कमी, बाढ़, डेंगू, ठेकेदार, नेता।

[एक संकट चुनिए] हर फ़ैसले का असर है। और बीच में UPSC का एक सवाल आता है: सही जवाब दिया, तो एक ख़ास चाल खुलती है।

[अंत का ग्रेड] आख़िर में आपकी ACR रिपोर्ट।

[चेहरा] खेलिए, और कमेंट में अपना ग्रेड बताइए। लिंक बायो में।

On screen: DM बनिए, 5 दिन के लिए | मुफ़्त गेम: aspiran.in/dispatch', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d024-rec-dm-game-instagram', 'on-camera', 24, 'Day 22 · Record: एक हफ़्ते के लिए DM बनिए · Reel', 'instagram', 'reel', 'hi', 'एक हफ़्ते के लिए DM बनिए 🎥
DM बनिए, 5 दिन के लिए | मुफ़्त गेम: aspiran.in/dispatch

लिंक बायो में।
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/', '2026-12-28', 'draft', 'The same video you record for today''s YouTube Short (Be a DM for a week). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d024-rec-dm-game-facebook', 'on-camera', 24, 'Day 22 · Record: एक हफ़्ते के लिए DM बनिए · Facebook Reel', 'facebook', 'reel', 'hi', 'एक हफ़्ते के लिए DM बनिए
DM बनिए, 5 दिन के लिए | मुफ़्त गेम: aspiran.in/dispatch

मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}', 'https://aspiran.in/hi/', '2026-12-28', 'draft', 'The same video you record for today''s YouTube Short (Be a DM for a week). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d024-rec-dm-game-x', 'on-camera', 24, 'Day 22 · Record: एक हफ़्ते के लिए DM बनिए · X video', 'x', 'video', 'hi', 'एक हफ़्ते के लिए DM बनिए 🎥
DM बनिए, 5 दिन के लिए | मुफ़्त गेम: aspiran.in/dispatch

मुफ़्त: {link}', 'https://aspiran.in/hi/', '2026-12-28', 'draft', 'The same video you record for today''s YouTube Short (Be a DM for a week). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d026-rec-mains-150-youtube', 'on-camera', 26, 'Day 24 · Record: मेन्स का उत्तर: 150 शब्द का ढाँचा · YouTube Short', 'youtube', 'short', 'hi', 'शीर्षक: मेन्स का उत्तर: 150 शब्द का ढाँचा | UPSC हिंदी #shorts

विवरण:
150 शब्द = शुरुआत + 3-4 बिंदु + निष्कर्ष
मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/', '2026-12-30', 'draft', 'Record first (phone upright, 9:16, 45-60 s).

Shots: चेहरा कैमरे पर, साथ में एक काग़ज़ पर तीन डिब्बे बनाकर दिखाइए।

Script:
[हुक] मेन्स में 150 शब्द का उत्तर। सात मिनट। शुरू कहाँ से करें?

तीन डिब्बे। [काग़ज़ दिखाइए]

पहला, दो लाइन की शुरुआत: प्रश्न का मुख्य शब्द, और एक तथ्य या परिभाषा।

दूसरा, बीच में तीन-चार बिंदु। हर बिंदु एक लाइन, हो सके तो एक उदाहरण के साथ।

तीसरा, एक लाइन का निष्कर्ष, आगे की राह।

बस। हर दिन एक प्रश्न, इसी ढाँचे में।

पिछले वर्षों के मेन्स प्रश्न, हिंदी में, मुफ़्त: लिंक बायो में।

On screen: 150 शब्द = शुरुआत + 3-4 बिंदु + निष्कर्ष', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d026-rec-mains-150-instagram', 'on-camera', 26, 'Day 24 · Record: मेन्स का उत्तर: 150 शब्द का ढाँचा · Reel', 'instagram', 'reel', 'hi', 'मेन्स का उत्तर: 150 शब्द का ढाँचा 🎥
150 शब्द = शुरुआत + 3-4 बिंदु + निष्कर्ष

लिंक बायो में।
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/', '2026-12-30', 'draft', 'The same video you record for today''s YouTube Short (A 150-word Mains answer frame). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d026-rec-mains-150-facebook', 'on-camera', 26, 'Day 24 · Record: मेन्स का उत्तर: 150 शब्द का ढाँचा · Facebook Reel', 'facebook', 'reel', 'hi', 'मेन्स का उत्तर: 150 शब्द का ढाँचा
150 शब्द = शुरुआत + 3-4 बिंदु + निष्कर्ष

मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}', 'https://aspiran.in/hi/', '2026-12-30', 'draft', 'The same video you record for today''s YouTube Short (A 150-word Mains answer frame). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d026-rec-mains-150-x', 'on-camera', 26, 'Day 24 · Record: मेन्स का उत्तर: 150 शब्द का ढाँचा · X video', 'x', 'video', 'hi', 'मेन्स का उत्तर: 150 शब्द का ढाँचा 🎥
150 शब्द = शुरुआत + 3-4 बिंदु + निष्कर्ष

मुफ़्त: {link}', 'https://aspiran.in/hi/', '2026-12-30', 'draft', 'The same video you record for today''s YouTube Short (A 150-word Mains answer frame). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d031-rec-pods-youtube', 'on-camera', 31, 'Day 29 · Record: अकेले पढ़ाई, पर अकेले नहीं · YouTube Short', 'youtube', 'short', 'hi', 'शीर्षक: अकेले पढ़ाई, पर अकेले नहीं | UPSC हिंदी #shorts

विवरण:
अकेले पढ़ाई, पर अकेले नहीं
मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/', '2027-01-04', 'draft', 'Record first (phone upright, 9:16, 45-60 s).

Shots: चेहरा कैमरे पर, नरम आवाज़। बीच में स्क्रीन: ऐप में पॉड।

Script:
[हुक] UPSC की तैयारी अकेले होती है। पर अकेलापन ज़रूरी नहीं।

साल लंबा है। कुछ दिन अच्छे जाते हैं, कुछ नहीं। ऐसे में चार-पाँच लोग चाहिए, जो उसी रास्ते पर हैं।

Aspiran में इसे पॉड कहते हैं: छोटा ग्रुप, एक जैसा लक्ष्य। रोज़ की चाय साथ, सवाल साथ।

[स्क्रीन: पॉड]

कोई तुलना नहीं, कोई लीडरबोर्ड नहीं। बस साथ।

लिंक बायो में।

On screen: अकेले पढ़ाई, पर अकेले नहीं', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d031-rec-pods-instagram', 'on-camera', 31, 'Day 29 · Record: अकेले पढ़ाई, पर अकेले नहीं · Reel', 'instagram', 'reel', 'hi', 'अकेले पढ़ाई, पर अकेले नहीं 🎥
अकेले पढ़ाई, पर अकेले नहीं

लिंक बायो में।
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/', '2027-01-04', 'draft', 'The same video you record for today''s YouTube Short (Studying alone, not alone). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d031-rec-pods-facebook', 'on-camera', 31, 'Day 29 · Record: अकेले पढ़ाई, पर अकेले नहीं · Facebook Reel', 'facebook', 'reel', 'hi', 'अकेले पढ़ाई, पर अकेले नहीं
अकेले पढ़ाई, पर अकेले नहीं

मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}', 'https://aspiran.in/hi/', '2027-01-04', 'draft', 'The same video you record for today''s YouTube Short (Studying alone, not alone). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d031-rec-pods-x', 'on-camera', 31, 'Day 29 · Record: अकेले पढ़ाई, पर अकेले नहीं · X video', 'x', 'video', 'hi', 'अकेले पढ़ाई, पर अकेले नहीं 🎥
अकेले पढ़ाई, पर अकेले नहीं

मुफ़्त: {link}', 'https://aspiran.in/hi/', '2027-01-04', 'draft', 'The same video you record for today''s YouTube Short (Studying alone, not alone). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d033-rec-ncert-youtube', 'on-camera', 33, 'Day 31 · Record: NCERT का एक अध्याय, सही तरीके से · YouTube Short', 'youtube', 'short', 'hi', 'शीर्षक: NCERT का एक अध्याय, सही तरीके से | UPSC हिंदी #shorts

विवरण:
5 मिनट झलक · 25 मिनट पढ़ना · 10 मिनट ख़ुद से सवाल
मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/', '2027-01-06', 'draft', 'Record first (phone upright, 9:16, 45-60 s).

Shots: टेबल पर NCERT, ऊपर से शॉट (हाथ और किताब), आवाज़ ऊपर से।

Script:
[हुक] NCERT का एक अध्याय। 40 मिनट। ऐसे पढ़िए।

पहले पाँच मिनट: अध्याय के शीर्षक और उप-शीर्षक पढ़िए, बस। दिमाग़ में नक़्शा बन जाता है।

फिर 25 मिनट: पूरा अध्याय, बिना हाइलाइटर। हाइलाइट करना पढ़ने जैसा लगता है, होता नहीं।

आख़िरी दस मिनट: किताब बंद। उप-शीर्षक से तीन सवाल बनाइए और जवाब लिखिए।

कल वही तीन सवाल फिर।

Aspiran पर हर विषय के ऐसे सवाल पहले से तैयार हैं, मुफ़्त। लिंक बायो में।

On screen: 5 मिनट झलक · 25 मिनट पढ़ना · 10 मिनट ख़ुद से सवाल', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d033-rec-ncert-instagram', 'on-camera', 33, 'Day 31 · Record: NCERT का एक अध्याय, सही तरीके से · Reel', 'instagram', 'reel', 'hi', 'NCERT का एक अध्याय, सही तरीके से 🎥
5 मिनट झलक · 25 मिनट पढ़ना · 10 मिनट ख़ुद से सवाल

लिंक बायो में।
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/', '2027-01-06', 'draft', 'The same video you record for today''s YouTube Short (One NCERT chapter, the right way). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d033-rec-ncert-facebook', 'on-camera', 33, 'Day 31 · Record: NCERT का एक अध्याय, सही तरीके से · Facebook Reel', 'facebook', 'reel', 'hi', 'NCERT का एक अध्याय, सही तरीके से
5 मिनट झलक · 25 मिनट पढ़ना · 10 मिनट ख़ुद से सवाल

मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}', 'https://aspiran.in/hi/', '2027-01-06', 'draft', 'The same video you record for today''s YouTube Short (One NCERT chapter, the right way). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d033-rec-ncert-x', 'on-camera', 33, 'Day 31 · Record: NCERT का एक अध्याय, सही तरीके से · X video', 'x', 'video', 'hi', 'NCERT का एक अध्याय, सही तरीके से 🎥
5 मिनट झलक · 25 मिनट पढ़ना · 10 मिनट ख़ुद से सवाल

मुफ़्त: {link}', 'https://aspiran.in/hi/', '2027-01-06', 'draft', 'The same video you record for today''s YouTube Short (One NCERT chapter, the right way). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d035-rec-sunday-ten-youtube', 'on-camera', 35, 'Day 33 · Record: रविवार: पूरे हफ़्ते के 10 सवाल · YouTube Short', 'youtube', 'short', 'hi', 'शीर्षक: रविवार: पूरे हफ़्ते के 10 सवाल | UPSC हिंदी #shorts

विवरण:
रविवार = 10 सवाल, बिना देखे
मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/', '2027-01-08', 'draft', 'Record first (phone upright, 9:16, 45-60 s).

Shots: चेहरा कैमरे पर। बीच में स्क्रीन: हफ़्ते की चाय।

Script:
[हुक] हफ़्ते भर की ख़बरें पढ़ीं। रविवार को कितनी याद हैं?

रविवार को नया कुछ मत पढ़िए। बस पूरे हफ़्ते से दस सवाल। बिना देखे।

जो सात से ऊपर गया, बढ़िया। जो नहीं, वो ख़बरें अगले हफ़्ते फिर आएँगी।

[स्क्रीन: हफ़्ते की चाय]

महीने के अंत में आप देखेंगे: करंट अफ़ेयर्स का ढेर नहीं, एक साफ़ सूची है जो याद है।

Aspiran पर हफ़्ते की चाय हर रविवार, मुफ़्त। लिंक बायो में।

On screen: रविवार = 10 सवाल, बिना देखे', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d035-rec-sunday-ten-instagram', 'on-camera', 35, 'Day 33 · Record: रविवार: पूरे हफ़्ते के 10 सवाल · Reel', 'instagram', 'reel', 'hi', 'रविवार: पूरे हफ़्ते के 10 सवाल 🎥
रविवार = 10 सवाल, बिना देखे

लिंक बायो में।
#UPSC #UPSCHindi #IAS', 'https://aspiran.in/hi/', '2027-01-08', 'draft', 'The same video you record for today''s YouTube Short (Sunday: ten questions on the week). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d035-rec-sunday-ten-facebook', 'on-camera', 35, 'Day 33 · Record: रविवार: पूरे हफ़्ते के 10 सवाल · Facebook Reel', 'facebook', 'reel', 'hi', 'रविवार: पूरे हफ़्ते के 10 सवाल
रविवार = 10 सवाल, बिना देखे

मुफ़्त ऐप, हिंदी और अंग्रेज़ी में: {link}', 'https://aspiran.in/hi/', '2027-01-08', 'draft', 'The same video you record for today''s YouTube Short (Sunday: ten questions on the week). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
INSERT INTO mkt_posts (id, campaign, plan_day, title, channel, format, lang, body, target, due, status, notes, created_by, created_at, updated_at) VALUES ('d035-rec-sunday-ten-x', 'on-camera', 35, 'Day 33 · Record: रविवार: पूरे हफ़्ते के 10 सवाल · X video', 'x', 'video', 'hi', 'रविवार: पूरे हफ़्ते के 10 सवाल 🎥
रविवार = 10 सवाल, बिना देखे

मुफ़्त: {link}', 'https://aspiran.in/hi/', '2027-01-08', 'draft', 'The same video you record for today''s YouTube Short (Sunday: ten questions on the week). Script and shots: in that post''s notes.', 'plan', '2026-12-10T00:00:00Z', '2026-12-10T00:00:00Z') ON CONFLICT(id) DO NOTHING;
