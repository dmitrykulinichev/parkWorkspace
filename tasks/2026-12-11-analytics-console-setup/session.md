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
