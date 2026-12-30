# Огляд SEO всіх проєктів (22.12)
Мета: стан SEO g24.com.ua, taxi.pl.ua, dididrive; виправити знайдене.
- [x] Історія задач + живі сайти
- [x] SC + GA (findings.md)
- [x] 1. GA: фільтр нашого трафіку на g24 і dididrive (опубліковано правило + новий IP)
- [x] 2. SC dididrive: 4 запити на індексацію (решта вже в індексі)
- [x] 3. taxi.pl.ua: сторінка /robota-vodiiem-taksi (uk/ru/en) + посилання з головної/футера → dididrive
- [ ] 3а. Викладка taxi-site-deploy.sh → перевірка на проді → SC запит на індексацію (3 мови)
Відкрите: H1 /blog g24 старий (FTP views/blog або кеш); кеш статики g24 (хостинг); multiReader IP 176.36.178.175 не додано.
Поточний крок: 3а — чекаю «викладай».
- [x] 4. 404 на всіх сайтах — аудит і виправлення в коді
- [x] 4а. Викладка: taxi-site-deploy → park-landing-deploy dididrive, kyiv → console.sh --run 20-taxi-site.sh, 22-park-landings.sh → перевірка (код 404, мова, /404 напряму = 404); g24 FTP (власник)
- [x] 4б. app.g24: RobotsTag noindex, крім входу й /p/… (тести ок)
- [x] 5. Власник: деплой park-react-spa; FTP g24 (layout.blade.php, errors/404.blade.php + storage/cache). Після — перевірити заголовки app.g24 і 404 g24
Поточний крок: готово. Далі: ~25.12 SC g24 «не проіндексовано»; ~02.01 позиції /ru/features і taxi /robota-vodiiem-taksi.

## Пауза 29.12 (власник: «сео поки залишимо»)
Огляд екосистеми — у session.md (29.12). Далі, коли повернемось:
- [ ] Власник: adm.tools — вимкнути блок «Managed content» у robots.txt (g24, help, driver): блокує Google-Favicon, Applebot, Bravebot, ШІ-пошук.
- [ ] ~02.01: SC — help.g24 (0 у індексі?), app.g24 (індекс має впасти до входу й /p/), /ru/features, taxi /robota-vodiiem-taksi.
- [ ] ~03.01: multireader — задача multiReader 2026-12-27-site-seo (серверний 301 для ?lang=).
- [ ] pincar.app — змістовні сторінки (FAQ, встановлення, ціна) після фактів від власника / виходу в стори.
- Хвости власника: статті в адмінці superpark; SaaSHub «Free» + пошта; mail@g24.com.ua для G2/Capterra/SourceForge; SourceForge $19; коміти kmp, taxiRealtime, park-react-spa, taxi-garage-site.
