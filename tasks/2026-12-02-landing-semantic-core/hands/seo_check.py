# Швидка перевірка щойно викладеної сторінки (крок щоденного флоу SEO, seo-plan.md).
#   python3 hands/seo_check.py https://g24.com.ua/ [https://g24.com.ua/ru ...] [--no-psi]
# Перевіряє: відповідь і час, розмір, title/description (довжина), один H1, canonical, hreflang, noindex, alt у картинок,
# дату в карті сайту, фрази з seo-registry.csv для цієї сторінки (де стоять: title / H1 / description / текст),
# «шкідливі» слова, і швидкість через PageSpeed Insights (мобільний: бал, LCP, CLS, TBT; без ключа API часто 429 —
# тоді швидкість дивимось на pagespeed.web.dev у браузері).
import sys, re, csv, html, json, time, os, urllib.request, urllib.parse

D = os.path.dirname(os.path.abspath(__file__))
REG = os.path.join(D, '..', 'seo-registry.csv')
BAD = ['в гараж', 'гараж 24', 'гаражі', 'open garage', 'crm для автопарків', 'crm для автопарков']
UA = {'User-Agent': 'Mozilla/5.0 (seo-check g24)'}

def get(url, timeout=60):
    t = time.time()
    r = urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=timeout)
    body = r.read()
    return r.status, r.geturl(), body.decode('utf-8', 'ignore'), time.time() - t, len(body)

def text(x):
    return re.sub(r'\s+', ' ', html.unescape(re.sub(r'<[^>]+>', ' ', x))).strip()

def norm_path(url):
    p = urllib.parse.urlparse(url).path or '/'
    return p if p == '/' else p.rstrip('/')

def phrases_for(path):
    if not os.path.exists(REG):
        return []
    out = []
    for r in csv.DictReader(open(REG, encoding='utf-8')):
        rp = r['сторінка'].strip()
        if rp.startswith('/') and (rp if rp == '/' else rp.rstrip('/')) == path and r['роль'] == 'ціль':
            out.append(r['фраза'])
    return out

def stem_hit(phrase, hay):
    # грубо: кожне слово фрази (перші 5 літер) є в тексті — щоб «таксопарку/таксопарка» рахувались
    hay = hay.replace('ё', 'е')
    return all(w.replace('ё', 'е')[:5] in hay for w in phrase.lower().split())

def psi(url):
    api = 'https://www.googleapis.com/pagespeedonline/v5/runPagespeed?' + urllib.parse.urlencode({'url': url, 'strategy': 'mobile', 'category': 'performance'})
    try:
        d = json.loads(get(api, timeout=120)[2])
        lh = d['lighthouseResult']; a = lh['audits']
        return (f"PSI mobile: {round(lh['categories']['performance']['score'] * 100)} · "
                f"LCP {a['largest-contentful-paint']['displayValue']} · CLS {a['cumulative-layout-shift']['displayValue']} · "
                f"TBT {a['total-blocking-time']['displayValue']}")
    except Exception as e:
        return f'PSI: не вдалось ({e})'

def check(url, use_psi):
    st, final, h, sec, size = get(url)
    low = h.lower()
    title = text((re.search(r'<title[^>]*>(.*?)</title>', h, re.S) or [None, ''])[1])
    desc = html.unescape((re.search(r'<meta[^>]+name="description"[^>]+content="([^"]*)', h) or [None, ''])[1])
    h1s = [text(x) for x in re.findall(r'<h1[^>]*>(.*?)</h1>', h, re.S)]
    canon = (re.search(r'<link[^>]+rel="canonical"[^>]+href="([^"]*)', h) or [None, '—'])[1]
    hreflang = re.findall(r'hreflang="([^"]+)"', h)
    noindex = bool(re.search(r'<meta[^>]+robots[^>]+noindex', low))
    imgs = re.findall(r'<img\b[^>]*>', h)
    no_alt = [i for i in imgs if not re.search(r'\salt="[^"]+"', i)]
    body = text(re.sub(r'<(script|style)[^>]*>.*?</\1>', ' ', h, flags=re.S)).lower()
    ok = lambda c: '✓' if c else '✗'
    print(f'\n== {url}')
    print(f'{ok(st == 200)} {st}{" → " + final if final != url else ""} · {sec:.2f} с · {size // 1024} КБ HTML · {len(body.split())} слів')
    print(f'{ok(10 <= len(title) <= 65)} title ({len(title)}): {title}')
    print(f'{ok(70 <= len(desc) <= 165)} description ({len(desc)}): {desc}')
    print(f'{ok(len(h1s) == 1)} H1 ×{len(h1s)}: {" | ".join(h1s)}')
    print(f'{ok(not noindex)} noindex: {"так!" if noindex else "ні"} · canonical: {canon} · hreflang: {", ".join(sorted(set(hreflang))) or "—"}')
    print(f'{ok(not no_alt)} картинки: {len(imgs)}, без alt: {len(no_alt)}')
    path = norm_path(final)
    try:
        sm = get(f'{urllib.parse.urlparse(final).scheme}://{urllib.parse.urlparse(final).netloc}/sitemap.xml')[2]
        m = re.search(r'<loc>[^<]*?' + re.escape(path if path != '/' else '/') + r'/?</loc>\s*<lastmod>([^<]+)', sm) if path != '/' else re.search(r'<loc>https?://[^/<]+/</loc>\s*<lastmod>([^<]+)', sm)
        print(f'· карта сайту lastmod: {m[1] if m else "сторінки немає в карті"}')
    except Exception as e:
        print(f'· карта сайту: не вдалось ({e})')
    ph = phrases_for(path)
    if ph:
        print('· фрази з реєстру (T=title, H=H1, D=description, B=текст):')
        for i, p in enumerate(ph):
            marks = ''.join(k for k, hay in (('T', title.lower()), ('H', ' '.join(h1s).lower()), ('D', desc.lower()), ('B', body)) if stem_hit(p, hay))
            good = ('T' in marks and 'H' in marks) if i == 0 else bool(marks)  # головна фраза — у title і H1, решта — будь-де
            print(f'   {ok(good)} {p}{" (головна)" if i == 0 else ""}: {marks or "немає на сторінці"}')
    bad = [w for w in BAD if w in body or w in title.lower()]
    print(f'{ok(not bad)} шкідливі слова: {", ".join(bad) or "немає"}')
    if use_psi:
        print('· ' + psi(final))

if __name__ == '__main__':
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    for u in args or ['https://g24.com.ua/']:
        check(u, '--no-psi' not in sys.argv)
