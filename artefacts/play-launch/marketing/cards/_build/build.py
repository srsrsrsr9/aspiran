#!/usr/bin/env python3
"""Launch cards: 5 ideas x 3 sizes x English and Hindi = 30 PNGs in ../. Screens are real captures of the live demo
(capture-screens.js: needs playwright-core; blocks every counter so no usage is logged). Run: python3 build.py [name-filter]"""
import pathlib, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
H = pathlib.Path(__file__).resolve().parent; OUT = H.parent
F = (H / "../../../../pamphlets-2026-11-22/fonts").resolve()
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
face = lambda fam, w, sub, r: f"@font-face{{font-family:{fam};font-weight:{w};src:url('file://{F}/{fam.lower()}-{sub}-{w}-normal.woff2');unicode-range:{r}}}"
LAT, DEV = "U+0000-02FF,U+2000-206F,U+20B9,U+2190-2212", "U+0900-097F,U+200C-200D,U+25CC"
FONTS = "".join(face(f, w, s, r) for f, ws in (("Martel", (800,)), ("Mukta", (500, 700, 800))) for w in ws for s, r in (("latin", LAT), ("devanagari", DEV)))
CUP = ('<svg viewBox="0 0 40 40"><path d="M14 3c-2 3 2 4 0 7M20 2c-2 3 2 4 0 8M26 3c-2 3 2 4 0 7" fill="none" stroke="#F2A54A" stroke-width="2" stroke-linecap="round"/>'
       '<path d="M5 15h30l-4.5 20.5a3 3 0 0 1-3 2.5H12.5a3 3 0 0 1-3-2.5z" fill="#C8693A"/><rect x="4" y="13" width="32" height="4.5" rx="2.2" fill="#E08A55"/></svg>')
CARDS = {  # name: (screen, {lang: (headline, line, pill)})
 "1-launch": ("demo", {"en": ("Study once. <b>Remember it</b> in the exam hall.", "UPSC prep in English and Hindi. Try a whole topic before you sign up.", "Free forever · no card"),
                       "hi": ("एक बार पढ़िए। <b>एग्ज़ाम हॉल तक</b> याद रहेगा।", "UPSC की तैयारी, हिंदी और अंग्रेज़ी में। जुड़ने से पहले पूरा एक टॉपिक आज़माइए।", "हमेशा फ़्री · कोई कार्ड नहीं")}),
 "2-governor": ("desk", {"en": ("You be <b>the Governor.</b>", "A Bill is on your desk. Sign it, or send it back? Learn Federalism by doing it.", "Try it free · no account"),
                         "hi": ("आज <b>राज्यपाल</b> आप हैं।", "विधेयक आपकी मेज़ पर है। हस्ताक्षर करेंगे या लौटाएँगे? संघवाद, करके सीखिए।", "फ़्री आज़माइए · बिना अकाउंट")}),
 "3-pyq": ("pyq", {"en": ("Were you sure, or <b>did you guess?</b>", "2,700+ PYQs. Say how sure you are before you see the answer.", "All PYQs are free"),
                   "hi": ("पक्का पता था, या <b>तुक्का था?</b>", "2,700+ PYQ। जवाब देखने से पहले बताइए, कितना पक्का है।", "सारे PYQ फ़्री")}),
 "4-answers": ("marking", {"en": ("“Nobody checks <b>my answers.”</b>", "Write on paper, take a photo. Marked on five parts in minutes, with one fix for each.", "3 answers a week, free"),
                           "hi": ("“मेरे उत्तर <b>कोई नहीं जाँचता।”</b>", "काग़ज़ पर लिखिए, फ़ोटो लीजिए। मिनटों में पाँच हिस्सों पर जाँच, हर एक में एक सुधार।", "हफ़्ते में 3 उत्तर, फ़्री")}),
 "5-memory": ("memory", {"en": ("It comes back <b>before you forget.</b>", "Missed it? Tomorrow. Knew it? Days later. A short review a day, then it ends.", "Daily revision is free"),
                         "hi": ("भूलने से पहले <b>लौट आता है।</b>", "भूल गए? कल फिर। याद था? कुछ दिन बाद। रोज़ छोटा-सा रिवीज़न, फिर छुट्टी।", "रोज़ का रिवीज़न फ़्री")}),
}
T = {"en": ("Now on Google Play", "Independent app, not affiliated with UPSC. Google Play is a trademark of Google LLC."),
     "hi": ("अब Google Play पर", "स्वतंत्र ऐप, UPSC से कोई संबंध नहीं। Google Play, Google LLC का ट्रेडमार्क है।")}
# size: (w, h, text box left/top/width, headline px, line px, phone left/top/width, foot px)
S = {"1080x1080": (1080, 1080, 64, 150, 540, 74, 33, 640, 130, 390, 19), "1080x1920": (1080, 1920, 80, 230, 920, 80, 38, 240, 860, 600, 22),
     "1200x630": (1200, 630, 56, 44, 680, 50, 25, 786, 40, 350, 15)}
def html(lang, name, size):
    scr, tx = CARDS[name]; hd, ln, pill = tx[lang]; now, foot = T[lang]
    w, h, x, y, tw, hp, lp, px, py, pw, fp = S[size]; hi = lang == "hi"
    ph = int(pw * 800 / 390)
    tall = size == "1080x1920"
    return f"""<!doctype html><meta charset=utf-8><style>{FONTS}*{{box-sizing:border-box;margin:0}}
body{{width:{w}px;height:{h}px;overflow:hidden;position:relative;color:#FFF8F3;font-family:Mukta;background:radial-gradient(ellipse at 78% 22%,#3d2c50 0%,#1d1a2e 52%,#141322 100%)}}
.t{{position:absolute;left:{x}px;top:{y}px;width:{tw}px;z-index:2}}
.br{{display:flex;align-items:center;gap:{hp*.18:.0f}px;font:800 {hp*.56:.0f}px Martel;margin-bottom:{hp*.45:.0f}px}}.br svg{{width:{hp*.8:.0f}px}}
.now{{display:inline-block;background:#F2A54A;color:#2A1B12;font-weight:800;font-size:{lp*.95:.0f}px;line-height:1.2;padding:{lp*.28:.0f}px {lp*.6:.0f}px;border-radius:99px;margin-bottom:{hp*.35:.0f}px}}
h1{{font:800 {hp*(.86 if hi else 1):.0f}px/{1.32 if hi else 1.12} Martel;text-wrap:balance}}h1 b{{color:#F2A54A;font-weight:800}}
p{{font-size:{lp}px;line-height:1.38;color:#FCE8C3;margin-top:{hp*.32:.0f}px;font-weight:500}}
.pill{{display:inline-block;border:2px solid #F2A54A;border-radius:99px;color:#FFD79B;font-weight:700;font-size:{lp*.9:.0f}px;padding:{lp*.2:.0f}px {lp*.6:.0f}px;margin-top:{hp*.36:.0f}px}}
.ph{{position:absolute;left:{px}px;top:{py}px;width:{pw}px;height:{ph}px;border-radius:{pw*.1:.0f}px;background:#0b0a12;padding:10px;box-shadow:0 24px 80px rgba(0,0,0,.55),0 0 0 3px #4a3f63}}
.ph div{{width:100%;height:100%;border-radius:{pw*.08:.0f}px;background:url('file://{H}/screens/{lang}-{scr}.jpg') 0 {-int(pw*.47) if tall and scr in ("pyq","marking","memory") else -int(pw*.0)}px/100% auto no-repeat #0c0e1c}}
.f{{position:absolute;left:{x}px;width:{tw if not tall else w-2*x}px;bottom:{'26' if not tall else '200'}px;z-index:3;font-size:{fp}px;line-height:1.3;color:#CFC3DA}}.f b{{display:block;color:#fff;font:800 {fp*1.75:.0f}px Martel;margin-bottom:4px}}
{'.f{text-align:center;padding-top:20px}.sh{position:absolute;left:0;right:0;bottom:0;height:450px;background:linear-gradient(transparent,#141322 34%);z-index:2}' if tall else ''}</style>
<div class=t><div class=br>{CUP}<span>Aspiran</span></div><div class=now>{now}</div><h1>{hd}</h1><p>{ln}</p><div class=pill>{pill}</div></div>
<div class=ph><div></div></div>{'<div class=sh></div>' if tall else ''}<div class=f><b>aspiran.in</b>{foot}</div>{'<script>document.fonts.ready.then(()=>{document.querySelector(".ph").style.top=document.querySelector(".t").getBoundingClientRect().bottom+44+"px"})</script>' if tall else ''}"""
def job(a):
    lang, name, size = a; w, h = S[size][:2]
    with tempfile.TemporaryDirectory() as d:
        f = pathlib.Path(d) / "c.html"; f.write_text(html(*a)); out = OUT / lang / f"{name}-{size}.png"; out.parent.mkdir(exist_ok=True)
        subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--allow-file-access-from-files", f"--user-data-dir={d}/p", f"--window-size={w},{h+150}", f"--screenshot={d}/o.png", "--virtual-time-budget=3000", f"file://{f}"], stderr=subprocess.DEVNULL, stdout=subprocess.DEVNULL, timeout=60)
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", f"{d}/o.png", "-vf", f"crop={w}:{h}:0:0", str(out)], check=True)
jobs = [(l, n, s) for l in ("en", "hi") for n in CARDS for s in S if len(sys.argv) < 2 or sys.argv[1] in f"{l}/{n}-{s}"]
with ThreadPoolExecutor(4) as ex: list(ex.map(job, jobs))
print(len(jobs), "cards")
