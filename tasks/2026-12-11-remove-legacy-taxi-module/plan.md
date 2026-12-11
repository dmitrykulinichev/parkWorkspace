# Прибрати старий модуль таксі `app/Taxi` повністю, не зламавши Taxi Garage

Власник (11.12.2026): «прибирай старий модуль повністю. головне не зламай новий модуль». Старого сервісу вже немає;
таксі — платформа Taxi Garage (`txcore.g24.com.ua`), SaaS підключається інтеграцією `app/Integrations/TaxiGarage`.

## Перевірено перед видаленням
- Застосунок водія (kmp) — таксі лише через платформу (`TaxiAccess`: `GET /taxi-garage/taxi` → url+token платформи).
- Клієнтський застосунок (taxiMobile) — `api.url=https://txcore.g24.com.ua`, не Laravel.
- Поза `app/Taxi` код на нього посилається лише: `config/app.php` (провайдер), `tests/Integrations/Uklon/UklonDemoTest.php:253`,
  тестова обв'язка (`TestCase` connectionsToTransact, `CreatesApplication` — з'єднання `taxi`), фронт зони «Таксі» суперпарку.
- Старі міграції `_taxi_` — `Schema::connection('taxi')`; з'єднання оголошує провайдер модуля. Старі міграції не чіпаємо →
  на чистій тестовій БД вони мають бути вже записані в знімку схеми (`schema:dump`).

## Кроки
- [x] Бекенд: видалити `app/Taxi`, `tests/Taxi`, провайдер у `config/app.php`, рядок у UklonDemoTest, `taxi` у TestCase/CreatesApplication, набір Taxi у phpunit.xml
- [x] Фронт: `resources/js/taxi`, маршрути `/taxi/*` в app.jsx, AreaSwitch у сайдбарах, i18n/i-doc ключі
- [x] Знімок схеми (`schema:dump`) — щоб міграції `_taxi_` вважались виконаними
- [x] Документація: CLAUDE.md (розділ «Таксі»), README TaxiGarage, docs
- [x] Повний набір тестів, збірка фронту
- [x] Залишки (таблиці taxi_*, .env TAXI_*, міграції _taxi_) позначені й записані в docs/refactoring-ongoing.md — прибрати пізніше (власник)

**Поточний крок:** готово локально; чекає заливки (порядок — docs/prod-deploy.md «Перенос або перейменування модуля») і відповіді про таблиці `taxi_*` / `.env TAXI_*`.
