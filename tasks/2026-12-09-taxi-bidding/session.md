# Сесія

2026-12-09: старт. Запит користувача: не служба з ланцюгом, а ринок за поїздку. Хто перший узяв — з'являється в списку
клієнта з кнопкою «Обрати»; інші водії можуть запропонувати нижчу ціну; водій (навіть один) може підняти ціну —
клієнт погоджується або чекає інших пропозицій. Клієнт теж може скоригувати свою ціну.

Відповіді користувача (09.12):
1. Межі ціни — робити.
2. «У клієнта в один момент одне замовлення» (так і є); про водія — ще уточнити (див. plan.md).
3. Орієнтовний час приїзду — важливий.
4. Старі застосунки — обов'язкове оновлення (ще не запустились).
5. Згоду 60 с замінити вибором зі списку — згоден.
Питання користувача: чи зберегти фіксовану ціну («імперативний» підхід) — для парків, що не хочуть торгів.

Відповідь мозку (09.12): зберегти як режим того самого механізму, не окремим кодом. Пропозиція водія завжди має
ціну; режим вирішує: чи можна водієві «Пропоную X», чи може клієнт коригувати ціну, і чи перше «Беру за N»
призначається одразу (фіксований режим) чи йде в список (ринок). Одна розсилка, одна модель — різниця в політиці
(як DispatchPolicy), без «каші».

Що вже є в ядрі (з попередньої задачі): пропозиції (`taxi_order_offers`, unique order+account), фільтр оплати,
`drivers_offered`, згода клієнта (`confirm_expires_at`, confirm/reject, повторна розсилка без відхиленого).

Відповіді на відкриті питання (09.12):
1. Межі ціни: від −30% до +50% від розрахунку — так (у налаштуваннях ядра).
2. Водій — одна активна пропозиція одночасно; відмовився від неї (чи вона закрилась) — бачить наступні замовлення.
3. Режим фіксованої ціни — на ПАРК.
4. ETA — водій шле свою точку з пропозицією, ядро рахує час до подачі.

Наслідок п.3 для задуму (вирішити в задумі ядра): одне замовлення бачать водії кількох парків з різними режимами.
Пропозиція мозку: режим парку стосується його водіїв — у «фіксованому» парку водій має лише «Беру за ціну клієнта»
(без «Пропоную X»); клієнтові однаково список. Автопризначення першого — лише коли ВСІ парки, що покривають поїздку,
фіксовані (тоді поведінка як зараз). Узгодити з користувачем разом із контрактом.

09.12 Користувач: робимо в цьому чаті. Вибрано за замовчуванням: пропозиція водія діє 60 с; ETA — по прямій
(відстань × 1,4 / 25 км/год + 1 хв), без Google; згодом можна маршрут.

ЗАДУМ ЯДРА (09.12, мозок):
- TaxiPark.pricing: 'market' (типово) | 'fixed'. TaxiOrder.pricing — знімок при розсилці: 'fixed' лише коли всі
  парки, що покривають поїздку, фіксовані. TaxiOrder.quotePrice — ціна розрахунку (межі); price — поточна ціна
  клієнта, після вибору — ціна обраної пропозиції. Межі: ceil(0,7·quote)…floor(1,5·quote).
- TaxiOrderOffer + bid_price, bid_expires_at, eta_s. Статуси: pending → bid → accepted | expired | declined.
- Водій: POST /driver/offers/{id}/accept { price?, lat?, lng? } — без ціни = «Беру за ціну клієнта». Фіксований
  парк — лише ціна клієнта (409 FIXED_PRICE). Замовлення 'fixed' + ціна клієнта → призначення одразу (як було).
  Інакше — пропозиція 'bid' на 60 с; поки вона жива, водій «зайнятий» для розсилки і бачить лише її. Відкликати —
  decline. Згасла/не обрали — offerWaiting (доступ до наступних). Відповідь: { order|null, offer }.
- Клієнт: POST /orders { quote_id, price? }; POST /orders/{id}/price { price } — змінити ціну під час пошуку
  (відхилені водії знову отримують пропозицію, push усім pending); POST /orders/{id}/choose { offer_id } — вибір =
  згода (accepted, ціна = bid). Order (searching): price, quote_price, price_min, price_max, bids[] (offer_id, price,
  eta_s, expires_at, driver, vehicle), drivers_offered. Push клієнту на нову пропозицію.
- Прибрати: confirm/reject, confirm_expires_at, client_confirmed_at, AWAITING_CLIENT (замінено вибором).
- Будильник orders.bid-alarm → expireBids. Боти: «Беру за ціну клієнта»; тестувальник обирає сам.
- Мін. збірка клієнта — env TAXI_CLIENT_MIN_BUILD (Railway) після релізу taxiMobile.
- 09.12 користувач: налаштування парку — у SaaS. Рішення: режим ціни (pricing) — як «accepting»: ядро
  PUT /integration/parks/{external}/pricing + адмінка ядра; SaaS (park-react-spa, TaxiGarage ConnectionController +
  сторінка підключення) — перемикач. Межі ціни — рівень платформи (одне замовлення — водії кількох парків), не парк.
- 09.12 зроблено в ядрі (ще не компілювалось): міграція 20261209*_taxi_bidding (park.pricing, order.quote_price/pricing,
  offer.bid_price/bid_expires_at/eta_s; прибрано confirm_*), order-status (BID_SECONDS, priceBounds, etaSeconds),
  OrderService (create+price, setPrice, choose, accept→bid/assign, expireBids, freeDrivers), Dispatch (pricing, bidding,
  closeOffers→freed, repriced), ClientNotifier.newBid, i18n, клієнтський вигляд bids + /price, /choose.
- 09.12 ЯДРО ТОРГУ ЗРОБЛЕНО (не задеплоєно): + водій accept { price?, lat?, lng? } → { order|null, offer }; Offer +
  price_min/max, can_bid, bid{price,expires_at,eta_s}, статус 'bid'; DriverOrder без confirm_expires_at; ParksService
  pricing + PUT /integration/parks/{ext}/pricing + адмінка (PATCH pricing, перемикач у Park.tsx «Замовлення й тариф»);
  боти: «Беру за ціну клієнта», тестувальник обирає. Тести: «перший виграв» тепер для парку fixed; нові: ринок
  (список, вибір, решта вільні), одна пропозиція одночасно (bidding), зміна ціни (декліновані знову), згасання 60 с,
  парк fixed → FIXED_PRICE. 228 зелені, check — ок.
- 09.12 контракт taxiMobile/docs/api.md: «Ринок за поїздку», Offer (bid, can_bid, межі), accept { price?, lat?, lng? },
  /orders/{id}/price, /choose; confirm/reject прибрано.
- 09.12 SaaS ЗРОБЛЕНО (park-react-spa, не задеплоєно): міграція 2026_12_09_100000 taxigarage_parks.pricing;
  TaxiGarageApi::setPricing, ParkConnection::setPricing (+pricing у remember/view), PUT /api/taxi-garage/v1/connection/pricing
  (throttle taxi-garage-pricing, section:taxi_garage), перемикач «Торг: водії пропонують свою ціну» на
  TaxiGarageSettingsPage, переклади uk/ru/en, тест у ParkConnectionTest. У репо SaaS були чужі незакомічені зміни
  (LandingApi) — не чіпав.
- 09.12 taxiMobile ЗРОБЛЕНО (не релізнуто): Order + quotePrice/priceMin/priceMax/bids (OrderBid), priceBounds();
  OrderRepository.create(…, price), setPrice, choose (confirm/reject прибрано); HomeViewModel: price (−/+10 грн у
  межах, скид при новому розрахунку), onChooseBid, onSearchPriceStep, тост «Нова пропозиція водія»; QuoteSection —
  «Ваша ціна» PriceStepper; OrderCard (пошук) — «Ваша ціна» −/+, список BidRow (водій ★, авто, ~N хв, приймає,
  ціна, «Обрати»), «Водії бачать замовлення…»; рядки uk/ru/en, тексти згоди прибрано. Ядро: price у POST /orders
  тепер nullish.
- 09.12 kmp ЗРОБЛЕНО (не релізнуто): TaxiOffer + priceMin/priceMax/canBid/bid (TaxiBid), TaxiAcceptResult;
  accept(offerId, price?, lat?, lng?) — точка з LocationTracker (дозвіл, ≤3 с); TaxiOfferSheet: «Ціна клієнта N ₴»,
  «Ваша ціна» −/+10 (canBid), кнопки «Беру за N ₴» / «Запропонувати N ₴», «Відхилити»; після відповіді —
  BidWaiting «Чекаємо вибору клієнта · N ₴ · S с» і «Відкликати»; OfferCard теж показує BidWaiting. Згоду 60 с з
  TaxiOrderSheet прибрано. Рядки uk/ru/en.
- ЛИШИЛОСЬ: деплой ядра (пуш користувача; міграція taxi_bidding прибирає confirm_* — старі taxiMobile 0.5.9 / kmp 2.0.41
  після деплою не бачать згоди, а прийняття водієм у них стає пропозицією без вибору → потрібні нові збірки одразу);
  деплой SaaS (пуш); релізи taxiMobile 0.6.0 (26) і kmp 2.0.42 (240); TAXI_CLIENT_MIN_BUILD=26 на Railway.
- 09.12 Безпечний перехід: окрема міграція 20261209120000_existing_parks_fixed_pricing — наявні парки 'fixed'
  (старі застосунки в сторах працюють як раніше: перший, хто взяв, везе). Після релізу нових застосунків парк вмикає
  торг у SaaS (Taxi Garage → «Торг») чи адмінці таксі. Тести 228 зелені. (Скидання локальної бази — заборонено
  дозволами, не знадобилось.)
- Коміти: core — «Таксі: ринок за поїздку — ціна клієнта, пропозиції водіїв, вибір клієнта; режим ціни парку»;
  park-react-spa — «Taxi Garage: перемикач торгу (режим ціни парку)»; taxiMobile — «Ринок: своя ціна, пропозиції
  водіїв, «Обрати»»; kmp — «Таксі: відповідь своєю ціною, «Чекаємо вибору клієнта»».
- 09.12 ядро й SaaS на проді. Android: taxiMobile 0.6.0 (26), kmp 2.0.42 (240) — у production. iOS — заливка в TestFlight.
  App Store taxiMobile: 0.5.9 ще WAITING_FOR_REVIEW → для 0.6.0 треба знову зняти 0.5.9 з черги (питаю користувача).
- 09.12 користувач: вимкнути parkService (старий сервіс реального часу на Railway). Перевірив: taxiMobile і kmp 2.0.37+
  ходять у txcore; Laravel-модуль таксі ще шле події в TAXI_REALTIME_URL (RealtimeSignals, помилка лише в лог) і дає 426
  старим клієнтам за TAXI_CLIENT_UPDATE_REQUIRED. Рекомендація: спершу прибрати TAXI_REALTIME_URL/SECRET з env Laravel,
  потім зупинити (не видаляти) parkService; CLI railway тут немає — робить користувач.
- 09.12 користувач: (1) клієнту з самого початку — орієнтовна ціна; (2) чи може парк налаштувати ціноутворення
  (подача, за км, математика). Перевірив: розрахунок = база + км·perKm + хв·perMinute, не менше minimum (fare-calculator);
  ціна для клієнта — СЕРЕДНЄ тарифів парків, що покривають поїздку (pricing.service, averageTariff). Тариф парку
  змінює лише адмінка таксі (Park.tsx); у SaaS / integration API тарифу немає. «Подачі за км» (порожній пробіг до
  клієнта) в моделі немає. Ціна розрахунку вже показується одразу й стоїть стартовою «Ваша ціна». Чекаю відповіді.
- 09.12 рішення користувача: водієві одразу підставляти рекомендовану ціну (з подачею). Задум: тариф парку +
  pickup_free_km, pickup_per_km; Offer водія — pickup тарифу його парку; kmp рахує відстань до подачі (по прямій ×1,4,
  як ETA ядра) і ставить «Ваша ціна» = ціна клієнта + (км − безкоштовні) × за км, у межах; парк без торгу — без доплати.
  Тариф (база, км, хв, мінімум, подача) — у SaaS: PUT /integration/parks/{ext}/tariff + форма в Taxi Garage.
- 09.12 користувач: рекомендована ціна — в МОДУЛІ ЦІНОУТВОРЕННЯ ядра, усереднено по тарифах усіх парків території
  (як розрахунок). Пізніше — статистика Uklon для корекції ціни (відкрите на майбутнє). Переробляю: замість
  offer.pickup у застосунку — PricingService.recommendedBid; водій отримує її запитом із своєю точкою.
- 09.12 ЯДРО (не задеплоєно): TaxiPark.pickupFreeKm (2) / pickupPerKm (0) — міграція park_pickup_tariff; Tariff +
  подача, averageTariff; pricing/bounds.ts (межі — у модулі ціноутворення, order-status реекспортує);
  geo/road-distance.ts (distanceM × 1,4; ETA через нього); PricingService.recommendedBid(trip, driver) — ціна клієнта
  + max(0, км − free)·per_km за середнім тарифом парків поїздки, у межах; GET /driver/offers/{id}/recommendation
  ?lat&lng → { price, pickup_m, eta_s } (парк fixed — ціна клієнта). PUT /integration/parks/{ext}/tariff (база, км,
  хв, мінімум, подача); parkView + tariff; адмінка — поля подачі, «Посадка» замість «Подача» для base. Тести 230.
- 09.12 kmp (не релізнуто): при відкритті пропозиції — GET /offers/{id}/recommendation з точкою (≤3 с) →
  state.recommendedPrice → одразу в «Ваша ціна» (водій може змінити), підпис «Рекомендовано з подачею: N ₴».
- 09.12 SaaS (не задеплоєно): міграція 2026_12_09_140000 taxigarage_parks.tariff (json); TaxiGarageApi::setTariff,
  ParkConnection::setTariff (+tariff у remember/view), PUT /connection/tariff (валідація, throttle taxi-garage-tariff),
  картка «Тариф» на TaxiGarageSettingsPage (6 полів), переклади. Тариф з'являється після «Звірити» (refresh) — коли
  ядро віддає tariff у park.
- ЛИШИЛОСЬ: пуш ядра (міграція park_pickup_tariff) і SaaS користувачем; потім kmp 2.0.43 (242) з рекомендованою ціною;
  iOS: taxiMobile 0.6.0 і kmp — після TestFlight на рев'ю (taxiMobile 0.5.9 у черзі — питання користувачу);
  TAXI_CLIENT_MIN_BUILD=26; parkService — зупинити (після прибирання TAXI_REALTIME_URL у Laravel).
- 09.12 ядро й SaaS (тариф, рекомендована ціна) на проді. kmp 2.0.43 (242) Android — production; iOS — у роботі
  (TestFlight → рев'ю). taxiMobile 0.6.0 (26) — TestFlight; на рев'ю — після рішення про 0.5.9 у черзі.
  Користувач прибрав parkservice-production (але /health ще 200 на момент перевірки) і TAXI_LOCATION_SECRET — ядро
  /health location:true (секрет у txcore лишився; потрібен ядру для позиції авто).
- 09.12 taxiMobile 0.6.0 (26) — на рев'ю Apple (0.5.9 знято). Правило користувача: попередню в черзі завжди знімати (пам'ять app-store-replace-pending).
- 09.12 kmp 2.0.43 (242) — на рев'ю Apple (2.0.41 знято з черги за правилом). Усі релізи задачі відправлено; лишилось: схвалення Apple, торг у кабінеті, TAXI_CLIENT_MIN_BUILD=26, зупинка parkService.
- 09.12 користувач поставив TAXI_CLIENT_MIN_BUILD=26 (iPhone до схвалення 0.6.0 бачить «Оновіть» — попередив,
  користувач: «не парся»). ЗАВЕРШЕННЯ: усе задеплоєно/залито; лишилось лише схвалення Apple (0.6.0, 2.0.43),
  торг і тариф у кабінеті, зупинка parkService (ще відповідав 200). Changelog: changelog/2026-12-09/taxi.md (2 записи).
  Коміт (якщо ще не): «Таксі: ринок за поїздку, режим ціни й тариф парку з подачею, рекомендована ціна водія».
