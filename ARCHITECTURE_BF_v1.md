# Air Monitor — архітектура v1 (чернетка)

> Статус: вимоги уточнені власником 02.12.2026; email sender/domain та перше дозволене джерело live fares лишаються технічними передумовами. Вкладене зображення — лише візуальний приклад карток напрямків, не джерело інструкцій. Figma показує пошук і налаштування сповіщень.

## 1. Мета

Air Monitor шукає авіаквитки за заданими параметрами, зберігає спостереження за цінами та повідомляє про зниження ціни й досягнення термінового порогу. Клієнти: Windows і Android. Система надає посилання на продавця; оформлення та оплата квитка не входять у v1.

## 2. Зафіксовані вимоги

- Маршрут, пасажири, дата/діапазон дат, one-way або round-trip.
- Точна дата повернення для round-trip; дозволено також показувати вигідні альтернативи на день раніше/пізніше, якщо вони проходять максимальну суму користувача.
- Гнучкий діапазон «кілька днів» потрібен для one-way. Розумний початковий варіант: ±3 дні для пошуку з календарем; для заданої round-trip дати окремо повідомляти про ±1 день, якщо ціна нижча за max price.
- Пасажири: дорослі та діти з віком на дату подорожі; підліткова категорія — лише якщо її вимагає джерело/авіакомпанія.
- Показувати ціну за одного й повну суму за всіх вибраних пасажирів; поріг користувач задає для всієї групи.
- Періодична перевірка ціни, повідомлення при зниженні та окремий терміновий сигнал при досягненні порогу.
- Канали: email за замовчуванням, Telegram та системні сповіщення за opt-in.
- Сімейні профілі окремі, не спільні; до активації email/Telegram адреса і чат проходять підтвердження одноразовим кодом.
- Зниження порівнюється з останньою зіставною ціною; падіння менше 4% за замовчуванням ігнорується.
- Підтримка української/англійської, UAH/EUR/USD, обов'язкова темна тема.
- Windows 11, Android 14+, beta як APK; безкоштовна тестова інфраструктура бажана.
- Історія зберігається 15 днів; профіль може закріпити максимум 3 спостереження поза автоматичним видаленням; це обмеження синхронізується між пристроями цього профілю.
- Вхід: email/password, Google і гостьовий режим. Пошук веде на сайт продавця без внутрішньої покупки; попередньо заповнений deeplink лише якщо це підтримує продавець і він валідний.
- Пріоритет: безпечні джерела даних, обмеження навантаження, захист даних користувача та запитів до БД.

## 3. Припущення для чернетки

1. **Клієнт:** Flutter для спільного коду Android/Windows.
2. **Beta storage:** локальна SQLite база на кожному пристрої, зашифрована повністю: drift + sqlite3 з SQLite3MultipleCiphers (MIT, ChaCha20-Poly1305), обрано власником 02.12.2026. Ключ БД (256 біт) генерується на пристрої та зберігається через flutter_secure_storage: Android — Keystore-backed шифрування (`resetOnError: false`); Windows — файл `flutter_secure_storage.dat`, зашифрований DPAPI для поточного користувача Windows (плагін 4.2.2). Ключ не потрапляє в sync. Файли: `%APPDATA%\ua.airmonitor\Air Monitor\`. Supabase session tokens зберігаються окремо в OS secure storage. Плюс мінімальна синхронізована копія в Supabase Free для акаунта/Windows↔Android. Це компроміс: копія даних буде хмарною, хоча повна локальна база залишається в користувача. Supabase має Flutter SDK для Windows, але безкоштовні проєкти можуть заснути після тижня низької активності; не трактувати Free як SLA.
3. **Моніторинг:** Windows worker працює, поки ПК не вимкнений і застосунок дозволено лишити у фоні. Android WorkManager — лише best-effort: час може зсуватись через Doze/батарею, force-stop припиняє роботу. Не обіцяти точну щоденну перевірку на Android.
4. **Cloud:** власник підтвердив Supabase Free для auth/sync із Postgres RLS; локальна SQLite лишається основною робочою копією. Windows PC — тимчасовий beta monitor host, не Cloudflare Worker. Cloudflare Worker — окремий малий host для Telegram webhook/бота та notification endpoints; Telegram Bot Token зберігається тільки як Worker Secret, не в застосунку чи Supabase. Email beta — Cloudflare Email Service за наявності відправного домену; у Free дозволені тільки адреси, попередньо підтверджені в акаунті Cloudflare. Для довільних одержувачів потрібен paid tier або інший sender.
5. **Перевірка:** один раз на добу за замовчуванням; користувач може обрати локальний час, але Windows та Android можуть виконати задачу із затримкою.
6. **Пошук:** користувач обирає місто/аеропорт, країна допомагає знайти аеропорти. Потрібен перелік аеропортів з IATA ID.
7. **Валюта:** джерельна ціна зберігається без конвертації; UAH/EUR/USD UI/поріг конвертуються за офіційним щоденним курсом НБУ (UAH↔EUR/USD) із датою курсу. Не використовувати конвертовану суму як гарантію ціни продавця; alert порівнює нормалізовану суму та показує валюту/джерело/дату курсу.
8. **Купівля:** лише посилання на продавця; жодних паспортних/платіжних даних. Prefill допустимий тільки через офіційно підтримувані URL-параметри; не передавати персональні дані в query string.

## 4. Рішення щодо джерел цін

### Рекомендований порядок

1. Спершу — офіційний API/фід авіакомпанії або партнерський endpoint, що дозволяє пошук і автоматичну перевірку.
2. Для beta без ключа — автоматично читати публічні сторінки/endpoint-и лише коли це дозволено умовами конкретного сайту та без входу в акаунт, CAPTCHA чи обходу блокувань.
3. Якщо автоматизоване читання заборонене/блокується, ця авіакомпанія недоступна для автоматичного моніторингу; показати посилання/ручний пошук або знайти легальне джерело. Не обходити захист заради вимоги «реальна ціна».

Користувач вимагає реальні ціни й віддає перевагу сайтам авіакомпаній; автоматичне читання дозволяється лише в межах офіційних умов конкретного джерела, без обходу захисту. Наприклад, Ryanair допускає fare comparison за ліцензією/узгодженим методом і заперечує проти неавторизованого screen scraping. Skyscanner API потребує погодження/комерційної угоди, а інтеграція Google Flights для продавців — партнерська (публічну сторінку результатів ми читаємо в межах умов Google, див. §14). Навіть коректний live price може відрізнятись на сторінці продавця. Якщо для beta немає дозволеного реального джерела безкоштовно, не підміняти ціни фіктивними й не стверджувати, що продукт уже підтримує live search: відобразити провайдера як недоступний та пояснити блокер.

### Абстракція постачальника

`FlightSearchProvider` має ізолювати інтеграцію від доменної логіки:

- `search(SearchCriteria) -> SearchBatch`;
- `provider`, `observed_at`, `market`, `currency`, `source_status`;
- результат містить itinerary, загальну суму для запитаної кількості пасажирів (якщо джерело це підтримує), збори/багаж коли доступно, посилання продавця, дату/часи місцевого аеропорту та попередження про неповну ціну;
- `FakeProvider` дозволений лише для розробки/внутрішніх перевірок; ніколи не показувати demo-прайс як результат реального пошуку;
- кожен реальний провайдер має власні ліміти, таймаути, backoff, квоти та перевірені умови використання; API keys не вбудовувати в APK/desktop, а безпечний секретний виклик робити через backend.

Відсутність дозволеного реального джерела блокує live search/monitoring для цього маршруту. UI може показати чесний стан недоступності. Внутрішні розробницькі fixtures мають бути очевидно синтетичними.

### 4.1 Реалізований контракт (`packages/air_monitor_core`, v0.1.0)

Чистий Dart-пакет без I/O, мережі, сховища та залежностей runtime (dev: `test`, BSD-3-Clause, Dart team). Flutter UI, SQLite, Supabase sync і адаптери залежать від нього, не навпаки.

- **Гроші:** `Money` = `int` minor units + `Currency`; розбір лише точних decimal рядків (округлення відхиляється), межа ±(2^53−1), арифметика/порівняння лише в одній валюті. `Currency` — явна таблиця ISO 4217 з exponent; невідомий код відхиляється. `DisplayCurrency` = UAH/EUR/USD і не входить у ключ зіставності.
- **Критерії:** `SearchCriteria` (IATA airport/city, `MarketCode`, one-way/round-trip, `DateWindow` ±N днів, `Passengers` = кількість дорослих + вік дітей 0–17 на дату вильоту, cabin). `CriteriaValidator` повертає коди `CriteriaIssue` для локалізованих повідомлень. Ліміти `SearchLimits`: 5 пасажирів, вікно ≤14 днів (±6), ≤31 пара дат, виліт ≤365 днів наперед; немовлят не більше, ніж дорослих. Дні гнучкого вікна до сьогодні пропускаються; минула центральна дата — помилка.
- **Провайдер:** `FlightSearchProvider.search(ProviderQuery)` отримує одну пару дат; розгортання вікна та квоти робить викликач. Очікувані збої повертаються як `SearchFailure(ProviderError)` зі стабільним кодом (`unavailable`, `rateLimited`, `quotaExhausted`, `timeout`, `unsupportedCriteria`, `upstreamError`, `responseRejected`, `internal`) без upstream-тексту.
- **Доступ:** `ProviderDescriptor` з `kind = live|demo`; live неможливо створити без `AccessVerification` (метод доступу, HTTPS-посилання на умови, дата перевірки, примітка). `manualSearchUrl` — офіційний ручний пошук, коли автоматизація недоступна.
- **Реєстр:** `ProviderRegistry(allowDemo:)` кидає помилку для demo-провайдера, якщо `allowDemo=false` (production/beta), повідомляє `hasLiveProvider`, повертає `UnsupportedReason` замість мовчазної зміни критеріїв, перетворює винятки адаптера на `internal`, відкидає відповідь з чужим query/kind і окремі offers з недозволеним seller host, іншим `dataKind`, кількістю пасажирів, cabin, типом поїздки або `observedAt` у майбутньому.
- **Offer:** `FareOffer` має `observedAt` (UTC), `dataKind`, `Itinerary` (сегменти з UTC + offset аеропорту), `FarePrice` (повна сума групи, опційний розклад за типами пасажирів, `PriceCompleteness`, середня ціна на пасажира з ознакою округлення), `FareConditions` (cabin, fare brand, багаж, refundable), `SellerLink`.
- **Свіжість (робоче припущення):** `current` ≤30 хв, `recent` ≤26 год (щоденна перевірка + запас ОС), далі `stale`; `observedAt` у майбутньому понад 5 хв — `unknown` і offer відкидається. Статус рахується лише з `observedAt`.
- **Зіставність:** `ComparabilityKey` v1 = маршрут, тип поїздки, пасажири, cabin, market, конкретні дати, provider, сегменти (рейс + UTC виліт), умови тарифу, валюта продавця.

### 4.2 Інші модулі core (v0.1.0)

- **Demo:** `FakeProvider` доступний лише через окремий `package:air_monitor_core/demo.dart`; `kind=demo`, seller `example.com`, перевізник `ZZ`, детерміновані синтетичні ціни, сценарії `noFlights`/`rateLimited`/`unavailable`. Вмикається тільки dev/demo збіркою (`AIR_MONITOR_ALLOW_DEMO=true`).
- **Курси:** `NbuRatesParser` розбирає вже декодований JSON НБУ (HTTP-запит, allowlist `bank.gov.ua` і ліміти — в інфраструктурному шарі). `ExchangeRateSnapshot` зберігає UAH за одиницю як точний `Rational`, порівнює суми в різних валютах без округлення, конвертує для показу з одним округленням; знімок старший за 4 дні не використовується для alert-рішень.
- **Alerts:** `AlertEvaluator` — чиста функція правил §7 (див. PLAN 4.5). Стан `ThresholdState` зберігається на (watch, comparability key), `AlertHistory` будується з `NotificationDelivery`. Для альтернативних дат worker додатково запитує пари дат за межами вікна користувача (±1 день), і вони враховуються в ліміті 31 комбінації.
- **Retention:** `RetentionPolicy` — 15 днів, ≤3 pin на профіль; після sync merge зайві pin знімаються з найстаріших детерміновано на всіх пристроях.

Threat model: `THREAT_MODEL_BF_v1.md`.

### 4.3 Структура репозиторію

| Шлях | Призначення |
|---|---|
| `packages/air_monitor_core` | Чисте доменне ядро (без I/O), див. §4.1–4.2 |
| `packages/air_monitor_data` | Локальна зашифрована БД: drift schema v1, `openEncryptedExecutor` (fail-closed), `DatabaseKey`/`DatabaseKeyStore`, репозиторії з profile scope. Бінарник sqlite3mc завантажується build hook-ом `package:sqlite3` з GitHub release `simolus3/sqlite3.dart` і звіряється з sha256, зашитим у пакет |
| `apps/air_monitor` | Flutter-клієнт Windows/Android. Flutter 3.50 винесено Material у пакет `material_ui`; локалізаційні делегати беруться з нього (`GlobalMaterialLocalizations.delegates`), а не з `flutter_localizations`. Переклади — `lib/l10n/*.arb` (uk, en). Темна тема — за замовчуванням. `AIR_MONITOR_ALLOW_DEMO` (dart-define) вмикає `FakeProvider` та DEMO-банер |
| `tools/branding` | Генератор логотипу й іконок (Pillow): `python tools/branding/generate_icons.py apps/air_monitor` |
| `design/logo` | Майстер-логотип 1024 px |

Логотип: літак над лінією ціни, що знижується, з бурштиновою точкою-сигналом; кольори `#38BDF8`/`#2DD4BF`/`#FBBF24` на `#0B1424`. Android має legacy, adaptive і monochrome (themed) іконки; Windows — `app_icon.ico` 16–256 px.

## 5. Структура системи

```mermaid
flowchart LR
  A[Flutter Android] --> LA[(Локальний зашифрований SQLite)]
  W[Flutter Windows] --> LW[(Локальний зашифрований SQLite)]
  A <-->|RLS sync| Cloud[Supabase Free auth + sync mirror]
  W <-->|RLS sync| Cloud
  W --> WW[Windows background worker]
  A --> AW[Android WorkManager, best-effort]
  WW --> Provider[Allowed flight provider adapters]
  AW --> Provider
  WW --> Notify[Notification dispatcher]
  AW --> Notify
  Notify --> Worker[Cloudflare Worker host]
  Worker --> Email[Cloudflare Email Service]
  Worker --> Bot[Власний Telegram bot, token у Worker Secret]
  Notify --> Push[Local Windows/Android notifications]
```

SQLite зберігає локальний робочий стан; Supabase зберігає мінімальні account/watch/observation дані для синхронізації між пристроями з RLS. Windows background worker перевіряє всі synced watches, поки ПК працює; Android WorkManager може виконувати локальні перевірки best-effort. Якщо Windows host вимкнений, гарантії 24/7 немає. Supabase Free може призупинити неактивний проєкт; beta показує стан sync/останнього успіху і не втрачає локальні дані. Пізніше можна замінити Supabase на власний сервер без зміни доменного шару.

### Модулі backend

- `identity`: гостьовий локальний профіль та Supabase Auth email/password + Google OAuth; account-data sync тільки з owner-scoped RLS.
- `search`: валідація критеріїв та інтеграція з provider adapter.
- `watches`: правила відстеження, розклад, ліміти й життєвий цикл.
- `pricing`: нормалізація, історія, порівняння однакових критеріїв.
- `alerts`: дедуплікація, cooldown, рівень звичайний/терміновий.
- `notifications`: email, Windows/Android локальні сповіщення, Telegram через власний hosted bot backend. Email і Telegram контакт не приймається для alert delivery, поки користувач не підтвердив контроль кодом.
- `notification host` (Cloudflare Worker): обслуговує `/v1/notification-contacts/*`, відправку alert-ів і `/internal/telegram/webhook`. Кожен публічний запит несе Supabase access token; Worker перевіряє JWT підпис через JWKS проєкту, `iss`/`aud`/`exp` і бере owner (`sub`) лише з токена, ніколи з тіла запиту. Підтверджені email/Telegram контакти, хеші OTP/nonce, chat_id та лічильники спроб/rate limits зберігаються у сховищі Worker (D1/KV), не в Supabase sync і не на клієнті. Клієнт бачить лише `contactId`, тип, маскований адрес/чат і стан verified. Відправка alert-у приймає `contactId` і перевіряє, що контакт належить `sub`.
- `admin/ops`: квоти провайдера, помилки, аудит, health/readiness.

## 6. Модель пошуку та порівняння

Однакова ціна має порівнюватися лише для сумісних критеріїв: напрямок/аеропорти, дати або визначене правило дат, тип маршруту, кількість/вік пасажирів на дату рейсу, клас, пересадки/багаж, ринок, валюта і постачальник. Не повідомляти про «здешевлення», якщо змінився склад пасажирів, itinerary або умови тарифу. Не зберігати повну дату народження дитини; потрібен вік/категорія на дату польоту.

Мінімальні сутності:

- `User`, `Session`, `Device`;
- `Watch` з власником, критеріями, датою завершення, станом і лімітом ціни;
- `PriceObservation` з watch ID, провайдером, сумою в minor units, валютою, часом, itinerary fingerprint, посиланням і ознакою свіжості;
- `AlertRule` з правилом падіння, терміновим порогом, каналами та cooldown;
- `NotificationDelivery` з ідемпотентним ключем, статусом і лічильником повторів;
- `AuditEvent` для важливих змін без паролів/секретів.

Точність суми — decimal або цілі minor units, не float. Зберігати локальні часові пояси аеропортів; не обчислювати тривалість рейсу простим відніманням різних локальних часів. Показувати час останньої успішної перевірки.

## 7. Правила сповіщення

- Звичайний сигнал: падіння від останньої успішної зіставної перевірки на тому самому itinerary; за замовчуванням ігнорувати зниження менше 4%.
- Терміновий сигнал: повна ціна всієї групи <= вибраного користувачем max price після контрольованої конвертації валюти.
- Альтернативна дата: шукати приліт/виліт приблизно в межах ±1 дня від точного вибору; повідомляти лише якщо альтернативна повна ціна не перевищує max price (≤, те саме правило, що й для термінового сигналу). Показати різницю дати й вимагати переходу користувача, не змінювати його точний маршрут мовчки.
- Дедуплікація за watch + itinerary fingerprint + типом сигналу + пороговим перетином.
- Cooldown і денний ліміт, повтор лише при новому значущому зниженні або повторному перетині після виходу вище порогу.
- Нотифікація має містити загальну суму, валюту, кількість пасажирів, маршрут/дати, продавця, час вимірювання, застереження про зміну ціни й deeplink.
- Зберігати статуси доставки; повторювати тимчасові помилки з backoff, не створюючи нескінченних повторів.
- Підтвердження email: згенерувати криптографічно випадковий одноразовий шестизначний код, TTL 10 хвилин, максимум 5 спроб, resend cooldown та rate limit; зберігати лише хеш і прив'язати challenge до користувача й конкретної адреси. Позначати контакт підтвердженим лише після успішного введення коду.
- Підтвердження Telegram: клієнт просить одноразовий nonce/deep link до власного бота; webhook перевіряє secret header, приймає `/start` challenge, читає chat_id без введення ID користувачем і надсилає одноразовий код у чат. Застосунок прив'язує чат лише після перевірки коду; nonce/code одноразові, короткоживучі та захищені attempt/rate limits. Відв'язка доступна власнику акаунта.

## 8. Безпека та приватність

- Клієнт не має прямих реквізитів PostgreSQL (DB password, connection string, service-role key). У beta API — Supabase PostgREST з RLS і лише publishable key; кожна таблиця sync має owner-scoped RLS policy. Власний backend пізніше замінить PostgREST без зміни доменного шару; там усі зміни — через API з перевіркою власника кожного об'єкта.
- Параметризовані запити/ORM; ніколи не конкатенувати SQL із введенням користувача. Перевіряти ID, дати, межі, enum-и та довжини на сервері.
- Авторизація на кожному endpoint і object-level access control; випадковий UUID не є дозволом. За multi-tenant моделлю — PostgreSQL RLS як додатковий шар, а не заміна API-перевірок.
- Паролі в beta обробляє Supabase Auth (bcrypt); застосунок паролі не зберігає й не хешує сам. У власному backend — Argon2id. Refresh tokens з ротацією/відкликанням, короткі access tokens. Не логувати токени, email-коди та секрети.
- Коди підтвердження зберігати тільки як хеш із TTL, одноразовим споживанням, лімітами спроб/частоти та прив'язкою до user+конкретного email/chat. Ніколи не записувати сам код у логи/аналітику.
- API secrets провайдерів та Telegram bot token зберігати лише на серверному host у secret store; ніколи не пакувати у мобільний/desktop клієнт, Supabase sync чи репозиторій. Cloudflare Worker secret доступний тільки обмеженому notification/webhook сервісу.
- TLS, CORS allowlist, secure headers, CSRF для cookie-сесій, rate limits, квоти та обмеження паралельності.
- Захист фонового fetcher-а від SSRF: клієнт не задає URL джерела; тільки allowlist hostnames; блокувати приватні/loopback/link-local адреси, redirects до них; обмежити response size, MIME, час і кількість redirect-ів.
- Валідувати і санітизувати deeplink-и; дозволяти лише HTTPS URL довірених доменів провайдера/продавця.
- Не зберігати паспортні дані, платіжні реквізити чи облікові дані авіакомпаній у v1.
- Мінімізувати збереження email, device token та історії; спостереження видаляти після 15 днів, крім максимум 3 закріплених записів на профіль. Профілі членів сім'ї окремі, спільні watches не передбачені.
- Застосувати threat modeling і перевірки OWASP ASVS/MASVS до релізу; оновлювати залежності та фіксувати lock-файли.

### Розумні стартові ліміти (налаштовуються)

Це тимчасові MVP значення, їх треба звірити з тарифом постачальника:

- до 5 активних watch на акаунт;
- максимум 14 днів у гнучкому вікні дат і не більше 31 комбінації дат на один watch;
- 1 автоматична перевірка на добу на watch за замовчуванням; Android виконує її best-effort;
- до 3 пошукових запитів вручну на хвилину на акаунт, до 30 на годину; IP-ліміти як додатковий захист;
- не більше 5 пасажирів у запиті, але підлаштувати під конкретного провайдера;
- обмежити одночасні запити, час очікування, retry, розмір відповіді, кількість збережених observation і частоту листів;
- локальні ліміти мають обмежувати навантаження на сайт, навіть якщо платної квоти нема; показувати користувачу дату останньої фактичної перевірки та збої.

## 9. Чернетка логічного API

Ці маршрути — логічний контракт майбутнього власного backend. У beta Auth/sync працюють через Supabase Auth/PostgREST з RLS; live search виконує provider worker локально, а не Supabase endpoint.

- `POST /v1/searches` — разовий пошук із лімітом і аудитом, якщо його винесено у власний backend.
- `GET /v1/watches`, `POST /v1/watches`, `GET /v1/watches/{id}`, `PATCH /v1/watches/{id}`, `DELETE /v1/watches/{id}`.
- `POST /v1/watches/{id}/check-now` — обмежений ручний запуск.
- `GET /v1/watches/{id}/observations` — пагінація/обмежене вікно історії.
- `GET/PATCH /v1/notification-preferences`.
- `POST /v1/notification-contacts/email/challenges`, `POST /v1/notification-contacts/email/verify` — підтвердження адреси одноразовим кодом.
- `POST /v1/notification-contacts/telegram/challenges`, `POST /v1/notification-contacts/telegram/verify`, `DELETE /v1/notification-contacts/{id}` — connect/verify/unlink власного Telegram контакту; webhook виконується тільки на host бота.
- `POST /internal/telegram/webhook` — закритий Telegram webhook із перевіркою secret header та одноразового link challenge.
- Маршрути `notification-contacts/*` і webhook виконує Cloudflare Worker (див. §5 `notification host`): авторизація — Supabase JWT, перевірений Worker-ом; дані контактів — у D1/KV Worker-а.
- `POST /v1/devices` / `DELETE /v1/devices/{id}` — push token registration/revocation. **Після beta:** у beta немає push-backend, лише локальні сповіщення на пристрої (PLAN 5.2), тому push tokens не збираються й не синхронізуються.
- `GET /v1/me`, `DELETE /v1/me` — профіль та видалення акаунту, якщо акаунти підтверджено.

Повернення помилок — стабільна схема з `code`, без SQL/stack trace/provider credentials. OpenAPI — контракт для Flutter-клієнтів.

## 10. Чернетка маршрутів інтерфейсу

- `/welcome` — вступ/пояснення реальних джерел і обмежень.
- `/sign-in`, `/sign-up`, `/forgot-password` — email/password та Google; гостьовий режим із локальним сховищем.
- `/search` — головна форма: маршрут, кількість пасажирів, тип поїздки, дати/гнучкість, пошук.
- `/results` — список результатів у стилі Skyscanner: напрямок/країна, ціна, кількість зупинок, тривалість, продавець, картка-напрямок із ліцензованим фото/атрибуцією, свіжість, створення відстеження.
- `/watches` — активні/призупинені відстеження, остання ціна, наступна перевірка.
- `/watches/:watchId` — ціна/історія, редагування порога, ручна перевірка, пауза/видалення.
- `/notifications` — як у макеті: список сповіщень, email увімкнений за замовчуванням, Telegram і системні повідомлення opt-in, max price/urgent threshold.
- `/settings` — мова, валюта, країна/ринок, часовий пояс, приватність, акаунт.

Пошук має підказувати місто та конкретний аеропорт, якщо вибрана країна має кілька аеропортів. Вкладений screenshot задає карткову композицію (фото краєвиду, назва країни, "Flights from" ціна, зупинки/посилання); фото мають бути з джерела з ліцензією на використання та атрибуцією.

## 11. Спостережуваність та відновлення

- Структуровані логи з correlation ID; секрети й персональні дані редагуються.
- Метрики: успішність/затримка постачальника, квота, черга, пропущені перевірки, доставки листів/push, частка застарілих цін.
- Ідемпотентні job-и; retry з exponential backoff+jitter; dead-letter/стан помилки після ліміту.
- Health/readiness endpoints, резервні копії БД, перевірений restore-процес.
- Тихо деградувати при недоступності API: показати «ціна не оновлена» та час, не видавати стару ціну за актуальну.

## 12. Невирішені рішення після уточнень

- **Підтверджено:** мінімальна cloud copy через Supabase для sync; SQLite локальна копія зберігається на кожному пристрої.
- **Підтверджено як тимчасова beta-модель:** Windows PC постійно ввімкнений як головний monitor host. Якщо він вимкнений/спить, гарантованої щоденної перевірки немає; Android WorkManager best-effort.
- **Підтверджено:** неповне безкоштовне джерельне покриття прийнятне. Початковий provider ще треба обрати після перевірки актуальних правил/доступу; заборонений scraping і обходи лишаються поза scope.
- **Email — технічна умова до запуску:** Cloudflare Email Service Free надсилає лише на destination addresses, підтверджені власником у Cloudflare; потрібен відправний домен. Це не дозволяє довільні адреси beta-користувачів без іншого sender/paid tier. Email у застосунку додатково підтверджує сам користувач одноразовим кодом. Власник має обрати або підтвердити наявність домену/allowlist чи альтернативного sender.
- **Підтверджено:** Telegram bot token зберігається тільки на host бота як secret; зв'язування чату відбувається через webhook + одноразовий код. Bot token і chat binding не записувати в клієнтський sync.
- **Підтверджено:** у кожного члена родини свій приватний профіль і власні watches; спільних watches не планується.
## 13. Джерела для первинного технічного огляду

- Skyscanner API доступ за заявкою/комерційною угодою: https://skyscannerpartnersupport.zendesk.com/hc/en-us/articles/10881129136029-How-do-I-get-access-to-the-Travel-API
- Skyscanner live pricing та нюанси свіжості/booking link: https://developers.skyscanner.net/docs/flights-live-prices/quick-start та https://developers.skyscanner.net/docs/faqs
- Google Flights Search — партнерська/відібрана інтеграція, не загальнодоступний API: https://developers.google.com/travel/flights
- Офіційний курс UAH до валют у JSON/XML через OpenData API НБУ: https://bank.gov.ua/NBUStatService/v1/statdirectory/exchangenew?json
- Приклад застереження авіакомпанії щодо scraping: Ryanair допускає fare comparison за ліцензією/узгодженим методом, а не неавторизований screen scraping: https://investor.ryanair.com/wp-content/uploads/2023/07/Ryanair-Holdings-plc-20-F-2023.pdf
- Android WorkManager періодична задача є приблизною і може затримуватись через Doze/battery optimizations: https://developer.android.com/reference/androidx/work/PeriodicWorkRequest
- Supabase Flutter SDK сумісний з Windows, Android і web: https://supabase.com/docs/guides/getting-started/quickstarts/flutter
- Cloudflare Email Service може надсилати через Workers, але Free надсилає лише на destination addresses, підтверджені в акаунті; довільні одержувачі потребують Paid Workers: https://developers.cloudflare.com/email-service/ та https://developers.cloudflare.com/email-service/platform/pricing/
- Cloudflare Email Service вимагає відправний домен і підтверджені адреси одержувачів: https://developers.cloudflare.com/email-service/configuration/destination-addresses/
- Supabase Free має 500 MB DB, 50K MAU, 5 GB egress, але проєкт може pause після 7 днів низької активності: https://supabase.com/pricing та https://supabase.com/docs/guides/platform/free-project-pausing
- Firebase Flutter docs застерігають, що Windows integration не призначений для production, тому не обирати Firebase як Windows auth/sync SDK для цієї beta: https://firebase.google.com/docs/flutter/setup
- Приклад повного трекера з Supabase/Amadeus (для вивчення структури; умови API треба перевірити окремо): https://github.com/diegodmitry/flight-price-tracker
- Приклад tracker з provider adapter, але неофіційним Google scraper (брати патерни лімітів/UX, не scraper): https://github.com/cchigu/flight-price-tracker
- Ще один passenger-aware tracker, GPL-3.0; перевірити ліцензію перед копіюванням коду: https://github.com/alexander-vyh/ticket-tracker

## 14. Фактична реалізація джерел (26.12.2026)

### Google Flights: ціна на цей момент

- **Чому дозволено.** [Умови Google](https://policies.google.com/terms) (чинні з 30.07.2026) забороняють автоматичний доступ, який порушує машиночитні вказівки сайту. [`robots.txt`](https://www.google.com/robots.txt) закриває `/travel/flights/search`, `/travel/flights/s/`, `/travel/flights/booking` і не закриває `/travel/flights`. Відкриваємо лише останню. Перевірено 26.12.2026.
- **Як.** `BrowserPageLoader` завантажує сторінку у вбудованому браузері пристрою (WebView2 або Android WebView) під його справжнім ім'ям. `GoogleFlightsPage` читає вбудовані в неї списки рейсів. Без підробки заголовків, проксі, входу в акаунт і розв'язання CAPTCHA.
- **Ліміти.** Одна сторінка за раз, пауза 4 с, відповідь пам'ятаємо 10 хв, до 120 сторінок на добу на пристрій. Якщо Google показує «незвичний трафік», живі перевірки зупиняються на 24 години.
- **Згода на cookies.** Якщо Google питає про неї, відповідає лише користувач, на сторінці Google.
- **Захист від хибної ціни.** Рейс відкидаємо, якщо валюта в його даних, дата вильоту або аеропорти не ті, що просили. Невідомий формат означає «не вдалося прочитати», а не ціну.
- **Поїздка туди й назад.** Ціна загальна, з найдешевшим зворотним рейсом. Сам зворотний рейс користувач обирає на сторінці.
- **Коли є жива ціна,** знахідки Aviasales на ті самі дати не показуються, не потрапляють в історію й не викликають сповіщень.

### Aviasales: знахідки за 7 днів

Travelpayouts Data API через `services/price-worker`. Ціни без продавця (оцінки `month-matrix`) не використовуються. Живий Search API Aviasales доступний лише проєктам від 50 000 користувачів на місяць.

### Каталог api-anything: що взято, а що ні

Каталог повторює внутрішні запити сайтів. Рішення щодо кожного:

| Запис | Рішення | Причина |
|---|---|---|
| `google-flights` search, top | взято ідею й карту даних | сторінка відкрита для програм; запит робить справжній браузер, а не копія його заголовків |
| `google-flights` priceCalendar | ні | потребує браузера, який Google «не вважає автоматичним», тобто обходу захисту |
| `kiwi` searchFlights | ні | внутрішній API сайту; `/en/search` закрито в `robots.txt`, офіційний API лише для партнерів |
| `kiwi` getRouteDeals | ні | сторінка відкрита, але не каже, коли знайдено ціну, тож назвати її поточною не можна |
| `kayak` | ні | [умови](https://www.kayak.com/terms-of-use) забороняють автоматичні інструменти без письмового дозволу; цін на обрані дати там немає |

### Стеження за одним рейсом

`Watches.flight` (схема v2) зберігає номер рейсу, наприклад `FR2204`. Дати й аеропорти тоді точні, інші рейси не враховуються.
