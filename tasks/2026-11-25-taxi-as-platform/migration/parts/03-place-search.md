# Частина 03 — Пошук адрес (підказки, місце, адреса за координатами)

Переносимо як є. Контракт — `taxiMobile/docs/api.md`, «Адреси». Статус маршрутів — `../inventory.md`.

## Що робить Laravel (зібрано 2026-11-26)

Код: `app/park-react-spa/app/Taxi/Http/Controllers/Client/PlaceController.php`, `app/Taxi/Geo/{PlaceService,
GeoProvider, GoogleGeoProvider, PlaceSuggestion, Coverage, ServiceArea, MapsUnavailable}.php`, моделі
`TaxiPark`, `TaxiParkCity`, тексти `app/Taxi/lang/*/geo.php`, тест `tests/Taxi/Feature/PlacesTest.php`.

**Маршрути** (усі з токеном клієнта; `autocomplete` і `reverse` — до `{placeId}`):

| Маршрут | Перевірка | Відповідь |
|---|---|---|
| `GET /client/places/autocomplete` | `q required\|string\|min:3\|max:200`, `session required\|uuid`, `lat`/`lng nullable\|numeric\|between` + `required_with` одне одного | `{ items: [{ place_id, title, subtitle }] }` |
| `GET /client/places/{placeId}` (`[A-Za-z0-9_-]{1,300}`, інакше 404 до токена) | `session required\|uuid` | `{ point: Point }`; немає — `404 { message: geo.place_not_found }` |
| `GET /client/places/reverse` | `lat`, `lng required\|numeric\|between` | `{ point: Point \| null }`; поза зоною — `422 { errors: { lat: [geo.outside_area] } }` без Google |

Помилка Google, немає ключа — `503 { code: MAPS_UNAVAILABLE, message: geo.unavailable }`. Мова Google — мова
`X-Locale`.

**`PlaceService`** (зона й кеш поверх постачальника):
- `autocomplete`: прямокутник навколо всіх міст парків, що приймають замовлення (`Coverage::searchBox`); міст
  немає → `[]` без Google. Підказки не кешуються.
- `place`: кеш `taxi:place:{locale}:{placeId}` 30 днів (зокрема «немає» = null — **не кешується**:
  `Cache::remember` з null не зберігає).
- `reverse`: поза зоною (`Coverage::contains` — у колі хоч одного міста) → 422. Координати округлюються до 4 знаків
  (~10 м) для запиту й кешу `taxi:reverse:{locale}:{lat},{lng}` 30 днів; кешується лише адреса, «нічого поруч» —
  як `''`. Відповідь — з точними координатами шпильки, `place_id: null`.

**`GoogleGeoProvider`** (ключ `TAXI_GOOGLE_MAPS_KEY`, таймаут 5 с, країна `ua`):
- підказки — Places API (New) `places:autocomplete` (`sessionToken`, `languageCode`, `includedRegionCodes`,
  `locationRestriction.rectangle`, `origin` якщо є lat/lng); беруться лише `placePrediction` з `placeId`;
  `title` = `structuredFormat.mainText` ‖ `text`, `subtitle` = `secondaryText` ‖ null;
- місце — `GET places/{id}` з `X-Goog-FieldMask: id,location,shortFormattedAddress,formattedAddress`; 404 чи без
  `location` → null; адреса — `shortFormattedAddress` ‖ `formattedAddress`;
- адреса за координатами — Geocoding API; `ZERO_RESULTS` → null; інший не-`OK` → 503; найкращий результат за типом
  (`street_address, premise, subpremise, route, establishment, point_of_interest`, інакше перший); коротка адреса
  — `route, street_number`, інакше перші дві частини `formatted_address`;
- `locality`, `route` — у цій частині не потрібні (налаштування парку, ціни).

**Зона обслуговування (`Coverage`):** міста (`taxi_park_cities`: `park_id`, `name`, `lat`/`lng` decimal(9,6),
`radius_km` decimal(6,2)) парків з `taxi_parks.accepts_orders = true`. Коло — гаверсинус, R = 6371 км;
прямокутник — описаний навколо кола.

## Підзадачі

| # | Що | Стан |
|---|---|---|
| a | Таблиці `taxi_parks`, `taxi_park_cities` (як є; тут лише читаються — пишуть налаштування парку пізніше) | готово 2026-11-26 |
| b | `Coverage`, `ServiceArea` | готово 2026-11-26 (лише `contains`, `searchBox`; парки поїздки — із замовленнями) |
| c | Кеш (30 днів) | готово 2026-11-26: таблиця `taxi_cache` |
| d | `GoogleGeoProvider` (autocomplete, place, reverse), `MapsUnavailable` | готово 2026-11-26 |
| e | `PlaceService` + маршрути + перевірка (uuid, min, required_with) + Swagger | готово 2026-11-26 |
| f | Тести-відповідники `PlacesTest` (Google підмінений) | готово 2026-11-26: 15 тестів, разом 53 |
| g | Порівняння з Laravel (локально, однакове місто в обох базах; без справжнього Google) | готово 2026-11-26: 75/75 збіг |

## Рішення по ходу

- **Код:** `core/apps/api/src/geo/` — `geo-provider.ts` (абстрактний `GeoProvider` + `MapsUnavailable`),
  `google-geo-provider.ts` (`fetch`, таймаут 5 с), `coverage.ts`, `service-area.ts`, `place.service.ts`,
  `places.controller.ts`, `geo.module.ts`; `src/cache/` — `CacheStore`. Міграція `…_place_search`
  (`taxi_parks`, `taxi_park_cities`, `taxi_cache`). Ключ — `TAXI_GOOGLE_MAPS_KEY` у `.env` (локально порожній → 503).
- **Кеш — таблиця Postgres `taxi_cache`** (ключ, JSON, `expires_at`) замість `Cache` Laravel: без Redis, переживає
  деплой. `remember` як у Laravel: `null` не зберігається (тому «місця немає» не кешується, а «поруч нічого» = `''`
  кешується). Прибирання прострочених — разом із розкладом (pg-boss), поки не робимо.
- **`park_id` — Int** (у MySQL `unsignedBigInteger`), як і решта id ядра.
- **`{placeId}`** — шлях з регулярним виразом Fastify `:placeId(^[A-Za-z0-9_-]{1,300}$)`: інше — 404 до токена.
- **Перевірка:** нові `rules.requiredStringBetween`, `requiredUuid` (як `Str::isUuid` Laravel 10),
  `nullableNumericBetween`; правила між полями — `withCrossRules(schema, requiredWith('lat','lng'), …)` (zod не
  запускає перевірку об'єкта, коли поле вже з помилкою, а Laravel перевіряє кожне правило). Помилки — у порядку полів
  схеми. Параметри запиту — `ValidQuery` (перевірка + кожен параметр у Swagger).
- **`{ message }` без коду** (404 місця) — `MessageError(status, key)` у фільтрі.
- Тести: Google — підмінений `fetch` (`vi.stubGlobal`), як `Http::fake`. Тексти перевірки звірені з tinker —
  `hands/places-search-laravel-validation.log`.

## Відкрито (до узгодження)

- **Зона — це налаштування парку в сервісі таксі** (власник, 2026-11-26): таблиці `taxi_parks`/`taxi_park_cities`
  тут лише читаються; пише їх частина «налаштування парку». Таксі й парки розділяємо: парк — окрема сутність
  сервісу таксі (підключається токеном парку), зараз `park_id` — номер із SaaS, переносимо як є.
  При реєстрації парку він зазначатиме локації, де працює; **передбачити ці та інші параметри** — у частині
  «налаштування парку» (`context.md` §22).

- **Ключ Google на Railway:** серверний ключ обмежений IP сервера, а в Railway вихідна IP не постійна. Вирішити
  перед переключенням (окремий ключ з іншим обмеженням / статична IP Railway).
