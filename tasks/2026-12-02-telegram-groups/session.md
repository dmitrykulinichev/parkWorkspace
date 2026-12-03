- 2026-12-02 — власник: дублювати нових водіїв у Telegram-групу персоналу (окрема група без водіїв). Зроблено функцію групи
  new_candidate: подія App\Events\DriverApplicationReceived (LandingRegistration, лише новий кандидат) → Listeners\PostNewCandidate
  (ім'я, телефон, UTM, сайт, посилання на /drivers). Тести NewCandidateTest, LandingApiTest (подія 1 раз).
- Власник: «всі розсилки в профілі доступними для груп, я сам вирішу». Функції report_<ключ> для 7 розсилок
  (config/telegram.php), SubscriptionManager::processGroups після розсилки людям: звіт парку — у групи парку (файл/текст);
  «кілька парків» — один звіт на групу по парках, де підключено цей chat_id. outgoing_features оновлено. Тест SubscriptionGroupsTest.
- 2026-12-02 — власник: групи винести в сайдбар. TelegramIntegrationSettings отримав `section` ('bot'|'groups'|'all'):
  /telegram-settings — бот/діагностика/вебхук/функції; нова сторінка /telegram-groups (pages/TelegramGroups) — групи;
  меню «Інтеграція Telegram → Групи» (+ ru/en), посилання «немає груп» → /telegram-groups. Функції в картці групи —
  два блоки: «Команди й сповіщення» і «Розсилки звітів» (report_*, без префікса «Розсилка:»). Кожна сторінка зберігає
  налаштування цілком зі свіжого завантаження. Збірка фронту OK; візуально не перевірено (вкладка розлогінена).
- 02.12 (блог): у групі «Київ» «Основна група» ввімкнено new_candidate, report_top_earnings, report_weekly_top_earnings_parks
  (дані для статей 07.12 і 13.12). Демо-кандидат «Ірина Коваль» +380671234570 через kyiv.taxi.pl.ua (utm facebook/cpc).
  Борг: сторінка «Групи Telegram» (TelegramIntegrationSettings) не перекладена en/ru — тексти зашиті українською.
