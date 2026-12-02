"""Аватар бота парку, варіант «навпіл»: ліворуч логотип парку, праворуч Garage24 (світла половина), між ними —
скісний розділ (без робота — власник 30.11). python botify_split.py <логотип парку> <вихід.png>"""
import sys
from PIL import Image, ImageDraw
G24 = '/Users/dmytro/Rep/park/kmp/iosApp/iosApp/Assets.xcassets/AppIcon.appiconset/AppIcon-512@2x.png'
src, out = sys.argv[1], sys.argv[2]
navy, accent = (23, 58, 99), '#22d3ee'
S, K = 640, 4; W = S*K
canvas = Image.new('RGBA', (W, W), 'white')
# Ліва половина (перша — парк) — фон кольору кута логотипа парку, сам логотип цілим по центру половини.
park = Image.open(src).convert('RGBA')
bg = park.getpixel((2, 2))
pm = Image.new('L', (W, W), 0); ImageDraw.Draw(pm).polygon([(0, 0), (int(W*0.56), 0), (int(W*0.44), W), (0, W)], fill=255)
right = Image.new('RGBA', (W, W), bg)
pw = int(W*0.74); right.paste(park.resize((pw, pw), Image.LANCZOS), (int(W*0.27)-pw//2, int(W*0.50)-pw//2))
canvas.paste(right, (0, 0), pm)
# Права половина — Garage24 цілим по центру своєї половини.
g = Image.open(G24).convert('RGBA').crop((150, 130, 880, 890))
gw = int(W*0.42); g = g.resize((gw, int(gw*g.height/g.width)), Image.LANCZOS)
canvas.paste(g, (int(W*0.745)-gw//2, int(W*0.50)-g.height//2), g)
d = ImageDraw.Draw(canvas)
d.line([(int(W*0.56), 0), (int(W*0.44), W)], fill='white', width=int(W*0.02))
canvas.resize((S, S), Image.LANCZOS).convert('RGB').save(out)
