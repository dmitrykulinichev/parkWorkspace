- 2026-11-27 Зроблено: `TrackerPlatform`/`TraccarPlatform` (iccid в add/update, атрибути), `Tracker` (iccid), `ParkTraccar`
  (передача, журнал), `TrackerController` (валідація `regex:/^\d{18,22}F?$/i`, верхній регістр), форма
  `TraccarTrackersPage` (поле в «Додати» і «Змінити», показ у списку), переклади uk/ru/en. Тести Traccar — 35 OK.
  Знайдено: підроблений Traccar у тестах ігнорував `?id=` (зміна йшла не в той пристрій) — виправлено.
  Коміт: «Трекери: поле ICCID SIM-картки, номер SIM необов'язковий».
