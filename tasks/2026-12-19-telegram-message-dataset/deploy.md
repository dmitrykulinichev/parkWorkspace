# Викладка 19.12 (FTP, корінь — app/park-react-spa)

1. Бекенд (нові й змінені):
   app/Console/Kernel.php
   app/Integrations/Telegram/TelegramServiceProvider.php
   app/Integrations/Telegram/README.md
   app/Integrations/Telegram/routes/cabinet.php
   app/Integrations/Telegram/Bot/Handlers/GroupMessageHandler.php
   app/Integrations/Telegram/Bot/Handlers/DirectMessageHandler.php
   app/Integrations/Telegram/Console/BuildMessageDataset.php            (новий)
   app/Integrations/Telegram/Dataset/                                   (нова тека, 5 файлів)
   app/Integrations/Telegram/Http/Controllers/SystemTelegramMessagesController.php (новий)
   app/Integrations/Telegram/Models/TelegramMessageAnalysis.php         (новий)
   database/migrations/2026_12_19_120000_telegram_message_logs_update_id_per_park.php
   database/migrations/2026_12_19_121000_create_telegram_message_analyses_table.php
2. Суперпарк → /debug → міграції: виконати дві нові.
3. Фронтенд: public/build (уся тека, зібрано 19.12).
4. /clear (кеш маршрутів).
Безпечно в будь-якому порядку: запис розбору ботом обгорнутий — без таблиці бот працює як раніше.
Заповнення року — само, нічний telegram:dataset о 03:40 (без ключів дорахує все, чого бракує).

# Викладка 2 — AI-етап (FTP, корінь app/park-react-spa)
1. Бекенд:
   app/Console/Kernel.php
   config/telegram.php
   app/Integrations/Telegram/README.md
   app/Integrations/Telegram/TelegramServiceProvider.php
   app/Integrations/Telegram/config/telegram_ai.php                     (новий)
   app/Integrations/Telegram/AiRecognition/                             (нова тека, 3 файли)
   app/Integrations/Telegram/Console/RecognizeWithAi.php                (новий)
   app/Integrations/Telegram/Models/TelegramAiSuggestion.php            (новий)
   app/Integrations/Telegram/Models/TelegramMessageAnalysis.php
   app/Integrations/Telegram/Dataset/AnalysisSource.php
   app/Integrations/Telegram/Dataset/MessageJournal.php
   app/Integrations/Telegram/Dataset/MessageOutcomes.php
   app/Integrations/Telegram/Bot/Handlers/GroupMessageHandler.php
   app/Integrations/Telegram/Bot/Handlers/CallbackQueryHandler.php
   database/migrations/2026_12_19_140000_create_telegram_ai_suggestions_table.php
2. /debug → міграції (одна нова).  3. public/build.  4. /clear.
5. Увімкнути: кабінет DiDiDrive → Інтеграція Telegram → функція «AI-розпізнавання» (парк) + галочка лише в «Технічна Didi Drive PL1».
Без кроку 5 нічого не відбувається (функція вимкнена за замовчуванням).

# Викладка 3 — звернення лише явною командою (FTP, корінь app/park-react-spa; фронтенд не змінювався)
   config/telegram.php
   app/Integrations/Telegram/config/telegram_patterns.php
   app/Integrations/Telegram/config/telegram_ai.php
   app/Integrations/Telegram/config/telegram_mistakes.php
   app/Integrations/Telegram/Bot/MessageAnalysisService.php
   app/Integrations/Telegram/Dataset/AnalysisSource.php
   app/Integrations/Telegram/README.md
   resources/views/pdf/driver-memo.blade.php
Потім /clear.

# Викладка 3 (оновлено 19.12 — разом з виправленням AI і довідником)
SaaS (FTP, app/park-react-spa):
   config/telegram.php
   app/Integrations/Telegram/config/telegram_patterns.php
   app/Integrations/Telegram/config/telegram_ai.php
   app/Integrations/Telegram/config/telegram_mistakes.php
   app/Integrations/Telegram/Bot/MessageAnalysisService.php
   app/Integrations/Telegram/Dataset/AnalysisSource.php
   app/Integrations/Telegram/AiRecognition/AiMessageRecognizer.php
   app/Integrations/Telegram/README.md
   resources/views/pdf/driver-memo.blade.php
   → /clear
Лендінг (FTP, landing/www): content/driver/telegram.md, telegram.en.md, telegram.ru.md → очистити storage/cache/
