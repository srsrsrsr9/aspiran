# CHANGES: Hindi explainers 201–250

One line per fact or term change. "FACT" lines are errors or out-of-date lines that are also in the English script (check and fix the English too). "TERM" lines are Hindi wording only. "SYNC" lines are timing-cue problems. S numbers count segments from 1, in playing order.

## Applied to all 50 files

- New file explainer.hi.json next to each English explainer.json, with the same fields, pictures, timings, focus points, sources, licences and quiz answer positions (checked by script against the English).
- Added "lang": "hi", "titleEn" (the English title), "status": "draft". "voice" set to "hi".
- endcard.line translated (चित्र, फ़ुटेज, आरेख, सार्वजनिक डोमेन, अज्ञात फ़ोटोग्राफ़र). Names of people and organisations and licence codes (CC BY 4.0, CC0, GODL-India) are unchanged.
- reviewNote: says to narrate with Aspiran Studio (Maya 2), ElevenLabs only as the fallback, never Fish Audio, and to render with Mukta. The English review note is kept after it.
- Narration ("say") has no digits and no Latin letters. Years, numbers and names with numbers are words (दो हज़ार तेईस, चंद्रयान-तीन, एल-वन, अनुच्छेद तीन सौ अड़सठ, पीएसएलवी-सी-सैंतीस).
- On screen (anim, numbers.text, numbers.sub, quiz) keeps digits, with Indian units: million and billion became लाख and करोड़ (1.5 million km = 15 लाख किमी; 6.5 billion = 650 करोड़; 5 MMT = 50 लाख टन; 100 billion = 10,000 करोड़), km became किमी, km/h became किमी/घंटा.
- Every numbers[].word appears in its segment's "say" exactly. Where the English cue was a whole number phrase, the Hindi cue is the full spoken phrase (for example "अनुच्छेद तीन सौ अड़सठ", "सात बनाम छह", "पचास लाख टन").
- Tone is unchanged (212, 223 and 240 stay SERIOUS). Built-in anim names (heat, winds, ghats, share) are unchanged; no anim was added.
- Terms follow NCERT Hindi and the official Hindi Constitution: मूल अधिकार, राज्य की नीति के निदेशक तत्त्व, निर्वाचकगण, एकल संक्रमणीय मत, महाभियोग, धन विधेयक, संयुक्त बैठक, आपात, सशस्त्र विद्रोह, बंदी प्रत्यक्षीकरण, परमादेश, प्रतिषेध, उत्प्रेषण, अधिकार-पृच्छा, प्राण या दैहिक स्वतंत्रता, विधि द्वारा स्थापित प्रक्रिया, अनुच्छेद 279क.

## Per explainer

- 211 (भूजल): FACT (source only). CGWB's 2025 assessment, released December 2025, gives a national stage of extraction of 60.63%. "About sixty per cent" still holds; add the 2025 report to the English source line.
- 214 (आदित्य-एल1): SYNC (also in English). S3 shows the card "1.5 million km" with cue word "million", but the English S3 narration never says the distance, so the pop-in has no word to sync to. Hindi S3 now says "पृथ्वी से लगभग पंद्रह लाख किलोमीटर दूर" and cues on "पंद्रह लाख". Add "about one and a half million kilometres from Earth" to the English S3 line.
- 217 (गगनयान): checked, no change. G1, the first uncrewed flight, has not flown; reports of 20 to 23 Nov 2026 put it no earlier than February 2027. The script gives no future dates.
- 221 (फ़ास्ट ब्रीडर रिएक्टर): FACT. S4 narration stopped at core loading in March 2024. The PFBR attained first criticality on 6 April 2026 (DAE release). Hindi S4 now says core loading began in March 2024 and the reactor went critical in April 2026. Fix the English S4 line.
- 224 (तीन चरणों वाली परमाणु योजना): FACT. S6 narration and timeline card said stage two's first big reactor "began loading fuel in 2024". Hindi S6 now says it went critical for the first time in 2026; the card reads "2024–26: कलपक्कम का 500 मेगावाट ब्रीडर: ईंधन भराई, फिर पहली क्रांतिकता". Fix the English line and card.
- 223 (रोगाणुरोधी प्रतिरोध): TERM. S5 narration says 1.27 million as "बारह लाख सत्तर हज़ार"; the bar label reads "लगभग 12.7 लाख".
- 228 (महँगाई और आरबीआई): checked, no change to narration. In March 2026 the government kept the target at 4% CPI with a 2–6% band for April 2026 to March 2031. The English review note's "the present target runs to March 2026" is out of date.
- 230 (जीएसटी): TERM. S3 narration adds "केवल उदाहरण के लिए" before the imaginary 10% rate, as the English review note asks. Article 279A is written 279क on screen and "दो सौ उन्यासी-क" in narration, as in the Hindi Constitution.
- 231 (राजकोषीय घाटा): TERM. S3 narration says the numbers are made up ("यह काल्पनिक उदाहरण है"), matching the bar title.
- 233 (रामसर स्थल): FACT. S6 narration said "more than eighty sites". India had 103 Ramsar sites by October 2026. Hindi now says "सौ से भी ज़्यादा". Update the English line.
- 239 (वित्त आयोग): FACT. S4 narration ended with the 15th Finance Commission. The 16th Finance Commission's report for 2026–31 (tabled 1 February 2026) kept the states' share at 41% and changed the criteria, adding a state's contribution to GDP. Hindi S4 now adds that the 16th kept 41%; quiz 2's explanation says so too. The bars and the criteria card are unchanged and labelled 15th FC. Fix the English S4 line; consider a new card for the 16th FC criteria.
- 240 (आपात उपबंध): TERM. "Rights to life and liberty" uses the Constitution's "प्राण और दैहिक स्वतंत्रता".
- 241 (अनुच्छेद 21): TERM. S1 quotes Article 21 in the wording of the official Hindi text ("प्राण या दैहिक स्वतंत्रता ... विधि द्वारा स्थापित प्रक्रिया"). "Due process" is सम्यक प्रक्रिया.
- 242 (बिम्सटेक): TERM. S3 narration gives the Hindi expansion of the name; the card keeps the English words in Devanagari, since the name is an acronym.
- 245 (खजुराहो): check before approval. The English source line says "about 20+ temples survive of an original 85" while the narration and card say about 25; counts differ between sources (UNESCO, ASI). Hindi keeps "लगभग पच्चीस" as in the English. Pick one figure for both languages.

4 fact fixes (221, 224, 233, 239), 1 sync fix (214), 1 source update (211), 1 count to settle (245), 7 term notes. The other 36 explainers needed no change beyond the shared rules above.

## Kept on purpose

- Satellite and instrument names on screen stay as they are spoken in India, written in Devanagari (पीएसएलवी-सी37, कार्टोसैट-2, टीवी-डी1, एम87*).
- 213 bar labels keep "ppm"; 220 keeps "फ़ैब" in quotes, as the industry word.
- 249 uses "दलित वर्ग" for "depressed classes", the term in Hindi texts of the period, and says in S2 that it was the term then used.
