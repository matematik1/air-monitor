// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appTitle => 'Air Monitor';

  @override
  String get navSearch => 'Пошук';

  @override
  String get navWatches => 'Відстеження';

  @override
  String get navAlerts => 'Сповіщення';

  @override
  String get navSettings => 'Налаштування';

  @override
  String get demoBanner => 'DEMO-збірка: синтетичні дані, не реальні ціни';

  @override
  String get storageTitle => 'Локальні дані';

  @override
  String get storageKeyMissing =>
      'Ключ шифрування локальних даних не знайдено, тому збережені відстеження не прочитати. Нічого не видалено.';

  @override
  String get storageCannotOpen =>
      'Не вдалося безпечно відкрити локальні дані. Нічого не видалено.';

  @override
  String get storageUnavailable =>
      'Локальне сховище зараз недоступне. Нічого не видалено.';

  @override
  String get storageReset => 'Почати з порожніми даними';

  @override
  String get storageResetConfirm =>
      'Старий файл і його ключ буде збережено поруч як резервну копію. Продовжити?';

  @override
  String get retry => 'Спробувати ще раз';

  @override
  String get cancel => 'Скасувати';

  @override
  String get save => 'Зберегти';

  @override
  String get close => 'Закрити';

  @override
  String get delete => 'Видалити';

  @override
  String get done => 'Готово';

  @override
  String get continueAction => 'Продовжити';

  @override
  String get welcomeTitle => 'Стежте за цінами на авіаквитки';

  @override
  String get welcomeTagline =>
      'Air Monitor щодня перевіряє ціни й сповіщає, коли вони падають.';

  @override
  String get welcomePoint1 =>
      'Ціни справжні: поточна з Google Flights і ті, що люди знайшли на Aviasales. Біля кожної видно, коли її перевірено.';

  @override
  String get welcomePoint2 =>
      'Ми нічого не продаємо. Купуєте ви на сайті авіакомпанії або продавця, там і видно остаточну ціну.';

  @override
  String get welcomePoint3 =>
      'Відстеження та історія зберігаються на вашому пристрої в зашифрованому вигляді.';

  @override
  String get welcomeStart => 'Почати пошук';

  @override
  String get from => 'Звідки';

  @override
  String get to => 'Куди';

  @override
  String get choosePlace => 'Місто або аеропорт';

  @override
  String get searchPlaceHint => 'Місто, країна або код, наприклад KRK';

  @override
  String get noPlacesFound =>
      'Нічого не знайдено. Перевірте назву або введіть код аеропорту.';

  @override
  String get noFlightsUkraine => 'Цивільні рейси зараз не виконуються';

  @override
  String get swapPlaces => 'Поміняти місцями';

  @override
  String get oneWay => 'В один бік';

  @override
  String get roundTrip => 'Туди й назад';

  @override
  String get departDate => 'Дата вильоту';

  @override
  String get returnDate => 'Дата повернення';

  @override
  String get chooseDate => 'Обрати дату';

  @override
  String get flexibility => 'Гнучкість дат';

  @override
  String get flexExact => 'Точно';

  @override
  String flexDays(int days) {
    return '±$days';
  }

  @override
  String get passengers => 'Пасажири';

  @override
  String get adults => 'Дорослі';

  @override
  String get adultsHint => 'від 18 років';

  @override
  String get children => 'Діти';

  @override
  String get childrenHint => 'вік на дату вильоту';

  @override
  String childAge(int number) {
    return 'Вік дитини $number';
  }

  @override
  String ageYears(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years року',
      many: '$years років',
      few: '$years роки',
      one: '$years рік',
      zero: 'до 1 року',
    );
    return '$_temp0';
  }

  @override
  String passengerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пасажира',
      many: '$count пасажирів',
      few: '$count пасажири',
      one: '$count пасажир',
    );
    return '$_temp0';
  }

  @override
  String get cabin => 'Клас';

  @override
  String get cabinEconomy => 'Економ';

  @override
  String get cabinPremium => 'Преміум-економ';

  @override
  String get cabinBusiness => 'Бізнес';

  @override
  String get cabinFirst => 'Перший';

  @override
  String get searchAction => 'Знайти квитки';

  @override
  String get watchAction => 'Стежити за ціною';

  @override
  String get searchEmptyTitle => 'Куди летимо?';

  @override
  String get searchEmptyBody =>
      'Оберіть маршрут і дати. Покажемо ціну на цей момент, знахідки за останні 7 днів і де купити.';

  @override
  String searchProgress(int done, int total) {
    return 'Перевіряємо дати: $done з $total';
  }

  @override
  String resultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count варіанта',
      many: '$count варіантів',
      few: '$count варіанти',
      one: '$count варіант',
      zero: 'Немає варіантів',
    );
    return '$_temp0';
  }

  @override
  String get noResultsTitle => 'Для цих дат немає збережених цін';

  @override
  String get noResultsBody =>
      'Це не означає, що рейсів немає: просто їх давно ніхто не шукав. Перевірте на сайті або створіть відстеження, і програма щодня шукатиме ціну сама.';

  @override
  String get openAviasales => 'Відкрити на Aviasales';

  @override
  String get openGoogleFlights => 'Відкрити в Google Flights';

  @override
  String openAirline(String airline) {
    return 'Сайт $airline';
  }

  @override
  String get sortBy => 'Сортувати';

  @override
  String get sortPrice => 'Дешевші';

  @override
  String get sortDate => 'За датою';

  @override
  String get directOnly => 'Лише прямі';

  @override
  String get direct => 'Прямий';

  @override
  String stops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пересадки',
      many: '$count пересадок',
      few: '$count пересадки',
      one: '$count пересадка',
    );
    return '$_temp0';
  }

  @override
  String duration(int hours, int minutes) {
    return '$hours год $minutes хв';
  }

  @override
  String foundAgo(String ago) {
    return 'Знайдено $ago';
  }

  @override
  String get foundWithin => 'Знайдено за останні 7 днів';

  @override
  String enteredAgo(String ago) {
    return 'Вписано $ago';
  }

  @override
  String get agoNow => 'щойно';

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count хвилини тому',
      many: '$count хвилин тому',
      few: '$count хвилини тому',
      one: '$count хвилину тому',
    );
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count години тому',
      many: '$count годин тому',
      few: '$count години тому',
      one: '$count годину тому',
    );
    return '$_temp0';
  }

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня тому',
      many: '$count днів тому',
      few: '$count дні тому',
      one: '$count день тому',
    );
    return '$_temp0';
  }

  @override
  String get staleLabel => 'застаріла';

  @override
  String groupEstimate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пасажира',
      many: '$count пасажирів',
      few: '$count пасажирів',
      one: '$count пасажира',
    );
    return 'Орієнтовно за $_temp0: джерело дає лише ціну одного квитка';
  }

  @override
  String perPassenger(String price) {
    return '$price за одного';
  }

  @override
  String approxConverted(String date, String price) {
    return '≈ $price за курсом НБУ на $date';
  }

  @override
  String get priceDisclaimer =>
      'Це ціни, які вже знайшли інші покупці. Поточну ціну покаже сайт продавця.';

  @override
  String get issueSamePlace => 'Виберіть різні міста';

  @override
  String get issuePast => 'Ця дата вже минула';

  @override
  String get issueTooFar => 'Оберіть дату в межах року';

  @override
  String get issueReturnMissing => 'Оберіть дату повернення';

  @override
  String get issueReturnBefore => 'Повернення має бути не раніше вильоту';

  @override
  String get issueTooManyDates =>
      'Забагато комбінацій дат (понад 31). Зменште гнучкість.';

  @override
  String get issuePassengers =>
      'Не більше 5 пасажирів, немовлят не більше, ніж дорослих';

  @override
  String get issueChoosePlaces => 'Вкажіть, звідки й куди летите';

  @override
  String get issueChooseDate => 'Оберіть дату вильоту';

  @override
  String throttled(int seconds) {
    return 'Забагато пошуків поспіль. Спробуйте за $seconds с.';
  }

  @override
  String get errorOffline =>
      'Немає зв\'язку з джерелом цін. Перевірте інтернет.';

  @override
  String get errorSourceBusy =>
      'Джерело цін просить зачекати. Спробуйте трохи пізніше.';

  @override
  String get errorSourceOff =>
      'Джерело цін ще не налаштоване. Можна стежити вручну: відкрийте сайт продавця й впишіть ціну.';

  @override
  String get errorCabin =>
      'Для цього класу немає автоматичного джерела. Ціни можна вписувати вручну.';

  @override
  String get errorGeneric => 'Не вдалося отримати ціни. Спробуйте ще раз.';

  @override
  String get watchesEmptyTitle => 'Ще немає відстежень';

  @override
  String get watchesEmptyBody =>
      'Знайдіть маршрут і натисніть «Стежити за ціною». Перевірятимемо його щодня.';

  @override
  String watchesLimit(int active, int max) {
    return '$active з $max активних';
  }

  @override
  String get statusActive => 'Активне';

  @override
  String get statusPaused => 'Призупинене';

  @override
  String get statusExpired => 'Дати минули';

  @override
  String get statusError => 'Помилка';

  @override
  String lastCheck(String ago) {
    return 'Перевірено $ago';
  }

  @override
  String get neverChecked => 'Ще не перевірялося';

  @override
  String get lastCheckFailed => 'Остання перевірка не вдалася';

  @override
  String get noPriceYet => 'Ціни поки немає';

  @override
  String get checkNow => 'Перевірити зараз';

  @override
  String get checking => 'Перевіряємо…';

  @override
  String get checkTooSoon => 'Щойно перевіряли. Спробуйте за 15 хвилин.';

  @override
  String get checkDone => 'Готово: ціни оновлено';

  @override
  String get checkNoData => 'Нових цін не знайдено';

  @override
  String get pause => 'Призупинити';

  @override
  String get resume => 'Відновити';

  @override
  String get deleteWatch => 'Видалити відстеження';

  @override
  String get deleteWatchConfirm =>
      'Відстеження та історія цін буде видалено назавжди.';

  @override
  String watchCreated(String route) {
    return 'Стежимо за $route';
  }

  @override
  String get watchLimitReached =>
      'Можна мати до 5 активних відстежень. Призупиніть або видаліть одне.';

  @override
  String get watchSettings => 'Коли сповіщати';

  @override
  String get maxPrice => 'Терміново, якщо не дорожче';

  @override
  String get maxPriceHint =>
      'Загальна сума за всіх пасажирів. Порожньо: вимкнено.';

  @override
  String get maxPriceInvalid => 'Введіть суму, наприклад 4500 або 120,50';

  @override
  String get dropThreshold => 'Звичайне сповіщення, якщо ціна впала на';

  @override
  String percent(String value) {
    return '$value%';
  }

  @override
  String get alternativeDates => 'Підказувати дешевші дати ±1 день';

  @override
  String get alternativeDatesHint =>
      'Лише для поїздок туди й назад із заданою межею ціни';

  @override
  String get priceHistory => 'Історія ціни';

  @override
  String get historyKept => 'Зберігаємо 15 днів. Закріпити можна до 3 записів.';

  @override
  String get historyEmpty => 'Історія з\'явиться після першої перевірки';

  @override
  String get lowest => 'Найнижча';

  @override
  String get latest => 'Остання';

  @override
  String yourLimit(String price) {
    return 'Ваша межа $price';
  }

  @override
  String get pin => 'Закріпити';

  @override
  String get unpin => 'Відкріпити';

  @override
  String get pinLimit => 'Уже закріплено 3 записи. Відкріпіть один.';

  @override
  String get addManualPrice => 'Вписати ціну вручну';

  @override
  String get manualPriceTitle => 'Яку ціну ви побачили?';

  @override
  String get manualPriceHint =>
      'Загальна сума за всіх пасажирів на сайті продавця';

  @override
  String get manualSeller => 'Де побачили';

  @override
  String get manualDates => 'Для яких дат';

  @override
  String get manualAdded => 'Ціну додано до історії';

  @override
  String dropPercent(String value) {
    return '−$value%';
  }

  @override
  String risePercent(String value) {
    return '+$value%';
  }

  @override
  String get alertsEmptyTitle => 'Сповіщень ще не було';

  @override
  String get alertsEmptyBody =>
      'Тут з\'являться зниження цін і термінові сигнали.';

  @override
  String get alertUrgent => 'Ціна у вашій межі';

  @override
  String get alertDrop => 'Ціна впала';

  @override
  String get alertAlternative => 'Дешевше на день раніше чи пізніше';

  @override
  String notifyUrgentTitle(String price, String route) {
    return '$route: $price, у вашій межі';
  }

  @override
  String notifyDropTitle(String price, String route) {
    return '$route: ціна впала до $price';
  }

  @override
  String notifyAlternativeTitle(String price, String route) {
    return '$route: $price в інші дати';
  }

  @override
  String notifyBody(String dates, String found) {
    return '$dates. $found. Ціна могла змінитися, перевірте на сайті.';
  }

  @override
  String notifyWas(String price) {
    return 'Було $price.';
  }

  @override
  String notifyMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ще $count дати підходять.',
      many: 'Ще $count дат підходять.',
      few: 'Ще $count дати підходять.',
      one: 'Ще $count дата підходить.',
    );
    return '$_temp0';
  }

  @override
  String get deliverySent => 'Надіслано';

  @override
  String get deliveryPending => 'Очікує';

  @override
  String get deliveryFailed => 'Не доставлено';

  @override
  String get channelSystem => 'Сповіщення на пристрої';

  @override
  String get channelSystemHint =>
      'Працюють, коли програма запущена (на Windows може бути у треї)';

  @override
  String get channelTelegram => 'Telegram';

  @override
  String get channelEmail => 'Пошта';

  @override
  String get channelEmailHint =>
      'Недоступно в безкоштовній версії: для листів потрібен власний домен';

  @override
  String get telegramSoon => 'Увійдіть в акаунт, щоб підключити';

  @override
  String get telegramConnect => 'Підключити';

  @override
  String get telegramDisconnect => 'Відключити';

  @override
  String get telegramConnected => 'Підключено';

  @override
  String get telegramStep1 =>
      'Відкрийте бота й натисніть Start. Він надішле 6-значний код.';

  @override
  String get telegramOpenBot => 'Відкрити бота';

  @override
  String get telegramCode => 'Код із Telegram';

  @override
  String get telegramConfirm => 'Підтвердити';

  @override
  String telegramWrongCode(int count) {
    return 'Код не підходить. Залишилось спроб: $count';
  }

  @override
  String get telegramExpired => 'Код більше не діє. Почніть спочатку.';

  @override
  String get testNotification => 'Надіслати пробне сповіщення';

  @override
  String get testNotificationBody =>
      'Сповіщення працюють. Так виглядатиме сигнал про ціну.';

  @override
  String get testSent => 'Пробне сповіщення надіслано';

  @override
  String get notificationsBlocked =>
      'Дозвольте сповіщення в налаштуваннях системи';

  @override
  String get quietHours => 'Тихі години';

  @override
  String get quietOff => 'Вимкнено';

  @override
  String quietRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get quietHint => 'Сповіщення почекають до кінця тихих годин';

  @override
  String get language => 'Мова';

  @override
  String get languageUk => 'Українська';

  @override
  String get languageEn => 'English';

  @override
  String get currency => 'Валюта';

  @override
  String get market => 'Країна покупки';

  @override
  String get monitorTitle => 'Перевірка цін';

  @override
  String get monitorActive => 'Щоденна перевірка працює';

  @override
  String monitorLast(String ago) {
    return 'Остання перевірка: $ago';
  }

  @override
  String get monitorNever => 'Перевірок ще не було';

  @override
  String get monitorWindowsHint =>
      'Поки ПК увімкнений і програма працює у фоні';

  @override
  String get monitorAndroidHint =>
      'Android сам обирає час і може відкладати перевірку, щоб берегти батарею';

  @override
  String get runInTray => 'Працювати у фоні після закриття вікна';

  @override
  String get launchAtStartup => 'Запускати разом із Windows';

  @override
  String get sourcesTitle => 'Джерела цін';

  @override
  String get sourceAviasales =>
      'Aviasales: ціни, які знайшли його користувачі за 7 днів';

  @override
  String get sourceOk => 'Працює';

  @override
  String get sourceIdle => 'Ще не використовувалося';

  @override
  String get sourcePaused => 'На паузі після помилок';

  @override
  String get sourceProblem => 'Є помилки';

  @override
  String get sourceNotConfigured => 'Не підключене';

  @override
  String get accountTitle => 'Акаунт';

  @override
  String get accountGuest =>
      'Ви в гостьовому режимі. Відстеження та історія лише на цьому пристрої; для цін Google і наш сервер отримують тільки сам запит.';

  @override
  String accountSignedIn(String email) {
    return 'Ви увійшли як $email';
  }

  @override
  String get signInGoogle => 'Увійти через Google';

  @override
  String get signInEmail => 'Увійти з поштою';

  @override
  String get signUpEmail => 'Створити акаунт';

  @override
  String get agoUnknown => 'у невідомий час';

  @override
  String get signOutBody =>
      'Відстеження та історія цього акаунта є й на цьому пристрої. Якщо ним користуються інші, видаліть їх тут: у хмарі вони залишаться й повернуться, коли ви знову увійдете.';

  @override
  String get signOutUnsynced =>
      'Деякі зміни ще не потрапили в хмару. Якщо видалити копію тут, вони зникнуть.';

  @override
  String get signOutKeep => 'Залишити копію';

  @override
  String get signOutDelete => 'Вийти й видалити';

  @override
  String priceAsOf(String time) {
    return 'Ціна станом на $time';
  }

  @override
  String get signOut => 'Вийти';

  @override
  String get email => 'Пошта';

  @override
  String get password => 'Пароль';

  @override
  String get passwordHint => 'Щонайменше 10 символів';

  @override
  String get signInFailed =>
      'Не вдалося увійти. Перевірте дані й спробуйте ще раз.';

  @override
  String get signInCancelled => 'Вхід скасовано';

  @override
  String get confirmEmailSent =>
      'Перевірте пошту й підтвердьте адресу, а тоді увійдіть.';

  @override
  String get invalidEmail => 'Введіть правильну адресу';

  @override
  String get moveGuestTitle => 'Перенести відстеження в акаунт?';

  @override
  String moveGuestBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count відстеження',
      many: '$count відстежень',
      few: '$count відстеження',
      one: '$count відстеження',
    );
    return '$_temp0 з цього пристрою синхронізуватиметься з іншими вашими пристроями.';
  }

  @override
  String get moveGuestYes => 'Перенести';

  @override
  String get moveGuestNo => 'Залишити тут';

  @override
  String get syncTitle => 'Синхронізація';

  @override
  String syncOk(String ago) {
    return 'Синхронізовано $ago';
  }

  @override
  String get syncNever => 'Ще не синхронізовано';

  @override
  String get syncFailed =>
      'Немає зв\'язку з хмарою. Дані на пристрої збережено.';

  @override
  String get syncNow => 'Синхронізувати';

  @override
  String get deleteAccount => 'Видалити акаунт';

  @override
  String get deleteAccountConfirm =>
      'Акаунт, відстеження та історію буде видалено з хмари й цього пристрою. Це не можна скасувати.';

  @override
  String get dataTitle => 'Дані';

  @override
  String get exportData => 'Експортувати дані';

  @override
  String exportDone(String path) {
    return 'Збережено: $path';
  }

  @override
  String get exportHint =>
      'Файл JSON без шифрування з вашими відстеженнями та історією';

  @override
  String get exportFailed => 'Не вдалося зберегти файл';

  @override
  String get clearData => 'Видалити всі дані на пристрої';

  @override
  String get clearDataConfirm =>
      'Усі відстеження, історію та сповіщення на цьому пристрої буде видалено, також від акаунтів, якими тут користувалися раніше. Копії в хмарі залишаться.';

  @override
  String get aboutTitle => 'Про програму';

  @override
  String get aboutBody =>
      'Air Monitor лише показує ціни й відкриває сайти продавців. Купівля та оплата відбуваються там.';

  @override
  String get aboutData =>
      'Аеропорти: OurAirports (суспільне надбання) та Wikidata (CC0). Курси: Національний банк України, bank.gov.ua.';

  @override
  String get privacy => 'Приватність';

  @override
  String get privacyBody =>
      'На пристрої: маршрути, дати, кількість і вік пасажирів, ціни. База зашифрована. Імен, паспортів і платіжних даних ми не збираємо.\n\nЩоб показати поточну ціну, програма відкриває Google Flights на вашому пристрої: Google отримує маршрут, дати, кількість пасажирів і вашу IP-адресу. Це можна вимкнути в налаштуваннях.\n\nДля пошуку на наш сервер (Cloudflare) ідуть лише коди аеропортів, місяць поїздки й валюта; він питає Aviasales (Travelpayouts) і нічого про вас не передає. Щоб обмежити зловживання, сервер зберігає знеособлений відбиток IP-адреси до 2 днів. Курси валют дає Національний банк України, який бачить вашу IP-адресу.\n\nЯкщо ви увійшли в акаунт, у хмару (Supabase, ЄС) копіюються пошта, відстеження та історія за 15 днів. Закріплені ціни лишаються, доки ви їх не відкріпите, і ще до 60 днів, щоб про це дізналися інші ваші пристрої. Усе можна видалити в налаштуваннях.\n\nЯкщо ви підключили Telegram, ми зберігаємо номер вашого чату, а текст сповіщення чекає в хмарі, доки не буде надісланий. Відключення в налаштуваннях або /stop у боті видаляє і те, і те.';

  @override
  String get licenses => 'Ліцензії';

  @override
  String get linkFailed => 'Не вдалося відкрити сайт';

  @override
  String get trayShow => 'Відкрити Air Monitor';

  @override
  String get trayCheck => 'Перевірити ціни';

  @override
  String get trayExit => 'Вийти';

  @override
  String soldBy(String seller) {
    return 'продає $seller';
  }

  @override
  String get splitTicket => 'Два окремі квитки';

  @override
  String get splitTicketNote =>
      'Сума двох квитків у один бік. Вони купуються окремо, тож зміна одного рейсу не змінює інший.';

  @override
  String allAirports(String codes) {
    return 'Усі аеропорти: $codes';
  }

  @override
  String get olderPrices => 'Знайдено понад 2 дні тому, ціна могла змінитися';

  @override
  String get liveNow => 'Ціна зараз на Google Flights';

  @override
  String get liveChecking => 'Дізнаємось поточну ціну…';

  @override
  String liveSource(String ago) {
    return 'Перевірено $ago';
  }

  @override
  String get liveCheck => 'Перевірити зараз';

  @override
  String get liveNone => 'На ці дати Google Flights не показує рейсів.';

  @override
  String liveGroupTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пасажира',
      many: '$count пасажирів',
      few: '$count пасажирів',
      one: '$count пасажира',
    );
    return 'Разом за $_temp0';
  }

  @override
  String get liveReturnOpen =>
      'Туди й назад. Зворотний рейс обираєте на сайті.';

  @override
  String liveMore(int count) {
    return 'Показати ще $count';
  }

  @override
  String liveSame(String price) {
    return 'Ціна підтверджена: $price';
  }

  @override
  String liveChanged(String price) {
    return 'Зараз цей рейс коштує $price';
  }

  @override
  String liveOther(String price, String airline, String time) {
    return 'Цього рейсу зараз немає. Найдешевший: $price, $airline, $time';
  }

  @override
  String get liveConsentTitle => 'Google питає про cookies';

  @override
  String get liveConsentBody =>
      'Дайте відповідь на сторінці Google один раз, і поточні ціни з\'являться тут.';

  @override
  String get liveConsentAction => 'Відповісти';

  @override
  String get livePaused =>
      'Google попросив зробити паузу. Поточні ціни повернуться протягом доби.';

  @override
  String get liveDailyLimit => 'На сьогодні ліміт живих перевірок вичерпано.';

  @override
  String get liveOffline =>
      'Не вдалося відкрити Google Flights. Перевірте інтернет.';

  @override
  String get liveUnreadable =>
      'Не вдалося прочитати ціну. Відкрийте Google Flights, щоб побачити її.';

  @override
  String get liveUnsupported => 'Поточна ціна для такої групи недоступна.';

  @override
  String get liveOffNotice => 'Поточні ціни вимкнено в налаштуваннях.';

  @override
  String get foundEarlier => 'Знайдено раніше на Aviasales';

  @override
  String get sourceGoogle => 'Google Flights: ціни на цей момент';

  @override
  String get sourceGoogleHint =>
      'Програма відкриває сторінку Google Flights на вашому пристрої. Google отримує маршрут, дати, кількість пасажирів і вашу IP-адресу.';

  @override
  String get checkDoneLive => 'Готово: це поточна ціна';

  @override
  String get watchFlight => 'Стежити за цим рейсом';

  @override
  String get flightMissing =>
      'Google Flights зараз не показує цей рейс. Перевіримо ще раз пізніше.';

  @override
  String get liveNoPrices =>
      'Рейси є, але Google Flights не показує їхніх цін. Спробуйте на сайті.';

  @override
  String get liveNoDirect => 'Прямих рейсів на ці дати немає.';

  @override
  String get liveShowAll => 'Показати всі';

  @override
  String liveEarlier(String ago) {
    return 'Google Flights, перевірено $ago';
  }

  @override
  String get liveRefresh => 'Оновити';

  @override
  String liveBest(String price, String airline, String time) {
    return 'Найдешевше зараз: $price, $airline, $time';
  }

  @override
  String liveBestRound(String price, String airline, String time) {
    return 'Найдешевше туди й назад одним квитком: $price, $airline, $time';
  }
}
