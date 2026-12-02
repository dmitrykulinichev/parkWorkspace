# Частина 07 — Оцінки поїздки

Переносимо як є. Контракт — `taxiMobile/docs/api.md`. Код Laravel: `app/Taxi/Ratings/RatingService.php`,
`Client\OrderController::rate`, `Driver\OrderController::rate`, тести `OrderFlowTest::test_both_sides_rate_once…`,
`test_rating_rules`.

## Що робить Laravel

`POST /client/orders/{id}/rating` (своє замовлення, інакше 404) і `POST /driver/orders/{id}/rating` (замовлення, де
водій — ця людина) → `204`. Тіло: `stars required|integer|between:1,5`, `reasons nullable|array`, `reasons.*
string|in:<причини сторони>`, `comment nullable|string|max:255`. Правила: лише `completed` і не пізніше 24 год після
`finished_at` (`409 NOT_RATEABLE`); причини — лише для 1–3 зірок (`422 reasons`); один раз від сторони
(`409 ALREADY_RATED`). Причини: клієнт — `rude, dirty_car, unsafe_driving, late, other`; водій — `late, rude, dirty,
other`. Рейтинг — середнє останніх 100, до 0,1. Особливості перевірки (tinker — `hands/rating-laravel-validation.log`):
`stars: true` проходить (як 1); `reasons` об'єктом — теж масив; помилки елементів (`reasons.0`, `reasons.1`) —
**після** всіх полів (звірено живим запитом).

## Підзадачі

| # | Що | Стан |
|---|---|---|
| a | `OrderRatings.rate` + причини, тексти | готово 2026-11-26 |
| b | Маршрути `rating` клієнта й водія | готово 2026-11-26 |
| c | Тести-відповідники; порівняння з Laravel | готово 2026-11-26 |

## Рішення по ходу

- `src/ratings/order-ratings.ts` — `rate`, `RATING_REASONS`, `RATE_WITHIN_HOURS`; `src/ratings/rating-body.ts` —
  спільне тіло (`ratingBody('client'|'driver')`).
- Нові правила перевірки: `requiredIntegerBetween` (`true` → 1, як `FILTER_VALIDATE_INT`), `nullableArray`
  (об'єкт — теж), `eachStringIn(field, values)` — правило `field.*` (помилки `field.N` — у кінці, як Laravel).
- **Пастка zod** (тричі за день): `z.any()…transform()` у `z.object` при відсутньому ключі дає «expected
  nonoptional» — для необовʼязкових правил потрібен `.optional().transform(v => v ?? null)` після перетворення.
- Тести — 2 у `test/driver-flow.test.ts` (усього 108, `hands/core-check-27.log`); порівняння — 115/115
  (`hands/compare-09.log`; оцінка водія живим запитом — лише 401).

**Частину 07 завершено.**
