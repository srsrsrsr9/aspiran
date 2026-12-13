# Hindi explainers 301-380: build on the Mac (13 Dec 2026)

80 new Hindi-only scripts (`explainer.hi.json`, no English yet), all "draft", from the 11 Dec pack.
Topics: Polity 301-325, Economy 326-345, Environment 346-363, Schemes 364-375, IR and others 376-380.
Review notes: `content/motion/explainers/hindi-review/TO-CHECK-301-380.md` (22 facts, 23 lines open) and
`PACK-README-2026-12-11.md` (what the writer decided and changed).

What is different from 201-300: the writer chose no pictures. Picture segments carry `needsPicture`
(an English description). `explainer.py` now paints those with Iris-3B on the Mac, the same way it paints
behind diagrams. If painting fails, the segment gets a plain sky background and the video still builds.
Voice is Maya 2 (Ahana). Run one build at a time, and not while the Maya re-voice job is using the GPU.

## Before you start: is the re-voice job finished?
```
tail -3 /Volumes/Srinivas/AspiranStudio/revoice-maya/night-2026-12-12.log
```
If it is still printing new lines, wait. Both jobs on the GPU at once will crash one of them.

## Build all 80 (explainers plus their Quick Quiz, Versus, Timeline and One Number shorts; leave it overnight)
```
cd ~/Documents/app && git checkout main && git pull origin main && caffeinate -i ~/Documents/app/.venv-video/bin/python ~/Documents/app/content/tools/story/night.py 301-380 --lang hi
```
A second run skips what was made and retries only what failed. The summary is in `out/night-<date>.txt`.

## Try one first (about 5 minutes)
```
cd ~/Documents/app && ~/Documents/app/.venv-video/bin/python ~/Documents/app/content/tools/story/explainer.py ~/Documents/app/content/motion/explainers/301-basic-structure-doctrine --lang hi
```
Video: `content/motion/explainers/301-basic-structure-doctrine/out/hi/basic-structure-doctrine.social.mp4`.

## Packing for the app (after you have read the Hindi scripts)
2002-30 for 301-310, 2002-31 for 311-320, and so on up to 2002-37 for 371-380.
```
cd ~/Documents/app && ~/Documents/app/.venv-video/bin/python content/tools/story/explainer.py pack ~/Documents/app/content/motion/shorts/2002-30 ~/Documents/app/content/motion/explainers/30[1-9]-* ~/Documents/app/content/motion/explainers/310-* --lang hi
```
`pack` refuses "draft" scripts: set "status": "approved" in each one you have read, or add `--owner-ok`.

## Changes made on the way in
- 54 segments had English letters in the narration (CAG, GST, UPI, CITES and so on). The Hindi voice reads
  only Devanagari, so these were written out in Devanagari (सी-ए-जी, जी-एस-टी, यू-पी-आई, साइट्स).
- Endcard credit set to "चित्र और रेखाचित्र: Aspiran" (the writer had left "pictures still to be sourced").
- The review note's line about the Fish voice was replaced (all voices are Maya 2 now).
- 27 scripts run over the 1,150-character target (303, 304, 324, 329 and 335 are the longest). Trim any
  that come out longer than 90 seconds.
