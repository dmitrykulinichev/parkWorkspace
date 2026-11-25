# Лад у трекерах: інтеграція окремо, керування сервером окремо

**Мета:** дві різні речі — дві зрозумілі папки без перетину.
- **Інтеграція парку з Traccar** (будь-який сервер, токен парку, кабінет парку) — зараз `app/Trackers`.
- **Керування нашим GPS-сервером** (суперпарк: стан сервера, диск, бекап) — зараз `app/Gps`, з дублем «парки/пристрої».
Заодно — зразок для наступних інтеграцій (Telegram, Uklon) в одній папці.

## Схема (пропозиція — чекає погодження)

| Було | Стане | Що всередині |
|---|---|---|
| `app/Trackers` (`App\Trackers`) | `app/Integrations/Traccar` (`App\Integrations\Traccar`) | без змін за суттю: підключення, трекери ↔ авто, карта (шар), команди, тривоги → порт |
| `app/Gps` (`App\Gps`) | `app/GpsServer` (`App\GpsServer`) | лише стан нашого сервера (вкладка «Сервер»); «Парки», «Пристрої», `gps_connections`, свій TraccarClient — прибрати |
| `resources/js/trackers` | `resources/js/integrations/traccar` | |
| `resources/js/gps` | `resources/js/gps-server` | лише ServerTab |
| `tests/Trackers`, `tests/Gps` | `tests/Integrations/Traccar`, `tests/GpsServer` | |

Не змінюється (щоб не ламати прод і дані): таблиці `trackers_*`, URL API `/api/trackers/v1`, дозвіл `trackers.view`,
ключі `.env` `TRACKERS_*`, `GPS_*`, адреси сторінок `/traccar-*`. Перейменування цього — окремо й лише якщо треба.

## Кроки
- [x] 1. Погодити схему (користувач: «папка інтеграції, а в ній Traccar, Telegram, Uklon»; «гарна ізоляція й логічна структура»)
- [x] 2. Перевірити прод — superpark API мені недоступний; рішення: таблицю gps_connections НЕ видаляти, лише код: чи є в `gps_connections` те, чого нема в `trackers_connections`
- [x] 3. Перенос `app/Trackers` → `app/Integrations/Traccar` (namespace, провайдер у config/app.php, AppServiceProvider, тести, фронт)
- [x] 4. `app/Gps` → `app/GpsServer`, прибрати парки/пристрої (+ міграція видалення `gps_connections`, якщо порожня/непотрібна)
- [x] 5. Тести (повний набір 556 ✓), документація, список файлів для викладки (що видалити на сервері)
