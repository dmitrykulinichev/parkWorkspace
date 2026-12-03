# Журнал рук

- 02.12 GSC у Chrome (розширення): 7 причин неіндексації, ефективність за 3 міс → цифри в session.md
- 02.12 PageSpeed мобільний (pagespeed.web.dev, API — квота вичерпана): до — FCP/LCP 7.2 с, 3.7 МБ
- 02.12 Локально localhost:8001 + Chrome: 301 docs, reCAPTCHA 0 запитів до форми, головна 359 КБ
- 02.12 Прод після деплою, curl: 301 docs (v1, .md, вкладки, /docs/, /en/docs/, /docs2) ✓, «Заробіток водіїв» 200, robots /api/ ✓, Cache-Control на статиці — немає (nginx)
- 02.12 PageSpeed прод мобільний: Performance 97, FCP/LCP 1.7 с, Accessibility 94, BP 100, SEO 100
- 02.12 Lighthouse headless (npx lighthouse@12): прод perf 49 / a11y 94 (render-blocking 1.9 с: Google Fonts; контраст: p.text-blue-200 у CTA, футер text-slate-500; заголовки h3/h4 не по порядку; logo.jpg без розмірів) → після пункту 3 локально perf 79 / a11y 100. Сирі JSON були в scratchpad сесії — не збереглися
- 02.12 API блогу суперпарку (/api/blog-publish/posts): 87 статей, перекладено en+ru лише 11 — лендінг показує саме їх
