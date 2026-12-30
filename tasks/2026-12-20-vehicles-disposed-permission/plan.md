# «Автомобілі» → вкладка «Вибулі»: свій пермішен + вкладки в URL

- [x] Міграція `2026_12_20_110000_add_vehicles_disposed_permission`: `vehicles.disposed.view` + `deny:vehicles.disposed.view`; новий пермішен — усім ролям, що мають `vehicles.list.view` (нічого не зникає). Нові парки: Admin бере весь каталог.
- [x] `GET /vehicles/disposed` — `section:vehicles.disposed` (було vehicles.list).
- [x] `pages/Vehicles/index.jsx`: вкладка з URL `?tab=disposed` (активні — без параметра); без доступу перемикача немає, `?tab=disposed` відкриває активні.
- [x] Тест SectionAccessTest (+1), 706 OK; збірка OK; локально міграція — ролі Admin/Owner/Finance Director як у vehicles.list.
- [ ] Деплой (власник): файли + міграція через суперпарк /debug, `/clear`. Фронт і міграцію — разом.
