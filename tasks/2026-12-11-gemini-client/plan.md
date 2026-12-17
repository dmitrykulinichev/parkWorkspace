# Підключення до AI (Gemini) — ізольований, масштабований модуль

Мета: базове «промпт → відповідь» до Gemini так, як у Everyday (workspace/temp/gemini-client-spec.md); легко змінити
провайдера AI (власник 11.12); ізольовано, але масштабовано.

- [x] Модуль app/Integrations/Ai: контракт AiProvider, сервіс Ai (кеш, повтори 429, JSON, помилки), GeminiProvider (v1, x-goog-api-key, без responseMimeType)
- [x] Консоль: ai:test, ai:ask, ai:models
- [x] Тести (набір Ai) — 8 OK
- [x] README модуля, .env.example, phpunit.xml, config/app.php
- [x] Ключ на проді (власник)
- [x] Сторінка суперпарку «AI» /system/ai (діагностика)
- [x] Деплой і перевірка на проді: OK за 444 мс, промпт — відповідь
- [x] Тривоги (billing/auth/rate_limit/budget) у технічний канал через подію AiAlert
- [x] Запобіжники: вимикач, розмір промпту, денний бюджет, пауза після billing/auth; облік токенів на сторінці
- [x] Журнал ai_requests + перегляд у суперпарку; чищення 90 днів
- [x] Деплой (власник), прод — працює
