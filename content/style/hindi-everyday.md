# Everyday Hindi for Aspiran marketing

Decided 11 Dec 2026. Pooja found our marketing Hindi read "like the Samvidhan". P approved the guide and said "go with your choice": style **A** for the website, app and most channels, and style **B** for Instagram, Reels and Shorts.
The full guide, with corpus picks and samples, is the Claude Doc "Aspiran everyday Hindi: corpus + style guide" (https://claude.ai/artifact/KDSWhyUL6N3Gmi3UxDPd4p).

Write it the way a senior who cleared prelims would say it to a junior over chai: friendly, a little direct, no lecture.

1. Say it out loud first. If you wouldn't say it to a friend on the phone, rewrite it.
2. Keep the English words aspirants use, and write them in English: UPSC, PYQ, Prelims, Mains, mock test, syllabus, notes, topic, chapter, answer, revision, current affairs, attempt, medium, app, link, free.
   - Voice scripts (anything read aloud, by a person or by Maya) stay in Devanagari: मॉक टेस्ट, सिलेबस.
   - Study notes keep the exact Hindi exam term (अनुच्छेद, मूल ढाँचा, संघवाद).
3. Use the everyday word, not the Sanskrit one: शुरू not प्रारंभ, मिलेगा not उपलब्ध, मदद not सहायता. The full list is in `hindi-swaps.json`.
4. Use short lines: one idea per sentence, 12 words or fewer in posts.
5. **A (आप, relaxed):** use करें / देखें / बताएँ, never कीजिए / देखिए / बताइए. **B (closer to street):** use करो / देखो in sentences without आप. Keep आप-sentences in A.
6. Talk, don't announce. Use हम and आप, ask questions, and add small spoken words (बस, सच में). Never use हेतु, एवं, द्वारा, अतः or कृपया.
7. Write the Hindi first. Don't translate line by line from English.
8. Don't overdo the slang: no भाई, बंदे, पकाना or लिट. A 24-year-old in Delhi or Lucknow should be able to say it to a stranger without cringing.
9. Write numbers as digits: 3 ख़बरें, 10 मिनट, ₹3,999.

## Tools
- `artefacts/marketing-system-2026-12-04/hindi_style.py`: `rewrite(text, "A"|"B")` and `formal_words(text)`.
- `apply_dec12_hindi.py` runs after `apply_dec11.py` on the plan and writes `server/migrations/0029_everyday_hindi.sql`, which touches never-posted posts only.
- Admin → Campaigns shows a "formal Hindi" chip on a post that still has office Hindi. Hover over it to see the swaps.
- The Chai prompts (`pipeline.ts`, the Hindi polish in `desk.ts`) ask for simple everyday Hindi, keeping exact exam terms.
