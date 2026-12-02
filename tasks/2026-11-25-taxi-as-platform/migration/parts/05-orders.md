# Частина 05 — Замовлення (клієнт) + межа з парками як інтерфейс

Переносимо як є. Контракт — `taxiMobile/docs/api.md`, «Замовлення». Статус маршрутів — `../inventory.md`.

## Правила власника для цієї частини (2026-11-26)

- «Усі міжсистемні залежності розв'язуватимемо після того, як запустимо базу.»
- «Додаток ще в закритому тестуванні» і «для нас не проблема напівфабрикат».

Тому: усе, що в Laravel іде в SaaS через `ParkGateway` (водії, їхні авто, push водіям), у ядрі — **інтерфейс
`ParkGateway` з реалізацією «не підключено»** (водіїв немає, push нікому). База працює: замовлення створюється,
шукає водія і через 7 хв стає `no_drivers`. Реалізацію межі робимо після запуску бази.

## Що робить Laravel (зібрано 2026-11-26)

Код: `app/Taxi/Orders/{OrderService, OrderErrors, DriverOrderHistory}.php`, `Dispatch/{DispatchService, PushOutbox}`,
`Enums/{OrderStatus, OfferStatus, PaymentMethod, CancelReason}`, `Http/Controllers/Client/OrderController.php`,
`Http/Resources/OrderResource.php`, `Push/*` (push клієнтам, свій Firebase-проєкт таксі), `Realtime/*` (сигнали
сервісу `taxiRealtime`), `Ratings/RatingService`, `Demo/*` (демо-водії тестувальників), тексти `lang/*/orders.php`.

**Таблиці** (з'єднання `taxi`, номери SaaS — без ключів, ADR 0001):
- `taxi_orders` — точки (адреса, lat/lng decimal(9,6), place_id), `comment`, маршрут і ціна з розрахунку,
  `status`, водій і авто на момент прийняття (знімок: імʼя, телефон, марка, модель, колір, номер), `cancelled_by`,
  `cancel_reason`, `payment_method`, `manual_trip_id`, `dispatch_snapshot` json, час кроків, `search_expires_at`;
- `taxi_order_offers` — пропозиція людині-водію (`user_id`, `driver_id`, `park_id`, `status`, `push_status`,
  `push_device`), одна на людину й замовлення;
- `taxi_order_ratings` — оцінки (клієнт → водій, водій → клієнт);
- `taxi_driver_presence` — реєстр «на лінії» (парк, водійський запис, авто, пристрій).

**Статуси:** `searching → accepted | cancelled | no_drivers`; `accepted → arrived | cancelled`;
`arrived → in_progress | cancelled`; `in_progress → completed`. Активні — перші чотири; у клієнта й водія
одночасно одне активне. Кожен перехід — транзакція з блокуванням рядка. Прострочений пошук закривається «ліниво»
перед читанням (`expireSearching`), без cron.

**Клієнт:** `POST /orders` (`quote_id`, `comment`; ціна лише з розрахунку; прострочений → `409 QUOTE_EXPIRED` з
новим розрахунком; активне вже є → `409 ACTIVE_ORDER_EXISTS` з ним), `GET /orders/active` (активне або щойно
завершене не клієнтом, 10 хв), `GET /orders/{id}`, `GET /orders` (сторінки по 20), `POST /orders/{id}/cancel`
(причина зі списку), `POST /orders/{id}/rating`.

**Що замовлення кличе назовні:** розсилку водіям (`DispatchService` → `ParkGateway`: `driversForOffer`,
`driverCard`, `notifyDrivers`, `pushToDevice`), push клієнту (`ClientNotifier`, FCM таксі), сигнали реального часу
(`RealtimeSignals` → Node), квиток позиції (`LocationTicket`), демо-водіїв (`Demo`).

## Підзадачі (порядок — пропозиція)

| # | Що | Стан |
|---|---|---|
| a | Таблиці `taxi_orders`, `taxi_order_offers`, `taxi_order_ratings`, `taxi_driver_presence`; статуси й переходи | готово 2026-11-26 |
| b | Інтерфейс `ParkGateway` (лише потрібні методи) + реалізація «не підключено» | готово 2026-11-26 |
| c | `RealtimeSignals`, `ClientNotifier` — інтерфейси без дії (реальний час і push — окремими частинами) | готово 2026-11-26 (+ `PushOutbox`) |
| d | `OrderService` (клієнт): створення, активне, одне, історія, скасування, лінивий таймаут, `hasActive`, `recentDestinations` | готово 2026-11-26 |
| e | `DispatchService.offer/closeOffers/notifyCancelledByClient` через інтерфейс (реєстр «на лінії» — таблиця таксі) | готово 2026-11-26 (без демо-водіїв) |
| f | Маршрути клієнта `POST/GET /orders…`, `cancel`; `OrderResource` (рейтинг, квиток позиції — поки null) | готово 2026-11-26 (оцінка — з частиною «оцінки») |
| g | Закриває хвости: 4.2d `recent` у «Моїх адресах», 4.1f `DELETE /me` | готово 2026-11-26 |
| h | Тести-відповідники клієнтських тестів замовлень; порівняння з Laravel | готово 2026-11-26 |

**Далі окремими частинами** (кожна — свій документ): оцінки; водій (на лінії, пропозиції, кроки поїздки, оплата,
історія); push клієнтам (FCM таксі); реальний час і таймери (злиття `taxiRealtime` у ядро, pg-boss); демо-водії;
адмінка й налаштування парку; **межа з парками (реалізація `ParkGateway`) — після запуску бази.**

## Рішення по ходу

- **a:** Prisma-моделі `TaxiOrder`, `TaxiOrderOffer`, `TaxiOrderRating`, `TaxiDriverPresence`, міграція `…_orders`
  (стан Laravel після всіх міграцій: `payment_method`, реєстр «на лінії», `push_status`/`push_device`,
  `dispatch_snapshot`; `search_expires_at` — nullable, як після `taxi_fix_timestamp_auto_update`). Номери з SaaS — Int
  без ключів. Статуси — `src/orders/order-status.ts` (`canBecome`, `ACTIVE_STATUSES`), тест переходів.

- **b:** `src/park/park-gateway.ts` — абстрактний `ParkGateway` лише з потрібними замовленням методами
  (`driversForOffer`, `driverCard`, `notifyDrivers`, `pushToDevice`) і типи `DriverRef`, `DriverCard`, `TaxiPush`;
  `NotConnectedParkGateway` (водіїв немає, push нікому — лише debug-лог); `ParkModule` (global). Справжня реалізація
  заміняє лише `useClass`. Решта методів Laravel (`authenticateDriver`, `parkDrivers`, `parkNames`, ринок, middleware
  адмінки) — з частинами, що їх кличуть.
- **c:** `src/push/push-outbox.ts` — черга push на запит (`AsyncLocalStorage`), надсилання після відповіді
  (`PushOutboxInterceptor`, глобальний: подія `finish` відповіді); поза запитом — `setImmediate`; збій одного не
  ламає решту. `ClientNotifier.orderChanged` і `RealtimeSignals.{order, client, driver, wakeAt}` — без дії (окремі
  частини). ESLint: параметри з `_` дозволено не використовувати.

- **d, e:** `src/orders/{order.service, order-errors, order.view, orders.module}.ts`, `src/dispatch/dispatch.service.ts`,
  `src/drivers/presence.service.ts` (лише `online`, `device`), `src/ratings/order-ratings.ts` (лише читання:
  `hasRated`, `driverRating`, `clientRating`), `src/location/location-ticket.ts` (як є, секрет `TAXI_LOCATION_SECRET`;
  немає — null). Тексти `orders.*` uk/ru/en.
- Блокування рядка — `SELECT … FOR UPDATE` у `prisma.$transaction` (клієнт — при створенні, замовлення — у
  переходах). `closeOffers` бере транзакцію переходу.
- **Демо-водії не перенесені** (окрема частина): у Laravel замовлення тестувальника (`is_tester`) йде лише ботам;
  у ядрі поки — як звичайне.
- Тести сервісу — `test/order-service.test.ts` (9; межа з парками підмінена: водій 7 з авто). Усього 80.

- **f:** `src/orders/orders.controller.ts` — `POST /client/orders` (201), `GET /orders/active`, `GET /orders`
  (`?page`, як пагінатор Laravel: не ціле ≥ 1 → 1), `GET /orders/{order}`, `POST /orders/{order}/cancel` (лише
  клієнтські причини); `{order}` — `:order(^\d+$)` (404 маршруту до токена, як `whereNumber`). Вигляд —
  `clientOrderView` (порядок полів як `OrderResource`). `POST /orders/{id}/rating` — з частиною «оцінки».
  Тести — `test/client-orders.test.ts` (7; усього 87). Порівняння з Laravel — 98/98 (`hands/compare-06.log`).

- **g:** `recent` — `OrderService.recentDestinations(client, 3)` у `SavedPlacesController`; `DELETE /client/me` —
  `AccountController` (активне замовлення → `409 ACTIVE_ORDER_EXISTS`; інакше `ClientAuthService.deleteAccount`:
  токени, «Мої адреси», телефон та імʼя стерто, `deleted_at`). Обидва маршрути — у новому `ClientAccountModule`
  (клієнти + замовлення), бо `OrdersModule` сам залежить від `ClientsModule`. Тести: нещодавні, адреси з акаунтом,
  видалення, 409 (усього 91). Порівняння — 98/98 (`hands/compare-07.log`; `DELETE /me` живим запитом не звіряли —
  видалив би порівняльного клієнта).

- **h (підсумок):** ядро — 91 тест, старий `taxiRealtime` — 20 (його `src/` не змінено), Swagger — 16 шляхів,
  порівняння з Laravel — 98/98 (`hands/core-check-23.log`, `hands/realtime-root-tests-2.log`). Нова змінна
  `TAXI_LOCATION_SECRET` — у `.env.example` і `environment.md`.

**Частину 05 завершено** (клієнтські замовлення). Свідомо не тут: оцінки, водій, push клієнтам, реальний час,
демо-водії (`plan.md`), реалізація `ParkGateway` — після запуску бази.

## Відкрито (до узгодження)
