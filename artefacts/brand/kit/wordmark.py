# Turns "Aspiran" in Martel 800 into an SVG path (outlines), so the logo looks the same without the font installed.
import sys, json
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.boundsPen import BoundsPen
f = TTFont(sys.argv[1]); gs = f.getGlyphSet(); cmap = f.getBestCmap(); hmtx = f['hmtx']
upm = f['head'].unitsPerEm
text = sys.argv[2] if len(sys.argv) > 2 else "Aspiran"
x = 0; pen = SVGPathPen(gs); bp = BoundsPen(gs)
for ch in text:
    g = cmap[ord(ch)]
    # flip y: font units are y-up
    gs[g].draw(TransformPen(pen, (1, 0, 0, -1, x, 0)))
    gs[g].draw(TransformPen(bp, (1, 0, 0, -1, x, 0)))
    x += hmtx[g][0]
print(json.dumps({"d": pen.getCommands(), "advance": x, "bounds": bp.bounds, "upm": upm}))
