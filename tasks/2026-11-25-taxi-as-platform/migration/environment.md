# Оточення ядра

Базовий документ, **доповнюємо в процесі**; кроки погоджуємо з власником.

## Головна умова

`taxiRealtime` зараз працює на проді (Railway, `railway.json`: build `npm run build`, start `npm start`,
health `/health`). Налаштування оточення **не чіпає живий сервіс**: нинішній `src/` і його деплой лишаються як є,
поки ядро не буде готове до переключення.

## Локальне оточення розробки (уточнення власника 2026-11-25)

Працюємо в **WebStorm**. На Маку вже є: Docker 29, Node 24, npm 11, WebStorm; у репозиторії — `.idea/`.

План (до узгодження):
- **Postgres + PostGIS у Docker** — свій `docker-compose.yml` у цьому репозиторії (не в спільному стеку `park`),
  порт, що не конфліктує з MySQL суперпарку; окрема тестова база для тестів.
- **Node:** `.nvmrc` = 22 (як `engines` і Railway); локально працює й Node 24.
- **WebStorm:** спільні конфігурації запуску в репозиторії (`.run/*.run.xml`): «api: dev», «api: test», «admin: dev»,
  «db: up» (Docker), «prisma: migrate»; підключення до бази у вкладці Database; ESLint і Prettier — з конфігів
  репозиторію, щоб форматування було однакове.
- **Одна команда старту:** `npm run dev` (база + api з автоперезапуском).

**Ризик для живого сервісу:** якщо зробити корінь репозиторію монорепозиторієм (npm workspaces у кореневому
`package.json`), зміниться `npm install`/`npm run build` на Railway для нинішнього `taxiRealtime`. Пропозиція:
до переключення ядро живе в підпапці з власним `package.json` (напр. `core/apps/api`, `core/apps/admin`,
`core/packages/contract`), а корінь і `src/` не змінюються. Об'єднаємо, коли переключимо деплой.

## Пропозиція (до узгодження)

1. **Монорепозиторій поруч із нинішнім кодом:** npm workspaces; `apps/api` (NestJS + Fastify), `apps/admin`
   (React + Vite), `packages/contract`. Нинішній `src/` поки не переносимо.
2. **Локально:** Postgres (з PostGIS) у Docker; `.env` для `apps/api`; Prisma (схема, міграції); тести ядра
   проти тестової бази.
3. **Railway:** новий сервіс `api` з `apps/api` + Postgres у тому ж проєкті — коли буде що показати; нинішній
   сервіс не змінюється.
4. **Перевірки:** збірка, тести, лінтер — один скрипт (`npm run check`).

## Стан (2026-11-25)

Зроблено в `taxiRealtime/core/` (опис запуску — `core/README.md`):

| Що | Статус |
|---|---|
| Ізоляція: `core/` зі своїм `package.json`; корінь, `src/` і деплой `taxiRealtime` не змінено (корінь: tsc і 20 тестів ок) | готово |
| `apps/api` — NestJS 12.4.2 + Fastify, ESM, `/health` (сервер + база) | готово |
| База — Postgres 18.7 + PostGIS 3.7 з Homebrew (без Docker): `taxi`, `taxi_test`, роль `taxi` | готово |
| Prisma 7.10.1 (`prisma.config.ts`, адаптер pg), моделей ще немає | готово |
| Тести — vitest 5 + SWC, проти `taxi_test`; `npm run check` (типи, тести, збірка) | готово |
| `npm run dev` — міграції + сервер з автоперезапуском, `.env` через `--env-file` | готово |
| WebStorm: «core: dev», «core: admin», «core: all (api + admin)», «core: test», «core: check» (`.run/`) | готово |
| Форматування: Prettier 3.10 + ESLint 9 (typescript-eslint, react-hooks) + `.editorconfig`; `npm run check` перевіряє | готово |
| `apps/admin` — каркас React 19 + Vite 8, порт 5180, проксі `/health` → api; показує стан API | готово |
| Railway: сервіс + Postgres | — (коли буде що показати) |

Рішення по ходу:
- Docker не беремо (ресурси, офіційний образ PostGIS лише amd64) — нативний Postgres з Homebrew.
- Postgres 18, бо PostGIS з Homebrew зібраний під 18/19 (17 без PostGIS).
- Nest 12 — лише ESM, тож `"type": "module"`, `nodenext`, імпорти з `.js`, Prisma `moduleFormat = "esm"`.
- npm 11 питає дозвіл на install-скрипти: схвалено `@swc/core`, `prisma`, `@prisma/engines` (`allowScripts`).
- Кореневий `vitest.config.ts` обмежує тести живого сервісу папкою `test/`, щоб не чіпав `core/`.
- База в WebStorm (Database): `localhost:5432`, база `taxi`, користувач/пароль `taxi`/`taxi` — додати вручну.

## Змінні `.env` ядра (`core/apps/api/.env.example`, 2026-11-26)

| Змінна | Для чого | Локально |
|---|---|---|
| `PORT` | порт API | 3100 |
| `DATABASE_URL`, `DATABASE_URL_TEST` | Postgres (робоча й тестова бази) | `taxi`, `taxi_test` |
| `TAXI_FIREBASE_PROJECT_ID` | перевірка входу клієнта | `g24-taxi` |
| `TAXI_GOOGLE_MAPS_KEY` | адреси й маршрути (Google) | окремий ключ «Taxi Core — локально (Дмитро)» (проєкт `g24-taxi`; Geocoding, Places (New), Routes; IP Мака `176.36.178.175` і `212.26.142.19` (2026-11-27) — адреса динамічна; зміниться (403 від Google) — додати нову в консолі) |
| `TAXI_FCM_CREDENTIALS_FILE` | push клієнтам (ключ сервісного акаунта FCM таксі) | `/Users/dmytro/keys/park/g24-taxi-6b16ab81f0b1.json` (ключ `6b16ab81f0b1…` сервісного акаунта `firebase-adminsdk@g24-taxi`, створено 2026-11-26 для розробки; лежить у теці ключів власника, поза репозиторієм) |
| `TAXI_REALTIME` | WebSocket `/api/taxi/v1/ws` — стан застосунків наживо (`parts/15-realtime.md`) | порожньо (увімкнено); `off` — лише HTTP і push |
| `TAXI_LOCATION_SECRET` | квиток і WebSocket позиції авто `/api/taxi/v1/location` (ADR 0002) | випадковий локальний (у `.env`); порожньо → `location_ticket: null`, `/location` закривається `1013` |
| `TAXI_API_DOCS` | Swagger на продакшні (`1`) | не потрібна (не продакшн — увімкнено) |

**Застосунок клієнта на локальне ядро (емулятор)** — тимчасово в `taxiMobile/local.properties` (повертати після перевірки):
`taxi.api.url.android=http://10.0.2.2:3100`, `taxi.realtime.url=ws://10.0.2.2:3100/api/taxi/v1/ws` (позиція — та сама
адреса з `/location`). `GET /health` → `connections` — скільки застосунків тримають сокет.

## Railway (прод ядра, 2026-11-28)
| Змінна | Значення / де взяти |
|---|---|
| `NODE_ENV`, `PORT`, `TAXI_FIREBASE_PROJECT_ID` | `production`, `8080`, `g24-taxi` (задано) |
| `DATABASE_URL` | `postgresql://taxi:<пароль>@gps.g24.com.ua:5432/taxi?sslmode=no-verify`; пароль — `/etc/g24/secrets/taxi-db-password` на сервері трекерів (крок 19) |
| `TAXI_GOOGLE_MAPS_KEY` | ключ «Taxi Core — Railway (прод)» (проєкт `g24-taxi`, 2026-11-28): лише Geocoding, Places (New), Routes; без обмеження за IP (адреси Railway не постійні) |
| `TAXI_FCM_CREDENTIALS` | ключ сервісного акаунта `firebase-adminsdk@g24-taxi` у base64: `base64 -i ~/keys/park/g24-taxi-6b16ab81f0b1.json \| pbcopy` (JSON у змінній Railway ламається при вставленні) |
| `TAXI_LOCATION_SECRET` | поки порожньо (позицію авто веде старий сервіс) — задати при переключенні |
