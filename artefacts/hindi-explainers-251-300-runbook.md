# Hindi explainers 251-300: build them on the Mac with Aspiran Studio (8 Dec 2026)

What changed: `content/tools/story/explainer.py` now builds a Hindi cut with `--lang hi`. It reads
`explainer.hi.json` (50 reviewed scripts, all still "draft"), voices each line with Aspiran Studio's Maya 2
(voice Ahana, free, on the Mac), checks every take with IndicConformer, draws all on-screen text in Mukta and writes
`audio/hi/` and `out/hi/` inside each explainer folder. English is unchanged except that Fish Audio is gone:
if ElevenLabs runs short the build stops instead of using Fish.

Needs: the external drive (Srinivas) plugged in, ~/AspiranStudio installed, and the video Python ~/Documents/app/.venv-video
(Homebrew Python with Pillow, numpy, pyobjc; set up 8 Dec 2026, because Anaconda's Pillow cannot shape Hindi). Run the commands
in your own Terminal: Maya 2 needs the Mac's graphics chip.

One-time setup on another Mac:
```
brew install fribidi && /opt/homebrew/bin/python3 -m venv ~/Documents/app/.venv-video && ~/Documents/app/.venv-video/bin/pip install pillow numpy pyobjc-framework-Cocoa
```

## One test video first (264, Tejas)
```
cd ~/Documents/app && git checkout main && git pull origin main && cd ~/Documents/app && ~/Documents/app/.venv-video/bin/python content/tools/story/explainer.py content/motion/explainers/264-tejas-lca --lang hi && open ~/Documents/app/content/motion/explainers/264-tejas-lca/out/hi
```
Watch `tejas-lca.social.mp4`. If the voice is good, build the other 49 (about 1-2 minutes each):
```
cd ~/Documents/app && for d in ~/Documents/app/content/motion/explainers/2[5-9][0-9]-* ~/Documents/app/content/motion/explainers/300-*; do ~/Documents/app/.venv-video/bin/python content/tools/story/explainer.py "$d" --lang hi; done
```
Lines whose speech check scores below 0.8 are listed at the end of each video as "listen to these".
To use ElevenLabs Sumeet instead of Maya for a video, add `--eleven` (costs credits).

## Packing for the app (after you have read the Hindi scripts)
`pack` refuses a script whose status is still "draft". Set "status": "approved" in each explainer.hi.json you have
read, or add `--owner-ok`, then:
```
cd ~/Documents/app && ~/Documents/app/.venv-video/bin/python content/tools/story/explainer.py pack ~/Documents/app/content/motion/shorts/2002-25 ~/Documents/app/content/motion/explainers/25[1-9]-* ~/Documents/app/content/motion/explainers/260-* --lang hi
```
(Use 2002-25 for 251-260, 2002-26 for 261-270, up to 2002-29 for 291-300, to pair with the English packs 2001-25 onward. In the repo only English 2001-25 and 2001-26 are packed so far.)

## English fixes in this change (re-voice only the changed lines with ElevenLabs)
254 ship rise, 255 quiet years, 264 Tejas Mk-1A deliveries not begun, 267 CRISPR approval (Casgevy, 2023),
286 RTI passed in May 2005 and enacted 15 June 2005, 296 Scott and Saunders. 297 was already right.
Rebuilding these six re-records only the changed lines:
```
cd ~/Documents/app && for n in 254 255 264 267 286 296; do ~/Documents/app/.venv-video/bin/python content/tools/story/explainer.py ~/Documents/app/content/motion/explainers/$n-*; done
```
