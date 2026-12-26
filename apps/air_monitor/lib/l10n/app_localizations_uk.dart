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
  String get welcomeTagline =>
      'Стежте за реальними цінами на авіаквитки й отримуйте сповіщення, коли вони знижуються.';

  @override
  String get welcomeRealPricesOnly =>
      'Показуємо лише фактичні ціни з джерел, умови яких дозволяють автоматичну перевірку. Ціна на сайті продавця може змінитися.';

  @override
  String get welcomeNoBooking =>
      'Air Monitor не бронює і не приймає оплату: результати відкривають сайт самого продавця.';

  @override
  String get sourcesTitle => 'Джерела цін';

  @override
  String get sourcesNoneLive =>
      'Жодне реальне джерело цін ще не підключене. Живий пошук і моніторинг недоступні, доки не додано дозволене джерело.';

  @override
  String sourcesLiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Підключено $count реальних джерел',
      many: 'Підключено $count реальних джерел',
      few: 'Підключено $count реальні джерела',
      one: 'Підключено $count реальне джерело',
    );
    return '$_temp0';
  }

  @override
  String get demoBanner => 'DEMO-збірка: синтетичні дані, не реальні ціни';

  @override
  String get freshnessExplainer =>
      'Біля кожної ціни видно, коли її перевірено. Невдала перевірка не робить стару ціну актуальною.';

  @override
  String get betaLabel => 'Бета';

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
}
