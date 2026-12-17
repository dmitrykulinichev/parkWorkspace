# Аналітика, Search Console, cookie й політика — правильно на всіх ресурсах

Власник (11.12.2026): «робимо правильно, а не костилі чи написи»; «перевірити аналітику на всіх проєктах (5 в акаунті)»;
«те саме в консолі»; «кукі, політика тощо є на всіх ресурсах»; «налаштуємо правильно аналітику та консоль».

## Ресурси (GA4 акаунт Garage24, 385103604)
| Сайт | Код | GA4 властивість | Згода | Політика |
|---|---|---|---|---|
| g24.com.ua + driver.g24.com.ua | landing/www (`partials/analytics`, `cookie-consent`) | 525349109, G-QEZ3ZYHQMP | так (переробили) | /privacy |
| app.g24.com.ua (кабінет + /p/* сторінки парків) | app/park-react-spa (`app.blade.php`, `landing/partials/head-styles`) | 532975691, G-QP9S… | НЕМАЄ | ? |
| taxi.pl.ua (Taxi Garage, сайт клієнта) | taxi-garage-site (Astro) | 568568692, G-95R4… | ? | /privacy |
| dididrive.taxi.pl.ua (лендінг парку) | taxi-park-landings/sites/dididrive | 568525692, G-XN16… | ? | ? |
| застосунок водія (Firebase) | kmp | 542187968 garage24-bd0f4 | — | — |

## Правильна схема (одна для всіх сайтів)
- Consent Mode v2: за замовчуванням denied; вибір відвідувача (дозволити / відхилити) зберігається й застосовується
  ДО config; змінити — посилання в підвалі; реклами немає → ad_* завжди denied.
- Ключові дії — gtag('event') з рекомендованими назвами GA4 (sign_up, generate_lead, …), позначені ключовими подіями.
- Політика конфіденційності — посилання на кожному сайті (банер + підвал).
- Search Console: кожен домен підтверджений, sitemap поданий, у GA4 — зв'язок із Search Console.

## Кроки
- [x] Лендінг g24.com.ua / driver: згода (дозволити/відхилити, підвал), події sign_up / generate_lead / app_store_click
- [x] Кабінет app.g24.com.ua: банер не потрібен (власник); прибрано легасі-Головну А
- [x] taxi.pl.ua: банер (public/consent.js), згода в ga.js, app_store_click, «Налаштування cookie» у підвалі
- [x] dididrive.taxi.pl.ua: банер (Base.astro), згода в ga.js; посилання на політику — CUSTOM.privacyUrl (порожньо, чекає рішення власника)
- [x] Лендінг g24.com.ua: хіро — нова Головна (варіант Б) трьома мовами; capture.mjs: опція hide
- [x] GA4: збереження подій 14 міс. — усі 5; зв'язок із Search Console — g24 (був), taxi.pl.ua, dididrive, app.g24.com.ua
- [ ] GA4: ключові події (sign_up, generate_lead, app_store_click) — ПІСЛЯ заливки, коли події прийдуть (позначити зірочкою в Адміністратор → Події)
- [x] Search Console: sitemap є в усіх 5 ресурсах; app.g24.com.ua/sitemap.xml подано заново (читався в квітні)

**Поточний крок:** аудит кабінету й сайтів таксі.

## Аудит (11.12.2026)
- g24.com.ua / driver: виправлено локально — згода, події (не залито).
- app.g24.com.ua: GA у кабінеті (`app.blade.php`) і на публічних сторінках парків `/p/*` (`landing/partials/head-styles`) —
  без згоди взагалі (cookie ставляться одразу), посилання на політику немає.
- taxi.pl.ua: Cloudflare Web Analytics (без cookie) + GA4 без згоди (cookie одразу); політика /privacy є (згадує cookie).
- dididrive.taxi.pl.ua: GA4 без згоди; сторінки політики немає (404); дані збирає хіба кнопка «зареєструватись» (#register).
- Питання власнику: (1) політика лендінгу парку — чия (парк як власник даних чи Garage24 від імені парку);
  (2) кабінет — банер згоди для персоналу чи аналітика без cookie.

- Власник: у SaaS (кабінет app.g24.com.ua) банер не потрібен; на dididrive.taxi.pl.ua — потрібен (окремий лендінг).
- [x] Тестовий парк «Київ» поза пошуком: налаштування лендінгу noindex (бекенд, шаблон, sitemap, UI), тест LandingNoindexTest
- [ ] sitemap кабінету — без «Київ» після крону 02:00 13.12 (перевірити); kyiv.taxi.pl.ua — власник запускає «Київ (тестовий): викласти»
- [x] «Київ»: noindex увімкнено (12.12), /p/kiyiv-NOV9YI і /news віддають noindex; SC app.g24.com.ua — тимчасове видалення префікса /p/kiyiv-NOV9YI подано (12.12)
- [x] kyiv.taxi.pl.ua / лендінги парків: meta robots noindex за налаштуванням парку (stock і dididrive Base.astro); команди kyiv:build / kyiv:deploy

## SEO/швидкість — PageSpeed (мобільний, 12.12.2026)
| Сайт | Швидк. | Доступн. | Практики | SEO | Що виправити |
|---|---|---|---|---|---|
| g24.com.ua | 99 | 100 | 100 | 100 | дрібне: кеш статики, формат картинок |
| taxi.pl.ua | 100 | 96 | 100 | 100 | контраст кольорів; HTTP/2 і кеш на сервері g24-gps |
| dididrive.taxi.pl.ua | 71 (LCP 7.0 с) | 93 | 100 | 100 | головна картинка (розмір/формат/preload), width/height картинок, шрифт (font-display), HTTP/2 і кеш на сервері, контраст |
- Core Web Vitals у SC: замало даних (мало відвідувачів) — орієнтуємось на PageSpeed.
- [x] dididrive: картинки в WebP ≤1600px під час збірки (kit/fetch.mjs, sharp), width/height, fetchpriority для головної, lazy для новин; прибирання невикористаних media (герой 750→42 КБ). Перевірити PageSpeed після викладки
- [x] g24-gps nginx: HTTP/2 (крок 23, 12.12); кеш статики вже був (_astro рік, media тиждень)
- [ ] taxi.pl.ua: JSON-LD (TaxiService/Organization)
- [ ] Bing Webmaster Tools — імпорт із Search Console
