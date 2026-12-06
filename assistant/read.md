# Chotu's Prep answers: sources for review

Everything the notes answers read, download or depend on, so each item can be approved or removed.
Checked 5 to 6 December 2026. **Wikipedia is not used anywhere.** No paid search service is used.

## 1. What Chotu answers from

| Source | What it is | How it reaches the phone |
|---|---|---|
| Aspiran notes | `content/syllabus/*.json` (English + Hindi) | Index and daily update packs from the pod server (`/notes/`, R2 `notes/`), SHA-256 checked |

Cards under an answer say "Aspiran notes" and the note's title.

## 2. Official feeds the phone reads itself, once a day

Government sources only. The phone downloads them directly; items are kept 90 days and shown as cards with source,
date and a link to the item.

| Source | Feed URL | Language | Status |
|---|---|---|---|
| Press Information Bureau (PIB), all ministries | https://www.pib.gov.in/RssMain.aspx?ModId=6&Lang=1&Regid=3&reg=3 | English | Verified, returns RSS |
| Press Information Bureau (PIB), all ministries | https://www.pib.gov.in/RssMain.aspx?ModId=6&Lang=2&Regid=3&reg=48 | Hindi | Verified, returns RSS |
| Reserve Bank of India, press releases | https://www.rbi.org.in/pressreleases_rss.xml | English | Verified, returns RSS |
| Reserve Bank of India, notifications | https://www.rbi.org.in/notifications_rss.xml | English | Verified, returns RSS |

Looked for but no working feed found: PRS Legislative Research, Ministry of External Affairs, ISRO,
Supreme Court of India, Department of Science and Technology. They can come in through the notes instead.
The list is in `android/app/src/main/java/com/upscpods/app/data/notes/FeedSources.kt`.

## 3. When the notes don't have it

Chotu answers the way it already does (no cards). Nothing extra is looked up on the web.

## 4. Models

| Model | Use | Original | Licence |
|---|---|---|---|
| Gemma 4 E2B / E4B | Chotu's existing on-phone model, unchanged; also writes the notes answers | litert-community, pinned commits in `server/src/chotu.ts` | Apache 2.0 |
| EmbeddingGemma 2 text 270M (165 MB) | Notes search only, on the CPU | https://huggingface.co/litert-community/embeddinggemma-2-text-270m-litert-lm @ 9be6e8b90982095dc05c2bd162e4b954ee4dbac7 (base https://huggingface.co/google/embeddinggemma-2) | Apache 2.0 |

## 5. Libraries added or changed in the app

| Library | Version | Purpose |
|---|---|---|
| LiteRT-LM for Android | 0.18.0 → 0.20.1 | Runs Gemma (Chotu) and EmbeddingGemma. https://github.com/google-ai-edge/LiteRT-LM |
| AndroidX SQLite, bundled | 2.6.2 (Room's version) | Notes index with FTS5 keyword search |

Already in the app and reused: WorkManager, OkHttp, kotlinx.serialization, Jetpack Compose.
