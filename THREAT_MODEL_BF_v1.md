# Air Monitor — threat model v1 (beta)

> PLAN 1.4. Стан на 02.12.2026. Переглядати при додаванні маршруту, таблиці, каналу сповіщень чи провайдера. Колонка «Де» вказує, де контроль уже є в коді або який пункт плану його реалізує.

## 1. Активи

| Актив | Чому цінний |
|---|---|
| Supabase сесії (access/refresh token) | Доступ до акаунта, watches та історії |
| Email/Telegram контакти, chat_id | PII; можливість спамити від імені сервісу |
| OTP коди, Telegram link nonce | Доказ володіння каналом |
| Telegram bot token, webhook secret, OTP pepper | Повний контроль бота / підробка підтверджень |
| Provider API keys (майбутні) | Квота й договір із джерелом |
| Watches, історія цін, сімейні профілі | Приватні плани подорожей |
| Ключ локальної SQLite | Розшифрування всієї локальної бази |
| Репутація джерел | Порушення умов → блокування, юридичний ризик |

## 2. Межі довіри

1. Користувач ↔ Flutter-клієнт (Windows/Android, пристрій може бути скомпрометований).
2. Клієнт ↔ Supabase (PostgREST + Auth, RLS).
3. Клієнт ↔ Cloudflare Worker (`/v1/notification-contacts/*`, alert delivery).
4. Telegram ↔ Worker webhook.
5. Windows/Android worker ↔ provider (зовнішні сайти/API).
6. Worker ↔ Cloudflare Email Service.
7. Члени родини між собою (окремі профілі на одному пристрої/акаунті).

## 3. Загрози та контролі

| # | Загроза | Контроль | Де |
|---|---|---|---|
| T1 | Крадіжка сесії з пристрою | Токени лише в OS secure storage; уся SQLite зашифрована, ключ у Keystore/DPAPI; sign-out відкликає refresh token | `air_monitor_data` (sqlite3mc, fail-closed), `SecureDatabaseKeyStore`; Android backup вимкнено; PLAN 6.10 |
| T2 | IDOR: читання/зміна чужого `watch_id`, контакту, observation | RLS `owner_id = auth.uid()` на кожній таблиці; Worker бере owner лише з перевіреного JWT `sub`; UUID не авторизація | PLAN 2.4, ARCH §5 |
| T3 | SQL injection | Лише параметризовані запити (SQLite/PostgREST/D1); жодної конкатенації | PLAN 2.2, 2.4 |
| T4 | SSRF через seller link або джерело | Клієнт не задає URL джерела; fetch тільки на фіксовані allowlist hosts, блок приватних/loopback/link-local IP та redirect-ів до них, ліміт розміру/часу | `SellerLink`, `ProviderDescriptor.sellerHosts` (core); fetcher — PLAN 3.4 |
| T5 | Фішинг через deeplink | Лише HTTPS, host з allowlist провайдера, без userinfo/IP/порту; registry відкидає offers з чужим host | `SellerLink`, `ProviderRegistry` (core) |
| T6 | Прив'язка чужого email/Telegram, спам на чужу адресу | Одноразовий код на адресу/в чат; chat_id визначає лише webhook; TTL 10 хв, 5 спроб, cooldown, rate limit на акаунт та адресу | PLAN 2.5, 2.6, 5.1a, 5.4a |
| T7 | Брутфорс OTP | 6 цифр, 5 спроб на challenge, ліміт challenge-ів на годину, HMAC-хеш з pepper | PLAN 2.5 |
| T8 | Підробка Telegram webhook | Перевірка `X-Telegram-Bot-Api-Secret-Token`, одноразовий nonce, ігнорувати невідомі апдейти | PLAN 5.4 |
| T9 | Витік секретів (bot token, pepper, provider keys) | Тільки Worker secrets / gitignored `.dev.vars`; не в APK/desktop/sync/логах; `.env.example` лише з фіктивними значеннями | `.env.example`, `.gitignore` |
| T10 | Логи з PII/секретами | Структуровані логи з редагуванням; не логувати токени, коди, nonce, повні deep links, email | ARCH §11 |
| T11 | Порушення умов джерела / бан | `AccessVerification` обов'язковий для live provider; без CAPTCHA, логіну, проксі, прихованих API; ліміти частоти й паралельності | `ProviderDescriptor` (core), PLAN 3.3–3.4 |
| T12 | Demo-ціни показані як реальні | `ProviderRegistry(allowDemo:false)` відмовляє demo; `dataKind` в кожному offer; demo не генерує alert | core: registry, `AlertEvaluator` |
| T13 | Хибне/застаріле сповіщення | Свіжість лише з `observedAt`; невдала перевірка не оновлює ціну; alert лише для current/recent; порівняння лише за `ComparabilityKey` | core: `FreshnessPolicy`, `AlertEvaluator` |
| T14 | Неточність грошей / валютні помилки | Minor units, без float; крос-валютне порівняння через точні дроби; курс НБУ з датою, старий курс не використовується | core: `Money`, `ExchangeRateSnapshot` |
| T15 | Квотні/спам-атаки (масові watches, check-now, листи) | 5 активних watches, 31 комбінація, 3 ручні пошуки/хв, 30/год; `maxAlertsPer24h`, cooldown; денний ліміт листів на Worker | core: `SearchLimits`, `AlertRule`; PLAN 4.3, 4.7 |
| T16 | Доступ одного члена родини до приватних watches іншого | Окремі профілі/акаунти, RLS по власнику; без shared-watch | PLAN 2.3 |
| T17 | Втрата/витік даних через sync | Sync лише мінімальних полів; без секретів, OTP, chat binding, push tokens; export/delete | PLAN 2.4, 7.3 |
| T18 | Supabase Free pause / недоступність Worker | Local-first SQLite; UI показує стан sync і останньої успішної перевірки | ARCH §5 |
| T19 | Компрометація залежностей | Мінімум залежностей, перевірка ліцензії та advisories, lock-файли | AGENTS.md |
| T20 | Чужа сторінка у вбудованому браузері | Дозволені лише `www.google.com/travel/flights`, сторінки відмови та `consent.google.com`; окремі cookies; після читання сторінка закривається; з неї беруться лише дані рейсів із перевіркою кожного поля | `BrowserRules`, `GoogleFlightsPage` |
| T21 | Стара сторінка сприйнята як відповідь на новий запит | Документ позначається перед заміною; дата, аеропорти й валюта кожного рейсу звіряються із запитом | `BrowserPageLoader`, `GoogleFlightsPage` |
| T22 | Google бачить маршрути й IP користувача | Сказано в приватності та біля перемикача; джерело можна вимкнути; персональних даних у запиті немає | `settings_screen.dart` |

## 4. Залишкові ризики (прийняті для beta)

- Windows ПК — єдиний гарантований monitor host; вимкнений ПК = пропущені перевірки.
- Android WorkManager не гарантує час перевірки.
- Скомпрометований пристрій користувача (root/malware) може прочитати дані цього користувача.
- Supabase Free може призупинити проєкт; sync тимчасово недоступний.
- Google Flights може змінити формат сторінки або обмежити доступ; тоді лишаються знахідки Aviasales та ручне внесення ціни.
