# Play listing pack for Aspiran (in.aspiran.app)

1 Dec 2026. Text written for version 19 (0.7.0). **Not finished: 5 English screenshots of 8, no Hindi screenshots yet.**
Read the mismatches at the top of `APP-CONTENT.md` before pasting anything.

## Paste order (Play Console)
1. Grow > Store presence > Main store listing, English (India):
   - Name: `text/name.en-IN.txt`. Short: `text/short.en-IN.txt`. Full: `text/full.en-IN.txt`.
   - Icon: `artefacts/play/play-icon-512.png` (checked, fine). Feature graphic: `feature-graphic.png`.
   - Phone screenshots: `screens/en-IN/`, in number order. Five are enough for Play (it needs at least 2).
2. Manage translations > Hindi (hi-IN): the same three `.hi-IN.txt` files. Without Hindi images, Play shows the English ones.
3. Policy > App content: follow `APP-CONTENT.md` top to bottom.
4. Data safety > Import from CSV: `data_safety_import-2026-12-01-v19.csv`. Read the preview before you submit.
5. Release notes: `text/release-19.*.txt`. If build 20 (0.7.1) ships instead, they still need a check against it.

Open each text file and copy all of it. All counts are within Play's limits (`python3 count.py`).

## Different from what is probably in Play now (the 3 Nov listing)
"Never prep alone" is gone from the text and feature graphic; the "AI" words and the "Always labelled AI" images are gone;
"3 cards a day" and "topic paths" are not claimed, because they aren't true on Android today.

## Screenshots: what they are
All five are the real Android app on an emulator (debug build 20, 0.7.1, work in progress at the time), against a local
server with the project's content and a made-up member. The status bar is cropped off.
- 1: Chai card (20 Nov). 4: Answer Studio. **The review text in 4 is a made-up sample from a stub, not a real reply.**
- 5: past papers. The list was cut to 6 questions locally to make the page open. The question and key are real.
- 6: practice question. 7: syllabus garden on Prep.
- Missing: 2 (recall), 3 (notes), 8 (pod), and all 8 in Hindi. The Chai Hindi for 20 Nov is broken; use 18 Nov.

Captions left to use: 2 "Recall it before it fades" / भूलने से पहले याद कीजिए; 3 "Syllabus notes you can hear" / सुनने लायक पाठ्यक्रम नोट्स;
8 "Study in a pod, not alone" / पॉड में पढ़िए, अकेले नहीं; Hindi 1 चाय के साथ करंट अफ़ेयर्स; 4 उत्तर लिखिए, जाँच देखिए;
5 UPSC कुंजी के साथ प्रश्नपत्र; 6 अभ्यास कीजिए, फिर मॉक दीजिए; 7 पूरा पाठ्यक्रम, एक जगह.

## Only you can see in Console
What is live in the listing now; the test tracks and their countries; the developer contact details; whether Data safety and
content rating are already submitted; the app access login; any policy warnings.
