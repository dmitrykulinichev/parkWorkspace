# SOS з авто (тривожна кнопка трекера) → застосунок і Telegram

**Мета:** тривога SOS від трекера (кнопка в авто, Traccar `alarm=sos`) — ще один різновид SOS парку: те саме коло людей
(push усім людям парку, Telegram-групи з функцією «sos»), але інше повідомлення: «в авто KA… натиснули SOS» + координати
трекера, водій — хто зараз на авті (якщо відомо).

## Що є
- SOS водія: `DriverSosController` → `SosAlertService::trigger` → `sos_alerts` (driver_id, vehicle_id, координати, push_log),
  Telegram (`getSosGroups`, sendMessage + sendLocation), push `sos_trigger` усім людям парку; закриває водій («Я в порядку»).
- Трекери: модуль `app/Trackers` (будь-який Traccar по URL+токену парку, стандартний API), прив'язка трекер ↔ авто по IMEI.
- GPS-сервер: правило SOS (крок 16) — `alarm=sos` для всіх Teltonika.
- KMP: `PushEvents` — тап лише для `sos_trigger`; при відкритому застосунку показує все `sos_*`.

## Схема (погоджено: webhook + опитування; закриває персонал у кабінеті)

Три шари, кожен знає лише свій бік; з'єднує їх один адаптер.

**1. Модуль Trackers — джерело тривог (про SOS не знає)**
- `Platform\TrackerPlatform::alarms(from, to)` → `Platform\Alarm` (id події, трекер, IMEI, тип, час, точка). Traccar —
  стандартний API: `/api/reports/events?type=alarm` + `/api/positions?id=`.
- `Alarms\AlarmListener` — порт модуля: `vehicleAlarm(VehicleAlarm)` (парк, авто, IMEI, тип, час, точка, ключ події).
- `Alarms\AlarmIntake` — єдиний вхід: тривога + підключення парку → авто по IMEI → дедуплікація (ключ сервер:id події)
  → журнал аудиту модуля → слухач (якщо підключений).
- Два шляхи в AlarmIntake:
  - `Http\...\TraccarWebhookController` — `event.forward` Traccar: секрет у заголовку, лише підключення з адресою
    сервера з налаштування (`TRACKERS_WEBHOOK_SERVER`); усі не-тривоги — одразу 200 і далі нічого;
  - `Console\PollAlarmsCommand` (`trackers:poll-alarms`, щохвилини) — будь-який Traccar; курсор
    `alarms_checked_at` у підключенні; тривоги старші 10 хв не піднімаються.
- Вимикач `TRACKERS_ALARMS_ENABLED`.

**2. SOS — продуктовий домен (про трекери не знає)**
- `Services\Sos\SosChannels` — винесено з SosAlertService: Telegram-групи парку з функцією «sos», push-токени людей
  парку, відправка, тестове перенаправлення. SOS водія користується ним же, тексти й поведінка — без змін.
- `Services\Sos\VehicleSosService` — новий різновид: `raise(vehicle, точка, ключ)` / `resolve(alert, user)`;
  повторне натискання при активному SOS цього авто — не новий сигнал. Тексти: Telegram «🆘 SOS з авто KA… — натиснуто
  тривожну кнопку» (+ водій на авті, якщо є, + точка); push `sos_vehicle_trigger` / `sos_vehicle_resolve`.
- `sos_alerts`: + `source` (driver | vehicle), `driver_id` nullable, `external_key` (унікальний у парку),
  `resolved_by` (хто з персоналу закрив).

**3. Адаптер (єдине місце, що знає обидва)** — `Services\Sos\TrackerAlarmSosBridge implements AlarmListener`:
тривога типу sos → `VehicleSosService::raise`. Реєструється в AppServiceProvider (як шар Uklon для карти).

**4. Кабінет** — сторінка «SOS-сигнали» парку: активні й історія, «Закрити» (дозвіл `sos.resolve`), обидва різновиди.

**5. KMP** — `sos_vehicle_trigger`: те саме вікно SOS, заголовок «SOS з авто», рядок водія — якщо є.
Стара версія (A): системне сповіщення видно, тап нічого не відкриває (код A не чіпаємо).

**6. GPS-сервер** — крок 17: `event.forward.url` → вебхук SaaS, секрет у `event.forward.header` (файл секретів).

## Кроки
- [x] 1. Погодити транспорт і закриття
- [x] 1а. Погодити схему модулів
- [x] 2. Бекенд SOS: SosChannels (винесено), VehicleSosService, міграція sos_alerts, кабінет /api/v1/sos-alerts (+ дозвіл sos.view), тести
- [x] 3. Trackers: Alarm/alarms(), AlarmIntake, AlarmPoller (розклад + після запитів карти), вебхук, trackers_alarms; адаптер TrackerAlarmSosBridge; тести
- [x] 3а. Фронт кабінету: сторінка «SOS-сигнали» (список, закрити), меню, i18n uk/ru/en
- [x] 4. KMP: sos_vehicle_trigger → SosPushData.fromVehicle, вікно «SOS з авто», рядки uk/ru/en, тест PushEventsSosTest
- [ ] 5. (поточний) Викладка користувачем + перевірка наживо (кнопка на стенді → Telegram «Київ»/тест-канал + push)
- [x] 6. Документація (trackers-integration.md, DRIVER_APP_API_CONTRACT.md, SERVER.md), ченджлог
- [x] 5а. GPS-сервер крок 17: event.forward → вебхук; секрет → keys/park/gps-server/saas-hook-secret.txt

## Відкриті питання
- Розклад Laravel на проді: у пам'яті «на cron не покладатися», але щоденні звіти о 10:00 ідуть — опитування працюватиме,
  лише якщо schedule:run справді щохвилини. Вебхук від цього не залежить.
