// Builds the brand kit that Admin → Marketing → Brand assets offers for download.
// Run from anywhere:  node artefacts/brand/kit/build.mjs   (needs Playwright + Chrome; fonts are in ./fonts)
// Writes server/public/brand/ (served at app.aspiran.in/brand/...) and a zip of everything.
import { chromium } from "playwright";
import { readFileSync, writeFileSync, mkdirSync, rmSync } from "node:fs";
import { execFileSync } from "node:child_process";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const OUT = join(here, "../../../server/public/brand");
const font = (f) => "data:font/woff2;base64," + readFileSync(join(here, "fonts", f)).toString("base64");
const WM = JSON.parse(readFileSync(join(here, "wordmark.json"), "utf8"));

// --- Colours (the website's, src/styles/site.css and home.css) -------------------------------------------------------
export const C = {
  chai: "#B4502A", terracotta: "#C8693A", saffron: "#F0A04B", haldi: "#F2B42C", leaf: "#2E6A4C",
  paper: "#FBF6EC", ink: "#1E1A16", night: "#15171F", void: "#06070F", cream: "#F3ECE0", muted: "#A3A8C6",
};

// --- The mark: the kulhad (also the favicon) ------------------------------------------------------------------------
const markInner = `<path d="M14 3c-2 3 2 4 0 7M20 2c-2 3 2 4 0 8M26 3c-2 3 2 4 0 7" fill="none" stroke="#D9822B" stroke-width="2" stroke-linecap="round"/><path d="M5 15h30l-4.5 20.5a3 3 0 0 1-3 2.5H12.5a3 3 0 0 1-3-2.5z" fill="#C8693A"/><rect x="4" y="13" width="32" height="4.5" rx="2.2" fill="#E08A55"/><rect x="14" y="22" width="3.2" height="5" rx="1.6" fill="#2A1B12"/><rect x="22.8" y="22" width="3.2" height="5" rx="1.6" fill="#2A1B12"/>`;
const markSvg = `<svg xmlns="http://www.w3.org/2000/svg" width="400" height="400" viewBox="0 0 40 40">${markInner}</svg>`;

// --- The logo: mark + "Aspiran" in Martel 800, as outlines ------------------------------------------------------------
function logoSvg(textColor) {
  // Mark 40 units tall; word cap height scaled to sit beside it.
  const s = 0.03, wx = 48, base = 31; // word scale, x start, baseline
  const w = Math.ceil(wx + WM.advance * s + 2);
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${w * 10}" height="400" viewBox="0 0 ${w} 40"><g>${markInner}</g><path transform="translate(${wx} ${base}) scale(${s})" fill="${textColor}" d="${WM.d}"/></svg>`;
}
const wordSvg = (c) => `<svg xmlns="http://www.w3.org/2000/svg" viewBox="${WM.bounds[0] - 10} ${WM.bounds[1] - 10} ${WM.bounds[2] - WM.bounds[0] + 20} ${WM.bounds[3] - WM.bounds[1] + 20}"><path fill="${c}" d="${WM.d}"/></svg>`;

// --- Chotu: the same drawing as server/public/app/kulhad.js -------------------------------------------------------------
const STEAM = {
  warm: ["M22 14 q-4 -6 0 -11", "M32 13 q4 -6 0 -12", "M42 14 q-4 -6 0 -11"],
  calm: ["M27 14 q-3 -5 0 -10", "M37 14 q3 -5 0 -10"],
  night: ["M32 14 q-2 -4 0 -8"],
  thinking: ["M24 14 q-4 -6 0 -11", "M32 13 q4 -6 0 -12", "M40 14 q-4 -6 0 -11"],
  quiet: [],
};
function chotuSvg(tone) {
  const steam = STEAM[tone].map((d) => `<path d="${d}" fill="none" stroke="#B9AA9C" stroke-width="2.4" stroke-linecap="round" opacity="${tone === "night" ? 0.45 : 0.8}"/>`).join("");
  return `<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 64 64">${steam}<path d="M12 20 L52 20 L46 56 Q32 60 18 56 Z" fill="#B5562B"/><path d="M12 20 L52 20 L51 25 L13 25 Z" fill="#9A4321"/><ellipse cx="32" cy="20" rx="20" ry="3.2" fill="#7A3418"/><path d="M18 30 Q20 44 22 52" fill="none" stroke="#CF7448" stroke-width="2" stroke-linecap="round" opacity="0.6"/><circle cx="26" cy="36" r="2.6" fill="#2A1A10"/><circle cx="38" cy="36" r="2.6" fill="#2A1A10"/></svg>`;
}

// --- A garden of stems (the home page's motif), drawn the same every time -------------------------------------------
function garden(w, h, { x0 = 0.55, x1 = 1, n = 9, maxH = 0.85, seed = 7 } = {}) {
  let r = seed; const rnd = () => ((r = (r * 9301 + 49297) % 233280) / 233280);
  let out = "";
  for (let i = 0; i < n; i++) {
    const x = w * (x0 + (x1 - x0) * (i + 0.3 + rnd() * 0.4) / n), top = h * (1 - maxH * (0.45 + rnd() * 0.55));
    const sway = (rnd() - 0.5) * 60;
    out += `<path d="M${x} ${h + 4} C ${x + sway} ${h - (h - top) * 0.4}, ${x - sway} ${h - (h - top) * 0.7}, ${x + sway * 0.4} ${top}" stroke="#4D6E4C" stroke-width="${Math.max(2, h / 260)}" fill="none" opacity=".85"/>`;
    const leaves = 3 + Math.floor(rnd() * 4);
    for (let j = 0; j < leaves; j++) {
      const t = 0.25 + j / leaves * 0.75, y = h - (h - top) * t, lx = x + sway * (0.4 - t * 0.3), side = j % 2 ? 1 : -1, s = Math.max(10, h / 30);
      const col = ["#6DB36F", "#9BE38C", "#C6FFA6"][Math.floor(rnd() * 3)];
      out += `<ellipse cx="${lx + side * s * 1.1}" cy="${y}" rx="${s * 1.2}" ry="${s * 0.45}" fill="${col}" opacity=".9" transform="rotate(${side * -28} ${lx + side * s * 1.1} ${y})"/>`;
    }
    if (rnd() > 0.35) out += `<circle cx="${x + sway * 0.4}" cy="${top}" r="${Math.max(5, h / 90)}" fill="#F0A04B"/><circle cx="${x + sway * 0.4}" cy="${top}" r="${Math.max(2, h / 260)}" fill="#FFE0A8"/>`;
  }
  return `<svg class="garden" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}" xmlns="http://www.w3.org/2000/svg">${out}</svg>`;
}

const FONTS = `
@font-face{font-family:Martel;font-weight:800;src:url(${font("martel-latin-800-normal.woff2")}) format("woff2")}
@font-face{font-family:Martel;font-weight:800;src:url(${font("martel-devanagari-800-normal.woff2")}) format("woff2");unicode-range:U+0900-097F,U+1CD0-1CF9,U+200C-200D,U+20A8,U+20B9,U+25CC,U+A830-A839,U+A8E0-A8FF}
${[400, 500, 700, 800].map((wt) => `@font-face{font-family:Mukta;font-weight:${wt};src:url(${font(`mukta-latin-${wt}-normal.woff2`)}) format("woff2")}
@font-face{font-family:Mukta;font-weight:${wt};src:url(${font(`mukta-devanagari-${wt}-normal.woff2`)}) format("woff2");unicode-range:U+0900-097F,U+1CD0-1CF9,U+200C-200D,U+20A8,U+20B9,U+25CC,U+A830-A839,U+A8E0-A8FF}`).join("\n")}`;

const page = (w, h, body, css = "") => `<!doctype html><html><head><meta charset="utf-8"><style>${FONTS}
*{box-sizing:border-box;margin:0}html,body{width:${w}px;height:${h}px;overflow:hidden}
body{font-family:Mukta,sans-serif;color:${C.cream};position:relative}
.night{background:radial-gradient(ellipse at 78% 110%,rgba(240,160,75,.20),transparent 55%),linear-gradient(160deg,#0B0E1C 0%,#15171F 55%,#1C140D 100%)}
.garden{position:absolute;left:0;top:0}
.box{position:absolute;display:flex;flex-direction:column;justify-content:center}
.brand{display:flex;align-items:center}
h1{font-family:Martel,serif;font-weight:800;letter-spacing:-.01em;line-height:1.12}
.hl{color:${C.saffron}}
.sub{font-weight:500;color:#D9D3E6}
.url{font-weight:700;color:${C.saffron};letter-spacing:.02em}
${css}</style></head><body>${body}</body></html>`;

const logoImg = (px, color = C.cream) => `<img style="height:${px}px" src="data:image/svg+xml;base64,${Buffer.from(logoSvg(color)).toString("base64")}">`;

const COPY = {
  hi: { h1: `एक बार पढ़िए।<br><span class="hl">Exam हॉल तक याद रहेगा।</span>`, sub: "हर सुबह 8 बजे आज की चाय · हर PYQ · मेन्स आंसर की जाँच · हिंदी और English में", line: "UPSC की तैयारी, हिंदी और English में" },
  en: { h1: `Study once.<br><span class="hl">Remember it on exam day.</span>`, sub: "Daily current affairs at 8 AM · Every PYQ · Mains answers checked · English and Hindi", line: "UPSC preparation in English and Hindi" },
};

// A banner: the night sky, a garden on one side, the words inside a safe box (x, y, w, h).
function banner(w, h, lang, safe, { scale = 1, gardenOpt = {}, align = "left", showSub = true } = {}) {
  const t = COPY[lang];
  const [sx, sy, sw, sh] = safe;
  const gardens = (Array.isArray(gardenOpt) ? gardenOpt : [gardenOpt]).map((g) => garden(w, h, g)).join("");
  return page(w, h, `${gardens}
  <div class="box" style="left:${sx}px;top:${sy}px;width:${sw}px;height:${sh}px;align-items:${align === "center" ? "center" : align === "right" ? "flex-end" : "flex-start"};text-align:${align};gap:${14 * scale}px">
    <div class="brand">${logoImg(56 * scale)}</div>
    <h1 style="font-size:${46 * scale}px">${t.h1}</h1>
    ${showSub ? `<p class="sub" style="font-size:${21 * scale}px">${t.sub}</p>` : ""}
    <p class="url" style="font-size:${22 * scale}px">aspiran.in</p>
  </div>`, "body{}").replace("<body>", '<body class="night">');
}

function square(px, bg) {
  return page(px, px, `<div style="position:absolute;inset:0;display:grid;place-items:center;background:${bg}"><img style="width:${px * 0.62}px" src="data:image/svg+xml;base64,${Buffer.from(markSvg).toString("base64")}"></div>`);
}

// Social post frames: brand at the top, an empty space for the picture or words, the address at the bottom.
function frame(w, h, lang, dark) {
  // Stories: Instagram and WhatsApp cover the top and bottom 250 px with their own buttons.
  const story = h > 1500, top = story ? 250 : 56, foot = story ? 300 : dark ? 210 : 58;
  const bg = dark ? "" : `background:${C.paper};color:${C.ink}`;
  return page(w, h, `<div style="position:absolute;inset:0;${bg}">
    ${dark ? garden(w, h, { x0: 0.05, x1: 0.95, n: 7, maxH: 0.11, seed: 3 }) : ""}
    <div style="position:absolute;left:64px;top:${top}px">${logoImg(64, dark ? C.cream : C.ink)}</div>
    <div style="position:absolute;left:64px;right:64px;top:${top + 114}px;bottom:${foot + 92}px;border:3px dashed ${dark ? "rgba(243,236,224,.22)" : "rgba(30,26,22,.18)"};border-radius:28px;display:grid;place-items:center;font-size:30px;opacity:.55">${lang === "hi" ? "यहाँ आपकी पोस्ट" : "Your post here"}</div>
    <div style="position:absolute;left:64px;right:64px;bottom:${foot}px;display:flex;justify-content:space-between;align-items:center;font-size:30px">
      <span style="font-weight:500">${COPY[lang].line}</span><span class="url" style="color:${dark ? C.saffron : C.chai}">aspiran.in</span></div>
  </div>`).replace("<body>", dark ? '<body class="night">' : "<body>");
}

const jobs = [];
const png = (file, w, h, html, transparent = false) => jobs.push({ file, w, h, html, transparent });

// Logos
const svgs = {
  "logo/aspiran-mark.svg": markSvg,
  "logo/aspiran-logo-on-light.svg": logoSvg(C.ink),
  "logo/aspiran-logo-on-dark.svg": logoSvg(C.cream),
  "logo/aspiran-wordmark-on-light.svg": wordSvg(C.ink),
  "logo/aspiran-wordmark-on-dark.svg": wordSvg(C.cream),
};
for (const tone of Object.keys(STEAM)) svgs[`chotu/chotu-${tone}.svg`] = chotuSvg(tone);

const svgPage = (svg, w, h, bg = "transparent") => page(w, h, `<div style="position:absolute;inset:0;background:${bg};display:grid;place-items:center"><img style="width:${w}px;height:${h}px" src="data:image/svg+xml;base64,${Buffer.from(svg).toString("base64")}"></div>`);
png("logo/aspiran-mark-1024.png", 1024, 1024, svgPage(markSvg, 1024, 1024), true);
const lw = Math.ceil(48 + WM.advance * 0.03 + 2);
png("logo/aspiran-logo-on-light-2000.png", 2000, Math.round(2000 * 40 / lw), svgPage(logoSvg(C.ink), 2000, Math.round(2000 * 40 / lw)), true);
png("logo/aspiran-logo-on-dark-2000.png", 2000, Math.round(2000 * 40 / lw), svgPage(logoSvg(C.cream), 2000, Math.round(2000 * 40 / lw)), true);
png("logo/profile-picture-cream-1024.png", 1024, 1024, square(1024, C.paper));
png("logo/profile-picture-night-1024.png", 1024, 1024, square(1024, C.night));
for (const tone of Object.keys(STEAM)) png(`chotu/chotu-${tone}-1024.png`, 1024, 1024, svgPage(chotuSvg(tone), 1024, 1024), true);

// Banners (sizes and safe areas: see brand-assets.json, which the admin page reads)
for (const lang of ["hi", "en"]) {
  // YouTube: 2560×1440; only the middle 1546×423 shows on every device.
  png(`banners/youtube-banner-${lang}-2560x1440.png`, 2560, 1440, banner(2560, 1440, lang, [507, 509, 1546, 423], { scale: 1.6, align: "center", gardenOpt: [{ x0: 0, x1: 0.19, n: 7, maxH: 0.85, seed: 11 }, { x0: 0.81, x1: 1, n: 7, maxH: 0.85, seed: 5 }, { x0: 0.19, x1: 0.81, n: 14, maxH: 0.2, seed: 9 }] }));
  // Quora Space cover: shown about 5:1 on the computer and cropped on phones; the Space's icon covers the bottom left.
  png(`banners/quora-space-cover-${lang}-2070x414.png`, 2070, 414, banner(2070, 414, lang, [560, 30, 1100, 354], { scale: 1.05, gardenOpt: { x0: 0.8, x1: 1, n: 5, maxH: 0.9 } }));
  // X header: 1500×500; the profile picture covers the bottom left.
  png(`banners/x-header-${lang}-1500x500.png`, 1500, 500, banner(1500, 500, lang, [430, 40, 880, 340], { scale: 1.0, gardenOpt: { x0: 0.82, x1: 1, n: 4, maxH: 0.9 } }));
  // Facebook cover: 1640×624 (phones cut the sides).
  png(`banners/facebook-cover-${lang}-1640x624.png`, 1640, 624, banner(1640, 624, lang, [260, 120, 1000, 384], { scale: 1.15, gardenOpt: { x0: 0.78, x1: 0.98, n: 5, maxH: 0.85 } }));
  // Instagram / WhatsApp / Telegram post and story frames
  png(`templates/post-frame-night-${lang}-1080x1350.png`, 1080, 1350, frame(1080, 1350, lang, true));
  png(`templates/post-frame-cream-${lang}-1080x1350.png`, 1080, 1350, frame(1080, 1350, lang, false));
  png(`templates/story-frame-night-${lang}-1080x1920.png`, 1080, 1920, frame(1080, 1920, lang, true));
}
// LinkedIn page cover: 1128×191, English (the page is for teachers and centres).
png("banners/linkedin-cover-en-1128x191.png", 1128, 191, banner(1128, 191, "en", [300, 12, 780, 167], { scale: 0.62, showSub: false, gardenOpt: { x0: 0.86, x1: 1, n: 3, maxH: 0.9 } }));

rmSync(OUT, { recursive: true, force: true });
for (const [f, s] of Object.entries(svgs)) { mkdirSync(dirname(join(OUT, f)), { recursive: true }); writeFileSync(join(OUT, f), s); }

const browser = await chromium.launch({ executablePath: "/usr/bin/google-chrome" });
for (const j of jobs) {
  const p = await browser.newPage({ viewport: { width: j.w, height: j.h }, deviceScaleFactor: 1 });
  await p.setContent(j.html, { waitUntil: "load" });
  await p.evaluate(() => document.fonts.ready);
  mkdirSync(dirname(join(OUT, j.file)), { recursive: true });
  await p.screenshot({ path: join(OUT, j.file), omitBackground: j.transparent, type: "png" });
  await p.close();
}
await browser.close();

writeFileSync(join(OUT, "colours.json"), JSON.stringify(C, null, 1));
// One zip of everything, for "Download the whole kit".
execFileSync("zip", ["-qr", "aspiran-brand-kit.zip", "logo", "chotu", "banners", "templates", "colours.json"], { cwd: OUT });
console.log(`${jobs.length} pictures and ${Object.keys(svgs).length} SVGs in ${OUT}`);
