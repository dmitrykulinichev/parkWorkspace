# Права на модулі кабінету на бекенді

Мета: бекенд `/api/v1` перевіряє ті самі пермішени, що й меню кабінету (deny-конвенція), — модулями,
починаючи з фінансів. Джерело — `workspace/backlog/backend-module-permissions.md`.

**Поточний крок:** власник викладає (24.11). Через кілька днів: «продовжуємо задачу backend-module-permissions» → прочитати звіти «🛡 Доступ: було б 403» у DiDi Log, виправити, увімкнути блокування, потім права на дії.

## Схема (пропозиція)
- Одне правило доступу: `can(X) && !can('deny:X')` — клас `App\Services\SectionAccess` (його ж бере `EnsureUklonAccess`).
- Middleware `section:<пермішен>[,<пермішен>…]` (будь-який з переліку) на групу маршрутів, а не в методах.
- Маршрут перевіряє **той самий пермішен, що й пункт меню сторінки**, яка його викликає → ніхто не втрачає те,
  що зараз бачить. Спільні маршрути — OR (напр. driver-earnings: earnings АБО payouts).
- Режим `report` → `enforce` (конфіг): спершу лише лог «було б 403» (хто, маршрут, пермішен) кілька днів на проді
  — це і є звірка ролей на бою; потім увімкнути.
- CRUD-пермішени (`transactions.create` тощо) — не цим етапом: фронтенд їх не перевіряє, увімкнення зламає роботу.

## Фінанси (етап 1)
| Маршрути | Пермішен |
|---|---|
| transactions | finance-transactions (+ finance-driver-deposits — сторінка залогів читає) |
| manual-trips | finance-manual-trips (+ finance-driver-deposits — сторінка залогів читає) |
| driver-expenses | finance-driver-expenses |
| bonuses-penalties | finance-bonuses-penalties |
| driver-debt-plans, debt-payments | finance-driver-debt-plans (+ наявні driver_debt_plans.* у контролері) |
| staff-payments | finance-staff-payments |
| driver-payouts | finance-driver-payouts |
| driver-earnings | finance-driver-earnings, finance-driver-payouts |
| vehicle-earnings, vehicle-economics | finance-vehicle-earnings (+ finance-park-economics — сторінка парку читає) |
| park-economics | finance-park-economics |
| driver-deposits | finance-driver-deposits |
| billing | billing |
| finance/settings, finance/history | finance (рішення 24.11) |

## Кроки
- [x] Схема: власник — «зроби правильно», головне нічого не зламати + закрити відкриті ендпоінти
- [x] Публічні: throttle на вхід кабінету, активацію, реєстрацію з лендингу парку (прод)
- [x] SectionAccess + middleware `section` + спостереження (`config/sections.php`), тести
- [x] Сторож `CabinetRoutesDeclareSectionTest` + перелік `cabinet-routes-pending.php` (299 на старті)
- [x] Фінанси + billing: маршрути, тести; меню «Налаштування» економіки — за `finance`
- [x] Решта модулів: усі ~510 маршрутів кабінету оголошують розділ; перелік-сторож порожній
- [x] Дірки в контролерах: сповіщення в чужий парк, файли чужого парку / довідника моделей, Telegram чужого акаунта
- [x] Тести: TestCase::grantAllSections, SectionAccessTest, CabinetOwnershipTest; повний прогін зелений; vite build ок
- [x] doc (розділ 9), CLAUDE.md, changelog
- [ ] Деплой (власник) + /clear
- [ ] Кілька днів читати «🛡 Доступ: було б 403» у DiDi Log; несподіване — додати розділ через кому
- [ ] Звузити `observe` (спершу finance, billing, park, telegram, trackers) → блокування
- [ ] Права на дії (домовлено 24.11, робити після звірки):
  1. бекенд — права, які фронтенд уже перевіряє: `transactions.create/edit/delete`, `settings.edit` («Команда», новини) — тим самим механізмом зі спостереженням;
  2. водії й авто — `drivers.*` / `vehicles.*`: ховати кнопки на фронтенді + перевірка на бекенді, лише після того, як звіти покажуть реальні ролі (кнопки зникнуть одразу, спостереження тут не рятує).
- [ ] Ієрархія ролей у «Команді» (працівник із розділом park може призначити Admin)
- [ ] Деплой у режимі report, зібрати лог, звірити
- [ ] enforce для фінансів
- [ ] Далі модулями: водії → авто → звіти → system → решта

## Рішення
1. «Налаштування» економіки — за `finance` (бек і меню).
2. Спостереження перед блокуванням — так, для кожного модуля.
