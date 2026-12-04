# आज की चाय: the daily news video

One folder per day, named by the date: `content/news-video/2026-12-05/`.

## Every morning (about 30 minutes)

1. Make today's folder and two empty files in it: `cards.txt` and `today.json`.
2. Copy today's 3 Chai cards, with their source lines, into `cards.txt`. Save.
3. Open free ChatGPT (or Gemini). Paste the prompt from
   `artefacts/marketing-system-2026-12-04/daily-news-video-prompt.md`. Paste the same 3 cards where it says.
   Add yesterday's quiz answer if there was one.
4. Copy its whole answer into `today.json`. Save.
5. In Terminal, from the `app` folder:

   ```
   python3 content/tools/news/aaj-ki-chai.py content/news-video/2026-12-05
   ```

   Add `--lang both` for the English version too.
6. If it says STOPPED, it names the line. Either fix that line in `today.json` or tell ChatGPT
   "fix this: <the line>, and return the full JSON again". Then run step 5 again. Nothing is recorded until every check passes.
7. Watch `out/hi/aaj-ki-chai-<date>.hi.mp4` once. Post it with the text from `posts.md`.

## What the maker checks

- Every fact in the script is found in `cards.txt`.
- Every number said or shown is in the cards (the wrong quiz options are allowed).
- None of these words appear: AI, bot, generated, topper, rank, "दिन बाकी", last chance, historic, shocking, controversial.
- Serious stories have no exclamation marks. On a serious day the posts have no emoji, and the video uses the plain grey look.
- Each recorded part is heard back by a speech checker. Every number is compared separately. If a number doesn't come back,
  it retakes (up to 3 times). If it still doesn't, it stops and asks you to listen.

## Voice

Your pick (4 Dec): **Sumeet** (ElevenLabs) first, then the **story narrator** (Fish), then Shilpa. This is set in `voice.json`;
the samples are in `voice-samples/`. ElevenLabs has 40,000 characters a month, shared with the explainers. A daily
video needs about 1,300 a day, so on days when the month runs out the maker uses the story narrator (about ₹5 a day).

Output (`out/`) isn't kept in git. `test/2026-12-04/` is a worked example made from settled facts, not real news.
