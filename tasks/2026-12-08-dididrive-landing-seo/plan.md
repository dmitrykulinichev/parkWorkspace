# Лендінг DiDiDrive: свій сайт, SEO, кастомні тексти

Мета: dididrive.taxi.pl.ua — зручніший для пошукових систем і кастомний; дані з API лишаються, поверх — хардкод
специфіки цього парку. Штатний `sites/stock` лишається шаблоном для решти парків (власник 08.12).

- [x] `sites/dididrive` — копія stock; `parks/dididrive.env` SITE=dididrive
- [x] Шар перевизначень `src/custom.ts` (свої тексти/факти поверх API)
- [x] SEO: robots.txt, sitemap.xml, title/description з містом, JSON-LD (LocalBusiness з адресою, FAQPage, новини)
- [x] Збірка, перевірка, викладка (park-landing-deploy.sh dididrive) — 20261208-213854
- [x] Російська: сайт /ru (custom.ts, Home.astro, hreflang) + адмінка translations.ru + анкета uk/ru
- [x] Сайт з /ru викладено (20261208-214524)
- [ ] Викласти бекенд/адмінку (власник); заповнити ru в кабінеті DiDiDrive (тоді RU_FALLBACK прибрати)
- [x] Search Console: taxi.pl.ua і dididrive.taxi.pl.ua підтверджено (HTML-файл), sitemap надіслано
- [x] Sitemap обох — Success (акаунт danutakiev)
- [ ] JobPosting: необов'язкові поля (тип зайнятості, зарплата, термін, адреса парку) — факти від власника
- [ ] Відкрите: факти для хардкоду (адреса, умови, JobPosting — зарплата/графік) — від власника
