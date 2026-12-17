# Вакансії в кабінеті (як новини) + «Лендінг» у «Інтеграції»

Рішення власника (13.12): вакансія — окрема сутність, ні з чим не пов'язана; поля як у новини + зображення.

## Кроки
- [x] Бекенд: `park_vacancies` (міграція 2026_12_13_100000), `ParkVacancy`, `ParkVacancyService`, `ParkVacancyController`,
      маршрути `/settings/landing/vacancies*` (section:park), FileService vacancy_image, API лендінгів `GET /vacancies`,
      відбиток `/version`, сигнал перезбірки; тести `tests/Feature/ParkVacancyTest.php` + LandingApiTest (29 зелених)
- [x] Кабінет: вкладка «Вакансії» (`pages/LandingSettings/tabs/VacanciesTab.jsx`), порядок стрілками; vite build ок
- [x] Меню: «Лендінг» з «Парку» → «Інтеграції» (permission park, доступ той самий)
- [x] Сайт dididrive: вакансії з API (`[vacancy].astro` за slug, хаб /vakansii з API), прибрати CARS/VACANCY_TEXT з custom.ts;
      ru-сторінки вакансій прибрати (вакансії лише uk, як новини); fetch терпить 404 /vacancies (до викладки SaaS)
- [ ] Сайт stock (інші парки): вакансії з API — уточнити, чи робити зараз
- [ ] Порядок викладки: SaaS (FTP + міграція через /debug) → я вношу 3 вакансії DiDiDrive у кабінеті (видимо) → сайт
- [x] Changelog, коміт-повідомлення

- [x] Картинки (з фото авто кабінету, номери розмиті)
- [x] Переклади ru (бекенд, форма, сайт) — код готовий
- [x] Викладка, ru-тексти внесено, перевірено на проді

**Поточний крок (старий):** викладка SaaS (користувач) → внести 3 вакансії DiDiDrive у кабінет (тексти — dididrive-vacancies.json) → викладка сайту.

**Поточний крок:** чекаємо викладку бекенду з перекладами.
