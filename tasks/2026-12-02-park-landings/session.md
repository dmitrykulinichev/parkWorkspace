- 2026-12-02 — власник: окремий лендінг DiDiDrive, окремий домен, сервер GPS поруч із таксі; лише через API, мінімум
  навантаження; окрема папка для лендінгів («можливо буде декілька, масштабувати»); «не змішуй все в купу»;
  «безпека сервера gps — ізолювати якомога сильніше». Рішення: Astro-статика (як taxi-garage-site), збірка на Mac,
  nginx віддає файли й проксіює POST /apply з токеном (без Node на сервері).
- Зроблено park-landings/: kit + sites/dididrive. Локальний токен «Локальний лендінг (розробка)» у локальній SaaS
  (sites/dididrive/.env, 600). Перевірено: збірка 7 сторінок, повторний fetch — 2 запити, /apply через проксі 201,
  повтор з тим самим ключем — та сама відповідь. Виправлено: [hidden] перебивався display:grid; скрипт форми
  виносимо у файл (assetsInlineLimit: 0) заради CSP. Локально створено тестового кандидата «Тест Лендінг» у DiDiDrive.
- Власник про майбутнє: перезбірка лендінгу з SaaS захищеним маршрутом.
- 2026-12-02 — домен dididrive.taxi.pl.ua (DNS taxi.pl.ua — freehost.com.ua, панель «Субдомени»; інші лендінги — теж
  *.taxi.pl.ua). gps-server/infra: крок 22-park-landings.sh (ізоляція: свій корінь/server/журнали/сертифікат, лише GET +
  POST /apply → API з перевіркою сертифіката, токен у /etc/nginx/g24-private 600, 8 КБ, 5/хв з IP, CSP self),
  tools/park-landing-deploy.sh, g24.conf G24_PARK_LANDINGS/G24_PARK_LANDING_API. Не запускався — чекає DNS і токен.
- Знайдено: на сервері не було default_server — будь-яке ім'я на наш IP отримувало сайт таксі. Крок 23-default-server.sh
  ЗАПУЩЕНО: невідоме ім'я HTTP → 404 заглушка, HTTPS → відмова TLS; taxi.pl.ua і gps.g24.com.ua 200 (до й після).
- DNS: радимо по запису на лендінг (CNAME → @), не wildcard: без wildcard-сертифіката невідомі піддомени по HTTPS
  все одно дали б помилку браузера.
- 2026-12-02 — DNS dididrive.taxi.pl.ua CNAME @ (власник). Токени прод: …6iktvc — сервер (/etc/g24/secrets/park-landing-
  dididrive-token), …dqeg0j — збірка Mac (sites/dididrive/.env, 600). Власник передав їх у чат.
- БАГ SaaS знайдено на проді: RateLimiter::for у файлі маршрутів → з route:cache ліміт «0» → 429 з 2-го запиту. Перенесено
  в App\LandingApi\LandingApiServiceProvider (config/app.php), тест RouteCacheLimitersTest; потрібен повторний деплой SaaS.
- Крок 22 запущено: сертифікат є, HTTPS 200, POST / 403, GET /apply 403, .env 404; /apply доходить до API (поки 429 —
  баг вище). Виправлено в кроці: proxy_ssl_verify_depth 3 (без нього 502), пауза після reload у кроках 22/23.
- Далі: деплой SaaS з фіксом → tools/park-landing-deploy.sh dididrive.
- 2026-12-02 — SaaS з фіксом лімітів задеплоєно (власник): 3 запити поспіль — 200. Лендінг викладено
  (реліз 20261202-102344): fetch з нуля — 6 запитів, 7 сторінок; https://dididrive.taxi.pl.ua 200, /news 200, /apply GET 403,
  POST /apply з порожніми полями → 422 від API (ланцюжок nginx → API з токеном працює). Справжню заявку не створювали.
  На Mac домен ще не резолвиться (кеш DNS) — перевіряли через --resolve.
- 2026-12-02 — папку перейменовано park-landings → taxi-park-landings (як репо github.com/dmitrykulinichev/taxi-park-landings); шляхи в gps-server/infra оновлено, назви на сервері не змінювались. Зареєстровано в кореневому README.
- 2026-12-02 — сайт таксі: «Стати партнером» → https://dididrive.taxi.pl.ua (src/site.ts), викладено (реліз 20261202-102832), посилання на проді перевірено.
- 2026-12-02 — «Стати водієм» відкриває вікно з анкетою (kit/components/ApplyModal.astro, <dialog>; ApplyForm підтримує кілька форм на сторінці). Перевірено в браузері (відкриття, фокус, Esc), викладено.
- 2026-12-02 — власник: дизайн «як /p/DiDiDrive» (структура й дизайн-система; анкета внизу, без вікна). Переписано сайт за Blade-шаблонами show/news.index/news.show + partials: Tailwind 3 (lp-primary/secondary), Font Awesome локально; ApplyModal прибрано; ApplyForm — розмітка оригіналу + логіка API. Текст новини — як текст (whitespace-pre-line), як в оригіналі. Порівняно в браузері, викладено. Помічено: на прод /p/DiDiDrive не вантажаться лого/hero/картинки новин.
- 2026-12-02 — парк «Київ» (демо): токени від власника (збірка → parks/kyiv.env, сервер → /etc/g24/secrets/park-landing-kyiv-token),
  домен kyiv.taxi.pl.ua (DNS є). Перебудова репо: один штатний сайт sites/stock для всіх парків + parks/<id>.env +
  kit/park.mjs (дані/картинки/збірка окремо на парк); sites/dididrive → sites/stock; скрипт викладки — через park.mjs
  (баг: без SITE= у env grep+pipefail мовчки зупиняв скрипт → `|| true`). DiDiDrive перевикладено (20261202-105037).
  Крок 22 для kyiv: сертифікат, HTTPS 200 (заглушка «Скоро»), захисти OK. API «Києва» — 404 «Landing is disabled»:
  лендінг вимкнений у налаштуваннях парку → чекаємо, поки власник увімкне, потім park-landing-deploy.sh kyiv.
- 2026-12-02 — «Київ» викладено (20261202-105717), налаштування лендінгу парку порожні (тексти, картинки). Справжня заявка через https://kyiv.taxi.pl.ua/apply (дозвіл власника, тестовий парк): 201 created (app 1, telegram_url) → повтор того ж Idempotency-Key — та сама відповідь (app 1) → інший ключ — 200 already_registered без telegram_url (app 2). Кандидат «Тест Лендінг» +380991234567 у парку Київ.
