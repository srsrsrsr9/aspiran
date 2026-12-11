# Map-chat Shorts: comic current affairs on a map

Countries talk to each other on a phone call over a map, with cartoon faces, pins, news cards, captions and a closing
"UPSC fact" card. No actors, no paid services: voices are Aspiran Studio's Maya 2 on the Mac (Hindi and English), and
the picture is drawn in code by `content/tools/story/mapchat.py`. Borders are Natural Earth's India point-of-view
borders (public domain), so India's map is the official one.

Pilot (11 Dec 2026), stories from the November 2026 current-affairs issue:

| Folder | Language | Story |
|---|---|---|
| ca-2026-11-nepal-visit | Hindi + English | Nepal PM's state visit |
| ca-2026-11-us-section-301 | Hindi | US Section 301 "excess capacity" check |
| ca-2026-11-cheetah-cubs | Hindi | Botswana-born cheetah's cubs, count 62 |
| ca-2026-11-india-japan-2plus2 | English | 4th India–Japan 2+2 in Tokyo |
| ca-2026-11-cop31-antalya | English | COP31 and the second global stocktake |

Rules for scripts: international relations, economy, science and environment only; no domestic party politics;
every fact from the month's issue; numbers written as words in "say" (digits go on cards); under 60 seconds;
the last line turns to the viewer, then the fact card.

## Make one (on the Mac, in your own Terminal: Maya needs the GPU)

```
cd ~/Documents/app
git pull origin main
caffeinate -i .venv-video/bin/python content/tools/story/mapchat.py content/motion/mapchat/ca-2026-11-nepal-visit --lang hi
```

Use `--lang en` for the English cut (reads mapchat.json; Hindi reads mapchat.hi.json). Add `--frames` to see 12 stills
(out/<lang>/contact.jpg) without making the video, and `--fake-voice` to test the picture with no voice.
The video is `out/<lang>/<id>.social.mp4`; `out/<lang>/youtube.txt` has the title, description with the UTM link,
tags and the pinned-comment quiz.
