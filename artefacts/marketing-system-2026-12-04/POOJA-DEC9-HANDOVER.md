# Pooja's 9 Dec list: where it stopped (10 Dec 2026)

Source: "Requirements" doc, tab 9 Dec (1KjMm3Iqm4uXwP9VsIr78WgxwVslOE_aNSJu6RewfrXA, tab t.w9n99znwss0q).

Found so far (nothing deployed, no server code changed yet):
- Five writs (explainer 238) was never built. Live explainers: English 201-210, 219, 221, 224, 229, 230, 231, 251-262; no Hindi explainer live. P was given a stand-in link (203 basic structure, https://app.aspiran.in/media/ca/2001-20/203-basic-structure.mp4). Plan: a server fill (like fillChai) that swaps an unbuilt planned explainer for the next built one and shows video links on the post; persist picks in a setting (no schema change).
- Day numbers: Pooja started posting Mon 7 Dec; admin says "plan day N (day 1 was Sat 5 Dec)". Plan: label days from 7 Dec (posting day N), keep dates.
- Daily channels: LinkedIn has a post on only 14 of 100 days (for-teachers + dispatch); WhatsApp Channel misses days 1, 3, 4, 5; Instagram misses only day 1. Plan: add an English "3 stories for UPSC" LinkedIn post (uses [story N], so fillChai fills it) and WhatsApp chai posts on missing days.
- YouTube videos only: no daily Chai video exists (no CA week since Nov), so YouTube chai Shorts (95), PYQ Shorts (13), community polls (14) and Hindi Thursday long videos (14) have no video. Plan: drop them (migration deleting untouched drafts) and use the free-pick video of the day (campaign free-picks, days 3-66, real mp4 links in notes) as the daily YouTube Short; explainer Shorts via the fill above.
- Recording scripts: 12 Hindi scripts written in record_scripts.json (one per date, 11 Dec to 8 Jan; script, shots, on-screen text). Still to do: add them as plan posts (YouTube, Instagram, Facebook, X) with the script in notes, and a copy in project files.
- Uniform: the game clips (Veo 3.1 Lite via OpenRouter, 5 Dec) show white shirts/navy caps (oath, finale). Plan: 4 new clips oath-ias, oath-ips, finale-ias, finale-ips (prompts in this thread's RC instructions), wire per role in public/dispatch/index.html, re-stitch trailer.mp4 / trailer-vertical.mp4. Blocked: no OpenRouter key on the Mac (OPENROUTER_API_KEY not set); P must set it or name the Keychain item.
- campaign-plan.ts says "do not edit by hand", but the dispatch posts were appended by script before; edit POSTS by script, keep the one-line JSON format.

## Done 10 Dec (branch claude/pooja-feedback-dec9)
- apply_dec9.py rewrites server/src/campaign-plan.ts and writes migrations/0027_pooja_dec9.sql (safe twice; touches only never-posted drafts).
- Day numbers from Mon 7 Dec ("Day 1"); 5-6 Dec are "Prep". Admin day header says "day N".
- Explainer Tuesday swapped to online explainers (238→203, 228→229, 233→209, 214→202, 248→219, 289→230, 236→231, 245→251, 222→267, 272→204; 201, 260, 252 kept), video link in notes. List: explainers-online-2026-12-10.json (all 36 English checked live 10 Dec; no Hindi explainer live).
- YouTube: dropped 139 video-less drafts (Chai/PYQ Shorts, community polls, Hindi Thursday, launch/Republic/Budget Shorts: add back when their videos exist). Free pick is the daily YouTube Short from 10 Dec to 9 Feb (Hindi video link). Dispatch YouTube post points at trailer-vertical.mp4.
- LinkedIn daily from 10 Dec: "3 stories for UPSC" (English, filled from Chai). WhatsApp Channel and Instagram already daily from 10 Dec.
- 12 recording scripts as "on-camera" posts (YouTube Short with the script in notes, plus Reel, Facebook Reel, X video).
- Admin: every Reel/Short/Video post shows "Download video" buttons, or says there's no video yet (use Image or skip); on-camera posts say "record it".
- Still open: Dispatch IAS/IPS clips (needs OPENROUTER_API_KEY on the Mac Keychain).
