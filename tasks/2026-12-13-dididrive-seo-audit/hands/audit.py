import re, json, urllib.request, html, sys
def get(u):
    req=urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0 (compatible; Googlebot/2.1)'})
    with urllib.request.urlopen(req,timeout=20) as r: return r.status, dict(r.headers), r.read().decode('utf-8','replace')
_,_,sm=get('https://dididrive.taxi.pl.ua/sitemap.xml')
urls=re.findall(r'<loc>(.*?)</loc>',sm)
print('sitemap urls',len(urls))
rows=[]
for u in urls:
    st,h,b=get(u)
    head=b[:b.find('</head>')]
    def m(p): x=re.search(p,head,re.S|re.I); return html.unescape(x.group(1)).strip() if x else None
    title=m(r'<title>(.*?)</title>'); desc=m(r'<meta name="description" content="([^"]*)"')
    canon=m(r'<link rel="canonical" href="([^"]*)"'); robots=m(r'<meta name="robots" content="([^"]*)"')
    lang=m(r'<html[^>]*lang="([^"]*)"'); vp=m(r'<meta name="viewport" content="([^"]*)"')
    alts=re.findall(r'<link rel="alternate" hreflang="([^"]*)" href="([^"]*)"',head)
    og={k:m(r'<meta property="og:%s" content="([^"]*)"'%k) for k in ['title','description','image','url','type','locale']}
    lds=re.findall(r'<script type="application/ld\+json"[^>]*>(.*?)</script>',b,re.S)
    types=[]
    for l in lds:
        try:
            j=json.loads(l); g=j.get('@graph',[j]); types+= [x.get('@type') for x in g]
        except Exception as e: types.append('BADJSON')
    h1=re.findall(r'<h1[^>]*>(.*?)</h1>',b,re.S); h2=len(re.findall(r'<h2',b))
    imgs=re.findall(r'<img [^>]*>',b); noalt=[i for i in imgs if not re.search(r'alt="[^"]+"',i)]; nosize=[i for i in imgs if 'width=' not in i]
    rows.append(dict(u=u.replace('https://dididrive.taxi.pl.ua',''),st=st,title=title,tlen=len(title or ''),dlen=len(desc or ''),canon=(canon==u),canonv=canon,robots=robots,lang=lang,vp=vp,alts=len(alts),og_img=bool(og['image']),og_loc=og['locale'],ld=types,h1=len(h1),h1t=re.sub('<[^>]+>','',h1[0]).strip()[:60] if h1 else None,h2=h2,imgs=len(imgs),noalt=len(noalt),nosize=len(nosize),kb=len(b)//1024))
for r in rows: print(json.dumps(r,ensure_ascii=False))
