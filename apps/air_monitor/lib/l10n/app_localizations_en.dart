// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Air Monitor';

  @override
  String get welcomeTagline =>
      'Watch real airfare prices and get notified when they drop.';

  @override
  String get welcomeRealPricesOnly =>
      'We show only actual prices from sources whose terms allow automated checks. Prices can change on the seller\'s site.';

  @override
  String get welcomeNoBooking =>
      'Air Monitor never books or takes payment: results open the seller\'s own website.';

  @override
  String get sourcesTitle => 'Price sources';

  @override
  String get sourcesNoneLive =>
      'No real price source is connected yet. Live search and monitoring are unavailable until an allowed source is added.';

  @override
  String sourcesLiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count real sources connected',
      one: '1 real source connected',
    );
    return '$_temp0';
  }

  @override
  String get demoBanner => 'DEMO build: synthetic data, not real prices';

  @override
  String get freshnessExplainer =>
      'Every price shows when it was checked. A failed check never makes an old price look current.';

  @override
  String get betaLabel => 'Beta';

  @override
  String get storageTitle => 'Local data';

  @override
  String get storageKeyMissing =>
      'The encryption key for local data was not found, so saved watches cannot be read. Nothing has been deleted.';

  @override
  String get storageCannotOpen =>
      'Local data could not be opened securely. Nothing has been deleted.';

  @override
  String get storageUnavailable =>
      'Local storage is unavailable right now. Nothing has been deleted.';
}
