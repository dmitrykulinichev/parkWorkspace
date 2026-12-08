# Сесія

2026-12-08: старт. Запит: (1) немає вільних водіїв — одразу казати клієнту; (2) клієнт бачить способи оплати водія й явно погоджує призначення (зараз автоматично); (3) при замовленні — фільтр способів оплати, розсилка лише водіям, що приймають хоч один вибраний; налаштування клієнта зберігаються, завжди під рукою; (4) явно: розрахунок напряму з водієм.
- Стан (ядро): пошук 7 хв навіть при 0 водіях; payment_methods водія в TaxiDriverPresence, розсилкою не враховуються;
  клієнт бачить «Приймає: …» після прийняття; прийняття — хто перший, без згоди клієнта.
- Пошук адрес: клієнт ходить у ядро → фікс searchBox(lat,lng) перенесено в core (domain/geo/coverage.ts, place.service.ts,
  тест places.test.ts, 18 зелені). Laravel-дзеркало теж виправлено.
- 08.12 рішення користувача: «роби» — (1) немає водіїв: одразу сказати клієнту, пошук триває 7 хв; (2) мовчання клієнта 60 с —
  згода; (3) усе одним релізом (ядро + taxiMobile + kmp). Логіка — лише в ядрі (taxiRealtime/core/apps/api).
- Вивчено ядро: order.service.ts (create → dispatch.offer; accept → status accepted, знімок driverPaymentMethods з
  presence; expireSearching → no_drivers), dispatch.service.ts (consider: busy / policy / not_registered /
  outside_coverage / offerReadiness → offer; знімок у dispatch_snapshot), order-status.ts (TRANSITIONS, PAYMENT_METHODS),
  api/client/order.view.ts (driver.payment_methods), auth.controller.ts (GET/PATCH me), контракт — taxiMobile/docs/api.md
  («Order», «Замовлення», «Push клієнту», «Таймаут пошуку»). Тести: client-orders, order-service, driver-flow, dispatch-policy.
- Задум реалізації (ще не почато):
  ядро — TaxiClient.paymentMethods (String[], за замовчуванням усі), PATCH /me payment_methods; TaxiOrder.acceptedPayments
  (знімок при create, body payment_methods необов'язково); consider: перетин з presence.paymentMethods, інакше 'payment_mismatch'
  (порожньо у водія = готівка); offer() з 0 пропозицій → поле order.no_drivers_now (або offered_count) у view + realtime;
  новий статус 'driver_offered' (searching → driver_offered → accepted | searching): accept водієм ставить driver_offered +
  confirmExpiresAt (60 с, scheduler), клієнт POST /orders/{id}/confirm | /reject (reject → водію taxi_order_cancelled,
  offer declined, повторна розсилка без нього); боти — так само (тестувальник погоджує).
  taxiMobile — чипи оплати над «Замовити» (зберігаються в профілі), «Розраховуєтесь напряму з водієм», банер «немає вільних
  водіїв», картка згоди з «Приймає: …»; kmp — «Чекаємо підтвердження клієнта» для driver_offered.
- 08.12 уточнення задуму (мозок): НЕ новий статус, а сумісний варіант — статус лишається `accepted`, нові поля
  `confirm_expires_at` / `client_confirmed_at`. Старі застосунки бачать звичне `accepted` (мовчання = згода — те саме).
  Відмова клієнта: accepted → searching (поля водія чистяться, його пропозиція `rejected`, водію push), повторна
  розсилка — upsert пропозицій (unique order+account), відхиленому — ні. «Немає водіїв зараз» — у вигляді
  `drivers_offered` = кількість pending-пропозицій (0 → банер); decline/нова пропозиція → realtime клієнту.
  Фільтр: order.accepted_payments порожньо = будь-яка; у водія порожньо = готівка; результат знімка `payment_mismatch`.
  «На місці» до згоди — 409 AWAITING_CLIENT.
- 08.12 ЯДРО ЗРОБЛЕНО (не задеплоєно): міграція 20261208205527_payment_match (taxi_clients.payment_methods,
  taxi_orders.accepted_payments/confirm_expires_at/client_confirmed_at). API клієнта: POST /orders + payment_methods
  (необов'язково, запам'ятовується), PUT /me/payment-methods, POST /orders/{id}/confirm|reject; Client.payment_methods;
  Order + accepted_payments, drivers_offered (лише searching), confirm_expires_at (лише поки чекає). Водій: DriverOrder
  + confirm_expires_at; «На місці» до згоди — 409 AWAITING_CLIENT; push taxi_order_cancelled з reason=client_rejected.
  Push клієнту при прийнятті — «Знайшли водія — підтвердіть» (offered). Будильник orders.confirm-alarm →
  expireConfirmations. Адмінка: підписи payment_mismatch/declined/rejected_by_client/rejected. Тести 225 зелені.
- 08.12 контракт taxiMobile/docs/api.md оновлено (Client, Order, DriverOrder, Offer, маршрути, «Оплата водієві й згода на водія», push).
- 08.12 taxiMobile ЗРОБЛЕНО (не релізнуто): Order + acceptedPayments/driversOffered/confirmExpiresAt; Client.paymentMethods
  (зберігається в SessionStore, PUT /me/payment-methods); OrderRepository.create(…, payments), confirmDriver/rejectDriver;
  HomeViewModel(+AuthRepository): payments з сесії, onTogglePayment (хоч один), onAnswerDriver; QuoteSection — «Чим
  платитимете водієві» + PaymentChips + «Розраховуєтесь напряму з водієм…»; OrderCard — банер «немає вільних водіїв»
  (driversOffered==0), «Знайшли водія» + «Підтвердити (N)» / «Шукати іншого водія». Рядки uk/ru/en. Збірка Android зелена.
- 08.12 kmp ЗРОБЛЕНО: TaxiOrder.confirmExpiresAt; TaxiOrderSheet — «Чекаємо підтвердження клієнта… N с», «Я на місці»
  неактивна до згоди/кінця відліку; рядок taxi_awaiting_client uk/ru/en. Збірка Android зелена.
- Changelog: workspace/changelog/2026-12-08/taxi.md («Оплата водієві: вибір клієнта, згода на водія…»).
- Релізи НЕ робились: спершу має задеплоїтись ядро (міграція + нові маршрути) — це пуш користувача (Railway).
  Порядок: ядро → taxiMobile (Android test track + TestFlight) → kmp (B, парна збірка). Старі застосунки сумісні:
  клієнт без кнопок — мовчання 60 с = згода; водій на старому kmp при «На місці» до згоди отримає 409 AWAITING_CLIENT.
- Коміт: «Таксі: вибір оплати клієнтом і фільтр розсилки, згода клієнта на водія (60 с), «немає вільних водіїв» одразу».
- 08.12 ядро задеплоєно (пуш користувача; /confirm на проді → 401). taxiMobile 0.5.8 (24): Android internal — ок, iOS TestFlight — у роботі.
- 08.12 користувач: «заливай усе одразу в продакшн» + доробки taxiMobile перед цим: (1) вибір мови на першому екрані
  (пояснення, як працює), (2) мова за замовчуванням — українська, поки не змінять, (3) повідомлення про помилку — через
  бота таксі, а не «Гаража». План: доробки → 0.5.9 (25) → production Android + App Store; kmp → production.
- 08.12 доробки taxiMobile: мова за замовчуванням — українська (AppSettings.language не-null, дефолт UK, мова пристрою
  більше не береться); перемикач мови вгорі IntroScreen (Українська/English/Русский); «Повідомити про помилку»
  відкриває t.me/taxiGarageBot (support.telegram) замість g24.com.ua/taxi/feedback. Версія 0.5.9 (25), збірка зелена.
- 08.12 App Store taxiMobile: 0.5.7 ще WAITING_FOR_REVIEW, Apple тримає лише одну невипущену версію → 0.5.9 не відправити.
  Скасування відправки 0.5.7 через API заблоковане дозволами — питаю користувача (скасувати й відправити 0.5.9 / чекати).
- 09.12 РЕЛІЗИ: Google Play production — taxiMobile 0.5.9 (25), kmp 2.0.41 (238) · B. App Store — обидві на рев'ю Apple
  (0.5.7 знято з черги з дозволу користувача й замінено на 0.5.9), випуск автоматично після схвалення.
  Лишилось: дочекатися рішення Apple. Коміти — користувач (ядро вже запушене; taxiMobile, kmp — версії, ченджлоги, код).
- Коміти: taxiMobile — «0.5.9 (25): вибір оплати водієві, згода на водія, «немає вільних водіїв», мова на першому екрані
  (за замовчуванням українська), «Повідомити про помилку» — бот таксі»; kmp — «2.0.41 (238): таксі — «Чекаємо
  підтвердження клієнта»».
