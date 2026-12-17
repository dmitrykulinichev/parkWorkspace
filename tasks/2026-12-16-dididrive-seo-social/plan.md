# dididrive.taxi.pl.ua — пошуковики й соцмережі «по максимуму» (власник 16.12)

- [x] 1. Аудит зібраних сторінок (hands/audit.txt): title/description/canonical/hreflang/OG/Twitter/JSON-LD/alt
- [x] 2. Прев'ю в соцмережах: kit/fetch.mjs готує /og/*.jpg 1200×630 для всіх картинок (логотип — на тлі його кута);
      Base.astro — og:image + secure_url/type/width/height/alt, og:locale:alternate; twitter:* як name= (було property=)
- [x] 3. 404 — noindex, без canonical і мовних пар
- [x] 4. Розмітка: WebSite (назва сайту в Google), LocalBusiness — фото парку + sameAs Telegram; JobPosting — identifier
- [x] 5. Короткі описи новин (<70 знаків) — дописуємо «Новини таксопарку … у Полтаві…»; список новин — прев'ю з фото
- [x] 6. Викладка (власник: «DiDiDrive: викласти») → перевірка: Rich Results Test (JobPosting, FAQ), прев'ю (Telegram/FB)
- [x] 7. Search Console: запит на індексацію після викладки (головна, вакансії)

Не робимо (свідомо): geo/вулиця в LocalBusiness (профіль Google — «без адреси», власник 14.12); baseSalary і
validThrough у вакансіях (оплата — відсоток, не сума; вакансії безстрокові — validThrough без перебудови зняв би їх).

Поточний крок: готово (16.12). Лишилось: викласти правку postalCode (36000) — власник «DiDiDrive: викласти».
