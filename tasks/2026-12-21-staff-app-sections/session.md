# Сесія: застосунок (режим персоналу) — доступ за розділами кабінету

## 21.12.2026

### З'ясовано
- Питання власника: чи діють у застосунку обмеження, задані в кабінеті (Володимир Профатило, Admin у DiDiDrive, з
  прямими `deny:` — виплати, графік, задачі, парк, Uklon, Telegram, карта, ТО-звіти тощо). Відповідь — **ні**:
  - сервер: `/api/driver/v1/staff/*` (`routes/driver_app/staff.php`, група `driver-api, auth:sanctum, app.client,
    app.context`) пускав будь-яку роль парку, крім водія; контролери `DriverStaff*` пермішенів не перевіряли
    (виняток — плитка «без застави» через `DriverDepositService::userCanAccess`);
  - застосунки (KMP `kmp/shared`, старий `mobile/app`) знають лише ролі людини в парках (`Membership.roles`),
    пермішенів не отримують і нічого за ними не ховають.
- `ResolveAppContext` підставляє в запит `Driver` (`setUserResolver`), якщо людина ще й водій; справжня людина —
  `$request->attributes->get('app_user')`. Через це `section`-middleware падав 500 (TypeError) — знайдено тестом
  `DriverStaffMaintenanceApiTest::test_create_uses_real_user_even_when_person_is_also_a_driver`.
- KMP: `StaffDtos.weekExpensesTotal: Double = 0.0` — не nullable; явний `null` у JSON зламав би розбір → без доступу
  віддаємо 0.

### Рішення
- Власник: «спочатку сервер, без зайвих тестів і коду; застосунок — потім (токени тижня закінчуються)»; потім
  «заверши сервер (перевірка, тести)».
- Правило те саме, що у вебкабінеті (`docs/architecture-multitenancy-permissions.md` §9): маршрут → `section:<розділ>`
  сторінки кабінету; довідники й зведення — `section:all`; `deny:` людині перемагає роль.
- Режим спостереження (`config/sections.php`, `observe => ['*']`) діє і для застосунку: поки не знято — лише звіти
  «було б 403» у техканал, без блокування. Пряма перевірка в контролері (витрати тижня) діє одразу.

### Зроблено
| Що | Де |
|---|---|
| Розділи на всіх маршрутах `/staff/*` (таблиця нижче) | `routes/driver_app/staff.php` |
| Людина для перевірки — `app_user` | `app/Http/Middleware/EnsureSectionAccess.php` (`person()`) |
| Витрати тижня — лише з `finance-transactions` або `finance-park-economics`, інакше 0 | `DriverStaffDashboardController::summary` |
| Сторож охоплює `api/driver/v1/staff/*` (43 маршрути, усі з розділом) | `tests/Feature/Access/CabinetRoutesDeclareSectionTest.php` |
| Тест блокування: без розділу 403 → з роллю 200 → deny людині 403 (людина ще й водій) | `DriverStaffMaintenanceApiTest::test_section_access_like_web_cabinet_even_when_person_is_also_a_driver` |
| Правило для застосунку | `docs/architecture-multitenancy-permissions.md` §9 |

Повний набір: **709 OK**.

Розділи маршрутів:

| Маршрут застосунку | Розділ |
|---|---|
| `earnings`, `earnings/options` | `finance-driver-earnings`, `finance-driver-payouts` |
| `payout-records/*` | `finance-driver-payouts` |
| `driver-deposits/*` | `finance-driver-deposits` |
| `driver-expenses/*` | `finance-driver-expenses` |
| `transactions` | `finance-transactions` |
| `manual-trips` | `finance-manual-trips` |
| `schedule`, `schedule/options` | `driver-schedule` |
| `maintenance-records/*` | `vehicles.maintenance` |
| `documents/*` | `vehicles.documents`, `vehicles.list`, `drivers` |
| `POST drivers`, `drivers/{id}/set-password`, `drivers/{id}/status` | `drivers` |
| `GET drivers`, `GET drivers/{id}`, `vehicles*`, `dashboard-summary` | `all` (довідники, зведення) |

### Деплой (власник)
Лише бекенд, без міграцій і фронту: `routes/driver_app/staff.php`, `app/Http/Middleware/EnsureSectionAccess.php`,
`app/Http/Controllers/Api/DriverApp/DriverStaffDashboardController.php`, docs, тести.
Після деплою: у техканалі можуть з'явитися звіти «було б 403» від застосунку (напр. Володимир → виплати) — це
очікувано, так видно, хто чим користується без права.

### Лишилось

1. **Застосунок (KMP, новий реліз)** — ховати недоступне, щоб людина не бачила розділів, які відповідають 403:
   - сервер: віддавати розділи людини в кожному парку разом з роллю — у memberships
     (`DriverAppAuthService::buildMemberships`) поле `sections` (з `SectionAccess::sections($user)` у команді
     парку); старі версії застосунку поле ігнорують;
   - KMP: `Membership.sections` → ховати вкладки/картки/кнопки режиму персоналу за тими самими розділами
     (таблиця вище); плитки Головної — як на вебі (віджет без доступу не показується);
   - старий `mobile/app` — не чіпати (лише якщо ще в сторах).
2. **Зняти спостереження** (`config/sections.php`) — розділ за розділом, після звірки звітів у техканалі; стосується
   і кабінету, і застосунку. Рішення — власника.
3. **Зведення Головної застосунку** (`staff/dashboard-summary`): решта полів — лічильники (вільні авто/водії,
   документи, ТО, ризик графіка, пробіг сьогодні, дні народження) — за бажанням звузити за розділами разом з п.1.

### Коміт
`Застосунок, режим персоналу: доступ за розділами кабінету (ті самі пермішени й заборони, що у вебі), сторож маршрутів /staff/*, витрати тижня — лише з доступом до фінансів`

### 21.12 (продовження): блокування в застосунку
- Власник: «заблокуємо доступ до недоступного контенту… щоб застосунок не знав причин, без повідомлення "у вас немає
  доступу" — якусь невідому помилку».
- KMP показує `message` з відповіді (`ApiErrorMapping.toDomainException` → `ApiException.serverMessage`), тож
  відповідаємо 500 з тим самим текстом, що `App\Exceptions\Handler` («Сталася помилка на сервері. Спробуйте ще раз
  або зверніться до підтримки.»). Причина — лише в серверному журналі (`SectionAccess: app denied`).
- Застосунок — без режиму спостереження: блок діє одразу після деплою. **Ризик:** ролі парків, крім Owner/Admin
  (напр. Finance Director, Manager), без потрібного `*.view` втратять відповідні розділи в застосунку одразу —
  перевірити ролі парків після деплою.
- `sections` у memberships (`DriverAppAuthService::staffSections`) — для п.1 «Лишилось» (KMP).
- Тести: 709 OK. Коміт: `Застосунок, режим персоналу: блокування недоступних розділів одразу (відповідь без причини), розділи людини в memberships`

### 21.12: кабінет — спостереження вимкнено
- Власник: «вимикай режим спостереження… блокувати доступи на беку кабінету так само як для додатку».
- `config/sections.php` → `observe => []`: сервер кабінету відмовляє (403 «Немає доступу до цього розділу.») за
  будь-яким розділом без права. Раніше (з 24.11) лише звітував у техканал. Меню й раніше ховало пункти —
  тепер закриті й прямі посилання (напр. `/landing-settings` без «Лендінгу») та API напряму.
- Відповідь кабінету лишилась 403 з поясненням (на відміну від застосунку, де 500 без причини) — змінити, якщо власник захоче так само.
- Ризик: сторінка, що читає маршрут чужого розділу, у людини з частковими правами покаже помилку; ролі, крім Owner/Admin,
  без потрібних `*.view` — втратять розділи. Після деплою — стежити.
