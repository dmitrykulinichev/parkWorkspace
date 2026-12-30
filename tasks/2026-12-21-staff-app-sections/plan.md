# Застосунок, режим персоналу: доступ за розділами, як у вебкабінеті

Причина: `/api/driver/v1/staff/*` не перевіряли пермішенів — заборони кабінету (напр. Володимир Профатило, DiDiDrive)
у застосунку не діяли. Власник (21.12): спочатку лише сервер, мінімально, без зайвих тестів; застосунок — пізніше.

- [x] `routes/driver_app/staff.php`: earnings → finance-driver-earnings|finance-driver-payouts; payout-records →
  finance-driver-payouts; driver-deposits → finance-driver-deposits; drivers POST/set-password/status → drivers;
  transactions → finance-transactions; manual-trips → finance-manual-trips; schedule → driver-schedule;
  driver-expenses → finance-driver-expenses; maintenance-records → vehicles.maintenance; documents →
  vehicles.documents|vehicles.list|drivers. Довідники (drivers GET, vehicles) і dashboard-summary — `section:all`.
- [x] `EnsureSectionAccess`: людина — `app_user` (застосунок підставляє Driver, якщо людина ще й водій).
- [ ] Деплой (власник). Режим спостереження (`config/sections.php`, observe `*`) діє й тут: спершу звіти
  «було б 403» у техканал; блокує — після зняття розділів зі спостереження.

## Доробка сервера (21.12, «заверши сервер»)
- [x] Відкриті свідомо маршрути (довідники drivers GET, vehicles*, dashboard-summary) — явно `section:all`.
- [x] `dashboard-summary`: `week_expenses_total` — лише з finance-transactions | finance-park-economics, інакше 0 (поле KMP не nullable); застави вже були звужені.
- [x] Сторож `CabinetRoutesDeclareSectionTest` охоплює й `api/driver/v1/staff/*` (43 маршрути, усі з розділом).
- [x] Тест блокування (`DriverStaffMaintenanceApiTest::test_section_access_like_web_cabinet_even_when_person_is_also_a_driver`): без розділу 403, з роллю 200, deny людині 403 — для людини, що ще й водій.
- [x] Docs: architecture-multitenancy-permissions.md §9. Повний набір 709 OK.

## Блокування в застосунку (21.12, рішення власника)
- [x] `EnsureSectionAccess`: маршрути `api/driver/v1/staff/*` блокуються одразу (без спостереження), відповідь — 500
  з текстом звичайної помилки сервера, без причини (умисно; позначено в коді «УМИСНЕ РІШЕННЯ ВЛАСНИКА»). Кабінет — як був (спостереження).
- [x] `DriverAppAuthService::buildMemberships` → поле `sections` у кожному парку з режимом staff (`staffSections`, команда = парк); старі версії ігнорують.
- [x] Тести: роль тестів ТО з розділом; тест блокування — 500 без «немає доступу». 709 OK.

## Лишилось (пізніше, за рішенням власника)
- [ ] Застосунок (KMP, новий реліз): читати `Membership.sections`, ховати недоступні екрани/картки/кнопки режиму персоналу — деталі в session.md.
- [x] Кабінет: спостереження вимкнено повністю (`config/sections.php` → `observe => []`, рішення власника 21.12) — сервер кабінету блокує всі розділи (403). Тести: тестовим Admin дано розділи landing / finance-park-economics / finance-vehicle-earnings; 709 OK.
- [ ] Після деплою: стежити за скаргами «не відкривається сторінка» в людей з частковими правами (сторінка може читати маршрут іншого розділу) і в ролей, крім Owner/Admin.
- [ ] (Опційно) звузити решту полів `staff/dashboard-summary` за розділами — разом з п.1.

Поточний крок: деплой сервера (власник); далі — лише застосунок KMP.
