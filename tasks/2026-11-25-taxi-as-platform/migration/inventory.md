# Що переносимо (як є)

Базовий перелік із коду Laravel (`app/Taxi/routes/*.php`, 2026-11-25). **Доповнюємо в процесі**: поведінку,
помилки, крайні випадки — під час перенесення кожної частини.

## Клієнтський API — `/api/taxi/v1/client` (контракт: `taxiMobile/docs/api.md`)

| Метод | Шлях | Статус |
|---|---|---|
| POST | /auth/phone | перенесено 2026-11-26, `parts/01-client-auth.md` |
| POST | /auth/logout | перенесено 2026-11-26 |
| GET · PATCH · DELETE | /me | перенесено 2026-11-26 (`parts/01-client-auth.md`, DELETE — `parts/05-orders.md` g) |
| PUT | /push-token | перенесено 2026-11-26 |
| GET | /places/autocomplete · /places/reverse · /places/{placeId} | перенесено 2026-11-26, `parts/03-place-search.md` |
| GET · PUT · DELETE | /saved-places · /saved-places/{kind} | перенесено 2026-11-26, `parts/02-saved-places.md` (`recent` — `parts/05-orders.md` g) |
| POST | /quote | перенесено 2026-11-26 без ринкового тарифу, `parts/04-quote.md` |
| POST · GET | /orders | перенесено 2026-11-26, `parts/05-orders.md` |
| GET | /orders/active · /orders/{order} | перенесено 2026-11-26 |
| POST | /orders/{order}/cancel · /orders/{order}/rating | перенесено 2026-11-26 (rating — `parts/07-ratings.md`) |
| POST | /feedback | перенесено 2026-11-26, `parts/09-feedback.md` |

## API водія — `/api/taxi/v1/driver`

| Метод | Шлях | Статус |
|---|---|---|
| GET | /state | перенесено 2026-11-26, `parts/06-driver.md` |
| GET · PUT | /presence | перенесено 2026-11-26, `parts/06-driver.md` |
| GET | /offers | перенесено 2026-11-26, `parts/06-driver.md` |
| POST | /offers/{offer}/accept · /offers/{offer}/decline | перенесено 2026-11-26, `parts/06-driver.md` |
| GET | /orders · /orders/active · /orders/summary · /orders/options · /orders/{order} | перенесено 2026-11-26, `parts/06-driver.md` |
| POST | /orders/{order}/arrived · /start · /complete · /cancel · /rating · /payment | перенесено 2026-11-26, `parts/06-driver.md` (rating — `parts/07-ratings.md`) |

## Налаштування парку — `/api/taxi/v1/park`

| Метод | Шлях | Статус |
|---|---|---|
| GET · PUT | /settings | — |
| GET | /cities/lookup | — |
| POST · PATCH · DELETE | /cities · /cities/{city} | — |

## Адмін-API — `/api/taxi/v1/admin`

| Метод | Шлях | Статус |
|---|---|---|
| GET | /pricing | — |
| GET | /orders/options · /orders · /orders/{order} | — |
| GET · PATCH | /clients · /clients/daily · /clients/{client} | — |
| GET | /demo-drivers | — |
| GET | /feedback | — |

## Реальний час (зараз Laravel ↔ `taxiRealtime`)

| Що | Зараз | Статус |
|---|---|---|
| POST /realtime/identify · /tick · /timers | Laravel, підпис `RealtimeSignature` | — |
| WebSocket клієнта й водія, позиція авто | `taxiRealtime` (ADR 0001, 0002) | — |

## Фонові задачі й таймери

| Що | Зараз | Статус |
|---|---|---|
| Таймаут пошуку водія | `wakeAt` у `taxiRealtime` → `/realtime/tick` | — |
| Кроки демо-водіїв | `DemoDriving` через `/tick` і при читанні (`advanceDue`) | — |
| Ринковий тариф | перерахунок після синхронізації Uklon (`onMarketDataUpdated`) | — |
| Чистка токенів клієнтів | `PruneClientTokens` (команда) | — |
| Push водіям | `PushOutbox` | — |

## Сторінки адмінки (вебкабінет суперпарку, `resources/js/taxi/pages`)

| Сторінка | Де | Статус |
|---|---|---|
| Замовлення | `/taxi/orders` — `TaxiOrders.jsx` | — |
| Клієнти | `/taxi/clients` — `TaxiClients.jsx` | — |
| Відгуки | `/taxi/feedback` — `TaxiFeedback.jsx` | — |
| Ціни | `/taxi/pricing` — `TaxiPricing.jsx` | — |
| Таксі в кабінеті парку | `/taxi-app` — `ParkTaxiApp.jsx` (налаштування парку) | — |
