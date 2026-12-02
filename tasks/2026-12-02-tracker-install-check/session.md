- 2026-12-02 — власник: монтажник має сам протестувати трекер; ідея власника — прив'язка лише до трекера (IMEI), не до авто;
  сторінка в застосунку — перебір. Рішення: тимчасове посилання з кабінету (24 год) → публічна сторінка: діагностика,
  що показує трекер, імітація реле, перевірка кнопки.
- Атрибути справжніх FMC920 у Traccar: power, battery, io9 (AIN1, мВ), ignition, sat, rssi, operator; DIN1/DOUT1 у
  регулярних точках немає — лише у відповіді getio. setdigout з таймером: вікі Teltonika (FMB setdigout, FMB125):
  «setdigout 1 30» — DOUT1 на 30 с; на нашому FMC920 не перевірено.
- Зроблено: app/Integrations/Traccar/Install (InstallLink, TrackerInstall, InstallController), таблиця trackers_install_links,
  Position + power/battery/ain1Mv/rssi, сторінка /install/{token} (Blade; маршрут у routes/web.php — у провайдері його
  перехоплював SPA catch-all), API status/actions/finish (throttle), кабінет POST /trackers/{id}/install-link + кнопка
  «Для монтажу» (uk/ru/en), подія TrackerInstallFinished → Telegram tracker_install. Тести InstallCheckTest 2, Trackers 37,
  Telegram 33 — OK; збірка фронту OK; сторінку переглянуто в браузері (локально без Traccar — лише верстка).
- Не перевірено: `setdigout 1 20` на живому FMC920.
- 2026-12-02 — прод: /api/trackers/v1/trackers 422 «Токен не прийнято». Розбір: Traccar лог «Token has expired» з 29.11 00:00
  (до 28.11 — 0), ~270/день — опитування тривог. Токен парку з вебу Traccar (~22.11, термін тиждень). Тривог SOS за 29.11–02.12
  не було (tc_events) — нічого не втрачено. Акаунти Traccar усі ввімкнені; серверні токени (admin, kyiv-test, saas) — 200.
  Прострочений — dididrive2 або «Станіслав». Власник: «терміни дії не підходять», «а якби сторонній клієнт».
  Зроблено: connect обмінює токен на 10-річний (issueToken), WatchedPlatform — одне сповіщення (alertStaff: дзвіночок +
  TechChannel) і token_rejected_at; міграція 2026_12_02_130000. Тести TokenLifetimeTest 2, Trackers 39 OK.
- Корінь тижня: веб Traccar, сторінка Налаштування (PreferencesPage-*.js) — дата токена за замовчуванням `add(1,week)`;
  серверного параметра немає (users.defaultExpirationDays — термін акаунта). Крок 24-traccar-token-default.sh — 10 років,
  ЗАПУЩЕНО. Після оновлення Traccar — повторити. Сторінка монтажника: вкладка «Як підключити» (інструкція + схеми,
  public/assets/img/trackers), баг [hidden] vs display:grid виправлено.
- Власник: «Як підключити» — перша вкладка; прибрати авто (BI5681IK) — «домовились, що електрику не треба зіставляти»:
  назву (= держномер) прибрано зі сторінки, title, API status і placeholder коментаря. Вкладка «Інсталяція»: фото (до 10,
  15 МБ, закритий диск local, камера або галерея — без capture), коментар, «Монтаж завершено» перенесено сюди; фото йдуть
  у Telegram-групу tracker_install файлами. Міграція 2026_12_02_140000 (photos). Тести: InstallCheck 3, TrackerInstallPost 1,
  Trackers 40, Telegram 34.
- 2026-12-02 — зйомка статті tracker-install-check (Chrome користувача, «Київ», мова кабінету → УКР): link.png знято (токен у кадрі обрізано). Знайдено й виправлено: напруга з крапкою (14.1 В) → кома (uk-UA); кадр «Перевірки» перезняти після деплою. Імітатор «Київ» шле power/io9/rssi (gps-server demo/tick.py, розгорнуто).
- Зйомка (тимчасове посилання на KA9001AR діє до 03.12 16:43): raw/link.png, raw/guide.png — готово. Чекаємо: деплой коми
  (кадр «Перевірка»), справжні фото монтажу для «Інсталяції». Реальний трекер «asx» (IMEI 862129085890287) у «Київ» —
  ще не на зв'язку; тест реле/таймера на ньому — після статей (власник).
