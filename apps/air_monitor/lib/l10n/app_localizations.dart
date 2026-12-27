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

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navWatches.
  ///
  /// In en, this message translates to:
  /// **'Watches'**
  String get navWatches;

  /// No description provided for @navAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get navAlerts;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @demoBanner.
  ///
  /// In en, this message translates to:
  /// **'DEMO build: synthetic data, not real prices'**
  String get demoBanner;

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

  /// No description provided for @storageReset.
  ///
  /// In en, this message translates to:
  /// **'Start with empty data'**
  String get storageReset;

  /// No description provided for @storageResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'The old file and its key are kept next to the new one as a backup. Continue?'**
  String get storageResetConfirm;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Watch airfare prices'**
  String get welcomeTitle;

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'Air Monitor checks prices every day and tells you when they drop.'**
  String get welcomeTagline;

  /// No description provided for @welcomePoint1.
  ///
  /// In en, this message translates to:
  /// **'Prices are real: the current one from Google Flights and those people found on Aviasales. Each one shows when it was checked.'**
  String get welcomePoint1;

  /// No description provided for @welcomePoint2.
  ///
  /// In en, this message translates to:
  /// **'We sell nothing. You buy on the airline\'s or seller\'s site, which shows the final price.'**
  String get welcomePoint2;

  /// No description provided for @welcomePoint3.
  ///
  /// In en, this message translates to:
  /// **'Your watches and history are stored on your device, encrypted.'**
  String get welcomePoint3;

  /// No description provided for @welcomeStart.
  ///
  /// In en, this message translates to:
  /// **'Start searching'**
  String get welcomeStart;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @choosePlace.
  ///
  /// In en, this message translates to:
  /// **'City or airport'**
  String get choosePlace;

  /// No description provided for @searchPlaceHint.
  ///
  /// In en, this message translates to:
  /// **'City, country or code, e.g. KRK'**
  String get searchPlaceHint;

  /// No description provided for @noPlacesFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found. Check the name or enter the airport code.'**
  String get noPlacesFound;

  /// No description provided for @noFlightsUkraine.
  ///
  /// In en, this message translates to:
  /// **'No civil flights at present'**
  String get noFlightsUkraine;

  /// No description provided for @swapPlaces.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get swapPlaces;

  /// No description provided for @oneWay.
  ///
  /// In en, this message translates to:
  /// **'One way'**
  String get oneWay;

  /// No description provided for @roundTrip.
  ///
  /// In en, this message translates to:
  /// **'Round trip'**
  String get roundTrip;

  /// No description provided for @departDate.
  ///
  /// In en, this message translates to:
  /// **'Departure'**
  String get departDate;

  /// No description provided for @returnDate.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get returnDate;

  /// No description provided for @chooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get chooseDate;

  /// No description provided for @flexibility.
  ///
  /// In en, this message translates to:
  /// **'Date flexibility'**
  String get flexibility;

  /// No description provided for @flexExact.
  ///
  /// In en, this message translates to:
  /// **'Exact'**
  String get flexExact;

  /// No description provided for @flexDays.
  ///
  /// In en, this message translates to:
  /// **'±{days}'**
  String flexDays(int days);

  /// No description provided for @passengers.
  ///
  /// In en, this message translates to:
  /// **'Passengers'**
  String get passengers;

  /// No description provided for @adults.
  ///
  /// In en, this message translates to:
  /// **'Adults'**
  String get adults;

  /// No description provided for @adultsHint.
  ///
  /// In en, this message translates to:
  /// **'18 and over'**
  String get adultsHint;

  /// No description provided for @children.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get children;

  /// No description provided for @childrenHint.
  ///
  /// In en, this message translates to:
  /// **'age on the travel date'**
  String get childrenHint;

  /// No description provided for @childAge.
  ///
  /// In en, this message translates to:
  /// **'Age of child {number}'**
  String childAge(int number);

  /// No description provided for @ageYears.
  ///
  /// In en, this message translates to:
  /// **'{years, plural, =0{under 1} =1{1 year} other{{years} years}}'**
  String ageYears(int years);

  /// No description provided for @passengerCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 passenger} other{{count} passengers}}'**
  String passengerCount(int count);

  /// No description provided for @cabin.
  ///
  /// In en, this message translates to:
  /// **'Cabin'**
  String get cabin;

  /// No description provided for @cabinEconomy.
  ///
  /// In en, this message translates to:
  /// **'Economy'**
  String get cabinEconomy;

  /// No description provided for @cabinPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium economy'**
  String get cabinPremium;

  /// No description provided for @cabinBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get cabinBusiness;

  /// No description provided for @cabinFirst.
  ///
  /// In en, this message translates to:
  /// **'First'**
  String get cabinFirst;

  /// No description provided for @searchAction.
  ///
  /// In en, this message translates to:
  /// **'Search flights'**
  String get searchAction;

  /// No description provided for @watchAction.
  ///
  /// In en, this message translates to:
  /// **'Watch this price'**
  String get watchAction;

  /// No description provided for @searchEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Where to?'**
  String get searchEmptyTitle;

  /// No description provided for @searchEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a route and dates. We show the price right now, finds from the last 7 days and where to buy.'**
  String get searchEmptyBody;

  /// No description provided for @searchProgress.
  ///
  /// In en, this message translates to:
  /// **'Checking dates: {done} of {total}'**
  String searchProgress(int done, int total);

  /// No description provided for @resultsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No options} =1{1 option} other{{count} options}}'**
  String resultsCount(int count);

  /// No description provided for @noResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No recent prices for these dates'**
  String get noResultsTitle;

  /// No description provided for @noResultsBody.
  ///
  /// In en, this message translates to:
  /// **'This does not mean there are no flights, only that nobody searched for them lately. Check on the site, or create a watch and the app will look for a price every day.'**
  String get noResultsBody;

  /// No description provided for @openAviasales.
  ///
  /// In en, this message translates to:
  /// **'Open on Aviasales'**
  String get openAviasales;

  /// No description provided for @openGoogleFlights.
  ///
  /// In en, this message translates to:
  /// **'Open in Google Flights'**
  String get openGoogleFlights;

  /// No description provided for @openAirline.
  ///
  /// In en, this message translates to:
  /// **'{airline} website'**
  String openAirline(String airline);

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @sortPrice.
  ///
  /// In en, this message translates to:
  /// **'Cheapest'**
  String get sortPrice;

  /// No description provided for @sortDate.
  ///
  /// In en, this message translates to:
  /// **'By date'**
  String get sortDate;

  /// No description provided for @directOnly.
  ///
  /// In en, this message translates to:
  /// **'Direct only'**
  String get directOnly;

  /// No description provided for @direct.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get direct;

  /// No description provided for @stops.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stop} other{{count} stops}}'**
  String stops(int count);

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String duration(int hours, int minutes);

  /// No description provided for @foundAgo.
  ///
  /// In en, this message translates to:
  /// **'Found {ago}'**
  String foundAgo(String ago);

  /// No description provided for @foundWithin.
  ///
  /// In en, this message translates to:
  /// **'Found within the last 7 days'**
  String get foundWithin;

  /// No description provided for @enteredAgo.
  ///
  /// In en, this message translates to:
  /// **'Entered {ago}'**
  String enteredAgo(String ago);

  /// No description provided for @agoNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get agoNow;

  /// No description provided for @agoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String agoMinutes(int count);

  /// No description provided for @agoHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String agoHours(int count);

  /// No description provided for @agoDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String agoDays(int count);

  /// No description provided for @staleLabel.
  ///
  /// In en, this message translates to:
  /// **'outdated'**
  String get staleLabel;

  /// No description provided for @groupEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimate for {count, plural, =1{1 passenger} other{{count} passengers}}: the source only gives the price of one ticket'**
  String groupEstimate(int count);

  /// No description provided for @perPassenger.
  ///
  /// In en, this message translates to:
  /// **'{price} each'**
  String perPassenger(String price);

  /// No description provided for @approxConverted.
  ///
  /// In en, this message translates to:
  /// **'≈ {price} at the NBU rate for {date}'**
  String approxConverted(String date, String price);

  /// No description provided for @priceDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'These prices were found by other travellers. The seller\'s site shows the current one.'**
  String get priceDisclaimer;

  /// No description provided for @issueSamePlace.
  ///
  /// In en, this message translates to:
  /// **'Choose two different places'**
  String get issueSamePlace;

  /// No description provided for @issuePast.
  ///
  /// In en, this message translates to:
  /// **'This date has passed'**
  String get issuePast;

  /// No description provided for @issueTooFar.
  ///
  /// In en, this message translates to:
  /// **'Choose a date within a year'**
  String get issueTooFar;

  /// No description provided for @issueReturnMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose a return date'**
  String get issueReturnMissing;

  /// No description provided for @issueReturnBefore.
  ///
  /// In en, this message translates to:
  /// **'The return must not be before departure'**
  String get issueReturnBefore;

  /// No description provided for @issueTooManyDates.
  ///
  /// In en, this message translates to:
  /// **'Too many date combinations (over 31). Reduce the flexibility.'**
  String get issueTooManyDates;

  /// No description provided for @issuePassengers.
  ///
  /// In en, this message translates to:
  /// **'Up to 5 passengers, and no more infants than adults'**
  String get issuePassengers;

  /// No description provided for @issueChoosePlaces.
  ///
  /// In en, this message translates to:
  /// **'Choose where you fly from and to'**
  String get issueChoosePlaces;

  /// No description provided for @issueChooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a departure date'**
  String get issueChooseDate;

  /// No description provided for @throttled.
  ///
  /// In en, this message translates to:
  /// **'Too many searches in a row. Try again in {seconds} s.'**
  String throttled(int seconds);

  /// No description provided for @errorOffline.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the price source. Check your connection.'**
  String get errorOffline;

  /// No description provided for @errorSourceBusy.
  ///
  /// In en, this message translates to:
  /// **'The price source asks us to wait. Try again a little later.'**
  String get errorSourceBusy;

  /// No description provided for @errorSourceOff.
  ///
  /// In en, this message translates to:
  /// **'The price source is not set up yet. You can track manually: open the seller\'s site and enter the price.'**
  String get errorSourceOff;

  /// No description provided for @errorCabin.
  ///
  /// In en, this message translates to:
  /// **'There is no automatic source for this cabin. You can enter prices by hand.'**
  String get errorCabin;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Could not get prices. Try again.'**
  String get errorGeneric;

  /// No description provided for @watchesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No watches yet'**
  String get watchesEmptyTitle;

  /// No description provided for @watchesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Find a route and choose \"Watch this price\". We will check it every day.'**
  String get watchesEmptyBody;

  /// No description provided for @watchesLimit.
  ///
  /// In en, this message translates to:
  /// **'{active} of {max} active'**
  String watchesLimit(int active, int max);

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statusPaused;

  /// No description provided for @statusExpired.
  ///
  /// In en, this message translates to:
  /// **'Dates passed'**
  String get statusExpired;

  /// No description provided for @statusError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get statusError;

  /// No description provided for @lastCheck.
  ///
  /// In en, this message translates to:
  /// **'Checked {ago}'**
  String lastCheck(String ago);

  /// No description provided for @neverChecked.
  ///
  /// In en, this message translates to:
  /// **'Not checked yet'**
  String get neverChecked;

  /// No description provided for @lastCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'The last check failed'**
  String get lastCheckFailed;

  /// No description provided for @noPriceYet.
  ///
  /// In en, this message translates to:
  /// **'No price yet'**
  String get noPriceYet;

  /// No description provided for @checkNow.
  ///
  /// In en, this message translates to:
  /// **'Check now'**
  String get checkNow;

  /// No description provided for @checking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get checking;

  /// No description provided for @checkTooSoon.
  ///
  /// In en, this message translates to:
  /// **'Checked just now. Try again in 15 minutes.'**
  String get checkTooSoon;

  /// No description provided for @checkDone.
  ///
  /// In en, this message translates to:
  /// **'Done: prices updated'**
  String get checkDone;

  /// No description provided for @checkNoData.
  ///
  /// In en, this message translates to:
  /// **'No new prices found'**
  String get checkNoData;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @deleteWatch.
  ///
  /// In en, this message translates to:
  /// **'Delete watch'**
  String get deleteWatch;

  /// No description provided for @deleteWatchConfirm.
  ///
  /// In en, this message translates to:
  /// **'The watch and its price history will be deleted for good.'**
  String get deleteWatchConfirm;

  /// No description provided for @watchCreated.
  ///
  /// In en, this message translates to:
  /// **'Watching {route}'**
  String watchCreated(String route);

  /// No description provided for @watchLimitReached.
  ///
  /// In en, this message translates to:
  /// **'You can have up to 5 active watches. Pause or delete one.'**
  String get watchLimitReached;

  /// No description provided for @watchSettings.
  ///
  /// In en, this message translates to:
  /// **'When to alert'**
  String get watchSettings;

  /// No description provided for @maxPrice.
  ///
  /// In en, this message translates to:
  /// **'Urgent alert at or below'**
  String get maxPrice;

  /// No description provided for @maxPriceHint.
  ///
  /// In en, this message translates to:
  /// **'Total for all passengers. Leave empty to turn off.'**
  String get maxPriceHint;

  /// No description provided for @maxPriceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount such as 4500 or 120.50'**
  String get maxPriceInvalid;

  /// No description provided for @dropThreshold.
  ///
  /// In en, this message translates to:
  /// **'Regular alert when the price drops by'**
  String get dropThreshold;

  /// No description provided for @percent.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String percent(String value);

  /// No description provided for @alternativeDates.
  ///
  /// In en, this message translates to:
  /// **'Suggest cheaper dates ±1 day'**
  String get alternativeDates;

  /// No description provided for @alternativeDatesHint.
  ///
  /// In en, this message translates to:
  /// **'Round trips with a max price only'**
  String get alternativeDatesHint;

  /// No description provided for @priceHistory.
  ///
  /// In en, this message translates to:
  /// **'Price history'**
  String get priceHistory;

  /// No description provided for @historyKept.
  ///
  /// In en, this message translates to:
  /// **'Kept for 15 days. You can pin up to 3 entries.'**
  String get historyKept;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'History appears after the first check'**
  String get historyEmpty;

  /// No description provided for @lowest.
  ///
  /// In en, this message translates to:
  /// **'Lowest'**
  String get lowest;

  /// No description provided for @latest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get latest;

  /// No description provided for @yourLimit.
  ///
  /// In en, this message translates to:
  /// **'Your limit {price}'**
  String yourLimit(String price);

  /// No description provided for @pin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pin;

  /// No description provided for @unpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpin;

  /// No description provided for @pinLimit.
  ///
  /// In en, this message translates to:
  /// **'3 entries are pinned already. Unpin one.'**
  String get pinLimit;

  /// No description provided for @addManualPrice.
  ///
  /// In en, this message translates to:
  /// **'Enter a price'**
  String get addManualPrice;

  /// No description provided for @manualPriceTitle.
  ///
  /// In en, this message translates to:
  /// **'What price did you see?'**
  String get manualPriceTitle;

  /// No description provided for @manualPriceHint.
  ///
  /// In en, this message translates to:
  /// **'Total for all passengers on the seller\'s site'**
  String get manualPriceHint;

  /// No description provided for @manualSeller.
  ///
  /// In en, this message translates to:
  /// **'Where you saw it'**
  String get manualSeller;

  /// No description provided for @manualDates.
  ///
  /// In en, this message translates to:
  /// **'For which dates'**
  String get manualDates;

  /// No description provided for @manualAdded.
  ///
  /// In en, this message translates to:
  /// **'Price added to history'**
  String get manualAdded;

  /// No description provided for @dropPercent.
  ///
  /// In en, this message translates to:
  /// **'−{value}%'**
  String dropPercent(String value);

  /// No description provided for @risePercent.
  ///
  /// In en, this message translates to:
  /// **'+{value}%'**
  String risePercent(String value);

  /// No description provided for @alertsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No alerts yet'**
  String get alertsEmptyTitle;

  /// No description provided for @alertsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Price drops and urgent alerts will show up here.'**
  String get alertsEmptyBody;

  /// No description provided for @alertUrgent.
  ///
  /// In en, this message translates to:
  /// **'Price within your limit'**
  String get alertUrgent;

  /// No description provided for @alertDrop.
  ///
  /// In en, this message translates to:
  /// **'Price dropped'**
  String get alertDrop;

  /// No description provided for @alertAlternative.
  ///
  /// In en, this message translates to:
  /// **'Cheaper a day earlier or later'**
  String get alertAlternative;

  /// No description provided for @notifyUrgentTitle.
  ///
  /// In en, this message translates to:
  /// **'{route}: {price}, within your limit'**
  String notifyUrgentTitle(String price, String route);

  /// No description provided for @notifyDropTitle.
  ///
  /// In en, this message translates to:
  /// **'{route}: price dropped to {price}'**
  String notifyDropTitle(String price, String route);

  /// No description provided for @notifyAlternativeTitle.
  ///
  /// In en, this message translates to:
  /// **'{route}: {price} on other dates'**
  String notifyAlternativeTitle(String price, String route);

  /// No description provided for @notifyBody.
  ///
  /// In en, this message translates to:
  /// **'{dates}. {found}. The price may have changed, check the site.'**
  String notifyBody(String dates, String found);

  /// No description provided for @notifyWas.
  ///
  /// In en, this message translates to:
  /// **'Was {price}.'**
  String notifyWas(String price);

  /// No description provided for @notifyMore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more date fits.} other{{count} more dates fit.}}'**
  String notifyMore(int count);

  /// No description provided for @deliverySent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get deliverySent;

  /// No description provided for @deliveryPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get deliveryPending;

  /// No description provided for @deliveryFailed.
  ///
  /// In en, this message translates to:
  /// **'Not delivered'**
  String get deliveryFailed;

  /// No description provided for @channelSystem.
  ///
  /// In en, this message translates to:
  /// **'Device notifications'**
  String get channelSystem;

  /// No description provided for @channelSystemHint.
  ///
  /// In en, this message translates to:
  /// **'Work while the app is running (on Windows it can sit in the tray)'**
  String get channelSystemHint;

  /// No description provided for @channelTelegram.
  ///
  /// In en, this message translates to:
  /// **'Telegram'**
  String get channelTelegram;

  /// No description provided for @channelEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get channelEmail;

  /// No description provided for @channelEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Not available in the free version: sending mail needs an own domain'**
  String get channelEmailHint;

  /// No description provided for @telegramSoon.
  ///
  /// In en, this message translates to:
  /// **'Sign in to connect'**
  String get telegramSoon;

  /// No description provided for @telegramConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get telegramConnect;

  /// No description provided for @telegramDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get telegramDisconnect;

  /// No description provided for @telegramConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get telegramConnected;

  /// No description provided for @telegramStep1.
  ///
  /// In en, this message translates to:
  /// **'Open the bot and press Start. It sends a 6-digit code.'**
  String get telegramStep1;

  /// No description provided for @telegramOpenBot.
  ///
  /// In en, this message translates to:
  /// **'Open the bot'**
  String get telegramOpenBot;

  /// No description provided for @telegramCode.
  ///
  /// In en, this message translates to:
  /// **'Code from Telegram'**
  String get telegramCode;

  /// No description provided for @telegramConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get telegramConfirm;

  /// No description provided for @telegramWrongCode.
  ///
  /// In en, this message translates to:
  /// **'Wrong code. Attempts left: {count}'**
  String telegramWrongCode(int count);

  /// No description provided for @telegramExpired.
  ///
  /// In en, this message translates to:
  /// **'The code is no longer valid. Start again.'**
  String get telegramExpired;

  /// No description provided for @testNotification.
  ///
  /// In en, this message translates to:
  /// **'Send a test notification'**
  String get testNotification;

  /// No description provided for @testNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Notifications work. This is how a price alert will look.'**
  String get testNotificationBody;

  /// No description provided for @testSent.
  ///
  /// In en, this message translates to:
  /// **'Test notification sent'**
  String get testSent;

  /// No description provided for @notificationsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications in the system settings'**
  String get notificationsBlocked;

  /// No description provided for @quietHours.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get quietHours;

  /// No description provided for @quietOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get quietOff;

  /// No description provided for @quietRange.
  ///
  /// In en, this message translates to:
  /// **'{from}–{to}'**
  String quietRange(String from, String to);

  /// No description provided for @quietHint.
  ///
  /// In en, this message translates to:
  /// **'Alerts wait until quiet hours end'**
  String get quietHint;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageUk.
  ///
  /// In en, this message translates to:
  /// **'Українська'**
  String get languageUk;

  /// No description provided for @languageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @market.
  ///
  /// In en, this message translates to:
  /// **'Country of purchase'**
  String get market;

  /// No description provided for @monitorTitle.
  ///
  /// In en, this message translates to:
  /// **'Price checks'**
  String get monitorTitle;

  /// No description provided for @monitorActive.
  ///
  /// In en, this message translates to:
  /// **'Daily checks are on'**
  String get monitorActive;

  /// No description provided for @monitorLast.
  ///
  /// In en, this message translates to:
  /// **'Last check: {ago}'**
  String monitorLast(String ago);

  /// No description provided for @monitorNever.
  ///
  /// In en, this message translates to:
  /// **'No checks yet'**
  String get monitorNever;

  /// No description provided for @monitorWindowsHint.
  ///
  /// In en, this message translates to:
  /// **'While the PC is on and the app runs in the background'**
  String get monitorWindowsHint;

  /// No description provided for @monitorAndroidHint.
  ///
  /// In en, this message translates to:
  /// **'Android picks the time and may delay checks to save battery'**
  String get monitorAndroidHint;

  /// No description provided for @runInTray.
  ///
  /// In en, this message translates to:
  /// **'Keep running after the window is closed'**
  String get runInTray;

  /// No description provided for @launchAtStartup.
  ///
  /// In en, this message translates to:
  /// **'Start with Windows'**
  String get launchAtStartup;

  /// No description provided for @sourcesTitle.
  ///
  /// In en, this message translates to:
  /// **'Price sources'**
  String get sourcesTitle;

  /// No description provided for @sourceAviasales.
  ///
  /// In en, this message translates to:
  /// **'Aviasales: prices found by its users in the last 7 days'**
  String get sourceAviasales;

  /// No description provided for @sourceOk.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get sourceOk;

  /// No description provided for @sourceIdle.
  ///
  /// In en, this message translates to:
  /// **'Not used yet'**
  String get sourceIdle;

  /// No description provided for @sourcePaused.
  ///
  /// In en, this message translates to:
  /// **'Paused after errors'**
  String get sourcePaused;

  /// No description provided for @sourceProblem.
  ///
  /// In en, this message translates to:
  /// **'Has errors'**
  String get sourceProblem;

  /// No description provided for @sourceNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get sourceNotConfigured;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @accountGuest.
  ///
  /// In en, this message translates to:
  /// **'You are in guest mode. Watches and history stay on this device; for prices, Google and our server receive only the search itself.'**
  String get accountGuest;

  /// No description provided for @accountSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String accountSignedIn(String email);

  /// No description provided for @signInGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInGoogle;

  /// No description provided for @signInEmail.
  ///
  /// In en, this message translates to:
  /// **'Sign in with email'**
  String get signInEmail;

  /// No description provided for @signUpEmail.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUpEmail;

  /// No description provided for @agoUnknown.
  ///
  /// In en, this message translates to:
  /// **'at an unknown time'**
  String get agoUnknown;

  /// No description provided for @signOutBody.
  ///
  /// In en, this message translates to:
  /// **'Watches and history of this account are also stored on this device. If others use it, delete them here; they stay in the cloud and come back when you sign in again.'**
  String get signOutBody;

  /// No description provided for @signOutUnsynced.
  ///
  /// In en, this message translates to:
  /// **'Some changes have not reached the cloud yet. If you delete the copy here, they will be lost.'**
  String get signOutUnsynced;

  /// No description provided for @signOutKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep the copy'**
  String get signOutKeep;

  /// No description provided for @signOutDelete.
  ///
  /// In en, this message translates to:
  /// **'Sign out and delete'**
  String get signOutDelete;

  /// No description provided for @priceAsOf.
  ///
  /// In en, this message translates to:
  /// **'Price as of {time}'**
  String priceAsOf(String time);

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 10 characters'**
  String get passwordHint;

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in. Check your details and try again.'**
  String get signInFailed;

  /// No description provided for @signInCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sign-in cancelled'**
  String get signInCancelled;

  /// No description provided for @confirmEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox, confirm the address, then sign in.'**
  String get confirmEmailSent;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid address'**
  String get invalidEmail;

  /// No description provided for @moveGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Move watches to your account?'**
  String get moveGuestTitle;

  /// No description provided for @moveGuestBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 watch} other{{count} watches}} from this device will sync with your other devices.'**
  String moveGuestBody(int count);

  /// No description provided for @moveGuestYes.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get moveGuestYes;

  /// No description provided for @moveGuestNo.
  ///
  /// In en, this message translates to:
  /// **'Keep here'**
  String get moveGuestNo;

  /// No description provided for @syncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncTitle;

  /// No description provided for @syncOk.
  ///
  /// In en, this message translates to:
  /// **'Synced {ago}'**
  String syncOk(String ago);

  /// No description provided for @syncNever.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get syncNever;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'The cloud is unreachable. Data on this device is safe.'**
  String get syncFailed;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Your account, watches and history will be deleted from the cloud and this device. This cannot be undone.'**
  String get deleteAccountConfirm;

  /// No description provided for @dataTitle.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get dataTitle;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get exportData;

  /// No description provided for @exportDone.
  ///
  /// In en, this message translates to:
  /// **'Saved: {path}'**
  String exportDone(String path);

  /// No description provided for @exportHint.
  ///
  /// In en, this message translates to:
  /// **'An unencrypted JSON file with your watches and history'**
  String get exportHint;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the file'**
  String get exportFailed;

  /// No description provided for @clearData.
  ///
  /// In en, this message translates to:
  /// **'Delete all data on this device'**
  String get clearData;

  /// No description provided for @clearDataConfirm.
  ///
  /// In en, this message translates to:
  /// **'All watches, history and alerts on this device will be deleted, also those of accounts used here before. Copies in the cloud stay.'**
  String get clearDataConfirm;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'Air Monitor only shows prices and opens sellers\' sites. You buy and pay there.'**
  String get aboutBody;

  /// No description provided for @aboutData.
  ///
  /// In en, this message translates to:
  /// **'Airports: OurAirports (public domain) and Wikidata (CC0). Exchange rates: National Bank of Ukraine, bank.gov.ua.'**
  String get aboutData;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @privacyBody.
  ///
  /// In en, this message translates to:
  /// **'On this device: routes, dates, number and ages of passengers, prices. The database is encrypted. We never collect names, passports or payment data.\n\nTo show the current price, the app opens Google Flights on your device: Google receives the route, dates, number of passengers and your IP address. You can switch this off in Settings.\n\nSearches send only airport codes, the travel month and currency to our server (Cloudflare), which asks Aviasales (Travelpayouts) without passing on anything about you. To limit abuse, the server keeps an anonymised fingerprint of the IP address for up to 2 days. Exchange rates come from the National Bank of Ukraine, which sees your IP address.\n\nIf you sign in, your email, watches and 15 days of history are copied to the cloud (Supabase, EU). Prices you pinned stay until you unpin them, and up to 60 days more so that your other devices learn of it. You can delete everything in Settings.\n\nIf you connect Telegram, we store your chat number, and the text of an alert waits in the cloud until it is sent. Disconnecting in Settings or sending /stop to the bot removes both.'**
  String get privacyBody;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get licenses;

  /// No description provided for @linkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the site'**
  String get linkFailed;

  /// No description provided for @trayShow.
  ///
  /// In en, this message translates to:
  /// **'Open Air Monitor'**
  String get trayShow;

  /// No description provided for @trayCheck.
  ///
  /// In en, this message translates to:
  /// **'Check prices'**
  String get trayCheck;

  /// No description provided for @trayExit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get trayExit;

  /// No description provided for @soldBy.
  ///
  /// In en, this message translates to:
  /// **'sold by {seller}'**
  String soldBy(String seller);

  /// No description provided for @splitTicket.
  ///
  /// In en, this message translates to:
  /// **'Two separate tickets'**
  String get splitTicket;

  /// No description provided for @splitTicketNote.
  ///
  /// In en, this message translates to:
  /// **'The sum of two one-way tickets. They are bought separately, so a change to one flight does not affect the other.'**
  String get splitTicketNote;

  /// No description provided for @allAirports.
  ///
  /// In en, this message translates to:
  /// **'All airports: {codes}'**
  String allAirports(String codes);

  /// No description provided for @olderPrices.
  ///
  /// In en, this message translates to:
  /// **'Found over 2 days ago, the price may have changed'**
  String get olderPrices;

  /// No description provided for @liveNow.
  ///
  /// In en, this message translates to:
  /// **'Price now on Google Flights'**
  String get liveNow;

  /// No description provided for @liveChecking.
  ///
  /// In en, this message translates to:
  /// **'Getting the current price…'**
  String get liveChecking;

  /// No description provided for @liveSource.
  ///
  /// In en, this message translates to:
  /// **'Checked {ago}'**
  String liveSource(String ago);

  /// No description provided for @liveCheck.
  ///
  /// In en, this message translates to:
  /// **'Check now'**
  String get liveCheck;

  /// No description provided for @liveNone.
  ///
  /// In en, this message translates to:
  /// **'Google Flights shows no flights on these dates.'**
  String get liveNone;

  /// No description provided for @liveGroupTotal.
  ///
  /// In en, this message translates to:
  /// **'Total for {count, plural, one{{count} passenger} other{{count} passengers}}'**
  String liveGroupTotal(int count);

  /// No description provided for @liveReturnOpen.
  ///
  /// In en, this message translates to:
  /// **'Round trip. You choose the return flight on the site.'**
  String get liveReturnOpen;

  /// No description provided for @liveMore.
  ///
  /// In en, this message translates to:
  /// **'Show {count} more'**
  String liveMore(int count);

  /// No description provided for @liveSame.
  ///
  /// In en, this message translates to:
  /// **'Price confirmed: {price}'**
  String liveSame(String price);

  /// No description provided for @liveChanged.
  ///
  /// In en, this message translates to:
  /// **'This flight now costs {price}'**
  String liveChanged(String price);

  /// No description provided for @liveOther.
  ///
  /// In en, this message translates to:
  /// **'This flight is not available now. Cheapest: {price}, {airline}, {time}'**
  String liveOther(String price, String airline, String time);

  /// No description provided for @liveConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Google asks about cookies'**
  String get liveConsentTitle;

  /// No description provided for @liveConsentBody.
  ///
  /// In en, this message translates to:
  /// **'Answer once on Google\'s page and current prices will appear here.'**
  String get liveConsentBody;

  /// No description provided for @liveConsentAction.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get liveConsentAction;

  /// No description provided for @livePaused.
  ///
  /// In en, this message translates to:
  /// **'Google asked us to pause. Current prices return within a day.'**
  String get livePaused;

  /// No description provided for @liveDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'Today\'s limit of live checks is used up.'**
  String get liveDailyLimit;

  /// No description provided for @liveOffline.
  ///
  /// In en, this message translates to:
  /// **'Could not open Google Flights. Check your internet connection.'**
  String get liveOffline;

  /// No description provided for @liveUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Could not read the price. Open Google Flights to see it.'**
  String get liveUnreadable;

  /// No description provided for @liveUnsupported.
  ///
  /// In en, this message translates to:
  /// **'No current price for a group like this.'**
  String get liveUnsupported;

  /// No description provided for @liveOffNotice.
  ///
  /// In en, this message translates to:
  /// **'Current prices are switched off in settings.'**
  String get liveOffNotice;

  /// No description provided for @foundEarlier.
  ///
  /// In en, this message translates to:
  /// **'Found earlier on Aviasales'**
  String get foundEarlier;

  /// No description provided for @sourceGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google Flights: prices at this moment'**
  String get sourceGoogle;

  /// No description provided for @sourceGoogleHint.
  ///
  /// In en, this message translates to:
  /// **'The app opens the Google Flights page on your device. Google receives the route, dates, number of passengers and your IP address.'**
  String get sourceGoogleHint;

  /// No description provided for @checkDoneLive.
  ///
  /// In en, this message translates to:
  /// **'Done: this is the current price'**
  String get checkDoneLive;

  /// No description provided for @watchFlight.
  ///
  /// In en, this message translates to:
  /// **'Watch this flight'**
  String get watchFlight;

  /// No description provided for @flightMissing.
  ///
  /// In en, this message translates to:
  /// **'Google Flights does not list this flight now. We will check again later.'**
  String get flightMissing;

  /// No description provided for @liveNoPrices.
  ///
  /// In en, this message translates to:
  /// **'There are flights, but Google Flights shows no prices for them. Try the site.'**
  String get liveNoPrices;

  /// No description provided for @liveNoDirect.
  ///
  /// In en, this message translates to:
  /// **'No direct flights on these dates.'**
  String get liveNoDirect;

  /// No description provided for @liveShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get liveShowAll;

  /// No description provided for @liveEarlier.
  ///
  /// In en, this message translates to:
  /// **'Google Flights, checked {ago}'**
  String liveEarlier(String ago);

  /// No description provided for @liveRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get liveRefresh;

  /// No description provided for @liveBest.
  ///
  /// In en, this message translates to:
  /// **'Cheapest now: {price}, {airline}, {time}'**
  String liveBest(String price, String airline, String time);

  /// No description provided for @liveBestRound.
  ///
  /// In en, this message translates to:
  /// **'Cheapest round trip on one ticket: {price}, {airline}, {time}'**
  String liveBestRound(String price, String airline, String time);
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
