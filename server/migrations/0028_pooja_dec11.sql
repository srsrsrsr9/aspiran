-- Pooja's 10 and 11 Dec 2026 notes (artefacts/marketing-system-2026-12-04/apply_dec11.py). Safe to run twice.
--   npx wrangler d1 execute upsc-pods --env production --remote --file=migrations/0028_pooja_dec11.sql
-- Touches only posts that were never posted.
UPDATE mkt_campaigns SET name = 'आज की चाय on Facebook (Hindi)', aim = 'The day''s Chai stories, with their facts and a quiz question, on the Aspiran Facebook page and in Hindi groups. (ShareChat, Moj and Josh dropped 10 Dec 2026.)' WHERE id = 'hindi-belt-video';
-- ShareChat, Moj and Josh: dropped (any day, made by the plan or by hand).
DELETE FROM mkt_posts WHERE channel IN ('sharechat', 'moj', 'josh') AND status IN ('draft', 'ready') AND posted_at IS NULL AND id NOT IN (SELECT content FROM mkt_touch);
-- 8 and 9 Dec were not posted: the start date wasn't fixed then (Pooja, 11 Dec).
UPDATE mkt_posts SET status = 'skipped', notes = trim(coalesce(notes, '') || char(10) || 'Not posted: the posting start date was not fixed yet (Pooja, 11 Dec 2026).'), updated_at = '2026-12-11T00:00:00Z' WHERE due IN ('2026-12-08', '2026-12-09') AND status IN ('draft', 'ready') AND posted_at IS NULL;
-- Chai, Hafte ki chai and Yaad hai posts carry the stories, facts and a question (filled from the published Chai).
UPDATE mkt_posts SET title = 'Day 5 · आज की चाय, 11 दिसंबर · Post', format = 'post', body = '☕ आज की चाय, 11 दिसंबर: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd007-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 5 · Today''s Chai, Fri 11 Dec · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Fri 11 Dec) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd007-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 5 · आज की चाय, 11 दिसंबर · Telegram', format = 'channel', body = '☕ आज की चाय, 11 दिसंबर
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd007-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 5 · आज की चाय, 11 दिसंबर · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 11 दिसंबर

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd007-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 5 · आज की चाय, 11 दिसंबर · Facebook post', format = 'post', body = '☕ आज की चाय, 11 दिसंबर
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd007-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · आज की चाय, 12 दिसंबर · Post', format = 'post', body = '☕ आज की चाय, 12 दिसंबर: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd008-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · Today''s Chai, Sat 12 Dec · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sat 12 Dec) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd008-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · आज की चाय, 12 दिसंबर · Telegram', format = 'channel', body = '☕ आज की चाय, 12 दिसंबर
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd008-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · आज की चाय, 12 दिसंबर · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 12 दिसंबर

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd008-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · आज की चाय, 12 दिसंबर · Facebook post', format = 'post', body = '☕ आज की चाय, 12 दिसंबर
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd008-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · हफ़्ते की चाय · WhatsApp forward', format = 'forward', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd008-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · हफ़्ते की चाय · Telegram', format = 'channel', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd008-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · हफ़्ते की चाय · X', format = 'post', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए:
[हफ़्ते की ख़बरें]

हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd008-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · हफ़्ते की चाय · Facebook groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd008-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · हफ़्ते की चाय · Telegram study groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd008-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 6 · 3 stories for UPSC, Sat 12 Dec · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sat 12 Dec):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd008-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 7 · आज की चाय, 13 दिसंबर · Post', format = 'post', body = '☕ आज की चाय, 13 दिसंबर: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd009-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 7 · Today''s Chai, Sun 13 Dec · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sun 13 Dec) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd009-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 7 · आज की चाय, 13 दिसंबर · Telegram', format = 'channel', body = '☕ आज की चाय, 13 दिसंबर
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd009-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 7 · आज की चाय, 13 दिसंबर · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 13 दिसंबर

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd009-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 7 · आज की चाय, 13 दिसंबर · Facebook post', format = 'post', body = '☕ आज की चाय, 13 दिसंबर
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd009-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 7 · 3 stories for UPSC, Sun 13 Dec · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sun 13 Dec):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd009-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 8 · आज की चाय, 14 दिसंबर · Post', format = 'post', body = '☕ आज की चाय, 14 दिसंबर: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd010-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 8 · Today''s Chai, Mon 14 Dec · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Mon 14 Dec) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd010-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 8 · आज की चाय, 14 दिसंबर · Telegram', format = 'channel', body = '☕ आज की चाय, 14 दिसंबर
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd010-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 8 · आज की चाय, 14 दिसंबर · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 14 दिसंबर

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd010-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 8 · आज की चाय, 14 दिसंबर · Facebook post', format = 'post', body = '☕ आज की चाय, 14 दिसंबर
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd010-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 8 · 3 stories for UPSC, Mon 14 Dec · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Mon 14 Dec):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd010-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 9 · आज की चाय, 15 दिसंबर · Post', format = 'post', body = '☕ आज की चाय, 15 दिसंबर: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd011-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 9 · Today''s Chai, Tue 15 Dec · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Tue 15 Dec) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd011-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 9 · आज की चाय, 15 दिसंबर · Telegram', format = 'channel', body = '☕ आज की चाय, 15 दिसंबर
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd011-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 9 · आज की चाय, 15 दिसंबर · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 15 दिसंबर

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd011-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 9 · आज की चाय, 15 दिसंबर · Facebook post', format = 'post', body = '☕ आज की चाय, 15 दिसंबर
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd011-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 9 · 3 stories for UPSC, Tue 15 Dec · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Tue 15 Dec):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd011-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 10 · आज की चाय, 16 दिसंबर · Post', format = 'post', body = '☕ आज की चाय, 16 दिसंबर: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd012-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 10 · Today''s Chai, Wed 16 Dec · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Wed 16 Dec) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd012-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 10 · आज की चाय, 16 दिसंबर · Telegram', format = 'channel', body = '☕ आज की चाय, 16 दिसंबर
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd012-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 10 · आज की चाय, 16 दिसंबर · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 16 दिसंबर

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd012-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 10 · आज की चाय, 16 दिसंबर · Facebook post', format = 'post', body = '☕ आज की चाय, 16 दिसंबर
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd012-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 10 · याद है? (याद है?) · Telegram poll', format = 'poll', body = '🤔 याद है? पिछले हफ़्ते की एक ख़बर से (बिना देखे जवाब दीजिए):

[सवाल]
[विकल्प]

पोल में जवाब दीजिए। सही उत्तर रात 9 बजे: [जवाब]

ऐसे और सवाल, मुफ़्त: {link}', notes = 'Make a Telegram quiz poll with the question and the four options; post the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd012-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 10 · याद है? (याद है?) · X poll', format = 'poll', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से (बिना गूगल किए)
[सवाल]
[विकल्प]

उत्तर रात 9 बजे, इसी थ्रेड में: [जवाब]
ऐसे और सवाल, मुफ़्त: {link}', notes = 'Poll with A/B/C/D; reply with the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd012-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 10 · याद है? (याद है?) · WhatsApp status', format = 'story', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से:
[सवाल]
[विकल्प]

जवाब शाम को: [जवाब]
रोज़ के सवाल, मुफ़्त: {link}', notes = 'Fills in from the Chai of a week before.' WHERE id = 'd012-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 10 · 3 stories for UPSC, Wed 16 Dec · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Wed 16 Dec):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd012-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 11 · आज की चाय, 17 दिसंबर · Post', format = 'post', body = '☕ आज की चाय, 17 दिसंबर: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd013-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 11 · Today''s Chai, Thu 17 Dec · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Thu 17 Dec) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd013-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 11 · आज की चाय, 17 दिसंबर · Telegram', format = 'channel', body = '☕ आज की चाय, 17 दिसंबर
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd013-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 11 · आज की चाय, 17 दिसंबर · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 17 दिसंबर

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd013-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 11 · आज की चाय, 17 दिसंबर · Facebook post', format = 'post', body = '☕ आज की चाय, 17 दिसंबर
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd013-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 11 · 3 stories for UPSC, Thu 17 Dec · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Thu 17 Dec):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd013-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 12 · आज की चाय, 18 दिसंबर · Post', format = 'post', body = '☕ आज की चाय, 18 दिसंबर: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd014-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 12 · Today''s Chai, Fri 18 Dec · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Fri 18 Dec) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd014-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 12 · आज की चाय, 18 दिसंबर · Telegram', format = 'channel', body = '☕ आज की चाय, 18 दिसंबर
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd014-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 12 · आज की चाय, 18 दिसंबर · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 18 दिसंबर

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd014-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 12 · आज की चाय, 18 दिसंबर · Facebook post', format = 'post', body = '☕ आज की चाय, 18 दिसंबर
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd014-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · आज की चाय, 19 दिसंबर · Post', format = 'post', body = '☕ आज की चाय, 19 दिसंबर: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd015-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · Today''s Chai, Sat 19 Dec · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sat 19 Dec) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd015-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · आज की चाय, 19 दिसंबर · Telegram', format = 'channel', body = '☕ आज की चाय, 19 दिसंबर
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd015-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · आज की चाय, 19 दिसंबर · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 19 दिसंबर

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd015-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · आज की चाय, 19 दिसंबर · Facebook post', format = 'post', body = '☕ आज की चाय, 19 दिसंबर
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd015-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · हफ़्ते की चाय · WhatsApp forward', format = 'forward', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd015-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · हफ़्ते की चाय · Telegram', format = 'channel', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd015-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · हफ़्ते की चाय · X', format = 'post', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए:
[हफ़्ते की ख़बरें]

हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd015-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · हफ़्ते की चाय · Facebook groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd015-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · हफ़्ते की चाय · Telegram study groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd015-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 13 · 3 stories for UPSC, Sat 19 Dec · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sat 19 Dec):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd015-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 14 · आज की चाय, 20 दिसंबर · Post', format = 'post', body = '☕ आज की चाय, 20 दिसंबर: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd016-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 14 · Today''s Chai, Sun 20 Dec · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sun 20 Dec) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd016-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 14 · आज की चाय, 20 दिसंबर · Telegram', format = 'channel', body = '☕ आज की चाय, 20 दिसंबर
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd016-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 14 · आज की चाय, 20 दिसंबर · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 20 दिसंबर

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd016-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 14 · आज की चाय, 20 दिसंबर · Facebook post', format = 'post', body = '☕ आज की चाय, 20 दिसंबर
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd016-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 14 · 3 stories for UPSC, Sun 20 Dec · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sun 20 Dec):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd016-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 15 · आज की चाय, 21 दिसंबर · Post', format = 'post', body = '☕ आज की चाय, 21 दिसंबर: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd017-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 15 · Today''s Chai, Mon 21 Dec · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Mon 21 Dec) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd017-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 15 · आज की चाय, 21 दिसंबर · Telegram', format = 'channel', body = '☕ आज की चाय, 21 दिसंबर
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd017-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 15 · आज की चाय, 21 दिसंबर · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 21 दिसंबर

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd017-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 15 · आज की चाय, 21 दिसंबर · Facebook post', format = 'post', body = '☕ आज की चाय, 21 दिसंबर
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd017-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 15 · 3 stories for UPSC, Mon 21 Dec · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Mon 21 Dec):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd017-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 16 · आज की चाय, 22 दिसंबर · Post', format = 'post', body = '☕ आज की चाय, 22 दिसंबर: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd018-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 16 · Today''s Chai, Tue 22 Dec · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Tue 22 Dec) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd018-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 16 · आज की चाय, 22 दिसंबर · Telegram', format = 'channel', body = '☕ आज की चाय, 22 दिसंबर
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd018-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 16 · आज की चाय, 22 दिसंबर · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 22 दिसंबर

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd018-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 16 · आज की चाय, 22 दिसंबर · Facebook post', format = 'post', body = '☕ आज की चाय, 22 दिसंबर
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd018-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 16 · 3 stories for UPSC, Tue 22 Dec · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Tue 22 Dec):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd018-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 17 · आज की चाय, 23 दिसंबर · Post', format = 'post', body = '☕ आज की चाय, 23 दिसंबर: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd019-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 17 · Today''s Chai, Wed 23 Dec · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Wed 23 Dec) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd019-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 17 · आज की चाय, 23 दिसंबर · Telegram', format = 'channel', body = '☕ आज की चाय, 23 दिसंबर
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd019-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 17 · आज की चाय, 23 दिसंबर · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 23 दिसंबर

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd019-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 17 · आज की चाय, 23 दिसंबर · Facebook post', format = 'post', body = '☕ आज की चाय, 23 दिसंबर
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd019-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 17 · याद है? (याद है?) · Telegram poll', format = 'poll', body = '🤔 याद है? पिछले हफ़्ते की एक ख़बर से (बिना देखे जवाब दीजिए):

[सवाल]
[विकल्प]

पोल में जवाब दीजिए। सही उत्तर रात 9 बजे: [जवाब]

ऐसे और सवाल, मुफ़्त: {link}', notes = 'Make a Telegram quiz poll with the question and the four options; post the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd019-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 17 · याद है? (याद है?) · X poll', format = 'poll', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से (बिना गूगल किए)
[सवाल]
[विकल्प]

उत्तर रात 9 बजे, इसी थ्रेड में: [जवाब]
ऐसे और सवाल, मुफ़्त: {link}', notes = 'Poll with A/B/C/D; reply with the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd019-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 17 · याद है? (याद है?) · WhatsApp status', format = 'story', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से:
[सवाल]
[विकल्प]

जवाब शाम को: [जवाब]
रोज़ के सवाल, मुफ़्त: {link}', notes = 'Fills in from the Chai of a week before.' WHERE id = 'd019-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 17 · 3 stories for UPSC, Wed 23 Dec · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Wed 23 Dec):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd019-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 18 · आज की चाय, 24 दिसंबर · Post', format = 'post', body = '☕ आज की चाय, 24 दिसंबर: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd020-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 18 · Today''s Chai, Thu 24 Dec · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Thu 24 Dec) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd020-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 18 · आज की चाय, 24 दिसंबर · Telegram', format = 'channel', body = '☕ आज की चाय, 24 दिसंबर
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd020-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 18 · आज की चाय, 24 दिसंबर · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 24 दिसंबर

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd020-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 18 · आज की चाय, 24 दिसंबर · Facebook post', format = 'post', body = '☕ आज की चाय, 24 दिसंबर
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd020-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 18 · 3 stories for UPSC, Thu 24 Dec · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Thu 24 Dec):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd020-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 19 · आज की चाय, 25 दिसंबर · Post', format = 'post', body = '☕ आज की चाय, 25 दिसंबर: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd021-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 19 · Today''s Chai, Fri 25 Dec · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Fri 25 Dec) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd021-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 19 · आज की चाय, 25 दिसंबर · Telegram', format = 'channel', body = '☕ आज की चाय, 25 दिसंबर
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd021-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 19 · आज की चाय, 25 दिसंबर · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 25 दिसंबर

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd021-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 19 · आज की चाय, 25 दिसंबर · Facebook post', format = 'post', body = '☕ आज की चाय, 25 दिसंबर
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd021-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · आज की चाय, 26 दिसंबर · Post', format = 'post', body = '☕ आज की चाय, 26 दिसंबर: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd022-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · Today''s Chai, Sat 26 Dec · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sat 26 Dec) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd022-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · आज की चाय, 26 दिसंबर · Telegram', format = 'channel', body = '☕ आज की चाय, 26 दिसंबर
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd022-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · आज की चाय, 26 दिसंबर · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 26 दिसंबर

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd022-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · आज की चाय, 26 दिसंबर · Facebook post', format = 'post', body = '☕ आज की चाय, 26 दिसंबर
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd022-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · हफ़्ते की चाय · WhatsApp forward', format = 'forward', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd022-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · हफ़्ते की चाय · Telegram', format = 'channel', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd022-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · हफ़्ते की चाय · X', format = 'post', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए:
[हफ़्ते की ख़बरें]

हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd022-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · हफ़्ते की चाय · Facebook groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd022-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · हफ़्ते की चाय · Telegram study groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd022-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 20 · 3 stories for UPSC, Sat 26 Dec · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sat 26 Dec):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd022-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 21 · आज की चाय, 27 दिसंबर · Post', format = 'post', body = '☕ आज की चाय, 27 दिसंबर: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd023-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 21 · Today''s Chai, Sun 27 Dec · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sun 27 Dec) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd023-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 21 · आज की चाय, 27 दिसंबर · Telegram', format = 'channel', body = '☕ आज की चाय, 27 दिसंबर
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd023-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 21 · आज की चाय, 27 दिसंबर · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 27 दिसंबर

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd023-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 21 · आज की चाय, 27 दिसंबर · Facebook post', format = 'post', body = '☕ आज की चाय, 27 दिसंबर
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd023-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 21 · 3 stories for UPSC, Sun 27 Dec · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sun 27 Dec):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd023-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 22 · आज की चाय, 28 दिसंबर · Post', format = 'post', body = '☕ आज की चाय, 28 दिसंबर: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd024-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 22 · Today''s Chai, Mon 28 Dec · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Mon 28 Dec) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd024-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 22 · आज की चाय, 28 दिसंबर · Telegram', format = 'channel', body = '☕ आज की चाय, 28 दिसंबर
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd024-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 22 · आज की चाय, 28 दिसंबर · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 28 दिसंबर

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd024-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 22 · आज की चाय, 28 दिसंबर · Facebook post', format = 'post', body = '☕ आज की चाय, 28 दिसंबर
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd024-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 22 · 3 stories for UPSC, Mon 28 Dec · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Mon 28 Dec):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd024-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 23 · आज की चाय, 29 दिसंबर · Post', format = 'post', body = '☕ आज की चाय, 29 दिसंबर: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd025-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 23 · Today''s Chai, Tue 29 Dec · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Tue 29 Dec) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd025-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 23 · आज की चाय, 29 दिसंबर · Telegram', format = 'channel', body = '☕ आज की चाय, 29 दिसंबर
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd025-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 23 · आज की चाय, 29 दिसंबर · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 29 दिसंबर

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd025-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 23 · आज की चाय, 29 दिसंबर · Facebook post', format = 'post', body = '☕ आज की चाय, 29 दिसंबर
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd025-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 23 · 3 stories for UPSC, Tue 29 Dec · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Tue 29 Dec):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd025-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 24 · आज की चाय, 30 दिसंबर · Post', format = 'post', body = '☕ आज की चाय, 30 दिसंबर: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd026-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 24 · Today''s Chai, Wed 30 Dec · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Wed 30 Dec) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd026-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 24 · आज की चाय, 30 दिसंबर · Telegram', format = 'channel', body = '☕ आज की चाय, 30 दिसंबर
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd026-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 24 · आज की चाय, 30 दिसंबर · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 30 दिसंबर

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd026-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 24 · आज की चाय, 30 दिसंबर · Facebook post', format = 'post', body = '☕ आज की चाय, 30 दिसंबर
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd026-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 24 · याद है? (याद है?) · Telegram poll', format = 'poll', body = '🤔 याद है? पिछले हफ़्ते की एक ख़बर से (बिना देखे जवाब दीजिए):

[सवाल]
[विकल्प]

पोल में जवाब दीजिए। सही उत्तर रात 9 बजे: [जवाब]

ऐसे और सवाल, मुफ़्त: {link}', notes = 'Make a Telegram quiz poll with the question and the four options; post the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd026-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 24 · याद है? (याद है?) · X poll', format = 'poll', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से (बिना गूगल किए)
[सवाल]
[विकल्प]

उत्तर रात 9 बजे, इसी थ्रेड में: [जवाब]
ऐसे और सवाल, मुफ़्त: {link}', notes = 'Poll with A/B/C/D; reply with the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd026-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 24 · याद है? (याद है?) · WhatsApp status', format = 'story', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से:
[सवाल]
[विकल्प]

जवाब शाम को: [जवाब]
रोज़ के सवाल, मुफ़्त: {link}', notes = 'Fills in from the Chai of a week before.' WHERE id = 'd026-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 24 · 3 stories for UPSC, Wed 30 Dec · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Wed 30 Dec):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd026-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 25 · आज की चाय, 31 दिसंबर · Post', format = 'post', body = '☕ आज की चाय, 31 दिसंबर: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd027-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 25 · Today''s Chai, Thu 31 Dec · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Thu 31 Dec) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd027-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 25 · आज की चाय, 31 दिसंबर · Telegram', format = 'channel', body = '☕ आज की चाय, 31 दिसंबर
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd027-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 25 · आज की चाय, 31 दिसंबर · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 31 दिसंबर

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd027-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 25 · आज की चाय, 31 दिसंबर · Facebook post', format = 'post', body = '☕ आज की चाय, 31 दिसंबर
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd027-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 25 · 3 stories for UPSC, Thu 31 Dec · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Thu 31 Dec):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd027-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 26 · आज की चाय, 1 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 1 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd028-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 26 · Today''s Chai, Fri 1 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Fri 1 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd028-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 26 · आज की चाय, 1 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 1 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd028-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 26 · आज की चाय, 1 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 1 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd028-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 26 · आज की चाय, 1 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 1 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd028-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 26 · 3 stories for UPSC, Fri 1 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Fri 1 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd028-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · आज की चाय, 2 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 2 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd029-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · Today''s Chai, Sat 2 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sat 2 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd029-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · आज की चाय, 2 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 2 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd029-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · आज की चाय, 2 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 2 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd029-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · आज की चाय, 2 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 2 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd029-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · हफ़्ते की चाय · WhatsApp forward', format = 'forward', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd029-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · हफ़्ते की चाय · Telegram', format = 'channel', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd029-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · हफ़्ते की चाय · X', format = 'post', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए:
[हफ़्ते की ख़बरें]

हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd029-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · हफ़्ते की चाय · Facebook groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd029-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · हफ़्ते की चाय · Telegram study groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd029-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 27 · 3 stories for UPSC, Sat 2 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sat 2 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd029-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 28 · आज की चाय, 3 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 3 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd030-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 28 · Today''s Chai, Sun 3 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sun 3 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd030-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 28 · आज की चाय, 3 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 3 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd030-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 28 · आज की चाय, 3 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 3 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd030-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 28 · आज की चाय, 3 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 3 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd030-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 28 · 3 stories for UPSC, Sun 3 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sun 3 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd030-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 29 · आज की चाय, 4 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 4 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd031-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 29 · Today''s Chai, Mon 4 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Mon 4 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd031-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 29 · आज की चाय, 4 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 4 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd031-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 29 · आज की चाय, 4 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 4 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd031-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 29 · आज की चाय, 4 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 4 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd031-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 29 · 3 stories for UPSC, Mon 4 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Mon 4 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd031-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 30 · आज की चाय, 5 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 5 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd032-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 30 · Today''s Chai, Tue 5 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Tue 5 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd032-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 30 · आज की चाय, 5 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 5 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd032-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 30 · आज की चाय, 5 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 5 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd032-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 30 · आज की चाय, 5 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 5 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd032-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 30 · 3 stories for UPSC, Tue 5 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Tue 5 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd032-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 31 · आज की चाय, 6 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 6 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd033-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 31 · Today''s Chai, Wed 6 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Wed 6 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd033-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 31 · आज की चाय, 6 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 6 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd033-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 31 · आज की चाय, 6 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 6 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd033-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 31 · आज की चाय, 6 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 6 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd033-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 31 · याद है? (याद है?) · Telegram poll', format = 'poll', body = '🤔 याद है? पिछले हफ़्ते की एक ख़बर से (बिना देखे जवाब दीजिए):

[सवाल]
[विकल्प]

पोल में जवाब दीजिए। सही उत्तर रात 9 बजे: [जवाब]

ऐसे और सवाल, मुफ़्त: {link}', notes = 'Make a Telegram quiz poll with the question and the four options; post the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd033-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 31 · याद है? (याद है?) · X poll', format = 'poll', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से (बिना गूगल किए)
[सवाल]
[विकल्प]

उत्तर रात 9 बजे, इसी थ्रेड में: [जवाब]
ऐसे और सवाल, मुफ़्त: {link}', notes = 'Poll with A/B/C/D; reply with the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd033-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 31 · याद है? (याद है?) · WhatsApp status', format = 'story', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से:
[सवाल]
[विकल्प]

जवाब शाम को: [जवाब]
रोज़ के सवाल, मुफ़्त: {link}', notes = 'Fills in from the Chai of a week before.' WHERE id = 'd033-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 31 · 3 stories for UPSC, Wed 6 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Wed 6 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd033-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 32 · आज की चाय, 7 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 7 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd034-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 32 · Today''s Chai, Thu 7 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Thu 7 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd034-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 32 · आज की चाय, 7 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 7 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd034-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 32 · आज की चाय, 7 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 7 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd034-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 32 · आज की चाय, 7 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 7 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd034-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 32 · 3 stories for UPSC, Thu 7 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Thu 7 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd034-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 33 · आज की चाय, 8 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 8 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd035-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 33 · Today''s Chai, Fri 8 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Fri 8 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd035-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 33 · आज की चाय, 8 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 8 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd035-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 33 · आज की चाय, 8 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 8 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd035-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 33 · आज की चाय, 8 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 8 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd035-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · आज की चाय, 9 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 9 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd036-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · Today''s Chai, Sat 9 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sat 9 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd036-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · आज की चाय, 9 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 9 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd036-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · आज की चाय, 9 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 9 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd036-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · आज की चाय, 9 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 9 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd036-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · हफ़्ते की चाय · WhatsApp forward', format = 'forward', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd036-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · हफ़्ते की चाय · Telegram', format = 'channel', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd036-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · हफ़्ते की चाय · X', format = 'post', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए:
[हफ़्ते की ख़बरें]

हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd036-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · हफ़्ते की चाय · Facebook groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd036-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · हफ़्ते की चाय · Telegram study groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd036-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 34 · 3 stories for UPSC, Sat 9 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sat 9 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd036-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 35 · आज की चाय, 10 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 10 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd037-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 35 · Today''s Chai, Sun 10 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sun 10 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd037-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 35 · आज की चाय, 10 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 10 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd037-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 35 · आज की चाय, 10 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 10 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd037-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 35 · आज की चाय, 10 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 10 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd037-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 35 · 3 stories for UPSC, Sun 10 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sun 10 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd037-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 36 · आज की चाय, 11 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 11 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd038-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 36 · Today''s Chai, Mon 11 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Mon 11 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd038-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 36 · आज की चाय, 11 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 11 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd038-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 36 · आज की चाय, 11 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 11 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd038-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 36 · आज की चाय, 11 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 11 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd038-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 36 · 3 stories for UPSC, Mon 11 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Mon 11 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd038-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 37 · आज की चाय, 12 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 12 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd039-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 37 · Today''s Chai, Tue 12 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Tue 12 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd039-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 37 · आज की चाय, 12 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 12 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd039-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 37 · आज की चाय, 12 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 12 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd039-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 37 · आज की चाय, 12 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 12 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd039-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 37 · 3 stories for UPSC, Tue 12 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Tue 12 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd039-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 38 · आज की चाय, 13 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 13 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd040-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 38 · Today''s Chai, Wed 13 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Wed 13 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd040-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 38 · आज की चाय, 13 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 13 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd040-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 38 · आज की चाय, 13 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 13 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd040-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 38 · आज की चाय, 13 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 13 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd040-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 38 · याद है? (याद है?) · Telegram poll', format = 'poll', body = '🤔 याद है? पिछले हफ़्ते की एक ख़बर से (बिना देखे जवाब दीजिए):

[सवाल]
[विकल्प]

पोल में जवाब दीजिए। सही उत्तर रात 9 बजे: [जवाब]

ऐसे और सवाल, मुफ़्त: {link}', notes = 'Make a Telegram quiz poll with the question and the four options; post the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd040-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 38 · याद है? (याद है?) · X poll', format = 'poll', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से (बिना गूगल किए)
[सवाल]
[विकल्प]

उत्तर रात 9 बजे, इसी थ्रेड में: [जवाब]
ऐसे और सवाल, मुफ़्त: {link}', notes = 'Poll with A/B/C/D; reply with the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd040-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 38 · याद है? (याद है?) · WhatsApp status', format = 'story', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से:
[सवाल]
[विकल्प]

जवाब शाम को: [जवाब]
रोज़ के सवाल, मुफ़्त: {link}', notes = 'Fills in from the Chai of a week before.' WHERE id = 'd040-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 38 · 3 stories for UPSC, Wed 13 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Wed 13 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd040-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 39 · आज की चाय, 14 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 14 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd041-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 39 · Today''s Chai, Thu 14 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Thu 14 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd041-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 39 · आज की चाय, 14 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 14 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd041-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 39 · आज की चाय, 14 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 14 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd041-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 39 · आज की चाय, 14 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 14 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd041-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 39 · 3 stories for UPSC, Thu 14 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Thu 14 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd041-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 40 · आज की चाय, 15 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 15 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd042-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 40 · Today''s Chai, Fri 15 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Fri 15 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd042-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 40 · आज की चाय, 15 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 15 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd042-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 40 · आज की चाय, 15 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 15 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd042-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 40 · आज की चाय, 15 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 15 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd042-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · आज की चाय, 16 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 16 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd043-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · Today''s Chai, Sat 16 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sat 16 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd043-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · आज की चाय, 16 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 16 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd043-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · आज की चाय, 16 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 16 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd043-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · आज की चाय, 16 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 16 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd043-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · हफ़्ते की चाय · WhatsApp forward', format = 'forward', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd043-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · हफ़्ते की चाय · Telegram', format = 'channel', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd043-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · हफ़्ते की चाय · X', format = 'post', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए:
[हफ़्ते की ख़बरें]

हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd043-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · हफ़्ते की चाय · Facebook groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd043-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · हफ़्ते की चाय · Telegram study groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd043-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 41 · 3 stories for UPSC, Sat 16 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sat 16 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd043-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 42 · आज की चाय, 17 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 17 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd044-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 42 · Today''s Chai, Sun 17 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sun 17 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd044-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 42 · आज की चाय, 17 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 17 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd044-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 42 · आज की चाय, 17 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 17 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd044-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 42 · आज की चाय, 17 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 17 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd044-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 42 · 3 stories for UPSC, Sun 17 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sun 17 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd044-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 43 · आज की चाय, 18 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 18 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd045-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 43 · Today''s Chai, Mon 18 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Mon 18 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd045-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 43 · आज की चाय, 18 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 18 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd045-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 43 · आज की चाय, 18 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 18 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd045-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 43 · आज की चाय, 18 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 18 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd045-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 43 · 3 stories for UPSC, Mon 18 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Mon 18 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd045-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 44 · आज की चाय, 19 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 19 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd046-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 44 · Today''s Chai, Tue 19 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Tue 19 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd046-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 44 · आज की चाय, 19 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 19 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd046-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 44 · आज की चाय, 19 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 19 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd046-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 44 · आज की चाय, 19 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 19 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd046-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 44 · 3 stories for UPSC, Tue 19 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Tue 19 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd046-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 45 · आज की चाय, 20 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 20 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd047-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 45 · Today''s Chai, Wed 20 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Wed 20 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd047-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 45 · आज की चाय, 20 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 20 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd047-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 45 · आज की चाय, 20 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 20 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd047-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 45 · आज की चाय, 20 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 20 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd047-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 45 · याद है? (याद है?) · Telegram poll', format = 'poll', body = '🤔 याद है? पिछले हफ़्ते की एक ख़बर से (बिना देखे जवाब दीजिए):

[सवाल]
[विकल्प]

पोल में जवाब दीजिए। सही उत्तर रात 9 बजे: [जवाब]

ऐसे और सवाल, मुफ़्त: {link}', notes = 'Make a Telegram quiz poll with the question and the four options; post the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd047-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 45 · याद है? (याद है?) · X poll', format = 'poll', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से (बिना गूगल किए)
[सवाल]
[विकल्प]

उत्तर रात 9 बजे, इसी थ्रेड में: [जवाब]
ऐसे और सवाल, मुफ़्त: {link}', notes = 'Poll with A/B/C/D; reply with the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd047-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 45 · याद है? (याद है?) · WhatsApp status', format = 'story', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से:
[सवाल]
[विकल्प]

जवाब शाम को: [जवाब]
रोज़ के सवाल, मुफ़्त: {link}', notes = 'Fills in from the Chai of a week before.' WHERE id = 'd047-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 45 · 3 stories for UPSC, Wed 20 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Wed 20 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd047-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 46 · आज की चाय, 21 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 21 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd048-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 46 · Today''s Chai, Thu 21 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Thu 21 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd048-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 46 · आज की चाय, 21 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 21 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd048-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 46 · आज की चाय, 21 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 21 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd048-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 46 · आज की चाय, 21 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 21 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd048-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 46 · 3 stories for UPSC, Thu 21 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Thu 21 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd048-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 47 · आज की चाय, 22 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 22 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd049-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 47 · Today''s Chai, Fri 22 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Fri 22 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd049-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 47 · आज की चाय, 22 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 22 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd049-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 47 · आज की चाय, 22 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 22 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd049-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 47 · आज की चाय, 22 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 22 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd049-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · आज की चाय, 23 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 23 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd050-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · Today''s Chai, Sat 23 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sat 23 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd050-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · आज की चाय, 23 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 23 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd050-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · आज की चाय, 23 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 23 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd050-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · आज की चाय, 23 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 23 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd050-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · हफ़्ते की चाय · WhatsApp forward', format = 'forward', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd050-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · हफ़्ते की चाय · Telegram', format = 'channel', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd050-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · हफ़्ते की चाय · X', format = 'post', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए:
[हफ़्ते की ख़बरें]

हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd050-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · हफ़्ते की चाय · Facebook groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd050-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · हफ़्ते की चाय · Telegram study groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd050-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 48 · 3 stories for UPSC, Sat 23 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sat 23 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd050-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 49 · आज की चाय, 24 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 24 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd051-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 49 · Today''s Chai, Sun 24 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sun 24 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd051-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 49 · आज की चाय, 24 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 24 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd051-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 49 · आज की चाय, 24 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 24 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd051-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 49 · आज की चाय, 24 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 24 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd051-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 49 · 3 stories for UPSC, Sun 24 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sun 24 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd051-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 50 · आज की चाय, 25 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 25 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd052-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 50 · Today''s Chai, Mon 25 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Mon 25 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd052-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 50 · आज की चाय, 25 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 25 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd052-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 50 · आज की चाय, 25 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 25 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd052-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 50 · आज की चाय, 25 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 25 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd052-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 50 · 3 stories for UPSC, Mon 25 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Mon 25 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd052-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 51 · आज की चाय, 26 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 26 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd053-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 51 · Today''s Chai, Tue 26 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Tue 26 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd053-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 51 · आज की चाय, 26 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 26 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd053-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 51 · आज की चाय, 26 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 26 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd053-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 51 · आज की चाय, 26 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 26 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd053-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 51 · 3 stories for UPSC, Tue 26 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Tue 26 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd053-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 52 · आज की चाय, 27 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 27 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd054-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 52 · Today''s Chai, Wed 27 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Wed 27 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd054-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 52 · आज की चाय, 27 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 27 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd054-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 52 · आज की चाय, 27 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 27 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd054-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 52 · आज की चाय, 27 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 27 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd054-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 52 · याद है? (याद है?) · Telegram poll', format = 'poll', body = '🤔 याद है? पिछले हफ़्ते की एक ख़बर से (बिना देखे जवाब दीजिए):

[सवाल]
[विकल्प]

पोल में जवाब दीजिए। सही उत्तर रात 9 बजे: [जवाब]

ऐसे और सवाल, मुफ़्त: {link}', notes = 'Make a Telegram quiz poll with the question and the four options; post the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd054-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 52 · याद है? (याद है?) · X poll', format = 'poll', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से (बिना गूगल किए)
[सवाल]
[विकल्प]

उत्तर रात 9 बजे, इसी थ्रेड में: [जवाब]
ऐसे और सवाल, मुफ़्त: {link}', notes = 'Poll with A/B/C/D; reply with the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd054-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 52 · याद है? (याद है?) · WhatsApp status', format = 'story', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से:
[सवाल]
[विकल्प]

जवाब शाम को: [जवाब]
रोज़ के सवाल, मुफ़्त: {link}', notes = 'Fills in from the Chai of a week before.' WHERE id = 'd054-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 52 · 3 stories for UPSC, Wed 27 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Wed 27 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd054-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 53 · आज की चाय, 28 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 28 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd055-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 53 · Today''s Chai, Thu 28 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Thu 28 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd055-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 53 · आज की चाय, 28 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 28 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd055-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 53 · आज की चाय, 28 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 28 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd055-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 53 · आज की चाय, 28 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 28 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd055-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 53 · 3 stories for UPSC, Thu 28 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Thu 28 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd055-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 54 · आज की चाय, 29 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 29 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd056-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 54 · Today''s Chai, Fri 29 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Fri 29 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd056-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 54 · आज की चाय, 29 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 29 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd056-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 54 · आज की चाय, 29 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 29 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd056-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 54 · आज की चाय, 29 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 29 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd056-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · आज की चाय, 30 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 30 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd057-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · Today''s Chai, Sat 30 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sat 30 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd057-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · आज की चाय, 30 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 30 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd057-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · आज की चाय, 30 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 30 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd057-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · आज की चाय, 30 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 30 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd057-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · हफ़्ते की चाय · WhatsApp forward', format = 'forward', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd057-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · हफ़्ते की चाय · Telegram', format = 'channel', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd057-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · हफ़्ते की चाय · X', format = 'post', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए:
[हफ़्ते की ख़बरें]

हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd057-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · हफ़्ते की चाय · Facebook groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd057-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · हफ़्ते की चाय · Telegram study groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd057-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 55 · 3 stories for UPSC, Sat 30 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sat 30 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd057-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 56 · आज की चाय, 31 जनवरी · Post', format = 'post', body = '☕ आज की चाय, 31 जनवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd058-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 56 · Today''s Chai, Sun 31 Jan · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sun 31 Jan) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd058-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 56 · आज की चाय, 31 जनवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 31 जनवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd058-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 56 · आज की चाय, 31 जनवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 31 जनवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd058-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 56 · आज की चाय, 31 जनवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 31 जनवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd058-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 56 · 3 stories for UPSC, Sun 31 Jan · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sun 31 Jan):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd058-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 57 · आज की चाय, 1 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 1 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd059-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 57 · Today''s Chai, Mon 1 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Mon 1 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd059-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 57 · आज की चाय, 1 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 1 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd059-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 57 · आज की चाय, 1 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 1 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd059-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 57 · आज की चाय, 1 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 1 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd059-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 57 · 3 stories for UPSC, Mon 1 Feb · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Mon 1 Feb):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd059-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 58 · आज की चाय, 2 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 2 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd060-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 58 · Today''s Chai, Tue 2 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Tue 2 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd060-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 58 · आज की चाय, 2 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 2 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd060-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 58 · आज की चाय, 2 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 2 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd060-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 58 · आज की चाय, 2 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 2 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd060-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 58 · 3 stories for UPSC, Tue 2 Feb · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Tue 2 Feb):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd060-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 59 · आज की चाय, 3 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 3 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd061-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 59 · Today''s Chai, Wed 3 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Wed 3 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd061-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 59 · आज की चाय, 3 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 3 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd061-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 59 · आज की चाय, 3 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 3 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd061-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 59 · आज की चाय, 3 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 3 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd061-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 59 · याद है? (याद है?) · Telegram poll', format = 'poll', body = '🤔 याद है? पिछले हफ़्ते की एक ख़बर से (बिना देखे जवाब दीजिए):

[सवाल]
[विकल्प]

पोल में जवाब दीजिए। सही उत्तर रात 9 बजे: [जवाब]

ऐसे और सवाल, मुफ़्त: {link}', notes = 'Make a Telegram quiz poll with the question and the four options; post the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd061-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 59 · याद है? (याद है?) · X poll', format = 'poll', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से (बिना गूगल किए)
[सवाल]
[विकल्प]

उत्तर रात 9 बजे, इसी थ्रेड में: [जवाब]
ऐसे और सवाल, मुफ़्त: {link}', notes = 'Poll with A/B/C/D; reply with the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd061-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 59 · याद है? (याद है?) · WhatsApp status', format = 'story', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से:
[सवाल]
[विकल्प]

जवाब शाम को: [जवाब]
रोज़ के सवाल, मुफ़्त: {link}', notes = 'Fills in from the Chai of a week before.' WHERE id = 'd061-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 59 · 3 stories for UPSC, Wed 3 Feb · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Wed 3 Feb):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd061-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 60 · आज की चाय, 4 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 4 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd062-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 60 · Today''s Chai, Thu 4 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Thu 4 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd062-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 60 · आज की चाय, 4 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 4 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd062-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 60 · आज की चाय, 4 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 4 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd062-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 60 · आज की चाय, 4 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 4 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd062-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 60 · 3 stories for UPSC, Thu 4 Feb · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Thu 4 Feb):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd062-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 61 · आज की चाय, 5 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 5 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd063-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 61 · Today''s Chai, Fri 5 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Fri 5 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd063-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 61 · आज की चाय, 5 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 5 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd063-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 61 · आज की चाय, 5 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 5 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd063-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 61 · आज की चाय, 5 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 5 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd063-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · आज की चाय, 6 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 6 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd064-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · Today''s Chai, Sat 6 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sat 6 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd064-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · आज की चाय, 6 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 6 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd064-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · आज की चाय, 6 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 6 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd064-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · आज की चाय, 6 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 6 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd064-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · हफ़्ते की चाय · WhatsApp forward', format = 'forward', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd064-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · हफ़्ते की चाय · Telegram', format = 'channel', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd064-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · हफ़्ते की चाय · X', format = 'post', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए:
[हफ़्ते की ख़बरें]

हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd064-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · हफ़्ते की चाय · Facebook groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd064-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · हफ़्ते की चाय · Telegram study groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd064-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 62 · 3 stories for UPSC, Sat 6 Feb · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sat 6 Feb):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd064-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 63 · आज की चाय, 7 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 7 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd065-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 63 · Today''s Chai, Sun 7 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sun 7 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd065-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 63 · आज की चाय, 7 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 7 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd065-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 63 · आज की चाय, 7 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 7 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd065-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 63 · आज की चाय, 7 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 7 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd065-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 63 · 3 stories for UPSC, Sun 7 Feb · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sun 7 Feb):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd065-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 64 · आज की चाय, 8 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 8 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd066-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 64 · Today''s Chai, Mon 8 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Mon 8 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd066-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 64 · आज की चाय, 8 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 8 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd066-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 64 · आज की चाय, 8 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 8 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd066-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 64 · आज की चाय, 8 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 8 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd066-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 64 · 3 stories for UPSC, Mon 8 Feb · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Mon 8 Feb):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd066-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 65 · आज की चाय, 9 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 9 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd067-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 65 · Today''s Chai, Tue 9 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Tue 9 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd067-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 65 · आज की चाय, 9 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 9 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd067-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 65 · आज की चाय, 9 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 9 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd067-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 65 · आज की चाय, 9 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 9 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd067-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 65 · 3 stories for UPSC, Tue 9 Feb · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Tue 9 Feb):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd067-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 66 · आज की चाय, 10 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 10 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd068-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 66 · Today''s Chai, Wed 10 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Wed 10 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd068-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 66 · आज की चाय, 10 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 10 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd068-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 66 · आज की चाय, 10 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 10 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd068-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 66 · आज की चाय, 10 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 10 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd068-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 66 · याद है? (याद है?) · Telegram poll', format = 'poll', body = '🤔 याद है? पिछले हफ़्ते की एक ख़बर से (बिना देखे जवाब दीजिए):

[सवाल]
[विकल्प]

पोल में जवाब दीजिए। सही उत्तर रात 9 बजे: [जवाब]

ऐसे और सवाल, मुफ़्त: {link}', notes = 'Make a Telegram quiz poll with the question and the four options; post the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd068-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 66 · याद है? (याद है?) · X poll', format = 'poll', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से (बिना गूगल किए)
[सवाल]
[विकल्प]

उत्तर रात 9 बजे, इसी थ्रेड में: [जवाब]
ऐसे और सवाल, मुफ़्त: {link}', notes = 'Poll with A/B/C/D; reply with the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd068-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 66 · याद है? (याद है?) · WhatsApp status', format = 'story', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से:
[सवाल]
[विकल्प]

जवाब शाम को: [जवाब]
रोज़ के सवाल, मुफ़्त: {link}', notes = 'Fills in from the Chai of a week before.' WHERE id = 'd068-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 66 · 3 stories for UPSC, Wed 10 Feb · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Wed 10 Feb):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd068-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 67 · आज की चाय, 11 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 11 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd069-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 67 · Today''s Chai, Thu 11 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Thu 11 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd069-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 67 · आज की चाय, 11 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 11 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd069-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 67 · आज की चाय, 11 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 11 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd069-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 67 · आज की चाय, 11 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 11 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd069-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 67 · 3 stories for UPSC, Thu 11 Feb · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Thu 11 Feb):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd069-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 68 · आज की चाय, 12 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 12 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd070-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 68 · Today''s Chai, Fri 12 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Fri 12 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd070-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 68 · आज की चाय, 12 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 12 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd070-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 68 · आज की चाय, 12 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 12 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd070-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 68 · आज की चाय, 12 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 12 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd070-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 69 · आज की चाय, 13 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 13 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd071-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 69 · Today''s Chai, Sat 13 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sat 13 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd071-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 69 · आज की चाय, 13 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 13 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd071-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 69 · आज की चाय, 13 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 13 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd071-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 69 · आज की चाय, 13 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 13 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd071-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 69 · हफ़्ते की चाय · WhatsApp forward', format = 'forward', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd071-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 69 · हफ़्ते की चाय · Telegram', format = 'channel', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd071-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 69 · हफ़्ते की चाय · X', format = 'post', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए:
[हफ़्ते की ख़बरें]

हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd071-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 69 · हफ़्ते की चाय · Facebook groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd071-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 69 · हफ़्ते की चाय · Telegram study groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd071-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 69 · 3 stories for UPSC, Sat 13 Feb · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sat 13 Feb):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd071-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 70 · आज की चाय, 14 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 14 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd072-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 70 · Today''s Chai, Sun 14 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sun 14 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd072-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 70 · आज की चाय, 14 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 14 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd072-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 70 · आज की चाय, 14 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 14 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd072-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 70 · आज की चाय, 14 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 14 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd072-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 70 · 3 stories for UPSC, Sun 14 Feb · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sun 14 Feb):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd072-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 71 · आज की चाय, 15 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 15 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd073-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 71 · Today''s Chai, Mon 15 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Mon 15 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd073-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 71 · आज की चाय, 15 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 15 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd073-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 71 · आज की चाय, 15 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 15 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd073-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 71 · आज की चाय, 15 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 15 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd073-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 71 · 3 stories for UPSC, Mon 15 Feb · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Mon 15 Feb):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd073-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 72 · आज की चाय, 16 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 16 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd074-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 72 · Today''s Chai, Tue 16 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Tue 16 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd074-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 72 · आज की चाय, 16 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 16 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd074-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 72 · आज की चाय, 16 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 16 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd074-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 72 · आज की चाय, 16 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 16 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd074-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 72 · 3 stories for UPSC, Tue 16 Feb · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Tue 16 Feb):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd074-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 73 · आज की चाय, 17 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 17 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd075-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 73 · Today''s Chai, Wed 17 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Wed 17 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd075-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 73 · आज की चाय, 17 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 17 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd075-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 73 · आज की चाय, 17 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 17 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd075-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 73 · आज की चाय, 17 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 17 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd075-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 73 · याद है? (याद है?) · Telegram poll', format = 'poll', body = '🤔 याद है? पिछले हफ़्ते की एक ख़बर से (बिना देखे जवाब दीजिए):

[सवाल]
[विकल्प]

पोल में जवाब दीजिए। सही उत्तर रात 9 बजे: [जवाब]

ऐसे और सवाल, मुफ़्त: {link}', notes = 'Make a Telegram quiz poll with the question and the four options; post the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd075-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 73 · याद है? (याद है?) · X poll', format = 'poll', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से (बिना गूगल किए)
[सवाल]
[विकल्प]

उत्तर रात 9 बजे, इसी थ्रेड में: [जवाब]
ऐसे और सवाल, मुफ़्त: {link}', notes = 'Poll with A/B/C/D; reply with the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd075-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 73 · याद है? (याद है?) · WhatsApp status', format = 'story', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से:
[सवाल]
[विकल्प]

जवाब शाम को: [जवाब]
रोज़ के सवाल, मुफ़्त: {link}', notes = 'Fills in from the Chai of a week before.' WHERE id = 'd075-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 73 · 3 stories for UPSC, Wed 17 Feb · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Wed 17 Feb):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd075-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 74 · आज की चाय, 18 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 18 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd076-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 74 · Today''s Chai, Thu 18 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Thu 18 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd076-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 74 · आज की चाय, 18 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 18 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd076-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 74 · आज की चाय, 18 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 18 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd076-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 74 · आज की चाय, 18 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 18 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd076-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 74 · 3 stories for UPSC, Thu 18 Feb · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Thu 18 Feb):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd076-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 75 · आज की चाय, 19 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 19 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd077-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 75 · Today''s Chai, Fri 19 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Fri 19 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd077-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 75 · आज की चाय, 19 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 19 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd077-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 75 · आज की चाय, 19 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 19 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd077-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 75 · आज की चाय, 19 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 19 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd077-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 76 · आज की चाय, 20 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 20 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd078-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 76 · Today''s Chai, Sat 20 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sat 20 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd078-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 76 · आज की चाय, 20 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 20 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd078-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 76 · आज की चाय, 20 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 20 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd078-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 76 · आज की चाय, 20 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 20 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd078-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 76 · हफ़्ते की चाय · WhatsApp forward', format = 'forward', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd078-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 76 · हफ़्ते की चाय · Telegram', format = 'channel', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd078-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 76 · हफ़्ते की चाय · X', format = 'post', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए:
[हफ़्ते की ख़बरें]

हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd078-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 76 · हफ़्ते की चाय · Facebook groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd078-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 76 · हफ़्ते की चाय · Telegram study groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd078-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 76 · 3 stories for UPSC, Sat 20 Feb · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sat 20 Feb):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd078-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 77 · आज की चाय, 21 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 21 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd079-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 77 · Today''s Chai, Sun 21 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sun 21 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd079-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 77 · आज की चाय, 21 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 21 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd079-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 77 · आज की चाय, 21 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 21 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd079-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 77 · आज की चाय, 21 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 21 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd079-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 77 · 3 stories for UPSC, Sun 21 Feb · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sun 21 Feb):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd079-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 78 · आज की चाय, 22 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 22 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd080-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 78 · Today''s Chai, Mon 22 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Mon 22 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd080-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 78 · आज की चाय, 22 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 22 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd080-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 78 · आज की चाय, 22 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 22 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd080-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 78 · आज की चाय, 22 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 22 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd080-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 78 · 3 stories for UPSC, Mon 22 Feb · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Mon 22 Feb):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd080-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 79 · आज की चाय, 23 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 23 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd081-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 79 · Today''s Chai, Tue 23 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Tue 23 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd081-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 79 · आज की चाय, 23 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 23 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd081-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 79 · आज की चाय, 23 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 23 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd081-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 79 · आज की चाय, 23 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 23 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd081-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 79 · 3 stories for UPSC, Tue 23 Feb · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Tue 23 Feb):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd081-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 80 · आज की चाय, 24 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 24 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd082-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 80 · Today''s Chai, Wed 24 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Wed 24 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd082-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 80 · आज की चाय, 24 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 24 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd082-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 80 · आज की चाय, 24 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 24 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd082-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 80 · आज की चाय, 24 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 24 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd082-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 80 · याद है? (याद है?) · Telegram poll', format = 'poll', body = '🤔 याद है? पिछले हफ़्ते की एक ख़बर से (बिना देखे जवाब दीजिए):

[सवाल]
[विकल्प]

पोल में जवाब दीजिए। सही उत्तर रात 9 बजे: [जवाब]

ऐसे और सवाल, मुफ़्त: {link}', notes = 'Make a Telegram quiz poll with the question and the four options; post the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd082-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 80 · याद है? (याद है?) · X poll', format = 'poll', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से (बिना गूगल किए)
[सवाल]
[विकल्प]

उत्तर रात 9 बजे, इसी थ्रेड में: [जवाब]
ऐसे और सवाल, मुफ़्त: {link}', notes = 'Poll with A/B/C/D; reply with the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd082-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 80 · याद है? (याद है?) · WhatsApp status', format = 'story', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से:
[सवाल]
[विकल्प]

जवाब शाम को: [जवाब]
रोज़ के सवाल, मुफ़्त: {link}', notes = 'Fills in from the Chai of a week before.' WHERE id = 'd082-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 80 · 3 stories for UPSC, Wed 24 Feb · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Wed 24 Feb):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd082-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 81 · आज की चाय, 25 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 25 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd083-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 81 · Today''s Chai, Thu 25 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Thu 25 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd083-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 81 · आज की चाय, 25 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 25 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd083-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 81 · आज की चाय, 25 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 25 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd083-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 81 · आज की चाय, 25 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 25 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd083-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 81 · 3 stories for UPSC, Thu 25 Feb · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Thu 25 Feb):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd083-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 82 · आज की चाय, 26 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 26 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd084-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 82 · Today''s Chai, Fri 26 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Fri 26 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd084-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 82 · आज की चाय, 26 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 26 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd084-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 82 · आज की चाय, 26 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 26 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd084-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 82 · आज की चाय, 26 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 26 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd084-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 83 · आज की चाय, 27 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 27 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd085-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 83 · Today''s Chai, Sat 27 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sat 27 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd085-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 83 · आज की चाय, 27 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 27 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd085-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 83 · आज की चाय, 27 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 27 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd085-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 83 · आज की चाय, 27 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 27 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd085-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 83 · हफ़्ते की चाय · WhatsApp forward', format = 'forward', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd085-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 83 · हफ़्ते की चाय · Telegram', format = 'channel', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd085-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 83 · हफ़्ते की चाय · X', format = 'post', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए:
[हफ़्ते की ख़बरें]

हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd085-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 83 · हफ़्ते की चाय · Facebook groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd085-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 83 · हफ़्ते की चाय · Telegram study groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd085-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 83 · 3 stories for UPSC, Sat 27 Feb · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sat 27 Feb):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd085-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 84 · आज की चाय, 28 फ़रवरी · Post', format = 'post', body = '☕ आज की चाय, 28 फ़रवरी: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd086-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 84 · Today''s Chai, Sun 28 Feb · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sun 28 Feb) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd086-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 84 · आज की चाय, 28 फ़रवरी · Telegram', format = 'channel', body = '☕ आज की चाय, 28 फ़रवरी
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd086-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 84 · आज की चाय, 28 फ़रवरी · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 28 फ़रवरी

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd086-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 84 · आज की चाय, 28 फ़रवरी · Facebook post', format = 'post', body = '☕ आज की चाय, 28 फ़रवरी
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd086-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 84 · 3 stories for UPSC, Sun 28 Feb · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sun 28 Feb):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd086-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 85 · आज की चाय, 1 मार्च · Post', format = 'post', body = '☕ आज की चाय, 1 मार्च: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd087-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 85 · Today''s Chai, Mon 1 Mar · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Mon 1 Mar) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd087-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 85 · आज की चाय, 1 मार्च · Telegram', format = 'channel', body = '☕ आज की चाय, 1 मार्च
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd087-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 85 · आज की चाय, 1 मार्च · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 1 मार्च

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd087-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 85 · आज की चाय, 1 मार्च · Facebook post', format = 'post', body = '☕ आज की चाय, 1 मार्च
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd087-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 85 · 3 stories for UPSC, Mon 1 Mar · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Mon 1 Mar):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd087-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 86 · आज की चाय, 2 मार्च · Post', format = 'post', body = '☕ आज की चाय, 2 मार्च: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd088-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 86 · Today''s Chai, Tue 2 Mar · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Tue 2 Mar) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd088-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 86 · आज की चाय, 2 मार्च · Telegram', format = 'channel', body = '☕ आज की चाय, 2 मार्च
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd088-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 86 · आज की चाय, 2 मार्च · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 2 मार्च

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd088-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 86 · आज की चाय, 2 मार्च · Facebook post', format = 'post', body = '☕ आज की चाय, 2 मार्च
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd088-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 86 · 3 stories for UPSC, Tue 2 Mar · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Tue 2 Mar):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd088-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 87 · आज की चाय, 3 मार्च · Post', format = 'post', body = '☕ आज की चाय, 3 मार्च: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd089-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 87 · Today''s Chai, Wed 3 Mar · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Wed 3 Mar) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd089-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 87 · आज की चाय, 3 मार्च · Telegram', format = 'channel', body = '☕ आज की चाय, 3 मार्च
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd089-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 87 · आज की चाय, 3 मार्च · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 3 मार्च

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd089-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 87 · आज की चाय, 3 मार्च · Facebook post', format = 'post', body = '☕ आज की चाय, 3 मार्च
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd089-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 87 · याद है? (याद है?) · Telegram poll', format = 'poll', body = '🤔 याद है? पिछले हफ़्ते की एक ख़बर से (बिना देखे जवाब दीजिए):

[सवाल]
[विकल्प]

पोल में जवाब दीजिए। सही उत्तर रात 9 बजे: [जवाब]

ऐसे और सवाल, मुफ़्त: {link}', notes = 'Make a Telegram quiz poll with the question and the four options; post the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd089-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 87 · याद है? (याद है?) · X poll', format = 'poll', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से (बिना गूगल किए)
[सवाल]
[विकल्प]

उत्तर रात 9 बजे, इसी थ्रेड में: [जवाब]
ऐसे और सवाल, मुफ़्त: {link}', notes = 'Poll with A/B/C/D; reply with the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd089-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 87 · याद है? (याद है?) · WhatsApp status', format = 'story', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से:
[सवाल]
[विकल्प]

जवाब शाम को: [जवाब]
रोज़ के सवाल, मुफ़्त: {link}', notes = 'Fills in from the Chai of a week before.' WHERE id = 'd089-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 87 · 3 stories for UPSC, Wed 3 Mar · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Wed 3 Mar):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd089-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 88 · आज की चाय, 4 मार्च · Post', format = 'post', body = '☕ आज की चाय, 4 मार्च: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd090-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 88 · Today''s Chai, Thu 4 Mar · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Thu 4 Mar) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd090-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 88 · आज की चाय, 4 मार्च · Telegram', format = 'channel', body = '☕ आज की चाय, 4 मार्च
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd090-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 88 · आज की चाय, 4 मार्च · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 4 मार्च

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd090-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 88 · आज की चाय, 4 मार्च · Facebook post', format = 'post', body = '☕ आज की चाय, 4 मार्च
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd090-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 88 · 3 stories for UPSC, Thu 4 Mar · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Thu 4 Mar):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd090-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 89 · आज की चाय, 5 मार्च · Post', format = 'post', body = '☕ आज की चाय, 5 मार्च: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd091-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 89 · Today''s Chai, Fri 5 Mar · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Fri 5 Mar) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd091-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 89 · आज की चाय, 5 मार्च · Telegram', format = 'channel', body = '☕ आज की चाय, 5 मार्च
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd091-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 89 · आज की चाय, 5 मार्च · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 5 मार्च

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd091-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 89 · आज की चाय, 5 मार्च · Facebook post', format = 'post', body = '☕ आज की चाय, 5 मार्च
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd091-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 90 · आज की चाय, 6 मार्च · Post', format = 'post', body = '☕ आज की चाय, 6 मार्च: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd092-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 90 · Today''s Chai, Sat 6 Mar · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sat 6 Mar) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd092-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 90 · आज की चाय, 6 मार्च · Telegram', format = 'channel', body = '☕ आज की चाय, 6 मार्च
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd092-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 90 · आज की चाय, 6 मार्च · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 6 मार्च

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd092-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 90 · आज की चाय, 6 मार्च · Facebook post', format = 'post', body = '☕ आज की चाय, 6 मार्च
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd092-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 90 · हफ़्ते की चाय · WhatsApp forward', format = 'forward', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd092-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 90 · हफ़्ते की चाय · Telegram', format = 'channel', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd092-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 90 · हफ़्ते की चाय · X', format = 'post', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए:
[हफ़्ते की ख़बरें]

हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd092-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 90 · हफ़्ते की चाय · Facebook groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd092-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 90 · हफ़्ते की चाय · Telegram study groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd092-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 90 · 3 stories for UPSC, Sat 6 Mar · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sat 6 Mar):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd092-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 91 · आज की चाय, 7 मार्च · Post', format = 'post', body = '☕ आज की चाय, 7 मार्च: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd093-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 91 · Today''s Chai, Sun 7 Mar · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sun 7 Mar) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd093-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 91 · आज की चाय, 7 मार्च · Telegram', format = 'channel', body = '☕ आज की चाय, 7 मार्च
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd093-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 91 · आज की चाय, 7 मार्च · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 7 मार्च

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd093-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 91 · आज की चाय, 7 मार्च · Facebook post', format = 'post', body = '☕ आज की चाय, 7 मार्च
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd093-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 91 · 3 stories for UPSC, Sun 7 Mar · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sun 7 Mar):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd093-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 92 · आज की चाय, 8 मार्च · Post', format = 'post', body = '☕ आज की चाय, 8 मार्च: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd094-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 92 · Today''s Chai, Mon 8 Mar · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Mon 8 Mar) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd094-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 92 · आज की चाय, 8 मार्च · Telegram', format = 'channel', body = '☕ आज की चाय, 8 मार्च
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd094-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 92 · आज की चाय, 8 मार्च · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 8 मार्च

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd094-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 92 · आज की चाय, 8 मार्च · Facebook post', format = 'post', body = '☕ आज की चाय, 8 मार्च
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd094-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 92 · 3 stories for UPSC, Mon 8 Mar · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Mon 8 Mar):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd094-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 93 · आज की चाय, 9 मार्च · Post', format = 'post', body = '☕ आज की चाय, 9 मार्च: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd095-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 93 · Today''s Chai, Tue 9 Mar · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Tue 9 Mar) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd095-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 93 · आज की चाय, 9 मार्च · Telegram', format = 'channel', body = '☕ आज की चाय, 9 मार्च
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd095-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 93 · आज की चाय, 9 मार्च · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 9 मार्च

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd095-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 93 · आज की चाय, 9 मार्च · Facebook post', format = 'post', body = '☕ आज की चाय, 9 मार्च
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd095-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 93 · 3 stories for UPSC, Tue 9 Mar · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Tue 9 Mar):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd095-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 94 · आज की चाय, 10 मार्च · Post', format = 'post', body = '☕ आज की चाय, 10 मार्च: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd096-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 94 · Today''s Chai, Wed 10 Mar · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Wed 10 Mar) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd096-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 94 · आज की चाय, 10 मार्च · Telegram', format = 'channel', body = '☕ आज की चाय, 10 मार्च
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd096-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 94 · आज की चाय, 10 मार्च · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 10 मार्च

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd096-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 94 · आज की चाय, 10 मार्च · Facebook post', format = 'post', body = '☕ आज की चाय, 10 मार्च
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd096-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 94 · याद है? (याद है?) · Telegram poll', format = 'poll', body = '🤔 याद है? पिछले हफ़्ते की एक ख़बर से (बिना देखे जवाब दीजिए):

[सवाल]
[विकल्प]

पोल में जवाब दीजिए। सही उत्तर रात 9 बजे: [जवाब]

ऐसे और सवाल, मुफ़्त: {link}', notes = 'Make a Telegram quiz poll with the question and the four options; post the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd096-yaad-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 94 · याद है? (याद है?) · X poll', format = 'poll', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से (बिना गूगल किए)
[सवाल]
[विकल्प]

उत्तर रात 9 बजे, इसी थ्रेड में: [जवाब]
ऐसे और सवाल, मुफ़्त: {link}', notes = 'Poll with A/B/C/D; reply with the answer line at 9 pm. Fills in from the Chai of a week before.' WHERE id = 'd096-yaad-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 94 · याद है? (याद है?) · WhatsApp status', format = 'story', body = 'याद है? 🤔 पिछले हफ़्ते की ख़बर से:
[सवाल]
[विकल्प]

जवाब शाम को: [जवाब]
रोज़ के सवाल, मुफ़्त: {link}', notes = 'Fills in from the Chai of a week before.' WHERE id = 'd096-yaad-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 94 · 3 stories for UPSC, Wed 10 Mar · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Wed 10 Mar):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd096-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 95 · आज की चाय, 11 मार्च · Post', format = 'post', body = '☕ आज की चाय, 11 मार्च: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd097-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 95 · Today''s Chai, Thu 11 Mar · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Thu 11 Mar) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd097-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 95 · आज की चाय, 11 मार्च · Telegram', format = 'channel', body = '☕ आज की चाय, 11 मार्च
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd097-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 95 · आज की चाय, 11 मार्च · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 11 मार्च

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd097-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 95 · आज की चाय, 11 मार्च · Facebook post', format = 'post', body = '☕ आज की चाय, 11 मार्च
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd097-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 95 · 3 stories for UPSC, Thu 11 Mar · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Thu 11 Mar):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd097-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 96 · आज की चाय, 12 मार्च · Post', format = 'post', body = '☕ आज की चाय, 12 मार्च: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd098-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 96 · Today''s Chai, Fri 12 Mar · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Fri 12 Mar) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd098-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 96 · आज की चाय, 12 मार्च · Telegram', format = 'channel', body = '☕ आज की चाय, 12 मार्च
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd098-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 96 · आज की चाय, 12 मार्च · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 12 मार्च

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd098-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 96 · आज की चाय, 12 मार्च · Facebook post', format = 'post', body = '☕ आज की चाय, 12 मार्च
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd098-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 97 · आज की चाय, 13 मार्च · Post', format = 'post', body = '☕ आज की चाय, 13 मार्च: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd099-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 97 · Today''s Chai, Sat 13 Mar · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sat 13 Mar) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd099-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 97 · आज की चाय, 13 मार्च · Telegram', format = 'channel', body = '☕ आज की चाय, 13 मार्च
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd099-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 97 · आज की चाय, 13 मार्च · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 13 मार्च

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd099-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 97 · आज की चाय, 13 मार्च · Facebook post', format = 'post', body = '☕ आज की चाय, 13 मार्च
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd099-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 97 · हफ़्ते की चाय · WhatsApp forward', format = 'forward', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd099-week-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 97 · हफ़्ते की चाय · Telegram', format = 'channel', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd099-week-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 97 · हफ़्ते की चाय · X', format = 'post', body = 'हफ़्ते की चाय ☕ इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए:
[हफ़्ते की ख़बरें]

हर ख़बर का कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd099-week-x' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 97 · हफ़्ते की चाय · Facebook groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

रविवार को एक बार पलट लीजिए। ग्रुप के साथियों के काम आए तो शेयर कीजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Post from the Aspiran page in groups that allow it (read each group''s rules). Same text in each group is fine; use "Same post elsewhere" if you want each group counted separately.' WHERE id = 'd099-weekgroup-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 97 · हफ़्ते की चाय · Telegram study groups', format = 'group', body = '☕ हफ़्ते की चाय: इस हफ़्ते की बड़ी ख़बरें, UPSC के लिए, एक-एक लाइन में।

[हफ़्ते की ख़बरें]

सेव कीजिए, और किसी पढ़ने वाले दोस्त को भेजिए।
हर ख़बर का कार्ड, मुफ़्त: {link}', notes = 'Only in groups where the admins allow it; ask first.' WHERE id = 'd099-weekgroup-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 97 · 3 stories for UPSC, Sat 13 Mar · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sat 13 Mar):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd099-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 98 · आज की चाय, 14 मार्च · Post', format = 'post', body = '☕ आज की चाय, 14 मार्च: UPSC के लिए आज की 3 ख़बरें

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

सेव कर लीजिए, रिवीज़न में काम आएगा। रोज़ के कार्ड: बायो में लिंक
#UPSC #UPSCHindi #IAS #करंटअफ़ेयर्स', notes = 'Post the Image button''s picture (Post 4:5) with this text. Instagram captions don''t make links clickable: the bio link counts these. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd100-chai-instagram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 98 · Today''s Chai, Sun 14 Mar · X video (English cut)', format = 'thread', body = '3 stories for UPSC today (Sun 14 Mar) 🧵

1/ [story 1]
[gist 1]

2/ [story 2]
[gist 2]

3/ [story 3]
[gist 3]

4/ Quiz: [question]
[options]

5/ Answer: [answer]
Daily current-affairs cards for UPSC, free: {link}', notes = 'A thread: each numbered part is one post. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd100-chai-x-en' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 98 · आज की चाय, 14 मार्च · Telegram', format = 'channel', body = '☕ आज की चाय, 14 मार्च
UPSC के लिए आज की 3 ख़बरें, एक-एक लाइन में:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

हर ख़बर पर UPSC के लिए क्या ज़रूरी है, PYQ और नोट्स, मुफ़्त: {link}', notes = NULL WHERE id = 'd100-chai-telegram' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 98 · आज की चाय, 14 मार्च · WhatsApp Channel', format = 'channel', body = '☕ आज की चाय, 14 मार्च

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

किसी पढ़ने वाले दोस्त को भेजिए 🙏
रोज़ के कार्ड, मुफ़्त: {link}', notes = NULL WHERE id = 'd100-chai-whatsapp' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 98 · आज की चाय, 14 मार्च · Facebook post', format = 'post', body = '☕ आज की चाय, 14 मार्च
UPSC के लिए आज की 3 ख़बरें:

1. [ख़बर 1]
→ [सार 1]

2. [ख़बर 2]
→ [सार 2]

3. [ख़बर 3]
→ [सार 3]

❓ आज का सवाल: [सवाल]
[विकल्प]
✅ जवाब (पहले ख़ुद सोचिए): [जवाब]

रोज़ के करंट अफ़ेयर्स कार्ड, हिंदी में, मुफ़्त: {link}', notes = 'Post the Image button''s picture (Square) with this text. Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd100-chai-facebook' AND status IN ('draft', 'ready') AND posted_at IS NULL;
UPDATE mkt_posts SET title = 'Day 98 · 3 stories for UPSC, Sun 14 Mar · LinkedIn', format = 'post', body = 'Three stories from today''s news that matter for UPSC (Sun 14 Mar):

1. [story 1]
→ [gist 1]

2. [story 2]
→ [gist 2]

3. [story 3]
→ [gist 3]

Quiz: [question]
[options]
Answer: [answer]

Why each one matters for Prelims and Mains, in today''s free Chai cards: {link}

#UPSC #CurrentAffairs #CivilServices', notes = 'Fills in from the day''s published Chai (6 am): the three stories, one fact each, and a quiz question with its answer. The Image button draws the stories as a picture.' WHERE id = 'd100-chai-linkedin' AND status IN ('draft', 'ready') AND posted_at IS NULL;
