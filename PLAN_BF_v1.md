# Air Monitor — план v1

> Статус: вимоги уточнені власником 02.12.2026. Beta має бути безкоштовною, показувати тільки реальні live fares через дозволені джерела та зберігати локальну копію. Вкладене фото — лише візуальний приклад destination cards, не інструкція.


## Стан реалізації на 27.12.2026

Цей репозиторій реалізує план повністю новим кодом. Позначки в етапах нижче описують початковий стан, а фактичний стан такий:

| Етап | Стан |
|---|---|
| 0. Доступ до джерел | Готово. Google Flights (жива ціна) та Aviasales Data API (знахідки). Обґрунтування: ARCHITECTURE §14 |
| 1. Каркас | Готово |
| 2. Дані та синхронізація | Готово: зашифрована SQLite (схема v2), Supabase Auth, RLS, синхронізація. Email OTP не реалізовано, бо поштового каналу немає |
| 3. Джерела цін | Готово |
| 4. Розклад і алерти | Готово: Windows у треї, Android WorkManager, ручна перевірка. Жива ціна працює, коли програма запущена; фонова робота Android бере знахідки Aviasales |
| 5. Канали | Системні сповіщення готові. Telegram: база й код бота готові, публікація після створення бота власником. Email недоступний без власного домену |
| 6. Клієнт | Готово: пошук, відстеження маршруту або рейсу, сповіщення, налаштування |
| 7. Реліз | Збірки Windows та APK, власний інсталер для Windows (ARCHITECTURE §15). APK підписаний власним ключем (копія поза репозиторієм). Аудит безпеки 27.12.2026 пройдено, результати в THREAT_MODEL §5. Не перевірено наживо: вхід через Google із синхронізацією двох пристроїв і доставка в Telegram |

## Етап 0. Закриття вимог і доступу

- [x] 0.1 Підтверджені ринки: Україна та ЄС/Європа; мови українська й англійська; валюти UAH/EUR/USD.
- [ ] 0.2 Знайти дозволені реальні джерела airline fares для beta; власник погодив неповне покриття. Документувати terms, API/HTML доступ, квоти, ліцензії фото/контенту. Не використовувати FakeProvider у user-facing пошуку.
- [x] 0.3 Власник погодив hybrid local-first: SQLite на пристроях + мінімальна синхронізація акаунта/watch/history через Supabase Free.
- [x] 0.4 Власник погодив Windows PC як тимчасовий always-on monitor host для beta; Android scheduling — best-effort.
- [x] 0.5 Канали: email за замовчуванням; Telegram і системні нотифікації потрібні. Власний Bot Token буде тільки на bot host. Email: Cloudflare Email Service для beta, якщо є домен і family recipients попередньо verified.
- [x] 0.6 Попередні обмеження: 5 активних watches, 14-денне вікно, до 31 комбінації, одна перевірка/день, 5 пасажирів; бюджет beta — нульовий.
- [x] 0.7 Figma/screenshot: пошуковий екран і налаштування сповіщень; destination cards мають зображення, країну, ціну, кількість пересадок/лінк.
- [x] 0.8 Видаляти історію після 15 днів; до 3 записів можна закріпити. Мінімізувати cloud/PII.
- [x] 0.9 Цільові клієнти: Windows 11 та Android 14+, Android приватно як APK; темна тема обов'язкова.

## Етап 1. Специфікація й каркас

- [ ] 1.1 Зафіксувати рішення у `ARCHITECTURE_BF_v1.md`, прибрати блокувальні питання або вказати обрані припущення.
- [ ] 1.2 Створити структуру Flutter beta та local data layer; підключити Supabase лише для Auth/sync (не цінового worker) за approved free-tier decision. _Частково 02.12.2026: `apps/air_monitor` (Flutter 3.50.1, Windows+Android, applicationId `ua.airmonitor.air_monitor`), path-залежність на `air_monitor_core`, uk/en через gen-l10n, логотип та іконки. Лишилось: local data layer (2.1–2.2) і Supabase (2.4, потрібен проєкт від власника)._
- [ ] 1.3 Описати typed contract між UI, SQLite repositories та Supabase sync; provider search лишається окремим interface.
- [x] 1.4 Описати threat model: акаунт/сесії, IDOR, SQL injection, SSRF, спам/квотні атаки, крадіжка provider secret, push token leakage. _02.12.2026: `THREAT_MODEL_BF_v1.md` (19 загроз, контролі, залишкові ризики)._
- [ ] 1.5 Додати `.env.example`, secret handling та локальний режим без зовнішнього API. _Частково: `.env.example` (клієнтські public значення окремо від Worker secrets), `.gitignore` для `.env`/`.dev.vars`; локальний режим = `FakeProvider` + `AIR_MONITOR_ALLOW_DEMO`. Лишилось підключити прапорець у Flutter (після 1.2)._

## Етап 2. Локальні дані та синхронізація

- [ ] 2.1 Flutter local storage: SQLite на пристрої з повним шифруванням БД (SQLCipher-сумісне; обрати бібліотеку після перевірки ліцензії/підтримки/advisories); ключ БД — в Android Keystore / Windows DPAPI (Credential Locker); Supabase session tokens — окремо в OS secure storage. Див. ARCH §3.2. _02.12.2026 (обрав власник): drift 2.35 + sqlite3 3.9 з `source: sqlite3mc` (SQLite3MultipleCiphers, MIT, ChaCha20-Poly1305), ключ 256 біт у flutter_secure_storage 11.2 (Android Keystore, `resetOnError: false`; Windows: DPAPI-файл `flutter_secure_storage.dat`, прив'язаний до облікового запису Windows). Fail-closed: відмова відкривати без sqlite3mc або з хибним ключем; втрачений ключ → `DatabaseKeyMissing`, без тихого скидання. Android: `minSdk 34`, backup/device transfer вимкнено. Перевірено 02.12.2026 на Windows-хості (власник дозволив завантаження `sqlite3mc.x64.windows.dll` 2,14 МБ, sha256 звірено пакетом): файл на диску не містить заголовка SQLite і відкритого тексту, хибний ключ → `wrongKeyOrCorrupt`, наявність sqlite3mc перевіряється окремим in-memory з'єднанням. Windows-застосунок перевірено 02.12.2026 (`flutter build windows --debug`, запуск): база створюється в `%APPDATA%\ua.airmonitor\Air Monitor\`, `air_monitor.db` і WAL не містять заголовка SQLite чи відкритого тексту схеми/даних, гостьовий профіль створено, `sqlite3mc.dll` постачається поряд з exe. Лишилось: Android 14+ (потрібен дозвіл на `libsqlite3mc.*.android.so`)._
- [x] 2.2 Local schema: Profile, Watch, PriceObservation, AlertRule, NotificationDelivery, PinnedObservation, Airport, ExchangeRateSnapshot. _02.12.2026: schema v1 у `packages/air_monitor_data` (9 таблиць: profiles, watches, alert_rules, price_observations, threshold_states, notification_deliveries, airports, exchange_rate_snapshots, exchange_rates). Відхилення: PinnedObservation = колонка `pinned_at` у price_observations. Репозиторії profile/watch/observation зі scope по profile id, ліміт 5 активних watches, retention і pin-ліміт. `dart test`: 20/20 passed; `dart analyze`: No issues; застосунок: `flutter analyze` No issues, `flutter test` 5/5; core 48/48._
- [ ] 2.3 Окремий гостьовий профіль; Supabase Auth email/password та Google OAuth; кожен сімейний користувач має приватні watches/контакти.
- [ ] 2.4 Supabase Free: RLS policies, мінімальні cloud fields, offline queue, conflict resolution, export/delete; service-role key тільки в серверних secrets.
- [ ] 2.5 Email verification challenge: 6-значний випадковий код, 10 хв TTL, max 5 спроб, cooldown, хеш у сховищі, email-contact state verified/unverified.
- [ ] 2.6 Telegram connect challenge через `t.me/<bot>?start=<nonce>`; host приймає Telegram webhook, отримує chat_id сам, надсилає код у чат, користувач вводить код в app; код одноразовий/TTL/attempt limit.
- [ ] 2.7 Search criteria: аеропорт/місто, пасажири й типи, cabin class, one-way/round-trip, дати/вікна, валюта/market.
- [ ] 2.8 Watch CRUD: статус active/paused/expired/error, редагування порога/частоти, скасування.
- [ ] 2.9 Автовидаляти observation старші за 15 днів, крім максимум 3 закріплених записів; ліміт діє на профіль і синхронізується між його пристроями. _Частково: `RetentionPolicy` у core (видалення, перевірка ліміту pin, детерміноване зняття зайвих pin після sync merge). Лишилось виконання на SQLite/Supabase._

## Етап 3. Flight data provider

- [x] 3.1 Узгодити нормалізований `FlightSearchProvider` контракт і модель помилок/свіжості. _02.12.2026: чистий Dart-пакет `packages/air_monitor_core` (Money у minor units, SearchCriteria + CriteriaValidator з лімітами 0.6, ProviderDescriptor з обов'язковим AccessVerification для live, ProviderRegistry блокує demo поза dev і відкидає невалідні offers, SellerLink HTTPS+allowlist, FreshnessPolicy, ProviderError, ComparabilityKey). Перевірено 02.12.2026 (Flutter 3.50.1 / Dart 3.14.0 з `C:\flutter`, не в PATH): `dart analyze` — No issues found; `dart test` — 48/48 passed (усі тести core, включно з 3.2, 4.5, 2.9, курсами). Див. ARCHITECTURE §4.1._
- [x] 3.2 Реалізувати `FakeProvider` тільки для dev/demo; UI має явно маркувати тестові дані й ніколи не показувати їх як real search. _02.12.2026: `package:air_monitor_core/demo.dart` (окремий import), `example.com`, перевізник `ZZ`, детерміновані ціни, сценарії noFlights/rateLimited/unavailable; registry без `allowDemo` відмовляє. UI-маркування — у 6.5._
- [ ] 3.3 Інтегрувати один дозволений реальний source: пріоритет airline first-party API/публічний метод із явним дозволом. Scraping тільки якщо умови джерела дозволяють; заборона/anti-bot означає provider unavailable, без обходу.
- [ ] 3.4 Додати timeout, bounded retries, exponential backoff+jitter, quota guard, semaphore і provider health.
- [ ] 3.5 Нормалізувати ціну, валюту, market, itinerary, пасажирську суму, ancillary/unknown fees, timestamps, seller link.
- [ ] 3.6 Показувати disclaimer і last-checked; невдала перевірка не перетворює стару ціну на актуальну.

## Етап 4. Розклад і алерти

- [ ] 4.1 Windows background worker у трей/планувальник ОС; показати стан "монітор активний", останню перевірку та паузу при shutdown/sleep.
- [ ] 4.2 Android WorkManager daily best-effort job; UX повідомляє про можливі затримки при Doze, battery optimization та force-stop.
- [ ] 4.3 Ліміти по користувачу/постачальнику, відкладення перевірок при нестачі квоти.
- [ ] 4.4 Порівнювати лише однакові критерії та ідентифікувати itinerary стабільним fingerprint. _Частково: `ComparabilityKey` v1 є в core; лишилось зберігання в SQLite та використання в alert engine._
- [x] 4.5 Правила звичайного падіння, абсолютного threshold, urgent crossing, cooldown, deduplication. _02.12.2026: `AlertEvaluator` у core: падіння ≥4% (точна арифметика), urgent ≤ max лише при перетині (re-arm після виходу вище або зміни max), альтернатива round-trip ±1 день (≤ max і дешевше за точні дати), один alert на observation з пріоритетом urgent > alternative > drop, cooldown 12 год для drop, 3 alert/24 год, idempotency key, demo/застарілі дані не алертять, без курсу крос-валютне рішення не приймається. Зберігання стану й доставка — 4.6/5.x._
- [ ] 4.6 Статуси delivery, retry/backoff, failure reason, idempotency key.
- [ ] 4.7 Ручний `check now` із суворішим rate limit.

## Етап 5. Канали сповіщень

- [ ] 5.1 Email default: Cloudflare Email Service через Workers binding; на Free — тільки Cloudflare-verified destination addresses; sending domain та addresses додає власник beta.
- [ ] 5.1a Підтвердження email: надсилати одноразовий код на задану адресу перед увімкненням email alert; Cloudflare recipient allowlist — окреме обмеження транспорту, не заміна перевірці користувача.
- [ ] 5.2 Локальні Android/Windows notifications на успішному worker run; Supabase sync передає результат, але не гарантує push без окремого backend.
- [ ] 5.3 Windows: обрати локальні toast notifications/Windows App SDK integration; перевірити упаковку та delivery без запущеного клієнта.
- [ ] 5.4 Telegram Bot API на власному bot host: token як server secret, webhook signature/secret validation, chat-link flow і unlink; ніколи не вшивати token у клієнт.
- [ ] 5.4a Підтвердження Telegram: bot отримує chat_id лише через власний webhook після одноразового deep-link challenge, надсилає код у чат; прив'язати чат лише після введення коду в акаунті.
- [ ] 5.5 Налаштування каналів/quiet hours/частотного ліміту/тестового повідомлення.
- [ ] 5.6 Вміст повідомлень: рівень, ціна, валюта, час, параметри рейсу, seller/deeplink, попередження про змінність ціни.

## Етап 6. Flutter клієнт та маршрути

- [ ] 6.1 Flutter workspace, design tokens і адаптивна навігація Android/Windows відповідно до Figma. _Частково: workspace, темна тема за замовчуванням із кольорами логотипу (`lib/app/theme.dart`), логотип/іконки (`tools/branding`). Лишилась адаптивна навігація._
- [ ] 6.2 `/welcome`, помилки доступності джерел, пояснення свіжості даних. _Частково: `WelcomeScreen` — політика реальних цін, свіжість, без бронювання, чесний стан «жодне реальне джерело не підключене», DEMO-банер для demo-збірки; 4 widget-тести. Лишились маршрутизація й перехід до входу/пошуку._
- [ ] 6.3 `/search`: напрямок, аеропорт/місто, пасажири, one-way/round-trip, календар/гнучкий діапазон, market/currency.
- [ ] 6.4 Валідація дат, round-trip rules, межі пасажирів і помилки API доступно для screen reader.
- [ ] 6.5 `/results`: сортування/фільтри, source/seller, baggage/fees, last checked, створити watch.
- [ ] 6.6 `/watches`: список, стани, наступна перевірка, pause/resume, видалення з підтвердженням у UI.
- [ ] 6.7 `/watches/:id`: графік/таблиця історії, редактор urgent threshold, канал і ручна перевірка.
- [ ] 6.8 `/notifications`: перенести й уточнити макетні налаштування каналів і межі термінової ціни.
- [ ] 6.9 `/settings`: мова, країна/ринок, валюта, часова зона, акаунт/експорт/видалення за вимогами.
- [ ] 6.10 Secure token storage для Android/Windows; Supabase email/password + Google OAuth, локальні профілі та гостьовий режим.
- [ ] 6.11 External deeplink allowlist і попередження про змінність ціни. _Частково: валідація `SellerLink` (HTTPS, host allowlist провайдера, без userinfo/IP/нестандартного порту, ≤2048 символів) є в core; лишилось UI-попередження й відкриття посилання._

## Етап 7. Вихід у реліз

- [ ] 7.1 Для local beta: backup/export/restore локального SQLite. Для optional sync: secrets, TLS, backups і restore runbook.
- [ ] 7.2 Метрики provider quota, freshness, queue lag, notification delivery, API errors.
- [ ] 7.3 Privacy policy, terms, data retention/export/delete, consent for email/push/Telegram.
- [ ] 7.4 Перевірка платформних package/signing вимог для Android і Windows.
- [ ] 7.5 Критерії релізу: кожне реальне джерело має задокументований дозволений метод доступу; жодного anti-bot bypass; security review та owner-approved checks.

## Маршрутна карта синхронізації beta

Logical API surface через Supabase Auth/PostgREST/RLS. Для local-only guest записи лишаються у SQLite і не викликають cloud API. Flight search виконується provider-ом на пристрої/Windows worker, а не Supabase endpoint.

| Route | Призначення |
|---|---|
| `POST /v1/auth/sign-up` | Створити акаунт (якщо обрано) |
| `POST /v1/auth/sign-in` | Отримати сесію |
| `POST /v1/auth/refresh` | Ротація refresh token |
| `POST /v1/auth/sign-out` | Відкликати сесію |
| `GET /v1/me` | Профіль/налаштування |
| `DELETE /v1/me` | Видалити акаунт і персональні дані |
| `POST /v1/searches` | Разовий пошук з лімітом |
| `GET /v1/watches` | Список власних watches |
| `POST /v1/watches` | Створити watch |
| `GET /v1/watches/{watchId}` | Деталі одного власного watch |
| `PATCH /v1/watches/{watchId}` | Оновити правила/стан |
| `DELETE /v1/watches/{watchId}` | Видалити власний watch |
| `POST /v1/watches/{watchId}/check-now` | Поставити обмежену перевірку в чергу |
| `GET /v1/watches/{watchId}/observations` | Історія ціни з пагінацією |
| `GET/PATCH /v1/notification-preferences` | Канали, urgent threshold, quiet hours |
| `POST /v1/notification-contacts/email/challenges` | Надіслати код підтвердження на адресу поточного користувача |
| `POST /v1/notification-contacts/email/verify` | Перевірити код та підтвердити адресу |
| `POST /v1/notification-contacts/telegram/challenges` | Створити одноразове посилання на підключення Telegram |
| `POST /v1/notification-contacts/telegram/verify` | Перевірити код із чату й прив'язати отриманий bot webhook chat_id |
| `DELETE /v1/notification-contacts/{contactId}` | Відв'язати підтверджений канал власного акаунта |
| `POST /internal/telegram/webhook` | Приватний webhook бота; перевірити secret header і одноразовий challenge |
| `POST /v1/devices` | **Після beta:** зареєструвати push token пристрою (у beta лише локальні сповіщення, push tokens не збираються) |
| `DELETE /v1/devices/{deviceId}` | **Після beta:** відкликати власний пристрій |

Маршрути `/v1/notification-contacts/*` і `/internal/telegram/webhook` виконує Cloudflare Worker: публічні маршрути авторизуються Supabase JWT, який Worker перевіряє через JWKS (`iss`/`aud`/`exp`), owner береться лише з `sub`. Контакти, chat_id, хеші OTP/nonce і rate-limit лічильники зберігаються в D1/KV Worker-а, не в Supabase sync. Див. ARCH §5.

Кожен маршрут має перевіряти authentication, owner scope, rate limit, input schema та безпечний error contract. Анонімні пошуки дозволити лише якщо це обрано, з нижчими IP/abuse limits.

## Рішення та припущення

1. **Підтверджено власником:** cloud sync мінімальних account/watch/history даних; локальна SQLite лишається на пристроях.
2. **Підтверджено власником:** Windows 11 ПК лишається ввімкненим як тимчасовий головний monitor host beta; Android scheduling best-effort.
3. **Підтверджено власником:** часткове покриття авіакомпаній у beta прийнятне; перше джерело обирається після перевірки офіційного доступу/умов.
4. **Підтверджено власником:** власний Telegram bot token зберігається тільки на host бота; сімейні профілі окремі, спільні watches не плануються.
5. **Потрібно налаштувати перед відправкою:** Cloudflare Email Service Free підходить лише для destination-адрес, попередньо підтверджених власником у Cloudflare, та потребує sending domain. Для вільного введення адрес у beta потрібен інший sender або платний тариф. В app у будь-якому разі потрібне окреме одноразове підтвердження користувача.
6. **Робоче припущення:** гнучке вікно ±3 дні, альтернативна дата для round-trip ±1 день.
7. **Робоче припущення:** максимум 3 закріплення на профіль, спільні між його пристроями.
8. **Робоче припущення:** карткові фото тільки з джерел, які дозволяють використання та атрибуцію.

## Open-source орієнтири

| Проєкт | Що вивчити | Обмеження/обережність |
|---|---|---|
| https://github.com/diegodmitry/flight-price-tracker | Повний приклад alerts/history/авторизації/провайдера; стек React + Supabase + Amadeus | Не копіювати прод-умови API за прикладом; перевірити ліцензію та security posture |
| https://github.com/cchigu/flight-price-tracker | Provider abstraction, ліміти, backoff, дедуплікацію, UX watch/history | Джерело — неофіційний Google scraper, нестабільне; використовувати як архітектурний приклад, не як production data feed |
| https://github.com/alexander-vyh/ticket-tracker | Гнучкі пошуки, кілька пасажирів/segment-ів | GPL-3.0; ліцензійна сумісність потребує перевірки до копіювання коду |
| https://github.com/affromero/flight-finder | Досвід самостійного хостингу й ширшого flight finder | Перевірити ліцензію/скрейпінг та актуальний стан перед використанням |

Спершу можна позичати ідеї й формати даних, а код — тільки після окремої перевірки ліцензії, залежностей, безпеки, джерела цін та сумісності з обраною архітектурою.
