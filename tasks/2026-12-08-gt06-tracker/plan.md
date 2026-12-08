# Новий різновид трекера: протокол gt06

**Мета:** (1) зафіксувати в репо gps-server зміни сервера від 07.12 (gt06), прибрати плутанину у фільтрах;
(2) у SaaS-інтеграції Traccar ввести поняття протоколу трекера: свої команди, своя сторінка інсталяції.

## Кроки
- [x] Вивчити сервер: traccar.xml, ufw, порти, дані пристрою 20 (02.12 → 08.12)
- [x] Фільтри: власник вимикав для пошуку збою → крок 15 + filter.past (репо)
- [x] Сервер: крок 15 (filter.past, один блок) і deploy.sh (сторож 5023)
- [x] TRACKER.md: розділ GT06, робочі налаштування з SMS
- [x] gps-server: крок 25-gt06.sh, кроки 01/03, health 5023, status.py, README, SERVER.md (на сервер ще не викладено: deploy.sh — разом з фільтрами)
- [ ] Прибрати подвійний блок фільтрів у traccar.xml (одне значення кожного ключа)
- [x] SaaS: Protocols/ (TrackerProtocol, Teltonika, Gt06, UnknownProtocol, Protocols, GuardedPlatform) — протокол з position.protocol
- [x] Сторінка монтажу за протоколом (guides/teltonika.blade.php, GPS-підміна), кабінет: виробник/протокол, швидкі команди; запобіжник команд
- [x] gt06: 6 перевірених запитів (кнопки, монтаж); заборона SERVER,/APN,
- [x] Вікно команд під протокол + потік команда/відповідь
- [ ] gt06: реле та інструкція підключення — після стенду
- [ ] Teltonika getver/getinfo/getparam — перевірити на живому FMC920
- [x] Тести (ProtocolsTest + оновлені фейки; Traccar+Feature 369 ок), docs/trackers-integration.md
- [ ] changelog

## Поточний крок
Готово до деплою SaaS. Далі: перевірити нові кнопки Teltonika на FMC920; реле GT06 на стенді; changelog.

## Відкриті питання
1. Фільтри: хто і навіщо 07.12 дописав другий блок (filter.zero false, maxSpeed 250, skipLimit 60, duplicate true)?
2. Модель gt06-трекера (GT06N? Concox? клон?) і перелік його SMS/GPRS-команд.
3. Пристрої 19 (FMC920) і 20 (gt06) обидва звуться BI9999IK.
