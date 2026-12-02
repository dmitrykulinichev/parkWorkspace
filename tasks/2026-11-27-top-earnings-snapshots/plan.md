# Знімки «Топ каси»

**Мета:** зберігати щоденні рейтинги «Топ каси» і номінації саме такими, як їх побачили люди (знімок), щоб на довгому інтервалі бачити кращих водіїв.

**Рішення власника (27.11):** варіант Б — знімки опублікованого (дані можуть змінитися, а рейтинг усі бачать у конкретний день). Не показники.

**Поточний крок:** готово локально → деплой.

## Схема (власник: «максимально абстрактно», «таблиця не повинна знати замовника даних»)
- Загальне сховище `app/Services/ReportSnapshots`: `report_snapshots` (report, period_start/end, scope json + scope_key sha1, text, meta), `report_snapshot_items` (group, key, position, subject_type/subject_id, label, values json). Перший знімок — остаточний.
- Адаптер «Топ каси» `App\Reports\TopEarningsSnapshot`: обидва різновиди (top_earnings, top_earnings_parks), scope `{"parks":[…]}`, рядки ranking / nomination, суб'єкт user|driver.
- UI — пізніше.

## Кроки
- [x] Загальне сховище знімків (міграція 2026_11_27_110000, timestamps() nullable) + адаптер TopEarningsSnapshot
- [x] Обидва звіти пишуть знімок (переможці номінацій винесено в nominationWinners — текст і знімок з одних даних); тести
- [x] Документація: app/Services/ReportSnapshots/README.md, Subscriptions/readme.md
- [ ] Деплой, перевірка наступного ранку (09:00)
