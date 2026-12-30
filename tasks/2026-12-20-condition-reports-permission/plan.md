# Пермішен «Стан авто» → vehicles.condition-reports (як у сусідів по меню «Автомобілі»)

- [x] Міграція `2026_12_20_100000_rename_condition_reports_permission_to_vehicles`: перейменування на місці (id той самий → ролі й прямі призначення, у т. ч. заборони, зберігаються), описи як у сусідів.
- [x] `routes/api/condition_reports.php` — `section:vehicles.condition-reports,vehicles.list`; `NavigationItems.js` — `permission: 'vehicles.condition-reports'`.
- [x] Локально: міграція OK, 703 тести OK, збірка OK.
- [ ] Деплой (власник): файли + міграція через суперпарк /debug, далі `/clear` (кеш пермішенів скидає сама міграція).

Модель доступу як у сусідів: перегляд — `section:all`, зміни — підрозділ або «Список авто»; заборона ховає пункт меню.
