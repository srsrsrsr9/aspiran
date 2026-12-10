# Making explainer videos yourself (9 Dec 2026)

Everything here runs on your Mac, in your own Terminal. Paste one block at a time and wait for it to finish.
**Run one build at a time:** two builds at once don't fit in 16 GB and stall the painter.

Start at the step that matches what you have:

| You have | Start at |
|---|---|
| Only a topic (or a list of topics) | Step 1 |
| An English script but no Hindi | Step 1, Hindi version |
| A zip of scripts back from the writer | Step 2 |
| Scripts already in the app folder (for example 201-300) | Step 3 |

---

## Step 1. Get the scripts written
The writing is done by a writing assistant in a separate chat (the other Claude). The Mac then does everything else.

1. Find the next free video number:
```
python3 ~/Documents/app/content/tools/story/add_scripts.py next
```
   Success: a number such as `301`.
2. Open a new chat with the writer. Attach or paste the file
   `~/Documents/app/artefacts/video-script-prompt.md`, and at the bottom add one line:
   `TOPICS: Monsoon trough; Lokpal appointments; Green hydrogen mission. START AT: 301`
   (any number of topics; ten is a good night's work).
3. **Hindi version** for videos that already have English: add `HINDI FOR:` instead, and attach their
   `explainer.json` files (each is in `~/Documents/app/content/motion/explainers/<number-name>/`).
4. It returns a zip. Save it to Downloads.

## Step 2. Check and add the scripts
Replace the zip name with yours:
```
cd ~/Documents/app && git checkout main && git pull origin main && python3 ~/Documents/app/content/tools/story/add_scripts.py ~/Downloads/scripts.zip
```
- Success: `All N script folder(s) pass the checks`, a line per video, then the exact build commands for Step 3.
- Failure: `N problem(s). Nothing was added.` with a list. Copy the whole list into the writer's chat, ask it to
  fix exactly those and send the zip again, then run this step again with the new zip.

Then save the scripts to GitHub (so nothing is lost if the Mac is):
```
cd ~/Documents/app && git add content/motion/explainers && git commit -m "New explainer scripts" && git push origin main
```
- Failure "nothing to commit": they were already saved. Fine.

## Step 3. Build the videos (leave it running; overnight for many)
Use the command Step 2 printed, or write the range yourself. Hindi (free):
```
cd ~/Documents/app && caffeinate -i ~/Documents/app/.venv-video/bin/python content/tools/story/night.py 301-310 --lang hi
```
English (uses ElevenLabs credits): the same without `--lang hi`.

For every video this makes: the explainer, 3 Quick Quiz shorts, a Versus short per comparison, a Timeline scroll per
timeline, and a One Number short per big figure. The painting scenes are checked by the local model first; any it
doubts are listed in `art/review.json` but still painted.

- Success: the last line says `done` with a count, and the list is in
  `~/Documents/app/content/motion/explainers/night-<date>-hi.txt`.
- A video that fails is marked `FAIL` and the next one starts. Run the same command again: it skips what's done and
  retries the rest. If the same one fails twice, send me the night file.
- Painting troubles never stop a video: it builds on a plain background instead.
- The painter is Iris-3B (fast, storybook look; picked in a test of six on 9 Dec). For a special video, put
  `ART_ENGINE=zimage` (more faithful, about 4 min a picture) or `ART_ENGINE=flux3` (soft oil painting) before `caffeinate`.
  Delete a video's `art/*.png` first to repaint it.

## Step 4. Watch them
```
open ~/Documents/app/content/motion/explainers/301-*/out/hi
```
(`out/hi` for Hindi, `out` for English; the short formats are in `formats/` inside it.) Each folder also has
`contact.jpg`, 12 frames on one page, for a quick look. If a line is wrong, tell the writer, add the fixed script
(Step 2) and build that one again (Step 3 with a range like `305-305`): only the changed lines are re-voiced.

## Step 5. Put them in the app (ten at a time)
Videos go in packs of ten: Hindi 301-310 is pack `2002-30`, 311-320 is `2002-31`; English uses `2001-30`, `2001-31`.
```
cd ~/Documents/app && ~/Documents/app/.venv-video/bin/python content/tools/story/explainer.py pack ~/Documents/app/content/motion/shorts/2002-30 ~/Documents/app/content/motion/explainers/30[1-9]-* ~/Documents/app/content/motion/explainers/310-* --lang hi --owner-ok
```
- Success: a line per video and the pack's `manifest.json`.

Then send the pack to the live app. First type your Desk key (it won't show):
```
read -s "EDITOR_TOKEN?Desk key: " && export EDITOR_TOKEN
```
```
cd ~/Documents/app/server && BASE=https://upsc-pods-production.chotu-aec.workers.dev npm run import:ca -- ../content/motion/shorts/2002-30
```
- Success: `uploaded N of N files`. Running it again only sends what's missing.
- Failure "401": the key was wrong; type it again.

## Step 6. Social media and YouTube
- Shorts for Instagram, YouTube Shorts and WhatsApp: the `*.social.mp4` files in `out/hi/` and `out/hi/formats/`.
- A long 16:9 lesson for YouTube from several built videos, in order (name it, then list the folders):
```
cd ~/Documents/app/content/motion/explainers && ~/Documents/app/.venv-video/bin/python ~/Documents/app/content/tools/story/formats.py lesson mars-and-moon 215-mangalyaan 226-first-picture-of-a-black-hole --lang hi && open ~/Documents/app/content/motion/explainers/lessons/hi
```
- To keep finished videos on the 5 TB disk, drag the `out` folders there in Finder. Keep the models on the Mac.
