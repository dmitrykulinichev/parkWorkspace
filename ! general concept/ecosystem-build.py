"""Схема екосистеми: одна модель → ecosystem.drawio (draw.io) + ecosystem.svg (для сторінки analysis.html).

Головна вісь (власник, 14.12.2026): Водій — SaaS — застосунок Garage — ядро таксі — застосунок таксі — клієнт.
Решта висить на осі збоку. Запуск: python3 ecosystem-build.py <папка>
"""
import html, zlib, base64, urllib.parse, sys
OUT = sys.argv[1] if len(sys.argv) > 1 else '.'

BH, GAP, PAD, TITLE = 34, 10, 12, 28
AXIS = 380  # центр головної осі по вертикалі

# групи: id → (назва, cx, cy, колонок, ширина квадратика, [(ресурс, план?)], вид)
groups = {
  'saas':   ('SaaS Garage24 · джерело доходу', 347, AXIS, 2, 150, [('app.g24.com.ua', 0), ('Telegram-боти парків', 0), ('AI-модуль', 0)], 'saas'),
  'hub':    ('Ядро таксі · агрегатор', 946, AXIS, 1, 160, [('txcore.g24.com.ua', 0)], 'hub'),
  'demand': ('Застосунки таксі', 1305, AXIS, 2, 150, [('Застосунок Taxi Garage', 0), ('taxi.pl.ua', 0), ('Інші бренди', 1)], 'grp'),
  'agg':    ('Агрегатори', 669, 200, 1, 150, [('Uklon', 0), ('Bolt', 1)], 'grp'),
  'app2':   ('Інший застосунок таксі', 1305, 200, 1, 170, [('приклад: бренд партнера', 1)], 'grp'),
  'adm':    ('Керування ядром таксі', 946, 200, 1, 180, [('txcore.g24.com.ua/admin', 0)], 'hub'),
  'desk':   ('Служба підтримки чатів', 946, 77, 1, 210, [('support-desk · Railway', 0), ('групи операторів у Telegram', 0)], 'hub'),
  'sell':   ('Сайт · блог · SEO', 347, 77, 1, 150, [('g24.com.ua', 0)], 'grp'),
  'land':   ('Сайти парків', 120, 200, 1, 160, [('dididrive.taxi.pl.ua', 0), ('kyiv.taxi.pl.ua', 0)], 'grp'),
  'gps':    ('Модуль GPS', 450, 610, 1, 170, [('gps.g24.com.ua', 0), ('Монтаж · партнер', 1)], 'hub'),
  'pincar': ('Pincar · де моє авто', 730, 610, 1, 170, [('Застосунок Pincar', 0), ('pincar.app', 1)], 'grp'),
}
# вузли: id → (підпис, cx, cy, w, h, вид)
nodes = {
  'drv':    ('Водій', 70, AXIS, 100, 40, 'pill'),
  'garage': ('Застосунок Garage24', 669, AXIS, 170, 50, 'main'),
  'pax':    ('Клієнт', 1592, AXIS, 120, 40, 'pill'),
  'parks':  ('Автопарки\nDiDiDrive — полігон', 347, 198, 200, 56, 'pill'),
  'other':  ('Інші системи парків', 946, 540, 190, 40, 'box'),
  'trk':    ('Трекери в авто', 450, 750, 170, 40, 'pill'),
  'sbot':   ('@garage24saasBot\nпокупці SaaS', 560, 77, 190, 56, 'box'),
  'tbot':   ('@taxiGarageBot\nклієнти таксі', 1440, 77, 170, 56, 'box'),
  'ext':    ('Чужий сервер GPS\nTraccar парку', 230, 610, 180, 56, 'box'),
  'owner':  ('Власник авто', 730, 750, 150, 40, 'pill'),
}
W, H = 1680, 790

# зв'язки: (звідки, куди, підпис, стрілка?, спосіб)
#   'h'  — горизонтально по осі: правий край → лівий край
#   'down' — низ → верх цілі (по центру джерела, якщо влазить)
#   'up' — верх джерела → низ цілі на тій самій x
edges = [
  ('drv', 'saas', '', 0, 'h'),
  ('saas', 'garage', '', 0, 'h'),
  ('garage', 'hub', '₴ інтеграція|замовлення', 'money2rev', 'h'),
  ('hub', 'demand', 'замовлення', 0, 'h'),
  ('demand', 'pax', '', 0, 'h'),
  ('sell', 'parks', 'нові парки', 1, 'down'),
  ('parks', 'saas', '₴ оплата · єдиний канал доходу', 'money', 'down'),
  ('agg', 'saas', 'поїздки', 1, 'down'),
  ('hub', 'other', 'API', 1, 'down'),
  ('app2', 'hub', 'замовлення', 0, 'down'),
  ('adm', 'hub', '', 0, 'down'),
  ('sell', 'sbot', '', 0, 'h'),
  ('sbot', 'desk', 'чати', 0, 'h'),
  ('desk', 'tbot', 'чати', 0, 'h'),
  ('tbot', 'demand', '', 0, 'down'),
  ('land', 'saas', '₴ інтеграція', 'money2', 'down'),
  ('ext', 'saas', 'дані авто', 1, 'up'),
  ('gps', 'saas', '₴ інтеграція', 'money2', 'up'),
  ('trk', 'gps', 'координати', 1, 'up'),
  ('gps', 'pincar', 'наживо', 1, 'h'),
  ('pincar', 'owner', '', 0, 'down'),
]

rects = {}
def group_size(gid):
    _, _, _, cols, bw, items, _ = groups[gid]
    rows = -(-len(items) // cols)
    return PAD * 2 + cols * bw + (cols - 1) * GAP, TITLE + rows * BH + (rows - 1) * GAP + PAD
for gid, (_, cx, cy, *_rest) in groups.items():
    w, h = group_size(gid)
    rects[gid] = (cx - w / 2, cy - h / 2, w, h)
for nid, (_, cx, cy, w, h, _) in nodes.items():
    rects[nid] = (cx - w / 2, cy - h / 2, w, h)

def child_rects(gid):
    _, _, _, cols, bw, items, _ = groups[gid]
    x0, y0, w, _ = rects[gid]
    out = []
    for i, (label, plan) in enumerate(items):
        r, c = divmod(i, cols)
        n = min(cols, len(items) - r * cols)
        row_w = n * bw + (n - 1) * GAP
        out.append((label, plan, x0 + (w - row_w) / 2 + c * (bw + GAP), y0 + TITLE + r * (BH + GAP), bw))
    return out

def route(f, t, how):
    fx, fy, fw, fh = rects[f]; tx, ty, tw, th = rects[t]
    if how == 'h':
        y = fy + fh / 2
        return [(fx + fw, y), (tx, y)]
    if how == 'up':
        x = fx + fw / 2
        return [(x, fy), (x, ty + th)]
    x1, y1 = fx + fw / 2, fy + fh
    x2 = min(max(x1, tx + 20), tx + tw - 20)
    if abs(x1 - x2) < 1:
        return [(x1, y1), (x2, ty)]
    my = (y1 + ty) / 2
    return [(x1, y1), (x1, my), (x2, my), (x2, ty)]

# ---------- SVG ----------
e = html.escape
svg = [f'<svg class="eco-svg" viewBox="0 0 {W} {H}" xmlns="http://www.w3.org/2000/svg" role="img" aria-label="Схема екосистеми">',
       '<defs><marker id="ah" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="8" markerHeight="8" orient="auto-start-reverse"><path d="M0 0L10 5L0 10z" class="s-head"/></marker><marker id="ahm" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0 0L10 5L0 10z" class="s-moneyhead"/></marker></defs>']
for gid, (title, _, _, _, _, _, kind) in groups.items():
    x, y, w, h = rects[gid]
    svg.append(f'<rect x="{x:.0f}" y="{y:.0f}" width="{w:.0f}" height="{h:.0f}" rx="10" class="s-grp s-{kind}"/>')
    svg.append(f'<text x="{x + w / 2:.0f}" y="{y + 19:.0f}" class="s-title" text-anchor="middle">{e(title)}</text>')
    for label, plan, bx, by, bw in child_rects(gid):
        cls = 's-box s-plan' if plan else ('s-box s-hubbox' if kind == 'hub' else 's-box')
        tcls = 's-text' + (' s-plantext' if plan else (' s-hubtext' if kind == 'hub' else ''))
        svg.append(f'<rect x="{bx:.0f}" y="{by:.0f}" width="{bw}" height="{BH}" rx="4" class="{cls}"/>')
        svg.append(f'<text x="{bx + bw / 2:.0f}" y="{by + BH / 2 + 4.5:.0f}" class="{tcls}" text-anchor="middle">{e(label)}</text>')
for nid, (label, cx, cy, w, h, kind) in nodes.items():
    x, y, _, _ = rects[nid]
    rx = h / 2 if kind == 'pill' else 6
    cls = 's-box' + (' s-strong' if nid == 'parks' else '') + (' s-main' if kind == 'main' else '')
    svg.append(f'<rect x="{x:.0f}" y="{y:.0f}" width="{w}" height="{h}" rx="{rx:.0f}" class="{cls}"/>')
    lines = label.split('\n')
    if len(lines) == 1:
        svg.append(f'<text x="{cx}" y="{cy + 5:.0f}" class="s-node" text-anchor="middle">{e(lines[0])}</text>')
    else:
        svg.append(f'<text x="{cx}" y="{cy - 4:.0f}" class="s-node" text-anchor="middle">{e(lines[0])}</text>')
        svg.append(f'<text x="{cx}" y="{cy + 15:.0f}" class="s-sub" text-anchor="middle">{e(lines[1])}</text>')
for f, t, label, arrow, how in edges:
    pts = route(f, t, how)
    d = 'M' + ' L'.join(f'{x:.0f},{y:.0f}' for x, y in pts)
    money = arrow in ('money', 'money2', 'money2rev')
    svg.append(f'<path d="{d}" class="s-wire{(" s-money" if arrow == "money" else " s-money2") if money else ""}"' + (' marker-start="url(#ahm)"' if arrow == 'money2rev' else ' marker-end="url(#ahm)"' if money else (' marker-end="url(#ah)"' if arrow else '')) + '/>')
    if label:
        (ax, ay), (bx, by) = pts[-2], pts[-1]
        if abs(ay - by) < 1:
            top, _, below = label.partition('|')
            svg.append(f'<text x="{(ax + bx) / 2:.0f}" y="{ay - 8:.0f}" class="s-label{" s-moneylabel" if money else ""}" text-anchor="middle">{e(top)}</text>')
            if below:
                svg.append(f'<text x="{(ax + bx) / 2:.0f}" y="{ay + 16:.0f}" class="s-label" text-anchor="middle">{e(below)}</text>')
        else:
            svg.append(f'<text x="{ax + 8:.0f}" y="{(ay + by) / 2 + 4:.0f}" class="s-label{" s-moneylabel" if money else ""}">{e(label)}</text>')
svg.append('</svg>')
open(f'{OUT}/ecosystem.svg', 'w').write('\n'.join(svg))

# ---------- draw.io ----------
GRP = 'rounded=1;arcSize=6;whiteSpace=wrap;html=1;verticalAlign=top;fontStyle=1;fontSize=13;spacingTop=4;'
STY = {
  'grp':  GRP + 'fillColor=#f6f7f5;strokeColor=#b9c4be;fontColor=#1d2421;',
  'saas': GRP + 'fillColor=#e3efea;strokeColor=#2f6f5e;fontColor=#1d2421;',
  'hub':  GRP + 'fillColor=#e3efea;strokeColor=#2f6f5e;fontColor=#1d2421;',
  'box':  'rounded=1;arcSize=12;whiteSpace=wrap;html=1;fontSize=12;fillColor=#ffffff;strokeColor=#b9c4be;fontColor=#1d2421;',
  'node': 'rounded=1;arcSize=12;whiteSpace=wrap;html=1;fontSize=13;fontStyle=1;fillColor=#ffffff;strokeColor=#b9c4be;fontColor=#1d2421;',
  'main': 'rounded=1;arcSize=12;whiteSpace=wrap;html=1;fontSize=13;fontStyle=1;fillColor=#ffffff;strokeColor=#2f6f5e;strokeWidth=2;fontColor=#1d2421;',
  'hubbox': 'rounded=1;arcSize=12;whiteSpace=wrap;html=1;fontSize=12;fillColor=#2f6f5e;strokeColor=#2f6f5e;fontColor=#ffffff;',
  'plan': 'rounded=1;arcSize=12;whiteSpace=wrap;html=1;fontSize=12;fillColor=#f6f7f5;strokeColor=#9aa8a1;fontColor=#5d6a64;dashed=1;',
  'pill': 'rounded=1;arcSize=50;whiteSpace=wrap;html=1;fontSize=13;fontStyle=1;fillColor=#ffffff;strokeColor=#b9c4be;fontColor=#1d2421;',
}
def geo(x, y, w, h): return f'<mxGeometry x="{x:.0f}" y="{y:.0f}" width="{w:.0f}" height="{h:.0f}" as="geometry"/>'
cells = ['<mxCell id="0"/>', '<mxCell id="1" parent="0"/>']
for gid, (title, _, _, _, _, _, kind) in groups.items():
    x, y, w, h = rects[gid]
    cells.append(f'<mxCell id="{gid}" value="{e(title)}" style="{STY[kind]}container=1;collapsible=0;" vertex="1" parent="1">{geo(x, y, w, h)}</mxCell>')
    for i, (label, plan, bx, by, bw) in enumerate(child_rects(gid)):
        st = STY['plan'] if plan else (STY['hubbox'] if kind == 'hub' else STY['box'])
        cells.append(f'<mxCell id="{gid}_{i}" value="{e(label)}" style="{st}" vertex="1" parent="{gid}">{geo(bx - x, by - y, bw, BH)}</mxCell>')
for nid, (label, cx, cy, w, h, kind) in nodes.items():
    x, y, _, _ = rects[nid]
    st = {'pill': STY['pill'], 'main': STY['main'], 'box': STY['node']}[kind] + ('strokeColor=#2f6f5e;' if nid == 'parks' else '')
    val = e(label)
    if '\n' in label:
        a, b = label.split('\n')
        val = e(a) + e('<br><span style="font-weight:normal;font-size:11px">') + e(b) + e('</span>')
    cells.append(f'<mxCell id="{nid}" value="{val}" style="{st}" vertex="1" parent="1">{geo(x, y, w, h)}</mxCell>')
for i, (f, t, label, arrow, how) in enumerate(edges):
    if arrow == 'money2rev':
        st = 'edgeStyle=orthogonalEdgeStyle;rounded=1;html=1;fontSize=11;fontStyle=1;strokeColor=#b7791f;strokeWidth=2;fontColor=#8a5a12;endArrow=none;startArrow=block;startFill=1;'
    elif arrow == 'money2':
        st = 'edgeStyle=orthogonalEdgeStyle;rounded=1;html=1;fontSize=11;fontStyle=1;strokeColor=#b7791f;strokeWidth=2;fontColor=#8a5a12;endArrow=block;endFill=1;'
    elif arrow == 'money':
        st = 'edgeStyle=orthogonalEdgeStyle;rounded=1;html=1;fontSize=12;fontStyle=1;strokeColor=#b7791f;strokeWidth=3;fontColor=#8a5a12;endArrow=block;endFill=1;'
    else:
        st = 'edgeStyle=orthogonalEdgeStyle;rounded=1;html=1;fontSize=11;strokeColor=#5d6a64;fontColor=#1d2421;' + ('endArrow=block;endFill=1;' if arrow else 'endArrow=none;')
    (x1, y1), (x2, y2) = route(f, t, how)[0], route(f, t, how)[-1]
    fx, fy, fw, fh = rects[f]; tx, ty, tw, th = rects[t]
    st += f'exitX={(x1 - fx) / fw:.3f};exitY={(y1 - fy) / fh:.3f};exitDx=0;exitDy=0;entryX={(x2 - tx) / tw:.3f};entryY={(y2 - ty) / th:.3f};entryDx=0;entryDy=0;'
    cells.append(f'<mxCell id="e{i}" value="{e(label.replace('|', ' · '))}" style="{st}" edge="1" parent="1" source="{f}" target="{t}"><mxGeometry relative="1" as="geometry"/></mxCell>')
xml = (f'<mxfile host="Claude"><diagram id="eco" name="Екосистема"><mxGraphModel dx="{W}" dy="{H}" grid="1" gridSize="10" page="1" pageWidth="{W}" pageHeight="{H}">'
       f'<root>{"".join(cells)}</root></mxGraphModel></diagram></mxfile>')
open(f'{OUT}/ecosystem.drawio', 'w').write(xml)
c = zlib.compressobj(9, zlib.DEFLATED, -15)
raw = c.compress(urllib.parse.quote(xml, safe='').encode()) + c.flush()
open(f'{OUT}/drawio-url.txt', 'w').write('https://app.diagrams.net/#R' + urllib.parse.quote(base64.b64encode(raw).decode(), safe=''))
print('ok', W, H)
