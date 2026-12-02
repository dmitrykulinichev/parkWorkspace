# 4.1 Вхід і профіль клієнта — перенесення як є

Робочий документ частини: що робить Laravel зараз (джерело правди), підзадачі, рішення по ходу, перевірка.
**Доповнюється на кожному кроці.** Код Laravel: `app/park-react-spa/app/Taxi`; контракт — `taxiMobile/docs/api.md`
(«Загальне», «Помилки», «Вхід і профіль»).

## Що робить Laravel (зібрано 2026-11-25)

### Маршрути (`/api/taxi/v1/client`, група `taxi-api`)

| Метод | Шлях | Доступ | Що |
|---|---|---|---|
| POST | /auth/phone | без токена, `throttle:taxi-auth` (30/хв з IP) | вхід через Firebase ID-токен |
| POST | /auth/logout | токен клієнта | відкликати лише цей токен → `204` |
| GET | /me | токен | `{ client }` |
| PATCH | /me | токен | `name`: `present\|nullable\|string\|max:60`; trim, порожнє → `null` → `{ client }` |
| DELETE | /me | токен | є активне замовлення → `409 ACTIVE_ORDER_EXISTS`; інакше знеособити → `204` |
| PUT | /push-token | токен | `token` `required\|string\|max:255`, `platform` `required\|in:android,ios` → `204` |

Група `taxi-api`: JSON-відповіді завжди (`ForceJsonResponse`), мова (`SetTaxiLocale`), `throttle:taxi-ip` (600/хв з IP).

### Вхід — `POST /auth/phone` (`ClientAuthService::loginWithFirebase`)
- Тіло: `firebase_id_token` (`required|string`).
- Firebase-токен недійсний → `422` `{ message, errors: { firebase_id_token: [текст] } }`.
- Клієнт — `createOrFirst(['phone' => $phone])` (два одночасні входи не створять двох).
- Перед видачею — видалити **цього** клієнта токени, не використані понад 90 днів (`last_used_at < cutoff` або
  `last_used_at` null і `created_at < cutoff`).
- Токен: `Str::random(64)` (літери й цифри), у базі — `sha256` (hex, 64 символи).
- Лог `taxi`: `client login` (`client_id`, `is_new`).
- Відповідь `200`: `{ token, client: { id, phone, name }, is_new }`.

### Перевірка Firebase (`PhoneTokenVerifier::verifiedPhone`)
- `taxi.firebase_project_id` (`TAXI_FIREBASE_PROJECT_ID`, запасний `FIREBASE_PROJECT_ID`) не задано → лог critical,
  `503 AUTH_UNAVAILABLE`.
- Ключі Google: JWKS `https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com`,
  кеш 1 год, тайм-аут 5 с; не отримали → кеш скинути, `503 AUTH_UNAVAILABLE` (не «невірний код»).
- Підпис RS256, `exp/nbf/iat` із запасом 60 с на розбіжність годинників.
- `iss` = `https://securetoken.google.com/<project>` і `aud` = `<project>`, інакше «код недійсний».
- `sub` — непорожній рядок, інакше «код недійсний».
- `firebase.sign_in_provider` = `phone` і непорожній `phone_number`, інакше «телефон не підтверджено».
- Тексти (`taxi::auth`): `code_invalid`, `phone_not_verified`, `unavailable`.

### Автентифікація запитів (`AuthenticateTaxiClient` + `clientForToken`)
- `Authorization: Bearer <token>` → пошук за `sha256`; немає/порожній/невідомий → `401 { message: unauthenticated }`.
- Ліміт **за клієнтом** 120/хв — лише після перевірки токена (вигадані токени ліміт не чіпають) →
  `429 { message: too_many_requests }` + `Retry-After`.
- `last_used_at` оновлюється не частіше ніж раз на 60 с; у той самий момент — позначка активності дня
  (`taxi_client_activity`, `insertOrIgnore`, день — за `taxi.timezone`, типово Europe/Kyiv).
- Токен водія чи кабінету в `/client/*` → `401`; токен клієнта в маршрутах водія/кабінету → `401`.

### Профіль
- `client` = `{ id, phone, name }`.
- `PATCH /me` без поля `name` → `422` (`present`): порожній запит нічого не стирає.
- `PUT /push-token`: у транзакції — той самий `push_token` в інших входах → `null`; поточному входу —
  `push_token`, `push_platform`, `push_locale` (мова запиту).

### Видалення акаунта (`deleteAccount`)
- Транзакція: видалити токени клієнта; «Мої адреси» (`taxi_client_places`) — геть; `phone` і `name` → `null`;
  м'яке видалення (`deleted_at`). Наступний вхід з тим самим номером — новий клієнт. Лог `client deleted`.
- Перевірка активного замовлення — `OrderService::hasActive` (модуль замовлень).

### Мова (`SetTaxiLocale`)
- `X-Locale` (`uk`, `ru`, `en`; регіон відкидається: `uk-UA` → `uk`), інакше `uk`.
- Тексти `auth`: `unauthenticated`, `code_invalid`, `phone_not_verified`, `unavailable`, `too_many_requests`
  (`app/Taxi/lang/{uk,ru,en}/auth.php`).

### Помилки (контракт)
- Свої: `{ code, message, ...extra }` зі статусом (`TaxiException`).
- Перевірка полів: `422 { message, errors: { поле: [тексти] } }` — формат Laravel (`message` — перший текст,
  «(and N more errors)» — дописується Laravel; уточнити по ходу, що саме бачить застосунок).
- `401 { message }`, `429 { message }` + `Retry-After`.

### Таблиці
- `taxi_clients`: `id`, `phone` varchar(20) null unique, `name` varchar(60) null, `is_tester` bool default false,
  `created_at`, `updated_at`, `deleted_at`.
- `taxi_client_tokens`: `id`, `client_id` FK cascade, `token_hash` char(64) unique, `last_used_at` null,
  `push_token` varchar(255) null unique, `push_platform` varchar(10) null, `push_locale` varchar(5) null, timestamps.
- `taxi_client_activity`: (`client_id` FK cascade, `day` date) — PK, індекс `day`.
- `taxi_client_places` (для видалення акаунта): див. частину «Мої адреси».

### Фонова задача
- `taxi:prune-client-tokens` щодня о 04:10: видалити токени, не використані понад 90 днів (на проді без cron
  працює лише чистка при вході).

### Тести Laravel (переносимо відповідники)
- `ClientAuthTest`: first_login_creates_client · second_login_returns_same_client_with_new_token ·
  login_prunes_this_clients_stale_tokens · invalid_firebase_token_is_rejected · auth_unavailable_is_503_with_code ·
  patch_without_name_does_not_erase_it · rate_limit_is_per_client_after_authentication · me_requires_token ·
  messages_follow_x_locale · update_name · logout_revokes_only_this_token ·
  delete_account_anonymizes_and_next_login_is_new_client · driver_app_token_does_not_open_client_routes ·
  client_token_does_not_open_driver_app_or_cabinet.
- `PhoneTokenVerifierTest` (unit): valid_token_gives_phone · rejects_other_project · rejects_expired_or_garbage ·
  tolerates_clock_skew… · unavailable_keys_are_not_an_invalid_code · missing_project_id_is_unavailable ·
  rejects_non_phone_sign_in.
- `PruneClientTokensTest`: removes_only_long_unused_tokens.

## Підзадачі

| # | Що | Статус |
|---|---|---|
| a | Схема Prisma: `taxi_clients`, `taxi_client_tokens`, `taxi_client_activity` (як є), перша міграція | готово 2026-11-25 |
| b | Спільне для API: префікс `/api/taxi/v1`, мова `X-Locale`, тексти uk/ru/en, формат помилок (`{code,message}`, `422`, `401`, `429`), ліміт за IP | готово 2026-11-25 |
| c | Перевірка Firebase-токена (JWKS, кеш, запас 60 с, iss/aud/sub/provider/phone) + unit-тести | готово 2026-11-25 |
| d | Вхід і токени: `/auth/phone`, `/auth/logout`, охоронець токена клієнта (sha256, `last_used_at`, активність дня, ліміт за клієнтом), чистка старих токенів при вході (+ `GET /me` — потрібен тестам) | готово 2026-11-25 |
| e | Профіль: `PATCH /me`, `PUT /push-token` (`GET /me` — уже в d) | готово 2026-11-26 |
| f | `DELETE /me` — залежить від замовлень (`hasActive`) і «Моїх адрес»; робимо, коли є їхні таблиці | готово 2026-11-26 (05, g) |
| g | Перевірка відповідності: тести-відповідники Laravel; порівняння відповідей з Laravel на тих самих запитах | частково 2026-11-26: без входу 40/40 + ліміт; з токеном (me, PATCH me, push-token) — збіг (див. 02); лишився сам вхід — потрібен веб-ключ Firebase |

## Рішення по ходу

- **4.1a (2026-11-25).** Назви таблиць і колонок — як у Laravel (`snake_case` через `@map`), щоб перенесення даних
  було прямим. Поля моделей Prisma — `camelCase`.
  - `id` — `INT` з автоінкрементом (у Laravel `BIGINT UNSIGNED`): значення малі, а `BigInt` у JS не серіалізується
    в JSON без обхідних шляхів. При перенесенні даних id зберігаються, лічильники виставляються на максимум.
  - Час — `TIMESTAMPTZ(0)` (у Laravel `TIMESTAMP` в UTC): ті самі моменти, явний пояс.
  - Унікальний `phone` з `NULL` — як у MySQL: кілька видалених (`NULL`) не конфліктують.
  - Міграція `20261125210806_client_auth`; тести застосовують міграції до `taxi_test` перед запуском
    (`test/support/global-setup.ts`) і йдуть по одному файлу (спільна база).

- **4.1b (2026-11-25).** Джерело — код Laravel (`SetTaxiLocale`, `TaxiException`, `TaxiServiceProvider`,
  `lang/{uk,ru}/validation.php`, англійські тексти Laravel, `app/Http/Kernel.php`).
  - Префікс `api/taxi/v1`; `/health` — без префікса (Railway).
  - Мова — `X-Locale` → `uk|ru|en` (регіон відкидається), інакше `uk` (`src/i18n/translate.ts`); тексти —
    `src/i18n/messages.ts`, кожна частина дописує свої ключі.
  - Помилки — один фільтр (`src/common/api-exception.filter.ts`): `TaxiError` → `{ code, message, ...extra }`;
    `ValidationFailed` → `422 { message, errors }`, `message` — перший текст + «(and N more error(s))» англійською
    (у Laravel `uk.json` перекладу немає); `Unauthenticated` → `401 { message }`; ліміт за клієнтом
    (`TooManyRequests`) → `429` перекладений текст + `Retry-After`; ліміт за IP (`IpThrottled`) → `429
    { message: "Too Many Attempts." }` + `Retry-After` (як `ThrottleRequests`); невідоме → `500 { message:
    "Server Error" }`.
  - Перевірка полів — zod з текстами правил Laravel (`src/common/validation.ts`, `rules.*`); перед перевіркою —
    як `TrimStrings` + `ConvertEmptyStringsToNull`: рядки обрізаються, порожні → `null`. Назви полів —
    `attributes.<поле>` (uk: `name` → «ім'я»), інакше поле з пробілами замість `_`.
  - Ліміт за IP — `@fastify/rate-limit` 600/хв (налаштовується для тестів), `trustProxy` для Railway; межі
    маршрутів (вхід 30/хв) — у контролерах.
  - Тести: `test/api-basics.test.ts` (префікс, 422, мови, `{code,message}`, 404, 429 за IP) + `test/health.test.ts`;
    `test/support/app.ts` — застосунок як у `main.ts`.

- **4.1c (2026-11-25).** `src/firebase/` — `GoogleKeys` (JWKS Google, кеш 1 год, тайм-аут 5 с, збій — кеш
  скинуто) і `PhoneTokenVerifier` (бібліотека `jose`: RS256, `clockTolerance` 60 с). Відмінність бібліотек:
  `jose` не відхиляє `iat` з майбутнього, а `firebase/php-jwt` відхиляє — перевірку додано явно (той самий
  запас 60 с). Проєкт — `TAXI_FIREBASE_PROJECT_ID` (запасний `FIREBASE_PROJECT_ID`), локально `g24-taxi`.
  Тести — `test/phone-token-verifier.test.ts` (7, відповідники Laravel; «прострочений» — `exp` −120 с, бо межа
  ±60 с у бібліотек може різнитись на секунду).

- **4.1d (2026-11-25).** `src/clients/`: `ClientAuthService` (вхід, `createOrFirst` через унікальний `phone` +
  P2002, чистка токенів 90 днів, токен — 64 символи `[A-Za-z0-9]` з `crypto.randomInt`, sha256), `ClientAuthGuard`
  (Bearer → клієнт; видалений → 401; `last_used_at` раз на 60 с + день активності; ліміт за клієнтом 120/хв у
  пам'яті процесу, як RateLimiter Laravel — одна копія сервера), `ClientActivity` (`ON CONFLICT DO NOTHING`, день за
  `TAXI_TIMEZONE`, типово Europe/Kyiv), `auth.controller.ts` (`POST /client/auth/phone` — ліміт 30/хв з IP через
  `@RouteConfig`, `POST /client/auth/logout`, `GET /client/me`). Firebase-помилка → `422` з полем
  `firebase_id_token` (як `ValidationException::withMessages`).
  - `GET /me` перенесено разом із d: тести Laravel перевіряють токен саме через нього.
  - Тести `test/client-auth.test.ts` (12) — відповідники `ClientAuthTest` + перевірка дня активності й видаленого
    клієнта; Firebase підмінено (`overrideProvider`), база чиститься перед кожним тестом (`resetDb`).

- **Swagger (2026-11-25).** Маршрути частини описані в `/docs` (схеми — із zod, `src/common/zod-api.ts`).
- **4.1e (2026-11-26).** `PATCH /client/me` — `name` `present|nullable|string|max:60`, обрізаний, порожній → `null`
  (як `trim(...) ?: null`); `PUT /client/push-token` — `token` `required|string|max:255`, `platform`
  `required|in:android,ios`, у транзакції: той самий `push_token` в інших входах → `null`, поточному — токен,
  платформа, мова з `X-Locale` (як `App::getLocale()`). Тести (5): ім'я й обрізання, `PATCH` без `name` → 422 без
  стирання, >60 → 422, push-токен переходить між входами, перевірка полів.

### g — порівняння з Laravel (2026-11-26)
- Скрипт `tools/compare.mjs` (той самий запит у Laravel :8010 і ядро :3100; порівнює статус і JSON без порядку ключів).
- Без входу: 401 (без токена, чужий токен) для me/PATCH me/push-token/logout, 422 входу (порожньо, пробіли,
  число, сміття, не JWT) × мови uk/ru/en/без заголовка — **40 із 40 збігаються** (`hands/compare-01.log`).
- Ліміт `auth/phone` 30/хв за IP: обидва — 429, `Retry-After`, «Too Many Attempts.» (`hands/compare-02-ratelimit.log`).
- Відмінності, що не впливають на клієнта: Laravel екранує кирилицю (`\u…`) — той самий JSON; локальний Laravel
  з APP_DEBUG додає trace до 429 (на продакшні його нема).
- Лишилось: порівняти успішний вхід, `GET/PATCH me`, push-token, logout зі справжнім Firebase-токеном (тестовий
  номер) — потрібен веб-ключ Firebase (`g24-taxi`).

## Відкрито (до узгодження)

- Чистка токенів за розкладом (04:10): переносимо як задачу pg-boss — у підзадачі d чи окремо з фоновими задачами?
- Логи (канал `taxi`): куди в ядрі — stdout (pino, як `taxiRealtime`) → Logtail?
