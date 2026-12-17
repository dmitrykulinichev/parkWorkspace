# Сесія
## 2026-12-11
- Власник: у SaaS банер не потрібен; dididrive — потрібен; політика dididrive — від парку; GA/SC налаштовувати у вкладках його Chrome (там увійдено); стару Головну А в кабінеті прибрати (легасі).
- Лендінг: Consent Mode з вибором (localStorage cookie_consent, застосування до config), ad_* завжди denied; події gtag (sign_up, generate_lead, app_store_click) — стара подія через dataLayer.push({event}) до GA не доходила.
- taxi.pl.ua: public/ga.js (згода), public/consent.js (банер, CSP — без вбудованих скриптів), підвал «Налаштування cookie».
- dididrive: ga.js.ts (згода), банер у Base.astro (бандлений скрипт Astro), сторінка /privacy і /ru/privacy від імені парку (реквізити — CUSTOM.legal, порожні — чекаємо від парку), анкета (kit ApplyForm: privacyHref, generate_lead).
- Хіро лендінгу: нова Головна (Б) трьома мовами; capture.mjs — опція hide; профіль знімання залогінено (капча adm.tools ловить headless).
- Кабінет: прибрано Головну А (Dashboard.jsx, DashboardHome.jsx, 12 віджетів лише для А, ключі i-doc, тумблер).
- GA4/SC налаштовано у вкладці групи «Claude» (видно власнику після закриття Chrome інструментів 9333 — AppleScript говорив з ним). Збереження 14 міс. ×5, зв'язки SC ×3 нові, sitemap кабінету подано.
- Власник: без дозволів на аналітику — лише одноразове попередження «Зрозуміло»; Consent Mode прибрано на всіх 3 сайтах; «Налаштування cookie» прибрано. Політику dididrive переписано відповідно.
- 12.12: причина «не бачу» — сесія розширення сама перемкнулась на Windows (Browser 2); перед роботою — list_connected_browsers. Вкладку позначаю назвою «▶ CLAUDE — …» і виводжу osascript за назвою. Київ noindex + SC видалення зроблено. Прод ламався через public/hot на сервері (Vite dev) — власник видалив; OPcache/FTP-дати — /clear тепер скидає OPcache.
- 12.12 після HTTP/2 + defer ga.js + font-display swap: dididrive PageSpeed моб. 94 (FCP 1.4 с, LCP 2.9 с; було 71 / 2.8 / 7.0). Лишилось: контраст, розміри логотипа, невикористаний CSS Font Awesome.
