# Taxi Garage у кабінеті: віджет «водії на лінії» на Головній (+ перевірка стану інтеграції)

Мета (власник 28.12): віджет на Головній; **найважливіше — чи є водії на лінії; жодного — критично**, решта показників
менш важлива. Потім — прямі push водієві з ядра (окрема задача).

## Перевірка стану (28.12)
- Доступ «Гаража» напряму в таксі (`tgd_`, kmp ADR 0014) — зроблено; README модуля SaaS був застарілий → виправлено.
- Заробіток водіїв (колонка Taxi Garage), Замовлення парку — зроблено.
- **Push водієві — НЕ напряму:** `dispatch.service.ts:327` → `ParkGateway.pushToDevice` → `EventsParkGateway`
  («тимчасове рішення») → `driver.push` → SaaS `EventsController` → Firebase «Гаража». У ядрі — лише push клієнтам.

## Кроки
- [x] Ядро: `GET /integration/parks/{park}/line` (`LineBoard.park`: online/free/busy, водії з номером у системі парку
      і станом, accepts_orders, last_seen_at парку) + тест; `npm run check` — 243 тести, типи, збірка ✓
      (format:check падає на 19 чужих файлах, мої відформатовані)
- [x] SaaS: `TaxiGarageApi::parkLine`, `Connections/ParkLine` (імена й номери авто з кабінету, `enabled_drivers`;
      не підключений → `connected:false`), `LineController`, маршрут `GET /api/taxi-garage/v1/line` (section:taxi_garage);
      `ParkLineTest` (3) — TaxiGarage 28 ✓
- [x] Віджет `integrations/taxi-garage/TaxiGarageLineCard.jsx`: велике число; 0 — червона картка «жодного водія на лінії»
      + коли востаннє на зв'язку; прийом вимкнено — жовте; список водіїв зі станом; оновлення щохвилини; Головна — одразу
      після героя; `dashboardConfig` (permission taxi_garage) → є в налаштуваннях віджетів; i18n uk/ru/en; збірка ✓
- [x] Локально: ядро (без `migrate dev` — він просив нову міграцію через розбіжність локальної бази), SaaS → парк 15:
      online 0, enabled 2, last_seen 27.12 ✓
- [x] Деплой (власник) → прод 28.12: віджет у налаштуваннях ✓; DiDiDrive2 — червона картка «0 водіїв на лінії, з 3 підключених, востаннє о 01:33» ✓ (спершу /line 404 — бекенд не був залитий; після заливки 401 без сесії, дані є)
- [x] changelog, коміти
- [ ] Далі: прямі push водієві з ядра (окрема задача)

**FTP (SaaS):** app/Integrations/TaxiGarage/{Connections/ParkLine.php, Http/Controllers/LineController.php,
Platform/TaxiGarageApi.php, routes/park.php, README.md}, збірка (public/build).
**Ядро:** core/apps/api/src/{domain/orders/line-board.ts, api/integration/orders.controller.ts}, test.

Поточний крок: ГОТОВО. Далі — прямі push водієві з ядра (окрема задача).
