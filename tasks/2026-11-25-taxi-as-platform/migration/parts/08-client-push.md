# Частина 08 — Push клієнтам (FCM проєкту таксі)

Переносимо як є. Не міжсистемне: Firebase-проєкт таксі свій (`g24-taxi`). Код Laravel:
`app/Taxi/Push/{ClientNotifier, ClientPushSender, FcmClientPushSender}.php`, тексти `orders.client_push_*`, тести
`OrderFlowTest::test_client_gets_push_on_each_step_in_own_language`, `…no_drivers_and_dead_token_is_dropped`,
`test_device_moves_to_the_last_account_that_registered_it`.

## Що робить Laravel

`ClientNotifier::orderChanged` — на `accepted`, `arrived`, `in_progress` (started), `completed`, `no_drivers`,
`cancelled` водієм: видимий push на всі пристрої клієнта (`taxi_client_tokens.push_token`) мовою пристрою
(`push_locale`, типово uk); `data { type: taxi_order_status, order_id, status }`; один слот у шторці на замовлення
(`android.notification.tag`, `apns-collapse-id` = `taxi_order_{id}`); канал Android `taxi_order_status`. Після
відповіді (`PushOutbox`). Мертвий токен (FCM 400/404 з `UNREGISTERED` / `registration token`) — прибирається;
недоступність FCM — ні. FCM HTTP v1, токен доступу — JWT RS256 ключем сервісного акаунта, кеш ~50 хв.

## Підзадачі

| # | Що | Стан |
|---|---|---|
| a | `ClientPushSender` + `FcmClientPushSender` (jose, токен доступу в пам'яті) | готово 2026-11-26 |
| b | `ClientNotifier` (замість заглушки), тексти uk/ru/en | готово 2026-11-26 |
| c | Тести-відповідники + тести відправника | готово 2026-11-26 |

## Рішення по ходу

- `src/push/client-push-sender.ts`, `src/push/client-notifier.ts`; змінна `TAXI_FCM_CREDENTIALS_FILE` (шлях до JSON
  ключа; порожній/немає — лог «unreachable», push не йде, нічого не падає).
- Тести: 3 відповідники в `test/driver-flow.test.ts` (підмінений відправник), 3 — `test/fcm-client-push-sender.test.ts`
  (ключ генерується в тесті, мережа підмінена). Усього 114 (`hands/core-check-28.log`).
- Живим запитом із Laravel не порівнюється (push не видно у відповіді); справжній push на пристрій — перевірити при
  переключенні.

**Частину 08 завершено.**

## Відкрито (до узгодження)

- Railway: ключ сервісного акаунта — файлом (як зараз) чи вмістом у змінній середовища — вирішити з деплоєм.
