#!/usr/bin/env python3
"""Pamphlets for when Android is live (1 Dec 2026). Reads the 22 Nov build script, changes only what's listed in
CHANGES, and writes here. The 22 Nov files are not touched. Needs segno: <venv with segno>/bin/python build.py"""
import pathlib
H = pathlib.Path(__file__).resolve().parent
OLD = (H / "../../../pamphlets-2026-11-22").resolve()
src = (OLD / "build.py").read_text()
PLAY = "https://play.google.com/store/apps/details?id=in.aspiran.app&referrer=utm_source%3Dpamphlet%26utm_medium%3Dstudent-{lang}-{v}%26utm_campaign%3Dplay-launch"
CHANGES = [
    ("HERE = pathlib.Path(__file__).parent", f"HERE = pathlib.Path({str(H)!r})"),
    ('CAMPAIGN = "print-2026-11"', 'CAMPAIGN = "play-launch"'),
    ('utm_medium=student"', 'utm_medium=student-en"'), ('utm_medium=student&lang=hi"', 'utm_medium=student-hi&lang=hi"'),
    ('    url = f"{LINKS[key]}&utm_campaign={CAMPAIGN}&utm_content={lang}-{VARIANT}"',
     '    url = PLAY.format(lang=lang, v=VARIANT) if key.startswith("play") else f"{LINKS[key]}&utm_campaign={CAMPAIGN}&utm_content={lang}-{VARIANT}"'),
    ('"1,797"', '"2,700+"'), ("PYQs 2016–2026, with UPSC’s own keys", "real PYQs"),
    ("PYQ 2016–2026, UPSC की अपनी आंसर-की के साथ", "असली PYQ"),
    ("PYQs on UPSC’s keys", "real PYQs"), ("PYQ, UPSC की आंसर-की के साथ", "असली PYQ"),
    ("every PYQ, and a pod", "real PYQs, and a pod"), ("हर PYQ, और साथ", "असली PYQ, और साथ"),
    ("All 35 full mocks", "All the mocks"), ("सारे 35 फ़ुल मॉक", "सारे मॉक"),
    ("Web now, Android soon", "Web and Android"), ("अभी वेब, Android जल्द", "वेब और Android"),
    ("Works on any phone, in the browser.", "Works on any phone: in the browser, or as an Android app."),
    ("किसी भी फ़ोन पर, ब्राउज़र में।", "किसी भी फ़ोन पर: ब्राउज़र में या Android ऐप में।"),
    ("<p class=\"url\">{d['url']}</p></div>\n    </div>\n    <p class=\"foot\">{d['foot']}</p>\n  </div>\n</section>\"\"\"\n\n\n# ----",
     "<p class=\"url\">{d['url']}</p></div>\n      <div class=\"play\"><div class=\"qrbox\">{qr('play-' + d['lang'])}</div><p>{'Android: Google Play' if d['lang'] == 'en' else 'Android: Google Play पर'}</p></div>\n    </div>\n"
     "    <p class=\"foot\">{d['foot']} · {'Independent app, not affiliated with UPSC. Google Play is a trademark of Google LLC.' if d['lang'] == 'en' else 'स्वतंत्र ऐप, UPSC से कोई संबंध नहीं। Google Play, Google LLC का ट्रेडमार्क है।'}</p>\n  </div>\n</section>\"\"\"\n\n\n# ----"),
    (".cta .qrbox{width:31mm;padding:2.2mm}", ".cta .qrbox{width:29mm;padding:2mm}.cta .play{margin-left:auto;text-align:center}.cta .play p{font-size:7pt;font-weight:700;margin-top:.6mm}.cta>div:nth-child(2){flex:1}"),
    # the 22 Nov English centre page lost its last line at the bottom edge; tighter here
    (".band{padding:8mm 12mm 6.5mm}", ".band{padding:6mm 12mm 4.5mm}"),
    (".body{flex:1;display:flex;flex-direction:column;padding:5mm 12mm 5mm;gap:3.4mm}", ".body{flex:1;display:flex;flex-direction:column;padding:3.6mm 12mm 4mm;gap:2.6mm}"),
    (".cta{margin-top:auto;padding:4mm;gap:5mm}", ".cta{margin-top:auto;padding:3mm 4mm;gap:5mm}"),
    ("We look at what’s working with you each week.", "We review it with you weekly."),
    (".band{padding:7.5mm 8mm 6.5mm}", ".band{padding:6mm 8mm 5mm}"),
    (".foot{font-size:6.8pt;", ".foot{font-size:6pt;"), (".cta h2{font-size:14pt}\n.hi .cta h2{font-size:12pt", ".cta h2{font-size:12.5pt}\n.hi .cta h2{font-size:11pt"),
]
for a, b in CHANGES:
    assert a in src, a
    src = src.replace(a, b)
src = src.replace("../fonts/", "../../../../pamphlets-2026-11-22/fonts/")
exec(compile(src, "pamphlets", "exec"), {"__name__": "x", "PLAY": PLAY, "__file__": str(H / "build.py")})
