# «Лендінг» — свій розділ `landing` (був під «Парком»)

Причина звернення: у Володимира Профатила (Admin, DiDiDrive) пряма `deny:park.view` → разом з «Парком» зникав і «Лендінг» (меню `permission: 'park'`, маршрути `section:park`). Окремо заборонити лендінг було неможливо.

- [x] Міграція `2026_12_20_120000_add_landing_permission`: `landing.view` + `deny:landing.view`; `landing.view` — усім ролям з `park.view`.
- [x] Маршрути: усі `/settings/landing/*` і `/settings/integrations/landing` (21) + LandingApi `api-tokens` (4) → `section:landing`; `GET /settings/integrations` → `uklon,telegram,park,landing`. Інфо-секції мобільного — лишились `park`.
- [x] Меню: «Лендінг» → `permission: 'landing'`.
- [x] Тест SectionAccessTest (+1), повний набір OK; збірка OK.
- [ ] Деплой (власник) + міграція /debug + `/clear`. Після — Володимир бачить «Лендінг» (якщо треба сховати — `deny:landing.view`).
