# Частина 09 — Відгуки з язичка застосунку

Переносимо як є. Код Laravel: `app/Taxi/Feedback/FeedbackInbox.php`, `Http/Controllers/Client/FeedbackController.php`,
`Models/TaxiFeedback.php`, міграція `2026_11_24_100000_taxi_create_feedback_table.php`, тест
`tests/Taxi/Feature/FeedbackTest.php`. Адмінський список (`GET /admin/feedback`) — з частиною «адмінка».

## Що робить Laravel

`POST /client/feedback` → 204, **без обов'язкового входу**: з дійсним токеном — прив'язується до клієнта, без нього чи
з застарілим — анонімно. Ліміт 20/хв з IP. Повтор того самого `uuid` (офлайн-черга телефона) — не дублює
(`firstOrCreate`). Поля: `uuid required|uuid`, `kind required|in:bug,idea`, `text required|string|max:2000` (обрізано),
`screen ≤64`, `dialog ≤255`, `order_id nullable|integer`, `app_version ≤32`, `os ≤64`, `device ≤128`, `written_at
nullable|date`, `context nullable|array|max:40`, `context.* nullable|string|max:200`. Особливості (tinker —
`hands/feedback-laravel-validation.log`): `written_at` числом — не дата; рядок без поясу — UTC; помилки
`context.<ключ>`.

## Підзадачі

| # | Що | Стан |
|---|---|---|
| a | Таблиця `taxi_feedback` | готово 2026-11-26 |
| b | `FeedbackInbox` (`accept`, `latest`) + `POST /client/feedback` | готово 2026-11-26 |
| c | Тести-відповідники; порівняння з Laravel | готово 2026-11-26 |

## Рішення по ходу

- `src/feedback/{feedback-inbox, feedback.controller, feedback.module}.ts`; міграція `…_feedback`.
- Нові правила: `nullableInteger`, `nullableDate` (без поясу — UTC; число — не дата), `nullableStringMap(max)` +
  `eachNullableString(field, max)` (правило `field.*`).
- Повтор `uuid` — `upsert` з порожнім `update` + перехоплення P2002 при одночасних повторах.
- Тести — `test/feedback.test.ts` (5; список для адмінки — через сервіс); усього 119 (`hands/core-check-29.log`).
  Порівняння — 124/124 (`hands/compare-10.log`; пише лише в локальні бази, фіксований `uuid`).

**Частину 09 завершено.**
