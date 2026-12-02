# Сесія: support-desk

- 2026-11-29 — власник: «хочу аналогічного бота для підтримки для нашої саас… на базі таксі кору?» → окремий сервіс
  (умова з README модуля: «той самий бот для інших продуктів»). Ядро таксі не знатиме про SaaS; PHP-дубль не робимо.
- Хостинг: Railway (не сервер GPS: Traccar критичний, деплой пушем, журнал). База — Postgres на сервері GPS, як у
  ядра таксі (крок 19): окрема база/роль `support`, hostssl+scram, без доступу до taxi/traccar; лише reload.
- Власник: «роби масштабовано одразу», «боти теж в базі — правильно» → столи (бот, група, тексти) у таблиці `desks`,
  токени зашифровані (AES-256-GCM, ключ `SUPPORT_SECRET_KEY`); CLI `npm run desk -- list|add|disable|enable`;
  сервіс перечитує столи раз на хвилину й сам ставить вебхук новим/зміненим; `pg_advisory_xact_lock` на стіл+людину.
  Черга відправки (ліміти Telegram) — не зараз, місце описано в README.
- Репо створено: `/Users/dmytro/Rep/park/support-desk`, origin — github.com/dmitrykulinichev/supportDesk (git init, лише
  remote; коміт і пуш — власник). Зареєстровано в кореневому README. `npm run check` 11 OK (`hands/check.log`).
- Порядок переїзду таксі: прибрати TAXI_SUPPORT_* з ядра ДО `desk add taxi` — інакше ядро при кожному перезапуску
  ставить вебхук @taxiGarageBot назад собі.
- 2026-11-29 — Railway (проєкт worthy-bravery, де txCore): сервіс `supportDesk` створено порожнім, домен
  `supportdesk-production-26c87968.up.railway.app` (PUBLIC_URL не потрібен — код бере RAILWAY_PUBLIC_DOMAIN).
  Репо не підключено: GitHub App Railway не має доступу до dmitrykulinichev/supportDesk (бачить лише parkService,
  everydayApi2025, everydayFrontend2025) — власник додає через Configure GitHub App. Код запушено (668cb2c «ініт»).
- Зараз @taxiGarageBot ніхто не обслуговує (змінні з ядра прибрано, вебхук — на ядро → 404); Telegram повторює до доби.
- Виправлення: домен — `supportdesk-production-26c87968.up.railway.app`. Railway: Config-as-code застарів і для нових
  сервісів не вмикається → `railway.json` не діє; в Settings вручну: pre-deploy `npm run migrate:deploy`,
  healthcheck `/health` (збірка/старт — типові Railpack: npm run build / npm start). Зміни staged, не застосовано.
- 2026-11-29 — сервіс на Railway працює: /health `{"ok":true,"db":true,"desks":{}}` (збірка спершу впала без
  DATABASE_URL — prisma.config читає змінну; після змінних ок). Власник підключив репо сам (GitHub → Railway App).
- Баг CLI: `--chat -100…` — parseArgs приймав id групи за опцію («argument is ambiguous») і падав до запиту токена.
  Виправлено `joinOptionValues` + тест (`npm run check` 12 OK); CLI локальний — деплой не потрібен.
- 2026-11-29 — власник: «зроби конфіг файл / де буде токен група бот» → `desks.local.json` (поза git) +
  `npm run desk -- sync`; зразок `desks.example.json`; незаповнені (`<…>`) столи sync пропускає. Приховане введення
  токена прибрано (виглядало як зависання).
- Стіл taxi у роботі: /health `desks.taxi: true`; наживо — повідомлення боту → «Передали в підтримку» вже з
  support-desk (нова тема в групі операторів, бо в новій базі розмов ще не було). Переїзд таксі завершено.
- Стіл garage24 — заглушка у desks.local.json (назва Garage24, підказки uk/en/ru); чекає бота й групу.
- Помічено: канал txCoreMessages отримав «🚕 txCore запущено» (17:39) — службові сповіщення ядра відновились.
- 2026-11-29 — SaaS: бот @garage24saasBot (власник; показне ім'я «garage24bot»), група «Garage24 · Оператори
  підтримки» `-1006026836232` (теми, бот — адмін лише «Manage Topics»); id групи — у desks.local.json. Токен вписує
  власник. Помічено: у BotFather у полі введення лежить чернетка з токеном SaaS-бота — не надсилати.
- 2026-11-29 — `npm run desk -- sync`: taxi і garage24 збережено; /health `{"taxi":true,"garage24":true}`. Наживо SaaS:
  /start → «Hello! This is Garage24 support… add your fleet name…», повідомлення → тема в «Garage24 · Оператори
  підтримки», «Passed it to support». Два столи в одному сервісі працюють.
- 2026-11-29 — SaaS-бот оформлено в BotFather: «Garage24 · Підтримка», опис (uk+en), «Про бота» (g24.com.ua),
  аватар — логотип G24 (kmp AppIcon). Група «Garage24 · Оператори підтримки»: аватар G24, опис-правила. Чернетку з
  токеном у полі BotFather стерто.
- Кореневий README: support-desk у «Репозиторії», «Налаштування» (.env, desks.local.json) і «Логи» (/health).
- 2026-11-29 — ядро таксі: модуль src/support прибрано (код, тест, правила ESLint, .env.example, README); таблиця —
  міграція 20261129200000_drop_support_threads; `npm run check` 214 OK.
- SaaS-кабінет: «Підтримка в Telegram» (t.me/garage24saasBot) над «Вийти» — DesktopSidebar (звичайний і згорнутий),
  MobileNavigationMenu; uk/ru/en у i18n/navigation.ts; посилання — resources/js/config/support.js. «Гараж» — ні:
  водії пишуть своєму парку. Лендінг g24.com.ua — не зроблено (ліміт токенів).
- 2026-11-30 — лендінг g24.com.ua: на «Контакти» під заголовком — кнопка «Написати в Telegram» (t.me/garage24saasBot),
  uk/en/ru (lang/*.php contacts.hero.telegram); CSS перезібрано (`npm run build`, assets/css/style.css). Перевірено
  локально у браузері (en).
- 2026-11-30 — «Гараж» (kmp): у бічному меню «Підтримка Garage24» (t.me/garage24saasBot) лише в режимі персоналу
  (`activeMode != DRIVER`), після «Посібник водія»; uk/ru/en (`support_telegram_menu`). Власник: «водіям точно не
  треба». Збірка Android OK (`hands/kmp-build.log`). Вийде з наступною версією «Гаража» (запис у CHANGELOG — при релізі).
- 2026-11-30 — релізи: «Гараж» 2.0.40 (236) — Android PRODUCTION опубліковано, iOS — збірка й подача (фон);
  клієнт таксі 0.5.3 (19) — Play alpha, потім iOS submit (фон, після «Гаража»). 0.5.1 таксі і 2.0.39 «Гаража» вже в
  App Store (READY_FOR_SALE), блоків немає.
- Демо на емуляторі (Купертіно): картка «For now we only operate in Poltava» + «Try a demo ride» → смуга «Demo ride…
  Exit», подача визначилась. Пошук «Apple Park» — «Nothing found»: ядро слало Google `includedRegionCodes:['ua']`
  → для демо прибрано (`countryOnly`), тест; `npm run check` 214 OK. Потрібен деплой ядра. Емулятори двічі зависали.
- Боти парків: @DiDiDrive2Bot (є в BotFather акаунта «Garage 24») — опис, «Про бота», аватар-логотип DiDi Drive
  (зі сторінки парку). @didi_drive_bot — в іншому акаунті Telegram, звідси недоступний. Імена не змінював (питання
  власнику). Помилково надіслав «/setdescription» у General групи Garage24 — видалено.
- 2026-11-30 — «Гараж» 2.0.40: Android production + iOS на рев'ю Apple (обидва EXIT 0). Таксі 0.5.3: Play alpha;
  iOS — у черзі (фон).
- Аватари ботів парків: стиль погоджено — «половинки»: ліворуч Garage24 (біле), праворуч логотип парку на його
  фоні, скісний розділ, БЕЗ робота (власник: «просто 2 аватара половинки… це ж аватар»). Скрипт —
  `bot-avatars/park-bot-avatar.py <логотип парку> <вихід.png>` (Pillow); DiDi Drive — `bot-avatars/didi-drive-bot.png`,
  стоїть на @DiDiDrive2Bot. Логотип парку — зі сторінки парку app.g24.com.ua/p/<код>.
- 2026-11-30 — таксі 0.5.3 (19): iOS залито й подано на рев'ю (див. hands/taxi-053-ios.log).
- 2026-11-30 — реєстр сповіщень клієнта таксі (власник: «щоби всі були описані в одному модулі як реєстр»): domain/notifications/NotificationRegistry.kt (стан замовлення з ядра + поради + відгук тестувальника, розклад TipSchedule), TipPlanner бере звідти; docs/notifications.md — «коли що вилазить». Збірка й тести OK. Мапу сайту власник забракував («потім повернемося»).
