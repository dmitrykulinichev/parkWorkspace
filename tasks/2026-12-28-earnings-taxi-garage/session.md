# Сесія

- 28.12 Власник: колонка Taxi Garage біля «Руки», з лого; за принципом Руки; універсальні маршрути (як Uklon). Аналіз — plan.md.
- 28.12 Власник: «можна 2 колонки» — Taxi Garage: к-сть і сума (як Рука).
- 28.12 Власник: «лише завершені» — скасовані (і після прийняття) не рахуються.
- 28.12 Core: `GET /integration/parks/{park}/driver-stats?date_from&date_to` (`ParkDriverStats`): завершені поїздки водіїв
  парку за днями (часовий пояс парку), trips / amount / by_payment (cash, card, terminal, unknown); період ≤ 93 дні.
  Тест ✓ (не запушено).
- 28.12 SaaS: порт `App\Services\Economy\ExternalTrips` (+ NoExternalTrips, ExternalTripsUnavailable), модуль
  `TaxiGarage\Connections\ParkDriverTrips` (+ `TaxiGarageApi::parkDriverStats`, прив'язка в провайдері модуля);
  `DriverEconomyCalculator`: taxi як «Рука» (база, % на дату, готівка, загальні поїздки), `taxi_connected` / `taxi_error`;
  DTO; контролер meta; таблиця — 2 колонки з лого (`/assets/img/taxi-garage-icon.svg`) біля «Руки», підсумки, деталі
  розрахунку («Поїздки Taxi Garage (База)»), експорт. i18n uk/ru/en. Тести 737 ✓, збірка ✓. README модуля.
  Деплой: core (пуш) ПЕРШИМ, потім SaaS (FTP: app/Services/Economy/*, app/Integrations/TaxiGarage/*, DriverEconomyCalculator,
  DTO, DriverEarningsController, Export, AppServiceProvider, public/assets/img/taxi-garage-icon.svg, збірка).
- 28.12 Задеплоєно (core + SaaS); прод перевірено на DiDiDrive2 (лише читання), тиждень 21–27.12: Дендак 3 / 557 ₴, Жила 2 / 419 ₴ — збігається з таксі ✓; Жила «До виплати» −147 ₴ (лише готівкові поїздки, як Рука) — очікувано.
- 28.12 Власник: тумблер на сторінці «вмикає та вимикає виведення (та калькуляцію) поїздок Taxi Garage». Зроблено:
  `ExternalTrips::connected()` (без запиту до таксі); `generateReport(..., $withTaxi)`; запит `taxi=0|1` (і експорт);
  meta `taxi_available` — тумблер лише для підключеного парку; стан тумблера — localStorage `driverEarningsNewTaxi`
  (за замовчуванням увімкнено). «Економіка парку» (parkSettlements) — завжди з таксі (тумблер лише цієї сторінки).
  Тест ✓, 739 ✓, збірка ✓. FTP: app/Services/Economy/{ExternalTrips,NoExternalTrips}.php,
  app/Integrations/TaxiGarage/Connections/ParkDriverTrips.php, app/Services/DriverEconomyCalculator.php,
  app/Http/Controllers/Api/DriverEarningsController.php, збірка.
