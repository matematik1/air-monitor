import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_uk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('uk'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Air Monitor'**
  String get appTitle;

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'Watch real airfare prices and get notified when they drop.'**
  String get welcomeTagline;

  /// No description provided for @welcomeRealPricesOnly.
  ///
  /// In en, this message translates to:
  /// **'We show only actual prices from sources whose terms allow automated checks. Prices can change on the seller\'s site.'**
  String get welcomeRealPricesOnly;

  /// No description provided for @welcomeNoBooking.
  ///
  /// In en, this message translates to:
  /// **'Air Monitor never books or takes payment: results open the seller\'s own website.'**
  String get welcomeNoBooking;

  /// No description provided for @sourcesTitle.
  ///
  /// In en, this message translates to:
  /// **'Price sources'**
  String get sourcesTitle;

  /// No description provided for @sourcesNoneLive.
  ///
  /// In en, this message translates to:
  /// **'No real price source is connected yet. Live search and monitoring are unavailable until an allowed source is added.'**
  String get sourcesNoneLive;

  /// No description provided for @sourcesLiveCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 real source connected} other{{count} real sources connected}}'**
  String sourcesLiveCount(int count);

  /// No description provided for @demoBanner.
  ///
  /// In en, this message translates to:
  /// **'DEMO build: synthetic data, not real prices'**
  String get demoBanner;

  /// No description provided for @freshnessExplainer.
  ///
  /// In en, this message translates to:
  /// **'Every price shows when it was checked. A failed check never makes an old price look current.'**
  String get freshnessExplainer;

  /// No description provided for @betaLabel.
  ///
  /// In en, this message translates to:
  /// **'Beta'**
  String get betaLabel;

  /// No description provided for @storageTitle.
  ///
  /// In en, this message translates to:
  /// **'Local data'**
  String get storageTitle;

  /// No description provided for @storageKeyMissing.
  ///
  /// In en, this message translates to:
  /// **'The encryption key for local data was not found, so saved watches cannot be read. Nothing has been deleted.'**
  String get storageKeyMissing;

  /// No description provided for @storageCannotOpen.
  ///
  /// In en, this message translates to:
  /// **'Local data could not be opened securely. Nothing has been deleted.'**
  String get storageCannotOpen;

  /// No description provided for @storageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Local storage is unavailable right now. Nothing has been deleted.'**
  String get storageUnavailable;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'uk'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
