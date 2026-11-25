# Uklon: окремий модуль інтеграції app/Integrations/Uklon

## Інвентаризація (23.11.2026)
- **З'єднувач (власне інтеграція):** клієнт API (`UklonApiService`, `Endpoints`, `UklonPayload`), кеш онлайн-даних
  (`UklonCachedClient`), налаштування парку (`parks.uklon_settings`), синхронізація замовлень / флоту / брендування
  (`UklonSyncService`, `UklonFleetService`, `UklonFleetAutoSync`, `UklonFleetSnapshot`, `SyncUklonOrdersJob`),
  автододавання водіїв і авто (`UklonAutoAdd*`, `UklonUnlinked*`, `UklonGoneReport`), демо (`Demo/*`), монітор схеми API
  (`Schema/*`), журнал запитів (`UklonApiLog`), пісочниця й діагностика (суперпарк), шар карти (`Map/UklonMapLayer`),
  10 команд, ~12 контролерів, 4 ресурси, 4 енуми, 2 події (`UklonOrdersSynced`, `UklonFleetSynced`), `config/uklon.php`,
  `routes/api/uklon.php`, архівне з'єднання БД `uklon`.
- **Дані Uklon** (окрема архівна БД `uklon`): `UklonOrder`, `UklonDriver`, `UklonVehicle`, `UklonBrandingBonus`,
  `UklonOnlineSnapshot`, `UklonSchemaVersion`.
- **Продукт на даних Uklon (гроші й звіти):** економіка парку/авто/водіїв (`ParkEconomicsService`, `FleetEconomicsService`,
  `VehicleEconomicsService`, `DriverEconomyCalculator`, `DriverSettlementsByMonth`), заробітки (`DriverEarningsController`,
  `VehicleEarningsController`, експорт), звітність (`ReportingService`, звіти-розсилки «Топ каси»), білінг
  (`SystemBilling`), дашборд, таксі (ціни від ринку — `Taxi/Park/LocalParkGateway`). ~60 файлів.

## Схема (пропозиція — чекає погодження)

```
app/Integrations/Uklon/          ← модуль: з'єднувач + дані Uklon
  UklonServiceProvider          (команди, розклад синків, події, маршрути модуля — як у Telegram)
  Api/        клієнт, кеш онлайн-даних, endpoints, payload
  Sync/       замовлення, флот, брендування, бекфіли; події UklonOrdersSynced / UklonFleetSynced
  AutoAdd/    автододавання, неприв'язані / зниклі
  Settings/   налаштування парку
  Demo/ Schema/ Map/
  Models/     UklonOrder, UklonDriver, UklonVehicle, …  (БД `uklon`)
  Reports/    звіти по даних Uklon (водій, авто, гроші — UklonIncome, *ReportService)
  Http/ Console/ routes/ config/
```

**Етап 1 — перенос без зміни поведінки** (як Telegram, етап 3): з'єднувач, моделі, звіти по даних Uklon — у модуль;
продукт поки звертається до класів модуля напряму. Перевірка: власна перевірка класів, список маршрутів до/після
ідентичний, повний набір тестів, у БД — імена класів (черга, журнали).

**Етап 2 — межа для продукту** (окремо, з подвійною перевіркою грошей): вузький контракт читання для економіки, звітів,
білінгу й таксі (замість прямих запитів до `UklonOrder`); розсилки, дашборд — через нього. Тут кожна зміна
перевіряється двічі: логіка + реальні числа до/після на тих самих періодах.

## Етапи
- [x] 1. Погодити: «переносимо без зміни поведінки і все; гарно ізолювати модуль без змін функціональності»; етап 2 (контракт читання) — колись пізніше
- [x] 2. Етап 1: 73 файли → app/Integrations/Uklon (Api, Sync, AutoAdd, Reports, Demo, Schema, Map, Models, Enums, Events, Jobs, Support, Http, Console), UklonServiceProvider (конфіг, команди, монітор схеми, шар карти), маршрути модуля (cabinet, dashboard, system, settings) + UklonSettingsController; тести → tests/Integrations/Uklon. Класи/маршрути (716)/команди (151) = базові лінії; тести 573 ✓
- [ ] 3. (відкладено користувачем) Етап 2: контракт читання для продукту, звірка чисел
- [ ] 4. Документація, викладка
