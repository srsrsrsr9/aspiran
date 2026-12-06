# Chotu's Prep answers from the notes

When a Plus member asks Chotu a question under the **Prep** chip and Chotu's model is on the phone, Chotu answers
from Aspiran's own syllabus notes and official feeds, and shows the notes it used as cards under the answer.
Talk and Plan are unchanged. When the notes don't have the answer, Chotu answers as it always has.

Everything runs on Chotu's own Gemma, on Chotu's engine and engine thread (`data/Chotu.kt`). Nothing downloads or
loads a second chat model. The only extra model is EmbeddingGemma 270M (about 165 MB, on the CPU) for search.

Sources for review: [read.md](read.md).

## Where things are
- `android/app/src/main/java/com/upscpods/app/data/notes/`: search (`NotesIndex`, `Fusion`, `ScriptDetector`),
  prompts (`NotesPrompts`), the daily sync (`NotesSync`, `NotesWork`, `RssParser`, `FeedSources`) and `Notes`
  (the index file and the embedder). Chotu calls it from `ask()` (`prepareNotes`, `streamNotes`).
- `server/src/chotu.ts`: `/models` also lists the embedder (pinned Hugging Face commit, SHA-256);
  `/notes/manifest.json` and `/notes/files/<name>.db` serve the index and update packs from R2 (`notes/`).
- `assistant/pipeline/`: builds the index and the daily update packs (Python, LiteRT-LM 0.20.1).
- `assistant/eval/`: end-to-end checks at the phone's real limits, plus the token-budget check.

The app module builds with the app's own settings: compileSdk 37, minSdk 26, AGP 9.4.1, Kotlin 2.4.21, LiteRT-LM 0.20.1.

## How it fits in Chotu
- **Plus only**, like offline Chotu (owner, 22 Nov 2026). The embedder download, the daily sync and the notes answers
  all check Plus. Nobody is told whether a reply came from the phone or the server; the cards name the notes only.
- **Download**: after Gemma is ready, the embedder comes down through Chotu's `ModelDownloadWorker` (Wi-Fi only,
  resumable, SHA-256 checked), then a first sync. "Remove" in Me → Privacy removes it with Gemma.
- **Context**: Chotu's engine holds 2048 tokens for prompt and answer. The notes block is capped at 4 pieces and
  1,400 estimated tokens (about 930 real ones), trimmed at line or sentence ends; answers get 256 tokens. `eval/check_budget.py` checks the
  estimate never runs low against Gemma's tokenizer.
- **Languages**: English and Hindi are searched as asked. Marathi, Tamil, Telugu, Bengali, Gujarati, Kannada,
  Malayalam, Punjabi, Odia and Hinglish are put into English by Chotu's model first, then answered in the asked language.
- **Daily sync**: a newer full index replaces the phone's (download, check, swap in one step); then any update packs
  after it. PIB (English, Hindi) and RBI feeds are read directly by the phone and kept 90 days.
- **Timing on phones**: every answer logs one line under the logcat tag `ChotuTiming` (time to first word, total time,
  GPU or CPU, app memory, notes used or not). No question text is logged. `adb logcat -s ChotuTiming`.

## Publish the notes (R2 bucket `upsc-pods-media`, prefix `notes/`)
```
python -I pipeline/build_index.py OUT VERSION ../content/syllabus/*.json      # full index (first time, or when packs pile up)
python -I pipeline/make_delta.py OUT NEW_VERSION ../content/syllabus/*.json   # daily: only what changed
python -I eval/check_budget.py OUT/index-VERSION.db gemma-4-E2B-it.litertlm
python -I eval/run_end_to_end.py OUT/index-VERSION.db gemma-4-E2B-it.litertlm eval/questions_en_hi.json out.json
python -I eval/score.py eval/questions_en_hi.json out.json
```
Upload `index-*.db` / `delta-*.db` to `notes/`, then `manifest.json` last. Versions must sort as text
(`2026.12.06.1`, `2026.12.07.1`). Set `ASPIRAN_EMBED_MODEL` to the embedder file (the same one phones use).
The embedder itself goes to R2 as `models/embeddinggemma-2-text-270m.litertlm` (or the server passes the pinned
Hugging Face file through, as it does for Gemma).
