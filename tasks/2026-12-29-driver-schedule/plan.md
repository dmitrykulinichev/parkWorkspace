# Графік роботи водіїв — доробки

Сторінка: https://app.g24.com.ua/driver-schedule
Код: resources/js/pages/DriverSchedule/ (index.jsx 801 р., ScheduleViews Desktop/Mobile), components/DriverSchedule/
(ScheduleCalendar, ScheduleSlotCell, DriverPool, AssignmentBar/TimelineRow), modals/DriverSchedule/, hooks/useDriverSchedulePage.js;
бекенд — Api/DriverScheduleController, Services/DriverScheduleService (слоти: shift/maintenance/repair, авто×дата×зміна,
генерація, bulk, reorder, експорт), застосунок — Api/DriverApp/DriverScheduleController, routes/driver_app/{driver,staff}.php.
Попередня задача: 2026-11-11-schedule-driver-list-leak.

## Кроки
- [x] Перелік доробок: нижня панель «Без змін» (пробно)
- [x] Код + vite build
- [x] Перевірка в браузері (локально): панель, лічильник, перетягування, сховати/показати, 7/14/місяць
- [x] Changelog + текст коміту
Далі: деплой власника → відгук користувача про пробну панель (лишити, змінити чи прибрати).

## Заміна (29.12): замість окремої панелі — права панель водіїв з режимом «знизу»
- [x] DriverPool dock right/bottom, кнопка, localStorage
- [x] Перевірка в браузері, vite build
- [x] Changelog + коміт
Далі: деплой власника → відгук користувача.

## Завершено 29.12.2026
Власник: «вважатимемо що зробили. закривай задачу». Відкрите на потім (питання власнику без відповіді):
- недоступність з майбутньою датою одразу міняє статус авто на «Обслуговування» — лишаємо чи міняємо;
- старий перемикач у формі слота — прибрано (лише для показу старих записів). Стаття — drafts/schedule-unavailability (uk на погодження).
Локально лишились демо-зміни графіка (storage/app/demo-schedule-slots.json) — лише локальна база.
