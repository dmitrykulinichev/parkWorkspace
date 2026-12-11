# Сесія

## 2026-12-11
- Власник: «прибирай старий модуль повністю. головне не зламай новий модуль». Старого сервісу вже немає.
- Перевірено: kmp — таксі лише через платформу (TaxiAccess → GET /taxi-garage/taxi); taxiMobile — api.url txcore.g24.com.ua.
- Знімок схеми: локально migrate (2026_12_11_180000) → schema:dump; міграції _taxi_ тепер записані як виконані (старий знімок — hands/mysql-schema.before.sql).
- Видалено: app/Taxi, tests/Taxi, провайдер у config/app.php, тест Uklon про ринкові дані таксі, taxi у TestCase/CreatesApplication/phpunit.xml; фронт resources/js/taxi, маршрути /taxi/*, AreaSwitch і меню «Таксі» в сайдбарах, i-doc ключі TAXI_*, nav.sections.taxi.
- Подію Uklon UklonOrdersSynced лишено (загальна, без слухачів зараз).
- Документація: CLAUDE.md (розділ «Таксі»), README TaxiGarage, коментарі провайдерів, trackers-integration.md; taxiMobile/docs/api.md (примітка раніше).
- Перевірка: повний набір 601 OK (hands/phpunit.log), TaxiGarage 19 OK, Uklon 52 OK, збірка фронту OK; маршрутів api/taxi/v1 немає, taxi-garage — на місці.
- Відкрите: таблиці taxi_* на проді, TAXI_* у .env прода (крім TAXI_GARAGE_*).
- Коміти: app — «Прибрано старий модуль таксі app/Taxi і зону «Таксі» суперпарку: таксі — платформа Taxi Garage»; taxiMobile — «docs: API налаштувань парку прибрано».
- Власник: таблиці й .env прибирати пізніше; позначити непотрібне в коді. Позначено: 17 міграцій _taxi_ (коментар «НЕ ПОТРІБНА» нагорі, код не змінено), блок TAXI_* у .env.example, пункт «Залишки старого модуля таксі» в docs/refactoring-ongoing.md (таблиці, змінні, журнал, як прибирати), рядок у CLAUDE.md.
