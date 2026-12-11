# Сесія

## 2026-12-11 — старт
- Відповіді: 1) будь-хто 2) лише коментар 3) не блокує 4) Б — за кліком. Віджет «СТО сьогодні» (план і факт).
- План — окрема таблиця (не vehicle_unavailabilities): план без started_at зламав би «активну недоступність».
- Крок 1 (бекенд): міграція 2026_12_11_120000, ServiceVisitPlan, ServiceVisitPlanService (attachVisit ±12 год, today()), ServiceVisitPlanController (/service-visit-plans, /today), водій: plan у GET /service-visit, POST /service-visit/plans/{id}/comment. Тести ServiceVisitPlanTest (4).
- Власник: СТО — і в запис заїзду (не лише план), поле з пошуком/додаванням (ProviderInput). Після задачі — видалити легасі-сторінку /taxi-app (сайдбар «Парк»).
- СТО і в заїзді: vehicle_unavailabilities.provider_id (та сама міграція), форма недоступності — ProviderInput; план → факт копіює роботи й СТО.
- Крок 2 (кабінет): ServiceVisitPlanFormModal, ServiceVisitPlansPanel (над таблицею недоступностей), «Запланувати СТО», картка DashboardB/ServiceVisitsCard («СТО сьогодні», віджет service_visits_today), i18n лише uk.
- Крок 3 (застосунок): ServiceVisitPlan у домені/DTO/репозиторії (plan StateFlow), Головна — плашка плану, шторка — PlanInfo + «Лише надіслати коментар».
- Крок 4 (журнал ТО за кліком): PATCH /vehicle-unavailabilities/{id}/maintenance-group; у таблиці — «У журнал ТО» для виконаного заїзду (форма журналу з prefill: дата, СТО, коментар), позначка «у журналі ТО».
- Попутно: ManualTripServiceTest падав між 00:00 і 01:00 (поїздка «годину тому» — вчора, а зміна — сьогодні) → дата зміни з дати поїздки.
- Легасі /taxi-app видалено: ParkTaxiApp.jsx, taxi/parkApi.js, маршрут, пункт меню «Додаток таксі», i18n, i-doc TAXI_APP. Бекенд /api/taxi/v1/park/* лишився (уточнити, чи потрібен).
- Коміти: app — «СТО: план персоналу → факт водія, СТО в заїзді, «СТО сьогодні» на головній, журнал ТО за кліком; прибрано легасі-сторінку «Додаток таксі»»; kmp — «СТО: план персоналу на Головній і в шторці, коментар до плану».
- Блог: drafts/service-visit-plan (22.12), скріни після заливки.
- Кадри блогу: застосунок (план на Головній, шторка) — flows/driver-service-visit-plan.py; кабінет — картка «СТО сьогодні», форма плану (зміна плану Tucson). Емулятор зависав — перезапуск emulator.sh.
- Блог service-visit-plan: status published, 22.12 (відкладено), uk/en/ru. Тестові заїзди не чіпати (власник).
- 2026-12-11 iOS 2.0.45 (246): TestFlight OK; publish-ios --submit → див. hands/publish-ios.log
- 2026-12-11 iOS 2.0.45 (246) — повторна подача: відправлено на рев'ю Apple (перша спроба — 500 від Apple). Android — production.

## 2026-12-11 — крок 5: сповіщення водієві про план
- Власник: «робити». Отримувач — водій, що зараз на авто плану (current_vehicle_id); авто без водія — нікому.
- ServiceVisitPlanNotifier (push ServiceVisitPlanPush, канал app_info; бот — ParkTelegram::toChat, лише якщо personalEnabled('service_visit_plan')). Після відповіді (terminating, разовий guard), без черги.
- Події: created / changed (лише якщо щось змінилось) / cancelled / reminder. Нагадування за 60 хв: команда service-visits:remind-plans кожні 5 хв; reminded_at (міграція 2026_12_11_180000). План, створений/перенесений менш ніж за годину, — reminded_at = now.
- Тексти — lang/{uk,ru,en}/service_visit.php plan_notice, мовою водія (users.locale).
- Функція Telegram service_visit_plan (personal, default false) — парк вмикає в налаштуваннях Telegram.
- Тестова обв'язка: grantAllSections кешував контролери всіх маршрутів → моки не доходили; тепер flushController().
- Застосунок не змінювали: push лише відкриває застосунок; при відкритому застосунку Android банер не показує (як інші не-таксі push).
- Коміт app: «СТО: сповіщення водієві про план (push, бот за функцією), нагадування за годину».
- Блог service-visit-plan: дописано розділ «Нагадування» (push, нагадування за годину, бот за функцією) uk/en/ru, перезалито --replace (правок в адмінці не було), лишається 22.12.
- Посібник водія (uk): service-visit.md — розділ «Якщо заїзд запланував парк» (сповіщення, нагадування, бот, коментар), скрін app-service-visit-plan (зареєстровано в screens.json, зібрано uk); «Через Telegram» — таблиця варіантів, час, коментар 1-2 слова (приклади перевірено парсером). telegram.md — рядок СТО з часом + абзац про вільні фрази. en/ru — після погодження (і кадри плану en/ru ще не знято).
- /api/taxi/v1/park/*: це єдиний API налаштувань таксі парку (приймає замовлення, тариф, міста й радіуси) — видалена сторінка /taxi-app була єдиним UI до них. Прибирати бекенд не можна, не вирішивши, де парк налаштовує таксі. Питання власнику.
- Власник: /taxi-app — перший варіант, замінений інтеграцією Taxi Garage (/taxi-garage); старий сервіс уже не працює. Прибрано /api/taxi/v1/park/*: app/Taxi/routes/park.php, Park/ParkSettingsController, ParkGateway::parkStaffMiddleware/currentParkId (+Local, Fake), tests/Taxi/Feature/ParkSettingsTest; taxiMobile/docs/api.md — примітка. Taxi Garage не чіпали. Повний набір: 752 OK (hands/phpunit-taxi-park-removal.log).
- Коміт app: «Таксі: прибрано API налаштувань парку першого варіанта (/api/taxi/v1/park) — парки підключаються через Taxi Garage»; taxiMobile: «docs: API налаштувань парку прибрано».
- Посібник en/ru: service-visit (розділ про план + «Через Telegram» з таблицею; ru-приклади перевірено парсером), telegram (рядок СТО з часом + абзац). Кадр плану en/ru не знято: Ткаченко досі на відкритому заїзді 00:22 (тестовий, не чіпаємо без слова власника); поки сторінки показують український кадр.
- Власник: кадр плану en/ru не знімати — лишається український (fallback). Посібник en/ru — лише тексти.
