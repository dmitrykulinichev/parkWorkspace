# title, description, canonical, H1, H2 і перші слова тексту сторінки → TSV-рядок
import sys, re, html, urllib.request
def get(u):
    req = urllib.request.Request(u, headers={'User-Agent': 'Mozilla/5.0'})
    return urllib.request.urlopen(req, timeout=20).read().decode('utf-8', 'ignore')
def t(x): return re.sub(r'\s+', ' ', html.unescape(re.sub(r'<[^>]+>', ' ', x))).strip()
for u in sys.argv[1:]:
    try: h = get(u)
    except Exception as e: print(f'{u}\tERR {e}'); continue
    title = t((re.search(r'<title[^>]*>(.*?)</title>', h, re.S) or [None, ''])[1])
    desc = (re.search(r'<meta[^>]+name=["\']description["\'][^>]+content=["\']([^"\']*)', h) or [None, ''])[1]
    canon = (re.search(r'<link[^>]+rel=["\']canonical["\'][^>]+href=["\']([^"\']*)', h) or [None, ''])[1]
    h1 = [t(x) for x in re.findall(r'<h1[^>]*>(.*?)</h1>', h, re.S)]
    h2 = [t(x) for x in re.findall(r'<h2[^>]*>(.*?)</h2>', h, re.S)][:12]
    body = t(re.sub(r'<(script|style)[^>]*>.*?</\1>', ' ', h, flags=re.S))
    words = len(body.split())
    print(f'## {u}\nTITLE: {title}\nDESC: {html.unescape(desc)}\nCANON: {canon}\nH1: {h1}\nH2: {h2}\nWORDS: {words}\n')
