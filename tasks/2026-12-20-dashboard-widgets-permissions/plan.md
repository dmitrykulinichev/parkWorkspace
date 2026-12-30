# Віджети Головної — за пермішенами сторінок

Рішення (власник «робити», 20.12): окремих deny для віджетів не робимо; віджет показується лише з доступом до розділу сторінки, з якої його дані. Шестерня — особисті уподобання, пермішени — дозволене.

- [x] `dashboardConfig.js`: `permission` у кожного віджета + `isWidgetAllowed(id, canAccess)` (масив = будь-який розділ).
  ТО → vehicles.maintenance; Документи → vehicles.documents; СТО сьогодні → vehicles.unavailabilities (план СТО — на сторінці «Недоступності»);
  Звернення → drivers; Задачі → tasks; Пульс Uklon / статистика Uklon → uklon; Топ каси → finance-driver-earnings; Без застави → finance-driver-deposits;
  Зв'язок з водіями, Telegram невідомі → drivers; Нові/Зникли з Уклону → drivers | vehicles.list. Пульс парку, Дні народження, Onboarding — усім.
- [x] DashboardB: `on(id)` = увімкнено && дозволено; без доступу запити віджетів не йдуть (enabled у useCriticalMaintenance, useActiveIssueReports, useTasksList, document-issues); лічильник «сховано» — лише дозволені.
- [x] Модалка налаштувань — лише дозволені віджети.
- [x] Сервер: маршрути лише віджетів — `section:<розділ>` (critical-overdue-maintenance, vehicles/document-issues, service-visit-plans/today, reports/active-issue-reports, uklon-pulse). `/tasks` спільний — без змін.
- [x] Документація: docs/architecture-multitenancy-permissions.md §9. Тести: SectionAccessTest (+2), повний набір 705 OK; збірка OK.
- [ ] Перевірка в браузері під власником після деплою (локальна сесія закінчилась).

Увага: `config/sections.php` → `observe => ['*']` — сервер поки лише звітує «було б 403» у техканал, не блокує (загальний режим з 24.11). Блокування — коли розділ приберуть зі спостереження.
