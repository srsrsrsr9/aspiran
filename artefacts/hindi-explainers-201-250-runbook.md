# Hindi explainers 201-250: build on the Mac (9 Dec 2026)

Same tool and setup as 251-300 (see `hindi-explainers-251-300-runbook.md`): Maya 2 voice Ahana, Mukta font,
paintings by FLUX.2 klein from `~/AspiranStudio/hf-local`. 50 new `explainer.hi.json` scripts, all still "draft".
Review notes: `content/motion/explainers/hindi-review/README-201-250.md` and `CHANGES-201-250.md`.

## Build all 50 Hindi videos (leave it running; a few minutes each)
```
cd ~/Documents/app && git checkout main && git pull origin main && for d in ~/Documents/app/content/motion/explainers/2[0-4][0-9]-* ~/Documents/app/content/motion/explainers/250-*; do ~/Documents/app/.venv-video/bin/python content/tools/story/explainer.py "$d" --lang hi; done
```

## Packing for the app (after you have read the Hindi scripts)
Use 2002-20 for 201-210, 2002-21 for 211-220, up to 2002-24 for 241-250, to pair with English 2001-20 onward.
```
cd ~/Documents/app && ~/Documents/app/.venv-video/bin/python content/tools/story/explainer.py pack ~/Documents/app/content/motion/shorts/2002-20 ~/Documents/app/content/motion/explainers/20[1-9]-* ~/Documents/app/content/motion/explainers/210-* --lang hi
```
`pack` refuses "draft" scripts: set "status": "approved" in each one you have read, or add `--owner-ok`.

## English fixes in this change
Narration changed (re-voice with ElevenLabs): 214 says the 1.5 million km distance, 221 and 224 PFBR first
criticality (6 April 2026), 233 more than a hundred Ramsar sites (103), 239 the 16th Finance Commission kept 41%.
Source lines only (no re-voice): 211 CGWB 2025 (60.63%), 245 Khajuraho about 25 temples survive.
```
cd ~/Documents/app && for n in 214 221 224 233 239; do ~/Documents/app/.venv-video/bin/python content/tools/story/explainer.py ~/Documents/app/content/motion/explainers/$n-*; done
```
