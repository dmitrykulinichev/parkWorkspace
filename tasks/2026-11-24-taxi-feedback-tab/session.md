# Сесія

- 2026-11-24 Погоджено полегшений варіант (схема в plan.md). Разом випускаємо зміни помилок входу (0.4.4).
- Бекенд: міграція 2026_11_24_100000 (taxi_feedback, uuid unique, client_id nullOnDelete), TaxiFeedback,
  App\Taxi\Feedback\FeedbackInbox (firstOrCreate за uuid; latest 200), Client/FeedbackController (токен необов'язковий:
  недійсний → анонімно), Admin/FeedbackController, throttle taxi-feedback 20/хв IP. Тести FeedbackTest (6) — Taxi 150 ок.
- Адмінка: TaxiFeedback.jsx, /taxi/feedback, меню «Відгуки», i-doc TAXI_FEEDBACK(_LIST). vite build ок.
- Застосунок: domain/feedback (FeedbackKind, FeedbackRepository, FeedbackContext screen/orderId), data/feedback
  (FeedbackApi, FeedbackQueue — SecureStorage JSON, run(): flush на старті, після submit, повтор 60 с; прибирає
  після 2xx або 400/422; 404/429/5xx/мережа — повтор: бекенд на проді ще не залито → нічого не губиться),
  ui/feedback/FeedbackTab (язичок CenterEnd у App поверх усього, лише TESTER_MODE; ModalBottomSheet).
- Перевірено (емулятор → локальний бекенд): режим польоту → «Дякуємо…» → перезапуск онлайн → запис у БД
  (screen=login, 0.4.3 (14), Android 17, written 16:16, received 16:18). Клавіатура після «Надіслати» — ховається (фікс).
- api.md: розділ «Відгуки», admin GET /feedback, таблиця taxi_feedback.
- Власник (посеред роботи): язичок завжди нагорі незалежно від вікон + передавати сторінку, діалог, версії, оточення.
  Рішення: язичок — Popup (власне вікно) з позицією від екрана (EdgeTabPosition віднімає зсув вікна-власника:
  positionOnScreen - positionInWindow); FeedbackOverlay у App + FeedbackDialog(name) у кожному діалозі
  (cancel_reason, edit_name, logout_confirm, delete_account_confirm, trip_details) — реєструє діалог і ставить свій
  язичок над ним; накладки у вікні екрана (address_search:<поле>, map_pick:<поле>) — лише реєстрація.
  Системні вікна (дозволи Android) перекрити не можна — обмеження ОС.
- Оточення: UI — language, theme, signed_in, density, font_scale; черга — timezone, location, queued_before;
  DeviceInfo.environment() — screen_dp, power_save; Android sdk/network/battery/installer; iOS model_id.
  Бекенд: dialog (255), context json (≤40 рядків ≤200), адмінка — «↳ діалог» і розгортуване «Оточення».
  Тести 150 ок (порядок ключів JSON у MySQL — assertEquals). Язичок звужено (перекривав перемикач у Налаштуваннях).
- Перевірено на емуляторі → локальний бекенд: діалог «Змінити ім'я» → язичок над затемненням у тій самій точці →
  аркуш → запис: screen=profile, dialog=edit_name, context 13 ключів, client_id. local.properties повернуто.
- Ідея власника: перетягування язичка з запам'ятовуванням — відповідь і очікування рішення.
- Власник залив бекенд. Прод: POST /client/feedback {} → 422 (маршрут є); адмінка «Таксі → Відгуки» відкривається, «Відгуків поки немає» (таблиця є, кеш скинуто).
- «додай і задеплоїмо вже з ним»: перетягування. FeedbackTabPosition (SecureStorage, частка висоти 0.1–0.85,
  типово 0.42), одна для екрана й діалогів. Живий рух вікна Popup під пальцем розгойдувався (події дотику —
  від старого місця вікна; лог FBDRAG: placed/pos скачуть, h змінюється з клавіатурою 2274↔1454) → рішення:
  під час руху вікно стоїть, язичок підсвічений/ширший; відпустили — fraction += (lastY - startY)/H, save.
  Перевірено: 1147→500 → став ~557; після перезапуску — там само.
- 0.4.4 (15): Android alpha опубліковано; iOS — TestFlight (у процесі). App Store — лише після «так».
- iOS 0.4.4 (15) → TestFlight (див. hands/release-ios-0.4.4.log). App Store не подано — потрібне «так». Ченджлог дня: backend/frontend/mobile.md.
- Коміт: «Таксі: язичок відгуків у застосунку (офлайн-черга, діалоги, оточення, перетягування) + приймання й сторінка «Відгуки»; зрозумілі помилки входу; 0.4.4 (15)»
