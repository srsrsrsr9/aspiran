# Videos overnight on the Mac, with local models (9 Dec 2026)

Who does what: Claude built the templates and the runner once. Every video is then made on the Mac:
a local writing model (Gemma 4 12B, mlx-lm) writes the painting scenes, FLUX 3 Image Klein paints (FLUX.2 klein as fallback), Maya 2 voices (Hindi),
IndicConformer checks the voice, and the templates render. Nothing per video needs Claude.

Formats made per explainer: the painted explainer, a Quick Quiz short per quiz question (3), and a Versus short per
compare diagram. Output: `out[/hi]/` and `out[/hi]/formats/` inside each explainer folder.

## One-time setup
```
uv pip install --python ~/AspiranStudio/.venv/bin/python mlx-lm
```
The writing model (about 7 GB) and FLUX 3 Klein downloads to `~/AspiranStudio/hf-local` the first time it runs.

## Try one explainer first (204, El Niño, Hindi)
```
cd ~/Documents/app && git checkout main && git pull origin main && ~/Documents/app/.venv-video/bin/python content/tools/story/night.py 204-204 --lang hi && open ~/Documents/app/content/motion/explainers/204-el-nino-india-rain/out/hi
```

## A whole night (Hindi 201-300)
```
cd ~/Documents/app && git checkout main && git pull origin main && caffeinate -i ~/Documents/app/.venv-video/bin/python content/tools/story/night.py 201-300 --lang hi
```
`caffeinate -i` keeps the Mac awake. A failure is logged and the next video starts; the list is in
`content/motion/explainers/night-<date>-hi.txt`. Run it again and it skips what is already done (voice takes and paintings are kept).
Only some steps: add `--only quiz,versus`.

English: same command without `--lang hi`. English narration uses ElevenLabs (Sumeet), so it costs credits.
