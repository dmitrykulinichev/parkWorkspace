# Частина 06 — Водій (на лінії, пропозиції, поїздка, оплата, історія)

Переносимо як є. Контракт — `taxiMobile/docs/api.md`, «Водій». Статус маршрутів — `../inventory.md`.
Правило власника: міжсистемне — після запуску бази; напівфабрикат — не проблема (`05-orders.md`).

## Що робить Laravel (зібрано 2026-11-26)

Код: `app/Taxi/routes/driver.php`, `Http/Middleware/AuthenticateTaxiDriver.php`, `Park/DriverIdentity.php`,
`Drivers/PresenceService.php`, `Http/Controllers/Driver/{State, Presence, Offer, Order}Controller.php`,
`Orders/{OrderService (водійська частина), DriverOrderHistory}.php`, `Http/Resources/{DriverOrder, DriverHistoryOrder,
Offer}Resource.php`, тексти `lang/*/driver.php`, тест `tests/Taxi/Feature/OrderFlowTest.php`.

**Вхід водія** (`AuthenticateTaxiDriver`): звичайний токен застосунку водія (Sanctum SaaS) → `ParkGateway::
authenticateDriver(token, parkIds усіх taxi_parks)` → `DriverIdentity { userId, drivers: DriverRef[], inactive:
[{park, status}] }`. Немає — `401 {message}`; лише неактивні записи — `403 { code: TAXI_DRIVER_NOT_ACTIVE, message }`;
жодного запису в парку з таксі — `403 { message: not_in_taxi_park }`; ліміт 120/хв за людиною → 429; кожен запит —
`presence.seen` (не частіше 60 с).

**На лінії** (`GET/PUT /presence`, `{ online, online_since }`): на лінію — з поточним авто (менший номер парку серед
записів з авто; немає — `409 NO_VEHICLE`), пристрій (`push_token`, `platform`) — у реєстр; повторне не скидає час;
з лінії — не з активним замовленням (`409 ACTIVE_ORDER_EXISTS`). На лінії = `online_since` і запит за 12 год.

**Стан одним запитом** (`GET /state`): `online`, `online_since`, `order` (DriverOrder) і `offers` (лише коли на лінії й
без замовлення).

**Пропозиції:** `GET /offers`; `POST /offers/{id}/accept` — перший виграє (`ORDER_TAKEN`, `OFFER_CLOSED`,
`DRIVER_BUSY`, `NO_VEHICLE` — 409), знімок водія й авто з `ParkGateway::driverCard`, решта пропозицій закриваються,
push клієнту; повтор після обриву — те саме замовлення. `decline` → 204.

**Поїздка:** `POST /orders/{id}/arrived|start|complete|cancel` (причини водія), повтор — не помилка; push клієнту.
`POST /orders/{id}/payment` (`cash|card|terminal`) — лише своє завершене, змінити можна.

**Історія:** `GET /orders` (`?result=completed|cancelled`, по 20), `GET /orders/{id}` (будь-яке своє, і активне),
`GET /orders/summary?days=1..31` (виконані, скасовані водієм/клієнтом, зароблено), `GET /orders/options` (словники
мовою застосунку). `POST /orders/{id}/rating` — з частиною «оцінки».

## Підзадачі

| # | Що | Стан |
|---|---|---|
| a | `ParkGateway.authenticateDriver` + `DriverIdentity`; `DriverAuthGuard` (401/403/429, `seen`); «не підключено» → 401 | готово 2026-11-26 |
| b | `PresenceService` повністю + `GET/PUT /presence` | готово 2026-11-26 |
| c | `OrderService` водія: пропозиції, прийняти/відхилити, активне, кроки поїздки, оплата | готово 2026-11-26 |
| d | Маршрути `/state`, `/offers…`, `/orders/active`, кроки, `cancel`, `payment`; вигляди `DriverOrder`, `Offer` | готово 2026-11-26 |
| e | Історія: `/orders`, `/orders/{id}`, `/summary`, `/options` + тексти | готово 2026-11-26 |
| f | Тести-відповідники `OrderFlowTest` (водійські; межа з парками підмінена); порівняння з Laravel (лише 401 — вхід водія через SaaS) | готово 2026-11-26 |

## Рішення по ходу

- **a:** `ParkGateway.authenticateDriver` + `DriverIdentity` (`canDrive`, `isInactiveInTaxiPark`); «не підключено» →
  null → 401. `src/drivers/driver-auth.guard.ts` — `DriverAuthGuard` (401; `403 TAXI_DRIVER_NOT_ACTIVE` з
  підстановками `:park`, `:status` — `TaxiError` отримав `params`; `403 {message}` без парку з таксі; 120/хв за
  людиною; `presence.seen`), `CurrentDriver`.
- **b:** `PresenceService` повністю (`isOnline`, `onlineSince`, `goOnline`, `goOffline`, `seen`, `online`, `device`).
- **c:** у `OrderService` — `offersForDriver`, `accept` (знімок із `driverCard`, решта пропозицій — `closeOffers`),
  `decline`, `activeForDriver`, `driverTransition`, `setPaymentMethod`, `withClient`.
- **d, e:** `src/drivers/driver.controller.ts` (усі маршрути водія, крім `rating`), `src/drivers/drivers.module.ts`;
  вигляди `src/orders/driver-order.view.ts` (`DriverOrder`, `Offer`, історія); `src/orders/driver-order-history.ts`
  (сторінки, одне, підсумок — SQL `FILTER`, словники мовою `X-Locale`). Нові правила перевірки: `requiredBoolean`
  (як Laravel 10: лише true/false/1/0/"1"/"0"), `nullableIn`, `nullableIntegerBetween` (як `FILTER_VALIDATE_INT`).
  Swagger — схема доступу `driver`.
- **f:** `test/support/fake-park-gateway.ts` (як `FakeParkGateway`, токен `driver-<id>`), `test/driver-flow.test.ts`
  — 15 тестів, відповідники водійських сценаріїв `OrderFlowTest` + вхід + історія; усього 106 (`hands/core-check-25.log`).
  Порівняння з Laravel — 108/108; водія — лише відмови й 404 (вхід через SaaS) (`hands/compare-08.log`).

**Частину 06 завершено.** Оцінка (`POST /orders/{id}/rating`) — `07-ratings.md`.

## Відкрито (до узгодження)

- Токени водія в платформі (зараз — Sanctum SaaS через межу): вирішимо з реалізацією межі після запуску бази
  (`context.md` §19, два рівні токенів).
