# Лендінг g24.com.ua: темна тема для всіх сторінок

## Мета
Темна тема (вже є механізм: tailwind darkMode 'class', layout ставить .dark на сторінках з @section('themeable'),
перемикач partials/theme-toggle, localStorage g24-theme) — на всіх сторінках лендінгу, не лише в блозі.
Тексти не змінюємо. Посібники водія/персоналу (driver./help., docs2) — пізніше окремо.

## Кроки
- [x] Перелік сторінок і партіалів: landing, features, target, pricing, contacts, page (privacy/terms/offer), errors/404, modal-form, screen
- [x] Головна (views/landing.blade.php)
- [x] Можливості, Для кого
- [x] Тарифи, Контакти, форма заявки
- [x] Текстові сторінки (page), 404
- [x] Увімкнути themeable для всіх сторінок основного сайту (не driver./help.)
- [x] Перевірка: десктоп + телефон, світла/темна
- [x] changelog

## Відкриті питання
