# «Гараж» — язичок відгуків (як у таксі)

**Мета:** у застосунку «Гараж» (kmp, у першу чергу роль водія) — та сама функція, що в таксі: язичок відгуку/багрепорту з
будь-якого екрана й діалогу, офлайн-черга, перетягування, авто-контекст (екран, діалог, версія, пристрій, оточення);
приймання на бекенді; перегляд у суперпарку.

**Рішення власника (24.11):** «зробити абсолютно так само. тільки звичайно щоби в суперпарку були розділені вони» —
відгуки таксі й «Гаража» в суперпарку окремо.

**Рішення 24.11 (оновлено, «так роби»):** роль тестувальника в системі; язичок — поки лише тестувальникам; «усім» —
перемикачем у суперпарку без релізу.

**Поточний крок:** готово. 2.0.37 (230): Android production, iOS — на рев'ю Apple (випуск одразу після схвалення). Далі за потреби — «Усім» у суперпарку. Еталон — задача `workspace/tasks/2026-11-24-taxi-feedback-tab/` (plan.md, session.md).

## Еталон у таксі (копіювати поведінку, не код наосліп — проєкти окремі, спільної бібліотеки нема)
- Застосунок `taxiMobile/shared/.../`: `ui/feedback/Feedback.kt`, `FeedbackTab.kt` (Popup над усім, FeedbackOverlay у App,
  FeedbackDialog(name) у кожному діалозі), `data/feedback/FeedbackQueue.kt` (офлайн-черга, uuid), `FeedbackApi.kt`,
  `FeedbackTabPosition.kt` (перетягування, частка висоти), `domain/feedback/Feedback.kt`; ввімкнення — `AppConfig.TESTER_MODE`
  (прапорець збірки `tester.mode`, `taxiMobile/shared/build.gradle.kts`). ~600 рядків.
- Бекенд: `app/Taxi/Feedback/FeedbackInbox.php`, `Http/Controllers/{Client,Admin}/FeedbackController.php`, таблиця `taxi_feedback`.
- Адмінка: `resources/js/taxi/pages/TaxiFeedback.jsx` (зона «Таксі» суперпарку).

## Схема для «Гаража» (уточнити на старті, коротко)
- **Роль тестувальника:** глобальна роль `Tester` (park_id NULL, як Owner/Bot) — ознака людини, не роль у парку, на права
  кабінету не впливає. Призначає/знімає лише суперпарк («Користувачі»). Застосунок отримує в сесії (`/auth/me`, memberships)
  `is_tester` — далі й для бета-функцій. У відгуках — позначка «тестувальник».
- **Показ язичка — вирішує сервер:** налаштування суперпарку «Язичок відгуків: тестувальникам / усім» (за замовчуванням —
  тестувальникам); застосунок отримує `feedback_tab: bool` у сесії/профілі. Без прапорця збірки — «усім» вмикається й
  вимикається без релізу.
- Застосунок `kmp`: перенести компоненти; екран-трекер для всіх екранів; FeedbackDialog — у головних діалогах водія
  (прийом/здача, поїздка, заправка, проблема…; повний список — з коду); показ — за `feedback_tab` із сервера.
- Бекенд: API застосунку водія (`/api/driver/v1/feedback`, `app.context` — user, парк, водій/персонал), своя таблиця в
  основній БД (park_id, user_id, driver_id, роль, екран, діалог, версія, пристрій, оточення, uuid). Відповідальність —
  де живе код застосунку водія (не в модулі таксі).
- Суперпарк: окрема сторінка «Відгуки з Гаража» в системному меню (таксі — лишається в зоні «Таксі»).

## Застосунок kmp — що з'ясовано (24.11)
- Пакет `kmp/shared/src/commonMain/kotlin/ua/g24/park/driver/shared` (domain / data / di / platform / ui), Koin (`di/AppModules.kt`),
  HTTP — `data/network/HttpClientProvider.kt` (X-App-Version/Build/Platform на кожен запит; X-Park-Id — `RequestContext.kt`),
  сховище — `platform/SecureStorage.kt`, версія — `platform/AppBuildInfo.kt` (пристрій/ОС — знайти/додати, як DeviceInfo таксі).
- **Екран — централізовано:** `ui/main/MainShell.kt` — один `NavHost` (маршрути `Tab.*` і сторінки меню `DrawerPage.route`):
  `FeedbackContext.screen` = поточний `route` у MainShell; до входу — `login`/`register`/`join_park` з `App.kt`.
- **Діалоги — централізовано:** усі 33 аркуші йдуть через `ui/common/ParkSheet.kt` → реєстрація + язичок у ParkSheet
  (ім'я — параметр або заголовок); 11 `AlertDialog` — точково.
- Язичок — у `App.kt` (над усім, включно з входом), показ — `feedback_tab` із сесії/`/me` (DTO — `data/auth/dto/AuthDtos.kt`,
  профіль `/me` — `data/profile`); до входу — не показувати (`feedback_tab` невідомий) або показувати, якщо був у попередній сесії.
- Рядки — `composeResources/values{,-en,-ru}` (uk першою, en/ru — переклад), іконка жука — з таксі (`ic_bug_outline`).
- Режим (`mode`) — `AuthSession.Authenticated.activeMode` (DRIVER/STAFF); парк — X-Park-Id з RequestContext.
- Документувати: `kmp/docs/domain/feedback.md` (спека перед кодом — конвенція kmp), `docs/design-system.md` (FeedbackTab, ParkSheet).

## Кроки
- [x] Кому показувати — тестувальникам; «усім» — перемикачем суперпарку (власник 24.11, замість «у всіх»)
- [x] Тестувальник: `users.is_tester` (не Spatie-роль: model_has_roles.park_id обов'язковий, роль у парку дала б доступ до кабінету), не fillable, тумблер у /system/users (десктоп і мобільний), `is_tester` у сесії й /me застосунку, тести
- [x] `feedback_tab` у сесії й /me (AppFeedbackTab: тестувальник або «усім» — `system_settings`)
- [ ] Уточнити: чи бачить відгуки адмін парку (за замовчуванням ні, лише суперпарк)
- [x] Бекенд: `app_feedback`, `App\Services\AppFeedback\FeedbackInbox`, POST /api/driver/v1/feedback (без входу, парк лише з роллю), `system_settings` + `SystemSettings`, тести
- [x] Суперпарк: «Застосунок → Відгуки з Гаража» (`/system/app-feedback`) + перемикач «Усім»
- [x] Застосунок (власник: «не вигадуй велик» → язичок SOS — контейнер кнопок `ui/common/EdgeTab`, дві кнопки одна під одною: SOS і «Відгук»; кожна кнопка — свій пакет; без накладок над діалогами)
- [x] Емулятор: кнопка з'являється за `feedback_tab` (тестувальник id 65), аркуш, офлайн → «Дякуємо…», SOS — та сама панель
- [x] Реліз 2.0.37 (230): Android production, iOS на рев'ю; документація; changelog
