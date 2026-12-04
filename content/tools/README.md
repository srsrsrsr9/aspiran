# Current-affairs build tools

The motion workstream's tools, kept with the content: `build-ca-week.cjs` voices, renders and packages a week
(`upsc-pods/ca-week@1`), which `server/scripts/import-ca.mjs` uploads from the desk.

- Voices (`motion-vo.cjs`): `story.voice.provider` is `elevenlabs` (needs `ELEVENLABS_API_KEY`) or `sarvam` (Sarvam
  Bulbul, for Hindi; needs `SARVAM_API_KEY`). Sarvam gives no word timings, so captions are timed by word length: check
  the sync before approving a scene.
- `player.html` loads `vendor/d3-array.min.js`, `vendor/d3-geo.min.js` and `vendor/topojson-client.min.js`, which are not
  in this folder. Copy them from the motion workstream's vendor folder before rendering.
- Keys are typed into the shell by the owner, never into files.
- Re-voicing a finished short (`story/revoice.py`): gives a short in `content/motion/shorts/<pack>/` a new ElevenLabs voice
  from its MP4 and captions alone, re-timing the pictures to the new voice. Caches every answer, checks credits before each
  video, and keeps the old files in `content/motion/shorts-fish/`.
