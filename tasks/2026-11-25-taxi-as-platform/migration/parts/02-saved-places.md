# Частина 02 — «Мої адреси» (дім, робота, нещодавні)

Переносимо як є. Контракт — `taxiMobile/docs/api.md`. Статус маршрутів — `../inventory.md`.

## Що робить Laravel (зібрано 2026-11-26)

Код: `app/park-react-spa/app/Taxi/Clients/SavedPlaces.php`, `Models/TaxiClientPlace.php`,
`Http/Controllers/Client/SavedPlaceController.php`, `routes/client.php` (36–38), міграція
`2026_11_21_120000_taxi_create_client_places_table.php`, тест `tests/Taxi/Feature/SavedPlacesTest.php`.

**Таблиця `taxi_client_places`:** `id`, `client_id` (FK → `taxi_clients`, cascade), `kind` varchar(10) `home|work`,
`address` varchar(255), `lat`/`lng` decimal(10,7), `place_id` varchar(300) null, `created_at`/`updated_at`;
унікальний (`client_id`, `kind`) — по одній адресі кожного виду.

**Маршрути** (усі з `AuthenticateTaxiClient`):

| Маршрут | Що робить |
|---|---|
| `GET /client/saved-places` | `{ home: Point\|null, work: Point\|null, recent: Point[] }`; `recent` — 3 різні (за `to_address`) призначення з останніх 20 **завершених** замовлень, новіші першими (`OrderService::recentDestinations`) |
| `PUT /client/saved-places/{kind}` | `updateOrCreate` за (`client_id`, `kind`) → `200 { place: Point }` (відповідь — з запиту, без округлення бази) |
| `DELETE /client/saved-places/{kind}` | видаляє, якщо є → `204` |

`Point` = `{ address, lat, lng, place_id }` (`lat`/`lng` — числа; з бази — округлені до 7 знаків).

`{kind}` обмежено `whereIn(home, work)` на рівні маршруту: інше — `404` **до** перевірки токена.

**Перевірка `PUT`:** `address required|string|max:255`, `lat required|numeric|between:-90,90`,
`lng required|numeric|between:-180,180`, `place_id nullable|string|max:300`. Числа приймаються й рядками
(`"50.4"`, `"1e1"`, `".5"`; не `"0x1A"`, не `true`). Перевірено в tinker — `hands/places-laravel-validation.log`.

**Видалення акаунта** (`ClientAuthService::deleteAccount`) викликає `SavedPlaces::forgetClient` — це 4.1f.

## Підзадачі

| # | Що | Стан |
|---|---|---|
| a | Таблиця `taxi_client_places` (Prisma + міграція) | готово 2026-11-26 |
| b | `SavedPlaces` (forClient, save, forget, forgetClient) | готово 2026-11-26 |
| c | Маршрути `GET/PUT/DELETE`, `kind` лише `home|work` (404 до токена), Swagger | готово 2026-11-26 |
| d | `recent` — з замовлень | готово 2026-11-26 (05, g) |
| e | Тести-відповідники `SavedPlacesTest` (крім `recent` і видалення акаунта — з d і 4.1f) | готово 2026-11-26: 5 тестів, разом 38 |
| f | Порівняння з Laravel (`tools/compare.mjs`) | готово 2026-11-26: 58/58 збіг |

## Рішення по ходу

- **Код:** `core/apps/api/src/clients/saved-places.ts` (сервіс), `saved-places.controller.ts`, `src/geo/point.ts`
  (`Point` — спільний для замовлень і місць). Міграція `…_saved_places`. Лишились у модулі клієнтів — як у Laravel
  (`App\Taxi\Clients`).
- **`kind` у маршруті:** два шляхи (`saved-places/home`, `saved-places/work`) замість параметра — тоді інше
  (`/gym`) дає 404 до перевірки токена, як `whereIn` у Laravel. Вид береться зі шляху маршруту.
- **404 немає маршруту** (спільне API): текст Laravel `The route <шлях> could not be found.` замість
  `Cannot PUT …` Nest.
- **Нові правила перевірки:** `rules.nullableString(max)`, `rules.requiredNumericBetween(min, max)` (як `is_numeric`
  PHP; рядок-число → число); тексти `validation.numeric`, `validation.between.numeric` uk/ru/en.
- **Свідома відмінність:** Laravel для нечислового рядка довше за межу `between` додає ще й текст «має бути від…»
  (рахує довжину рядка) — випадковість Laravel, не переносимо; клієнт таких значень не шле.
- **`recent` = `[]`** до перенесення замовлень (d) — у коді коментар.
- **Порівняння з токеном:** `tools/seed-compare-client.sh` створює однакового локального клієнта (вигаданий номер
  `+380000000999`, токен 64×`c`) в обох базах; `compare.mjs` порівнює й запити з токеном (профіль, адреси),
  без `id` і без debug-полів Laravel. Лише локально.

## Відкрито (до узгодження)
