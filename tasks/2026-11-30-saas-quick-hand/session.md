# Сесія: швидка «рука» з фінансів водіїв

- 2026-11-30 — власник: на /driver-earnings-new бачу забуту руку — треба швидко додати. Зроблено: «Детальний
  розрахунок» (DriverEarningsDetailsModal) → кнопка «+ Рука» → наявна «Додати ручну поїздку» (ManualTripModal) з
  вибраним водієм і датою (зараз, якщо сьогодні в періоді, інакше останній день періоду 12:00); після збереження —
  invalidate ['driver-earnings'].
- Власник: «авто обов'язкове — вибрати останнє авто водія»: options ручних поїздок → у водіїв `last_vehicle_id`
  (останнє закріплення VehicleAssignment за assigned_at, запасне — current_vehicle_id); форма підставляє авто, щойно
  вибрано водія і авто порожнє (і в інших місцях, де відкривається форма). Тести ManualTrip — 11 OK.
- Власник: з фінансів — тихий режим увімкнено (initialValues.silent=true).
- Власник: «у нас своя система призначень» → останнє авто береться з графіка DriverScheduleSlot (type=shift, з авто, date<=сьогодні, найсвіжіша); запасне — VehicleAssignment, далі current_vehicle_id. На проді у Байдака не було закріплень → було порожньо (перевірено через /api/v1/manual-trips/options у кабінеті власника). Тести ManualTrip 11 OK.
- Власник: «Зберегти попри це?» — перевірка закріплення дивилась лише VehicleAssignment. ManualTripService: зміна за графіком (DriverScheduleSlot type=shift на цьому авто в київську дату поїздки або напередодні — нічна) теж підтверджує, у create і update. Тест test_schedule_shift_on_vehicle_confirms_without_warning; ManualTrip 12 OK.
- Власник: «правильне рішення» — іконка «+» прямо в таблиці при наведенні: стовпчики «Рука» (ManualTripModal: водій, останнє авто, тихий режим, дата в періоді), «Бонуси»/«Штрафи» (BonusPenaltyModal з initialValues: type, target_type=driver, target_id, дата); onSaved → invalidate driver-earnings. Кнопку з «Детального розрахунку» прибрано. Синтаксис OK, у браузері не перевірено (потрібен деплой/вхід).
