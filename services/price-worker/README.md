# air-monitor-prices

Cloudflare Worker, через який застосунок Air Monitor отримує ціни на авіаквитки з [Aviasales Data API](https://support.travelpayouts.com/hc/en-us/articles/203956163) (Travelpayouts). Токен API зберігається лише в секретах Cloudflare. Клієнт його ніколи не отримує.

## Що це за ціни

Worker повертає **збережені спостереження**, а не ціни в реальному часі. Aviasales віддає квитки, які її користувачі знайшли за останні 7 днів. Worker додатково зберігає відповідь до 20 хвилин. Квиток міг подорожчати або закінчитися.

- `fetchedAt`: коли Worker отримав відповідь від Aviasales. Це не час, коли бачили саму ціну.
- `foundAt`: коли ціну знайшли. Значення `null` означає, що час невідомий.
- `cached`: чи взято відповідь зі сховища Worker.

Застосунок має показувати час спостереження й пропонувати перевірити ціну на сайті продавця. Порожній список `fares` означає, що Aviasales не має збережених цін на ці дати. Рейси при цьому можуть існувати.

## Маршрути

### `GET /v1/health`

```json
{"ok":true,"source":"aviasales","configured":true}
```

`configured` показує лише те, чи задано `TRAVELPAYOUTS_TOKEN`. Якщо бракує `RATE_LIMIT_SALT` або він коротший за 16 символів, `/v1/fares` відповідає `not_configured`.

### `GET /v1/fares`

| Параметр | Значення |
| --- | --- |
| `origin`, `destination` | Різні коди IATA зі списку застосунку (`src/places.ts`) |
| `depart` | Місяць `YYYY-MM`, від поточного до року наперед |
| `return` | Необов'язковий місяць `YYYY-MM`, не раніше `depart`. Без нього шукаються квитки в один бік |
| `currency` | `uah`, `eur` або `usd` |

Невідомі та повторені параметри відхиляються.

```json
{
  "source": "aviasales",
  "fetchedAt": "2026-12-26T10:15:00.000Z",
  "cached": false,
  "currency": "EUR",
  "maxAgeHours": 168,
  "fares": [
    {
      "departDate": "2027-02-10",
      "returnDate": null,
      "originAirport": "KRK",
      "destinationAirport": "STN",
      "price": "59.00",
      "airline": "FR",
      "flightNumber": "2434",
      "departureAt": "2027-02-10T06:25:00+01:00",
      "returnAt": null,
      "transfers": 0,
      "returnTransfers": null,
      "durationMinutes": 150,
      "durationToMinutes": 150,
      "durationBackMinutes": null,
      "foundAt": "2026-12-26T06:00:00.000Z",
      "seller": "Ryanair",
      "path": "/search/..."
    }
  ]
}
```

У відповіді всі відомі ціни місяця. Методи календаря (`month-matrix` тощо) не використовуються: порожні дні вони заповнюють оцінками, які схожі на ціни, але їх ніхто не знаходив.

`price` є точним десятковим рядком. `path` додається до адреси сайту Aviasales.

Помилки мають вигляд `{"error":{"code":"..."}}`:

| Код | HTTP | Причина |
| --- | --- | --- |
| `invalid_request` | 400 | Неправильні параметри |
| `not_found` | 404 | Немає такого маршруту |
| `method_not_allowed` | 405 | Дозволено лише `GET` |
| `rate_limited` | 429 | Клієнт вичерпав ліміт, див. `Retry-After` |
| `internal` | 500 | Внутрішня помилка |
| `upstream_error` | 502 | Aviasales відповів помилкою або неочікуваними даними |
| `currency_mismatch` | 502 | Aviasales повернув ціни в іншій валюті |
| `not_configured` | 503 | Не задано секрети |
| `quota_exhausted` | 503 | Вичерпано спільний денний ліміт, див. `Retry-After` |
| `upstream_rate_limited` | 503 | Aviasales обмежив запити, див. `Retry-After` |
| `upstream_timeout` | 504 | Aviasales не відповів за 12 секунд |

### User-Agent клієнта

На `workers.dev` Cloudflare блокує деякі стандартні User-Agent бібліотек (помилка 1010). Такий запит не доходить до Worker. Клієнт має надсилати власний заголовок, наприклад `User-Agent: AirMonitor/1.0`.

## Розгортання (PowerShell)

Потрібні Node.js 22 або новіший, безкоштовний акаунт Cloudflare і токен Travelpayouts.

```powershell
cd services\price-worker
npm ci
npx wrangler login
npx wrangler d1 create air-monitor-prices
```

Остання команда виведе `database_id`. Впишіть його у `wrangler.jsonc` замість нулів. Якщо wrangler запропонує сам додати базу до конфігурації, відмовтеся, бо запис `DB` там уже є. Цей ідентифікатор не є секретом.

```powershell
npx wrangler d1 migrations apply air-monitor-prices --remote
npx wrangler secret put TRAVELPAYOUTS_TOKEN
```

Вставте токен у відповідь на запит. На пропозицію створити новий Worker погодьтеся. Не передавайте токен аргументом команди, інакше він залишиться в історії термінала.

Далі створіть випадкову сіль і опублікуйте Worker:

```powershell
$bytes = New-Object byte[] 32
[Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
[Convert]::ToBase64String($bytes) | npx wrangler secret put RATE_LIMIT_SALT
npx wrangler deploy
```

Перевірка, де `<адреса>` виводить `wrangler deploy`:

```powershell
Invoke-RestMethod "https://<адреса>/v1/health" -UserAgent "AirMonitor/1.0"
```

Якщо PowerShell забороняє запускати скрипти, використовуйте `npx.cmd` і `npm.cmd`.

## Ліміти

| Обмеження | Значення |
| --- | --- |
| Запити одного клієнта | 60 на годину, 400 на добу |
| Мережа IPv6 `/48` | 240 на годину, 1600 на добу |
| Виклики Aviasales від усіх клієнтів | 1000 на годину, 8000 на добу (`UPSTREAM_DAILY_CAP`) |
| Відповідь Aviasales | 1 МБ після розпакування, 12 секунд |
| Кількість цін у відповіді | 200 |

Години й доби рахуються за UTC. Один новий пошук витрачає один виклик Aviasales. Якщо Aviasales просить зачекати, усі нові пошуки чекають разом. Значення `UPSTREAM_DAILY_CAP: 0` вимикає звернення до Aviasales, а збережені відповіді працюють далі.

Запит із кешу нічого не записує і не рахується, новий пошук змінює кілька рядків. Відхилені через ліміт запити нічого не записують. Однакові одночасні пошуки чекають на спільний результат.

## Приватність

Worker не зберігає IP-адрес. Для лімітів він записує HMAC-SHA256 адреси з секретною сіллю (для IPv6 береться префікс `/64`). Щогодинне завдання видаляє лічильники за позаминулу добу і старіші, а також прострочений кеш. У власних журналах Worker є лише коди помилок, а журнали викликів з адресами запитів вимкнено.

## Розробка

```powershell
Copy-Item .dev.vars.example .dev.vars
npm run migrate:local
npm run dev
```

Файл `.dev.vars` ігнорується Git. З фіктивним токеном працюють `/v1/health` і перевірка параметрів, а пошук повертає `upstream_error`.

```powershell
npm run typecheck
npm test
```

Тести запускають Worker і D1 локально в середовищі Workers. Aviasales у них замінено синтетичними відповідями.
