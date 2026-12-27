# Air Monitor

Застосунок для Windows 11 та Android 14+, який стежить за цінами на авіаквитки. Він нічого не продає: показує реальні ціни, сповіщає про зниження й веде на сайт продавця.

## Що вміє

- **Ціна зараз.** Для обраних дат показує рейси й ціни з Google Flights на цей момент, одразу за всю групу пасажирів.
- **Знахідки за 7 днів.** Ціни, які знайшли користувачі Aviasales, з часом кожної знахідки. Ними зручно шукати дешевші дні.
- **Стеження.** До 5 активних відстежень маршруту або одного конкретного рейсу. Поки програма працює, живу ціну перевіряє приблизно що 6 годин.
- **Сповіщення.** На пристрій і в Telegram: ціна у вашій межі, помітне падіння, дешевша сусідня дата.
- **Дані у вас.** База на пристрої зашифрована. Вхід в акаунт потрібен лише для синхронізації.

## Встановлення на Windows

Потрібен лише `AirMonitorSetup.exe` зі сторінки [Releases](https://github.com/matematik1/air-monitor/releases/latest). Він завантажує програму й усе, що їй треба, та ставить значки в меню «Пуск» і на робочий стіл.

| Як запустити | Куди ставить | Для кого |
|---|---|---|
| звичайно | `%LOCALAPPDATA%\Programs\Air Monitor` | лише для вас, прав адміністратора не просить |
| від імені адміністратора | `C:\ProgramData\Air Monitor` | для всіх користувачів ПК |

Оновлення: запустіть новіший інсталер. Дані лишаються, а стеження триває далі. Видалення: Параметри Windows, розділ «Програми». Власні дані можна зберегти або стерти.

Файл не має платного підпису, тому SmartScreen може попередити. Натисніть «Докладніше», потім «Виконати в будь-якому разі».

Без вікна: `/quiet`, `/quiet /nodesktop`, `/uninstall /quiet`.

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

Інсталер для Windows (потрібен ще .NET SDK):

```powershell
powershell -ExecutionPolicy Bypass -File tools/windows/build_setup.ps1
```

У `dist/` з'являться ZIP програми та `AirMonitorSetup.exe`, який знає SHA-256 саме цього ZIP. Обидва файли разом ідуть у реліз `v<версія>`. Перевірка інсталера, яка не чіпає встановлену програму: збірка з `-Configuration Debug -SkipApp`, далі `tools/windows/test_setup.ps1`.

APK потребує власного ключа підпису: файл `android/key.properties` із `storeFile`, `storePassword`, `keyAlias`, `keyPassword` (у git не потрапляє). Без нього збірка зупиниться. Для приватної проби з ключем налагодження задайте `$env:ORG_GRADLE_PROJECT_allowDebugSigning = 'true'`. Ключ бережіть: без нього встановлену програму не оновити.

Перевірка живих цін на справжньому пристрої:

```powershell
flutter build windows --debug -t tool/live_probe.dart
```

Далі запустіть зібраний `air_monitor.exe` зі змінною `PROBE_OUT=<файл>`.

## Структура

| Папка | Вміст |
|---|---|
| `apps/air_monitor` | застосунок Flutter |
| `apps/windows_setup` | інсталер для Windows (C#, WPF) |
| `packages/air_monitor_core` | правила: гроші, критерії, сповіщення, свіжість цін |
| `packages/air_monitor_data` | зашифрована база на пристрої |
| `packages/air_monitor_services` | джерела цін, монітор, синхронізація |
| `services/price-worker` | Cloudflare Worker для цін Aviasales |
| `services/telegram-bot` | бот на Telegram Serverless |
| `supabase` | схема хмари та її перевірки |
| `third_party` | виправлена копія плагіна WebView2 (BSD-3-Clause) |

Тести: `dart test` у кожному пакеті, `flutter test` у застосунку, `npm test` у сервісах.

Правила розробки: [AGENTS.md](AGENTS.md). План: [PLAN_BF_v1.md](PLAN_BF_v1.md). Загрози: [THREAT_MODEL_BF_v1.md](THREAT_MODEL_BF_v1.md).

## Права

Код Air Monitor © 2026 matematik1, усі права захищено: його можна читати, але не поширювати чи використовувати без дозволу. Сторонні частини мають власні ліцензії: `third_party/webview_win_floating` (BSD-3-Clause), аеропорти з OurAirports (суспільне надбання) та Wikidata (CC0), назви країн з Unicode CLDR (Unicode License v3), решта бібліотек перелічена в застосунку в розділі «Ліцензії».
