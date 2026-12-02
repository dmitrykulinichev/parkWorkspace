# Руки
- 2026-11-25 core: npm install → hands/npm-install.log; check з docker → hands/core-check-1/2.log (arm64, потім TS5107 → виправлено, ESM)
- 2026-11-25 brew install postgresql@18 postgis → hands/brew-install.log; core check → hands/core-check-3.log (ок)
- 2026-11-25 admin npm install → hands/npm-install-admin.log; check → hands/core-check-4.log
- 2026-11-25 lint/format → hands/prettier-1.log, eslint-1.log; check → hands/core-check-5.log (ок)
- 2026-11-25 prisma migrate dev client_auth → hands/prisma-migrate-01.log; check → hands/core-check-6.log (ок)
- 2026-11-25 4.1b тести → hands/test-b-1/2.log (виправлено: exclude health, IpThrottled, порядок imports у тестовому застосунку); check → hands/core-check-7.log (ок)
- 2026-11-25 4.1c check → hands/core-check-8.log (ок, 14 тестів)
- 2026-11-25 4.1d check → hands/core-check-9.log (ок, 26 тестів)
- 2026-11-25 swagger check → hands/core-check-10.log (ок, 28 тестів)
- 2026-11-26 4.1e check → hands/core-check-11.log (ок, 33 тести)

- 2026-11-26 compare.mjs (Laravel :8010 vs ядро :3100, 40 запитів без входу) → 40/40 збіг → `hands/compare-01.log`
- 2026-11-26 ліміт auth/phone, 35 запитів на кожен сервер → обидва 429, Retry-After, «Too Many Attempts.» → `hands/compare-02-ratelimit.log`

- 2026-11-26 tinker: правила перевірки PUT saved-places на крайніх значеннях → як працює `numeric|between` → `hands/places-laravel-validation.log`
- 2026-11-26 prisma migrate dev --name saved_places → таблиця `taxi_client_places` → `hands/prisma-migrate-02.log`
- 2026-11-26 npm run check (ядро) → зелено, 38 тестів → `hands/core-check-12.log`
- 2026-11-26 seed-compare-client.sh + compare.mjs (без токена і з токеном) → 58/58 збіг → `hands/compare-03.log`

- 2026-11-26 tinker: перевірка autocomplete (uuid, min, required_with) uk/ru/en → тексти → `hands/places-search-laravel-validation.log`
- 2026-11-26 prisma migrate dev --name place_search → `taxi_parks`, `taxi_park_cities`, `taxi_cache` → `hands/prisma-migrate-03.log`
- 2026-11-26 npm run check (ядро) → зелено, 53 тести → `hands/core-check-13.log`
- 2026-11-26 seed-compare-client.sh (+ парк 15 «Київ») + compare.mjs → 75/75 збіг → `hands/compare-04.log`

- 2026-11-26 tinker: правила з крапкою для quote (from/to) → особливості Laravel → `hands/quote-laravel-validation.log`
- 2026-11-26 npm run check (ядро) → зелено, 69 тестів → `hands/core-check-15.log`
- 2026-11-26 compare.mjs (+ quote) → 86/86 збіг → `hands/compare-05.log`

- 2026-11-26 npm run check після прибирання ринкової заготовки → зелено, 66 тестів → `hands/core-check-16.log`

- 2026-11-26 prisma migrate dev --name orders → 4 таблиці → `hands/prisma-migrate-04.log`; npm run check → 69 тестів → `hands/core-check-17.log`
- 2026-11-26 npm run check після 4.5b/c → 71 тест → `hands/core-check-18.log`, `hands/core-check-19.log`
- 2026-11-26 npm run check після 4.5d/e → 80 тестів → `hands/core-check-20.log`
- 2026-11-26 npm run check → 87 тестів → `hands/core-check-21.log`; compare.mjs (+ orders) → 98/98 → `hands/compare-06.log`
- 2026-11-26 npm run check → 91 тест → `hands/core-check-22.log`; compare.mjs → 98/98 → `hands/compare-07.log`
- 2026-11-26 підсумок 4.5: core check → 91 (`hands/core-check-23.log`), старий сервіс → 20 (`hands/realtime-root-tests-2.log`)
- 2026-11-26 4.6: npm run check → 106 тестів → `hands/core-check-25.log`; compare.mjs (+ водій) → 108/108 → `hands/compare-08.log`
- 2026-11-26 4.7: tinker правила оцінки → `hands/rating-laravel-validation.log`; check → 108 → `hands/core-check-27.log`; compare → 115/115 → `hands/compare-09.log`
- 2026-11-26 4.8: npm run check → 114 → `hands/core-check-28.log`
- 2026-11-26 4.9: tinker правила відгуків → `hands/feedback-laravel-validation.log`; check → 119 → `hands/core-check-29.log`; compare → 124/124 → `hands/compare-10.log`
- 2026-11-26 4.10a: міграція providers_parks (вручну) → `hands/prisma-migrate-06.log`; check → 120 → `hands/core-check-31.log`; compare → 124/124 → `hands/compare-11.log`
- 2026-11-26 4.11a: migrate admins → `hands/prisma-migrate-07.log`; npm i @fastify/cookie@11.1.5 → `hands/npm-cookie.log`;
  check → завис (quote beforeEach 267 с) → `hands/core-check-32.log`; повтор → 126 за 24 с → `hands/core-check-33.log`.
  Нагляд за блокуваннями: `select pid, left(query,60), pg_blocking_pids(pid) from pg_stat_activity where datname='taxi_test' and wait_event_type='Lock'`.
- 2026-11-26 4.11b: check → 132 → `hands/core-check-34.log`
- 2026-11-26 4.11c: check → 138 → `hands/core-check-35.log`
- 2026-11-26 4.11 d, e: npm (UI, React dedupe) → `hands/npm-admin-ui.log`, `hands/npm-react-dedupe.log`; check → 138 + збірка → `hands/core-check-37.log`
- 2026-11-26 4.12: check → 138 → `hands/core-check-38.log`; шляхи Swagger → `hands/swagger-paths-after-12.txt`; дерево → `hands/core-tree-12.txt`; compare → 124/124 → `hands/compare-12.log`
- 2026-11-26 10 c: check → 143 → `hands/core-check-39.log`
- 2026-11-26 4.13 a–c: migrate drivers_vehicles (вручну) → `hands/prisma-migrate-08.log`; check → 146 → `hands/core-check-41.log`
- 2026-11-26 4.13 d, e: npm pg-boss → `hands/npm-pgboss.log`; check → 148 → `hands/core-check-43.log`
- 2026-11-26 4.13 f, g: check → 150 + збірка → `hands/core-check-46.log`; наживо — бот-парк, черга (kill -9)
- 2026-11-26 Chrome: консоль Google Cloud (g24-taxi) → новий ключ для розробки (3 API, IP 176.36.178.175); перевірка reverse/autocomplete/quote наживо → працює
- 2026-11-26 емулятор: збірка → `hands/taxi-app-build-core.log`; емулятор → `hands/emulator-core.log`; знімки — scratchpad (s1–s14)
- 2026-11-26 Chrome: новий ключ сервісного акаунта g24-taxi (6b16ab81f0b1), перший (735b90ee43af) — зайвий; емулятор — push і оцінка через ядро ✓ (знімки s15–s18)
- 2026-11-26 check-49: 153 тести ✓; браузер: /admin/orders, /admin/orders/1 ✓ (після виправлень)
- 2026-11-27 емулятор: реальний час ✓ (r16–r17), /health connections=1; check-53: 164 тести ✓
- 2026-11-27 taxiMobile: :shared:testDebugUnitTest 7/7 ✓, compileKotlinIosSimulatorArm64 ✓; емулятор t1–t4 (тайм-аут)
- 2026-11-28 emulator «Гараж»: вхід Петренко, на лінію, замовлення 6 (клієнт 17, не тестувальник) прийнято/довезено/оплачено → completed, cash, 5★
- 2026-11-28 vitest ядро → 184 OK → `hands/core-check-65.log`; ядро перезібрано й перезапущено (dist, порт 3100)
- 2026-11-28 kmp TaxiAccessTest + усі тести (40 OK) + assembleDebug → `hands/kmp-check-persist.log`; installDebug з локальним SaaS → `hands/kmp-install-persist.log`; перезапуск: SaaS-запитів 1 → 1, ядро `tgd_` 10:20:59
- 2026-11-28 Chrome: прод адмінка — список парків (дубля garage24 немає), DiDiDrive: WAcA відкликано 20:49 ✓
- 2026-11-28 ядро check (+426) → 203 OK → `hands/core-check-84.log`
- 2026-11-28 taxiMobile тести + assembleDebug → `hands/taxi-mobile-050-check.log`, `…-tests.log` (9 OK); iOS compile → `…-ios.log`
- 2026-11-28 Google Play internal 0.5.0 (16) → `hands/taxi-mobile-050-play-internal.log` ✓; TestFlight → `hands/taxi-mobile-050-testflight.log`
- 2026-11-28 ядро check (+Лінія) → 205 OK → `hands/core-check-85.log`; Chrome: localhost:5180/admin/line ✓
- 2026-11-28 емулятори: Pixel2_API30 (cmdline-tools → `hands/sdk-android30.log`), збірки → `hands/emu-taxi-build.log`, `hands/emu-garage-build.log`; знімки — scratchpad (g1–g5, c1–c9); прод замовлення №1 (бот) ✓
- 2026-11-28 SaaS tests TaxiGarage 19 OK → `hands/saas-taxigarage-events.log`; ядро check 208 OK → `hands/core-check-87.log`
- 2026-11-28 Pixel 2: смуга кроків після виправлення — час 22:11 видно повністю, спінер рівно ✓ (тестове замовлення скасовано)
- 2026-11-28 Chrome: groups.google.com/g/g24app — нове обговорення 0.5.1 → «Повідомлення опубліковано» 23:01
