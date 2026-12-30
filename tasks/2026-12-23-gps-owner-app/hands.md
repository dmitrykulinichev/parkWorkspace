# Журнал рук — застосунок для власників авто

### 2026-12-23 15:11 · скрипт (gradle)
Android debug-збірка pincar → ок. hands/build-android-1.log
### 2026-12-23 15:12 · тести
`:shared:testDebugUnitTest` → 3/3 (помилки ключа, сервер, розбір позиції). hands/test-1.log
### 2026-12-23 15:19 · скрипт (xcodebuild)
iOS симулятор, Debug → BUILD SUCCEEDED. hands/build-ios-1.log
### 2026-12-23 15:20–15:41 · емулятор
Вхід `kyiv-test`: спершу 415 (Content-Type) → виправлено; ручний набір ключа губить символи → debug-інтент. Підсумок: 4 авто наживо, картка. hands/02-map.png, 03-selected.png

### 2026-12-23 16:20–16:55 · gradle / xcodebuild / емулятор / симулятор
Карта MapLibre + вибір карти: Android зібрано (тести 3/3), iOS зібрано (спершу конфлікт імені `annotations` → перейменовано).
Перевірено на обох: Київ, 4 авто, українські підписи. Знімки: hands/04-maplibre.png (Android), 05-ios-maplibre.png (iOS); логи build-*-5/6.log

### 2026-12-23 18:00–18:08 · gradle / xcodebuild / емулятор / симулятор
Без Google, 4 стилі OpenFreeMap: тести 3/3, Android і iOS зібрано (build-ios-7.log). Android: стилі перемикаються,
авто лишаються (06-android-styles, 07-android-choice, 08-android-dark, 09-android-light). iOS: старт зі Звичайною (11-ios-styles).
Коротка плашка помилки зв'язку під час підвисання емулятора (10-android-banner) — зникла сама після перепідключення.

### 2026-12-23 19:10–19:50 · keytool / gradle / release-ios / ASC API / браузер
Ключ підпису створено; AAB 0.1.0 (1) підписано. Google Play: запис створено, API 403 (нема прав у сервісного акаунта).
iOS: bundle id + профіль через API; запис ASC «Pincar — де моє авто» (6851281046); TestFlight 0.1.0 (1) VALID, група Team
(Danuta — запрошено; Dmytro Novikov API не додав — немає доступу до застосунку). Логи: release-ios-1.log, release-android-1.log. Лого: 12-logo-a.png

### 2026-12-23 20:00 · release-android / браузер
AAB 0.1.0 (1) у internal (release-android-3.log); тестувальники — «Taxi Garage team».

- 24.12 ASC API: Dmytro Novikov (dmytro.novikov.ua@gmail.com, роль Marketing) — додано доступ до застосунку Pincar (visibleApps). Додати в групу TestFlight «Team» через API — 409, як і раніше; далі через вебкабінет (сесія в браузері закінчилася, чекаю входу власника).
- 24.12 TestFlight вебкабінет: dmytro.novikov.ua@gmail.com додано в групу «Team» (Pincar) — статус Invited, у групі 2 тестувальники.
- 24.12 white-label, Pincar: assembleDebug + тести — ок (hands/wl-build-android-1.log, -2.log); APK app.pincar 0.1.0 (1) «Pincar»; bundleRelease — підпис CN=Pincar (той самий ключ, hands/wl-build-aab-1.log); iOS симулятор — app.pincar / Pincar / 0.1.0 (1) (hands/wl-build-ios-1.log, -2.log).
- 24.12 white-label, бренд demo: Android app.pincar.demo «GPS Demo» — заставка й значок зелені, карта Світла, авто зелені (hands/13-demo-login.png, 14-demo-map.png, 15-demo-home.png); iOS GPSDemo.app app.pincar.demo — так само (hands/16-demo-ios-map.png). Демо видалено з емулятора й симулятора, активний бренд — pincar.
- 24.12 скрипти релізу (без заливки): release.mjs → app.pincar, 0.1.0 (1), asc 6851281046, ченджлог brands/pincar; ASC API бачить bundle app.pincar; Play API — edit відкривається (не комітився); --brand=demo → app.pincar.demo, без asc.app.id — зрозуміла помилка.
- 24.12 реліз 0.1.0 (2) Pincar (перша заливка через white-label, --brand=pincar): Android — internal, versionCode 2 (hands/release-android-2-0.1.0-2.log); iOS — TestFlight, processingState=VALID (hands/release-ios-2-0.1.0-2.log).
- 25.12 pincar-site: npm install + build — 12 сторінок (uk/en/ru: головна, privacy, terms, 404); знімки headless Chrome (1280 і 500 px) — без вад; DNS pincar.app (1.1.1.1) — 194.0.200.201 (freehost), ще не наш.
- 25.12 сервер, крок 27 pincar.app (спільна консоль): 1-й прогін — DNS ще старий (вихід 2, лише HTTP); викладка pincar-site-deploy.sh — реліз 20261224-220952; після DNS — сертифікат до 24.03.2027; перевірка ззовні (за IP): /, /en, /privacy, /ru/terms — 200; http і www → 301; /nope — 404; HSTS. Інші сайти — 200.
- 27.12 крок 28 на сервері (spilna) → перевірки з ключем 404 (гонка reload) → hands/server-28-pincar-api-1.log
- 27.12 крок 28 повтор зі sleep → усі перевірки ок, токен у журналах 0 → hands/server-28-pincar-api-2.log
- 27.12 тести shared → 4/4 → hands/test-2.log
- 27.12 збірка debug + емулятор 5556 → ок; вхід kyiv-test, запити в pincar-api.access.log 200 → hands/build-android-m-1.log; емулятор потім завис, перезапуск
- 27.12 емулятор 5556 перезапуск + знімок → карта, 4 авто → hands/18-m-api-map.png
- 27.12 картка: збірки build-android-sheet-1..2, build-sheet-3 (+тести, iOS compile) ок; скріни hands/22–32
- 27.12 налаштування: збірки build-settings-1..2 ок; емулятор 5556 — мова/тема/шестерня → hands/33–41
- 27.12 логотип: brand.mjs pincar, build-logo-1 ок; значок на емуляторі → hands/42-launcher.png
- 28.12 Crashlytics: gradle build-crash-1 ок; xcodebuild build-ios-crash-1 ок (без конфігу)
- 28.12 Crashlytics: конфіги, build-crash-2, build-ios-crash-2 ок; тест на емуляторі → crashlytics-android-1..3.log (3 — відправлено)
- 28.12 сайт: npm run build після правки політики — ок → hands/site-build-privacy-1.log
- 28.12 сайт: news — build site-build-news-1 (дата не рядок) → -2 ок; перегляд localhost:4329
- 28.12 реліз 0.1.0 (3): тести test-3 ок; Play internal → release-android-3-0.1.0-3.log; TestFlight VALID → release-ios-3-0.1.0-3.log
- 28.12 сайт викладено 20261228-141537 → site-deploy-news-1.log; сторінки 200
- 28.12 сайт: переклади news — build site-build-news-3 ок; викладка 20261228-143109 → site-deploy-news-2.log
- 28.12 Play Console: декларації, категорія, контакти, сторінка (тексти, значок, графіка, 3 скріни) — браузер, група Claude
- 28.12 ASC API: метадані, вік, країни UKR, скрін 6.9 → ок; симулятор iPhone 18 Pro Max
- 28.12 скріни App Store: симулятор iPhone 18 Pro Max, серія c7..c11; API — 3 скріни APP_IPHONE_67
- 28.12 реліз 0.1.0 (4): TestFlight VALID, Play internal
- 28.12 App Store: content rights, ціна, збірка 4 → подано на рев'ю (publish-ios-1..2.log)
