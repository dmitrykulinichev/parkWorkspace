# Частина 04 — Ціна поїздки (розрахунок, тарифи) — без Uklon

Переносимо як є, **без залежності від Uklon** (рішення власника 2026-11-26: «переносив модуль ціноутворення без
залежності від уклона для початку»). Контракт — `taxiMobile/docs/api.md`, «Ціна».

## Що робить Laravel (зібрано 2026-11-26)

Код: `app/Taxi/Pricing/{PricingService, FareCalculator, Tariff, Quote, MarketTariffService, PricingOverview}.php`,
`Geo/{Route, Coverage::parksFor}`, `GoogleGeoProvider::route`, `Http/Controllers/Client/QuoteController.php`,
тести `tests/Taxi/Feature/QuoteTest.php`, `tests/Taxi/Unit/FareCalculatorTest.php`.

**`POST /client/quote`** (токен клієнта): `{ from: {lat, lng, address?, place_id?}, to: {…} }` →
`200 { quote: { id, distance_m, duration_s, price, route_polyline, expires_at } }`.

Перевірка — правила з крапкою (`from required|array`, `from.lat required|numeric|between`, `from.address
nullable|string|max:255`, `from.place_id nullable|string|max:300`; так само `to`). Особливості Laravel (tinker —
`hands/quote-laravel-validation.log`): `from` немає / null / `{}` / `[]` → `from` обов'язкове **і** `from.lat`,
`from.lng` обов'язкові; `from: "abc"` → «має бути масивом» + обов'язкові діти; назви полів — `from.lat`,
`from.place id`. Зайві поля відкидаються.

**`PricingService::quote`:**
1. Обидві точки в зоні (`Coverage::contains`), інакше `422 { from|to: geo.outside_area }` без Google; обидві в
   зонах, але жоден парк не має обох (`parksFor`) → `422 { to: outside_area }`.
2. Маршрут — Google Routes API (`DRIVE`, `TRAFFIC_UNAWARE`, поля `distanceMeters,duration,polyline`), координати
   округлені до 4 знаків, кеш `taxi:route:…` 5 хв (зокрема «проїзду немає» = `[]` — не кешується, бо порожній масив).
   Немає маршруту → `422 { to: geo.no_route }`. Збій → `503 MAPS_UNAVAILABLE`.
3. Тариф: свіжий ринковий (`MarketTariffService::current`, ≤ 6 год) мінус 5 % без хвилин; інакше — середнє
   тарифів парків поїздки (`TaxiPark` base/per_km/per_minute/minimum, кожна складова окремо).
4. Ціна (`FareCalculator`): `round(max(minimum, base + км × per_km + хв × per_minute))`.
5. Розрахунок — `uuid`, діє 10 хв (`expires_at`), зберігається 1 год у кеші `taxi:quote:{id}` (з `client_id`,
   `from`, `to` з адресами) — замовлення бере ціну звідти (`find(id, clientId)`; чужий — null).

**Ринковий тариф (Uklon):** `MarketTariffService::recalculate` — пряма за поїздками ринку з SaaS
(`ParkGateway::marketTrips`) після кожної синхронізації Uklon; таблиця `taxi_market_tariffs` (історія).
`PricingOverview` — сторінка цін в адмінці.

## Що переносимо / що ні

- **Так:** `POST /client/quote`, `FareCalculator`, `Tariff` (average, market), `Quote` і його збереження,
  `PricingService`, маршрут Google (`GeoProvider.route`, `Route`), `Coverage.parksFor`.
- **Ринковий тариф — лише місце під джерело** (`MarketTariffSource.current()`), поки завжди «немає» → діє тариф
  парків (так само Laravel поводиться, коли ринковий застарів). Без `taxi_market_tariffs`, без перерахунку.
- **Ні (пізніше):** звідки брати ринкові ціни (зворотний канал даних із SaaS — `context.md`), `PricingOverview` —
  з адмінкою.

**Наслідок:** до підключення ринкового джерела ядро рахує за тарифами парків, а прод зараз — від ринку. Закрити
до переключення.

## Підзадачі

| # | Що | Стан |
|---|---|---|
| a | `FareCalculator`, `Tariff` (+ тест-відповідник `FareCalculatorTest`) | готово 2026-11-26 |
| b | `Route`, `GeoProvider.route` (Google Routes), `Coverage.parksAt/parksFor` | готово 2026-11-26 |
| c | ~~`MarketTariffSource`~~ — прибрано за рішенням власника (базовий модуль без коригувань) | — |
| d | `PricingService` (quote, find), збереження розрахунку | готово 2026-11-26 |
| e | `POST /client/quote` — перевірка з крапкою як у Laravel, Swagger | готово 2026-11-26 |
| f | Тести-відповідники `QuoteTest` (ринковий — через підміну джерела) | готово 2026-11-26: 13 + 3, разом 69 |
| g | Порівняння з Laravel (локально, без Google) | готово 2026-11-26: 86/86 збіг |

## Рішення по ходу

- **Код:** `core/apps/api/src/pricing/` — `fare-calculator.ts` (`fare`), `tariff.ts` (`parkTariff`, `averageTariff`,
  `marketTariff`, знижка 5 %), `market-tariff-source.ts`, `quote.ts`, `pricing.service.ts`, `quote.controller.ts`,
  `pricing.module.ts`; `src/geo/route.ts`, `GoogleGeoProvider.route`, `Coverage.parksAt/parksFor`;
  `src/common/php.ts` (`phpRound` як `round()` PHP, `iso8601` як Carbon у UTC).
- **Основний модуль ціни самодостатній** (власник): тарифи парків + формула + маршрут. **Ринкове коригування** —
  окремо, через `MarketTariffSource`; «матиме багато додаткових джерел і це буде потім» (як Uklon — навіть погода в
  місцевості); модуль-«шпигун» ринкових тарифів — «в самому кінці». Розрахунок від джерел не залежить.
- **Розрахунок і маршрут — у `taxi_cache`** (`put`/`get` додано до `CacheStore`), як `Cache` у Laravel; «проїзду
  немає» не кешується.
- **`expires_at`** — без мілісекунд, `+00:00` (Laravel: UTC, `toIso8601String`).
- **Правила з крапкою:** `withDotRules(schema, ['from','to'])` розкладає запит на плоскі ключі (`from`, `from.lat`…),
  кожен перевіряється окремо, як у Laravel; `unflatten` — назад; `rules.requiredArray()`.
- Тести: ринковий тариф — підміна `MarketTariffSource` (у Laravel — рядок `taxi_market_tariffs`); тест «застарілий
  ринковий → тариф парку» став «ринкового немає → тариф парку» (свіжість — справа джерела).

## Відкрито (до узгодження)

- Джерела ринкового коригування (зворотний канал із SaaS, «шпигун» тарифів, погода…) — потім, наприкінці.
  До переключення вирішити: чи йти на прод з тарифами парків, чи спершу дати ринкове джерело (прод зараз — від ринку).

### Уточнення власника (2026-11-26, після перенесення)

«Рахуємо базовим модулем без залежностей зовні та коригувань». Тому **`MarketTariffSource` і `marketTariff`
прибрано** — у ядрі ціна лише за тарифами парків; тести з ринковим тарифом прибрано (66 тестів, `hands/core-check-16.log`).
Питання «йти на прод з тарифами парків?» закрите: так. Ринкове коригування — окремою роботою наприкінці (`context.md` §23).
