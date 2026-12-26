# Air Monitor

Застосунок для Windows 11 та Android 14+, який стежить за цінами на авіаквитки. Він нічого не продає: показує реальні ціни, сповіщає про зниження й веде на сайт продавця.

## Що вміє

- **Ціна зараз.** Для обраних дат показує рейси й ціни з Google Flights на цей момент, одразу за всю групу пасажирів.
- **Знахідки за 7 днів.** Ціни, які знайшли користувачі Aviasales, з часом кожної знахідки. Ними зручно шукати дешевші дні.
- **Стеження.** До 5 активних відстежень маршруту або одного конкретного рейсу. Поки програма працює, живу ціну перевіряє приблизно що 6 годин.
- **Сповіщення.** На пристрій і в Telegram: ціна у вашій межі, помітне падіння, дешевша сусідня дата.
- **Дані у вас.** База на пристрої зашифрована. Вхід в акаунт потрібен лише для синхронізації.

## Звідки ціни

| Джерело | Що дає | Як підключене |
|---|---|---|
| Google Flights | ціна на цей момент | публічна сторінка `/travel/flights` у вбудованому браузері пристрою, під його власним ім'ям |
| Aviasales | знахідки користувачів до 7 днів | офіційний Travelpayouts Data API через наш Cloudflare Worker |

Чому не Kiwi, KAYAK та інші, описано в [ARCHITECTURE_BF_v1.md](ARCHITECTURE_BF_v1.md), розділ 14.

Google Flights не має відкритого API, тому формат сторінки може змінитися. Тоді програма чесно скаже, що не змогла прочитати ціну, і відкриє сторінку. Хибну ціну вона не покаже: валюта, дата й аеропорти кожного рейсу перевіряються.

## Збірка

Потрібні Flutter 3.50+, Visual Studio з C++ (Windows) та Android SDK.

```powershell
cd apps/air_monitor
flutter pub get
flutter build windows --release
flutter build apk --release
```

Перевірка живих цін на справжньому пристрої:

```powershell
flutter build windows --debug -t tool/live_probe.dart
```

Далі запустіть зібраний `air_monitor.exe` зі змінною `PROBE_OUT=<файл>`.

## Структура

| Папка | Вміст |
|---|---|
| `apps/air_monitor` | застосунок Flutter |
| `packages/air_monitor_core` | правила: гроші, критерії, сповіщення, свіжість цін |
| `packages/air_monitor_data` | зашифрована база на пристрої |
| `packages/air_monitor_services` | джерела цін, монітор, синхронізація |
| `services/price-worker` | Cloudflare Worker для цін Aviasales |
| `services/telegram-bot` | бот на Telegram Serverless |
| `supabase` | схема хмари та її перевірки |

Тести: `dart test` у кожному пакеті, `flutter test` у застосунку, `npm test` у сервісах.

Правила розробки: [AGENTS.md](AGENTS.md). План: [PLAN_BF_v1.md](PLAN_BF_v1.md). Загрози: [THREAT_MODEL_BF_v1.md](THREAT_MODEL_BF_v1.md).
