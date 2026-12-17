# Google Analytics: виправити все (огляд — tasks/2026-12-16-search-console-review/ga-findings.md)

- [x] 1. taxi.pl.ua: облік app_store_click після переходу на /go — виправлено в ga.js (чекає викладки сайту)
- [~] 2. Основні події (конверсії) в GA: taxi.pl.ua app_store_click; dididrive — анкета; g24.com.ua — заявка/реєстрація
      (зміна налаштувань GA — чекає дозволу власника)
- [x] 3. Свій трафік: фільтр Internal Traffic (IP власника) активний на 4 ресурсах; ga.js taxi і dididrive — не шлють з localhost (чекає викладки)
- [x] 4. Боти — GA сам відкидає відомих ботів; дата-центри (Boardman, Ashburn, Шанхай) IP-фільтром не прибрати — дивитись звіти з порівнянням «Україна»
- [x] 5. app.g24.com.ua: заголовок вкладки за розділом меню (hooks/usePageTitle.js, Layout.jsx) — чекає збірки й викладки public/build
- [ ] 6. Застосунок водія B (kmp): Firebase Analytics НЕ підключено (лише auth, messaging, crashlytics) — нова функція + оновити декларації даних у сторах → рішення власника
- [x] 7. g24.com.ua 404: /product/* (чужий старий сайт на домені) і /service-visit (1 перегляд) — 404 правильний, нічого не робимо
- [~] 8. (задача 2026-12-16-dididrive-seo-social) dididrive.taxi.pl.ua — максимально причесати під пошуковики й соцмережі (SEO, OG,
      розмітка даних schema.org)

Поточний крок: чекаю — (а) поява подій у GA для позначки основними (app_store_click — 17.12), (б) рішення власника щодо аналітики в застосунку B, (в) викладка; далі — 8 (dididrive SEO).
