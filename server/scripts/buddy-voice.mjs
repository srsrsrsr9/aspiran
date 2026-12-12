// Records Chotu's demo lines (public/app/buddy.js, LINES) as small MP3s in public/app/demo-voice/chotu/<key>-<lang>.mp3.
// Uses Chotu's designed Fish Audio voice (src/voice.ts, VOICES.chotu), made younger and a touch slower for the demo:
// spoken at SPEED, then raised PITCH semitones (tempo kept) and trimmed of silence at both ends with ffmpeg.
// These settings are Chotu's own; the Showreel narrator has his own script (showreel-voice.mjs).
// Run from server/:  FISH_AUDIO_API_KEY=… node scripts/buddy-voice.mjs --fish [key] [--force]   (needs ffmpeg)
// Maya 2 (default since 12 Dec 2026: the owner moved all voices to Aspiran Studio): node scripts/buddy-voice.mjs [key] [--force]
//   [--maya-voice=Siddhant] [--out=<folder>]. Needs ~/AspiranStudio and its drive; run in your own Terminal (graphics chip).
//   --out writes the clips to another folder (for listening before they replace the live ones). Same pitch lift and trim.
// The key is read from the environment only; never put it in a file. Existing files are kept unless --force.
import { mkdirSync, existsSync, writeFileSync, unlinkSync } from "node:fs";
import { resolve } from "node:path";
import { execFileSync } from "node:child_process";
import { fileURLToPath } from "node:url";

// buddy.js imports kulhad.js, which only touches `document` when called; importing it in node is safe.
const { LINES } = await import(new URL("../public/app/buddy.js", import.meta.url));
const KEY = process.env.FISH_AUDIO_API_KEY;
const arg = (n) => process.argv.find((a) => a.startsWith(`--${n}=`))?.split("=")[1];
const FISH = process.argv.includes("--fish");
if (FISH && !KEY) { console.error("FISH_AUDIO_API_KEY is not set."); process.exit(1); }
const CHOTU = "cae60a8fbea3456c9c941161ce4e9d80", MODEL = "s2.1-pro";
const SPEED = 0.9, PITCH = 2; // sample A, owner pick (22 Nov 2026); PITCH in semitones
const F = 2 ** (PITCH / 12);
const TRIM = "silenceremove=start_periods=1:start_threshold=-45dB:start_silence=0.05";
const force = process.argv.includes("--force");
const only = process.argv.slice(2).find((a) => !a.startsWith("--"));
const maya = [];   // [text, wav, mp3, key, lang]
const dir = arg("out") ? new URL(`file://${resolve(arg("out"))}/`) : new URL("../public/app/demo-voice/chotu/", import.meta.url);
mkdirSync(dir, { recursive: true });

/** Pitch lift (younger), trim, 64k MP3. Maya speaks at its own pace, so only Fish takes SPEED. */
function finish(wav, mp3, key, lang) {
  const sr = execFileSync("ffprobe", ["-v", "0", "-show_entries", "stream=sample_rate", "-of", "csv=p=0", wav]).toString().trim();
  execFileSync("ffmpeg", ["-v", "error", "-y", "-i", wav, "-af", `asetrate=${sr}*${F},aresample=${sr},atempo=${1 / F},${TRIM},areverse,${TRIM},areverse`, "-b:a", "64k", mp3]);
  unlinkSync(wav);
  console.log("made", key, lang);
}

for (const [key, line] of Object.entries(LINES)) {
  if (only && only !== key) continue;
  for (const lang of ["en", "hi"]) {
    const file = new URL(`${key}-${lang}.mp3`, dir);
    if (existsSync(file) && !force) { console.log("kept", key, lang); continue; }
    const text = line[lang].speak ?? line[lang].text;
    if (!FISH) { const mp3 = fileURLToPath(file); maya.push([text, mp3 + ".wav", mp3, key, lang]); continue; }
    let res = null;
    for (let tries = 0; tries < 3 && !res?.ok; tries++) {
      try {
        res = await fetch("https://api.fish.audio/v1/tts", {
          method: "POST", signal: AbortSignal.timeout(60000),
          headers: { authorization: `Bearer ${KEY}`, "content-type": "application/json", model: MODEL },
          body: JSON.stringify({ text, reference_id: CHOTU, format: "wav", normalize: true, latency: "normal", prosody: { speed: SPEED } }),
        });
      } catch (e) { console.error("retry", key, lang, e.name); res = null; }
    }
    if (!res) { console.error("failed", key, lang, "timeout"); process.exitCode = 1; continue; }
    if (!res.ok) { console.error("failed", key, lang, res.status); process.exitCode = 1; continue; }
    const wav = fileURLToPath(file) + ".wav";
    writeFileSync(wav, Buffer.from(await res.arrayBuffer()));
    finish(wav, fileURLToPath(file), key, lang);
  }
}

// Maya 2: one model load per language for every clip (content/tools/story/studio_say.py inside Aspiran Studio's Python).
const sayPy = fileURLToPath(new URL("../../content/tools/story/studio_say.py", import.meta.url));
for (const lang of ["en", "hi"]) {
  const list = maya.filter((m) => m[4] === lang); if (!list.length) continue;
  const jf = fileURLToPath(new URL(`maya-jobs-${lang}.json`, dir));
  writeFileSync(jf, JSON.stringify({ voice: arg("maya-voice") ?? "Siddhant", lang, jobs: list.map(([t, w]) => [t, w]) }));
  console.log(`Maya 2: ${list.length} ${lang} clips (the first loads the model)...`);
  try { execFileSync("bash", ["-c", '. "$HOME/AspiranStudio/lib/common.sh" || exit 1; exec "$VENV_PY" "$0" "$1"', sayPy, jf], { stdio: "inherit" }); }
  catch (e) { console.error("Maya 2 failed for", lang, "- is the external drive plugged in?", e.message); process.exitCode = 1; }
  unlinkSync(jf);
  for (const [, wav, mp3, key] of list) existsSync(wav) ? finish(wav, mp3, key, lang) : (console.error("failed", key, lang), process.exitCode = 1);
}
