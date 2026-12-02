# support-desk — сервіс підтримки в Telegram для кількох продуктів

Мета (власник 29.11): бот підтримки, як у таксі, і для SaaS (Garage24, PHP) — не дублювати, а винести модуль
`taxiRealtime/core/apps/api/src/support` в окремий сервіс на кілька «столів» (бот + група операторів + тексти).
Хостинг — Railway; база — Postgres на сервері GPS (власник: «ми вже її і так використовуємо»; крок 21).

- [x] Крок сервера `gps-server/infra/setup/21-support-db.sh` (база й роль support, hostssl, reload)
- [x] Крок 21 на сервері (29.11, ок); [ ] пароль — у Railway
- [x] Репо `/Users/dmytro/Rep/park/support-desk` (origin github.com/dmitrykulinichev/supportDesk): NestJS + Fastify +
      Prisma, README, CLAUDE.md, .run; `npm run check` 11 OK
- [x] Масштабовано: столи й боти в базі (токени AES-256-GCM, `SUPPORT_SECRET_KEY`), CLI `npm run desk`, перечитування
      раз на хвилину (без деплою), advisory lock — одна тема при одночасних повідомленнях / кількох екземплярах
- [x] Railway: сервіс supportDesk (supportdesk-production-26c87968.up.railway.app), змінні, деплой
- [x] Переїзд таксі (вебхук → support-desk, перевірено) ; [ ] прибрати модуль з ядра: прибрати TAXI_SUPPORT_* з ядра (інакше ядро при перезапуску поверне вебхук собі) →
      `npm run desk -- add taxi …` → перевірка → модуль `src/support` з ядра прибрати (код, таблиця — окремою міграцією)
- [x] SaaS: @garage24saasBot, група -1006026836232, стіл garage24 — працює
- [ ] Перевірка наживо обох столів; документація (README проєкту, gps-server SERVER.md)

Поточний крок: власник — крок 21 на сервері, сервіс у Railway, змінні; потім переїзд таксі.
