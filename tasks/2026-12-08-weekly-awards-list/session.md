# Нагороди тижня в списку водіїв
- 2026-12-08 — тижневий звіт 07.12 спрацював (група «Парк Київ - Водії», 09:05); знімок записано — картка водія показує нагороди. Список /drivers — `weekly_awards: []` у всіх.
- Корінь: DriverService::getDriversList повертає DriverResource::collection, тож у DriverController::index `$drivers->items()` — DriverResource, а WeeklyAwards типізує `Driver $d` → TypeError, lastWeek ловить і тихо віддає []. Тест сервісу передавав моделі — не ловив.
- Виправлення: контролер передає `->resource` (моделі). Тест HTTP test_drivers_list_returns_last_week_awards (без виправлення падає); WeeklyAwards|Driver|TopEarnings|Subscription — 275 OK.
- Коміт: «Список водіїв: іконки тижневих нагород — у сервіс передаються моделі, а не DriverResource (+ HTTP-тест)».
- 2026-12-08 — викладено на прод (власник); API списку: Reviewer Google 💰🎯, Коваленко Марія 🚀📏🙏. Кадри для статті 13.12 — hands/kyiv-*.jpg.
- 2026-12-08 — чернетка статті 13.12: workspace/blog/drafts/weekly-top-awards (uk), кадри telegram/list/card.webp; чекає погодження тексту, потім en/ru й завантаження.
- 2026-12-08 — текст погоджено; en/ru написано; завантажено чернеткою (uk/en/ru), дата 13.12 → blog/uploaded/weekly-top-awards. Лишилось: власник публікує в адмінці.
