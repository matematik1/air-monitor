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
  String get navSearch => 'Search';

  @override
  String get navWatches => 'Watches';

  @override
  String get navAlerts => 'Alerts';

  @override
  String get navSettings => 'Settings';

  @override
  String get demoBanner => 'DEMO build: synthetic data, not real prices';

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

  @override
  String get storageReset => 'Start with empty data';

  @override
  String get storageResetConfirm =>
      'The old file and its key are kept next to the new one as a backup. Continue?';

  @override
  String get retry => 'Try again';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String get delete => 'Delete';

  @override
  String get done => 'Done';

  @override
  String get continueAction => 'Continue';

  @override
  String get welcomeTitle => 'Watch airfare prices';

  @override
  String get welcomeTagline =>
      'Air Monitor checks prices every day and tells you when they drop.';

  @override
  String get welcomePoint1 =>
      'Prices are real: the current one from Google Flights and those people found on Aviasales. Each one shows when it was checked.';

  @override
  String get welcomePoint2 =>
      'We sell nothing. You buy on the airline\'s or seller\'s site, which shows the final price.';

  @override
  String get welcomePoint3 =>
      'Your watches and history are stored on your device, encrypted.';

  @override
  String get welcomeStart => 'Start searching';

  @override
  String get from => 'From';

  @override
  String get to => 'To';

  @override
  String get choosePlace => 'City or airport';

  @override
  String get searchPlaceHint => 'City, country or code, e.g. KRK';

  @override
  String get noPlacesFound =>
      'Nothing found. Check the name or enter the airport code.';

  @override
  String get noFlightsUkraine => 'No civil flights at present';

  @override
  String get swapPlaces => 'Swap';

  @override
  String get oneWay => 'One way';

  @override
  String get roundTrip => 'Round trip';

  @override
  String get departDate => 'Departure';

  @override
  String get returnDate => 'Return';

  @override
  String get chooseDate => 'Choose a date';

  @override
  String get flexibility => 'Date flexibility';

  @override
  String get flexExact => 'Exact';

  @override
  String flexDays(int days) {
    return '±$days';
  }

  @override
  String get passengers => 'Passengers';

  @override
  String get adults => 'Adults';

  @override
  String get adultsHint => '18 and over';

  @override
  String get children => 'Children';

  @override
  String get childrenHint => 'age on the travel date';

  @override
  String childAge(int number) {
    return 'Age of child $number';
  }

  @override
  String ageYears(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years years',
      one: '1 year',
      zero: 'under 1',
    );
    return '$_temp0';
  }

  @override
  String passengerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passengers',
      one: '1 passenger',
    );
    return '$_temp0';
  }

  @override
  String get cabin => 'Cabin';

  @override
  String get cabinEconomy => 'Economy';

  @override
  String get cabinPremium => 'Premium economy';

  @override
  String get cabinBusiness => 'Business';

  @override
  String get cabinFirst => 'First';

  @override
  String get searchAction => 'Search flights';

  @override
  String get watchAction => 'Watch this price';

  @override
  String get searchEmptyTitle => 'Where to?';

  @override
  String get searchEmptyBody =>
      'Choose a route and dates. We show the price right now, finds from the last 7 days and where to buy.';

  @override
  String searchProgress(int done, int total) {
    return 'Checking dates: $done of $total';
  }

  @override
  String resultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count options',
      one: '1 option',
      zero: 'No options',
    );
    return '$_temp0';
  }

  @override
  String get noResultsTitle => 'No recent prices for these dates';

  @override
  String get noResultsBody =>
      'This does not mean there are no flights, only that nobody searched for them lately. Check on the site, or create a watch and the app will look for a price every day.';

  @override
  String get openAviasales => 'Open on Aviasales';

  @override
  String get openGoogleFlights => 'Open in Google Flights';

  @override
  String openAirline(String airline) {
    return '$airline website';
  }

  @override
  String get sortBy => 'Sort by';

  @override
  String get sortPrice => 'Cheapest';

  @override
  String get sortDate => 'By date';

  @override
  String get directOnly => 'Direct only';

  @override
  String get direct => 'Direct';

  @override
  String stops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops',
      one: '1 stop',
    );
    return '$_temp0';
  }

  @override
  String duration(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String foundAgo(String ago) {
    return 'Found $ago';
  }

  @override
  String get foundWithin => 'Found within the last 7 days';

  @override
  String enteredAgo(String ago) {
    return 'Entered $ago';
  }

  @override
  String get agoNow => 'just now';

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get staleLabel => 'outdated';

  @override
  String groupEstimate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passengers',
      one: '1 passenger',
    );
    return 'Estimate for $_temp0: the source only gives the price of one ticket';
  }

  @override
  String perPassenger(String price) {
    return '$price each';
  }

  @override
  String approxConverted(String date, String price) {
    return '≈ $price at the NBU rate for $date';
  }

  @override
  String get priceDisclaimer =>
      'These prices were found by other travellers. The seller\'s site shows the current one.';

  @override
  String get issueSamePlace => 'Choose two different places';

  @override
  String get issuePast => 'This date has passed';

  @override
  String get issueTooFar => 'Choose a date within a year';

  @override
  String get issueReturnMissing => 'Choose a return date';

  @override
  String get issueReturnBefore => 'The return must not be before departure';

  @override
  String get issueTooManyDates =>
      'Too many date combinations (over 31). Reduce the flexibility.';

  @override
  String get issuePassengers =>
      'Up to 5 passengers, and no more infants than adults';

  @override
  String get issueChoosePlaces => 'Choose where you fly from and to';

  @override
  String get issueChooseDate => 'Choose a departure date';

  @override
  String throttled(int seconds) {
    return 'Too many searches in a row. Try again in $seconds s.';
  }

  @override
  String get errorOffline =>
      'Cannot reach the price source. Check your connection.';

  @override
  String get errorSourceBusy =>
      'The price source asks us to wait. Try again a little later.';

  @override
  String get errorSourceOff =>
      'The price source is not set up yet. You can track manually: open the seller\'s site and enter the price.';

  @override
  String get errorCabin =>
      'There is no automatic source for this cabin. You can enter prices by hand.';

  @override
  String get errorGeneric => 'Could not get prices. Try again.';

  @override
  String get watchesEmptyTitle => 'No watches yet';

  @override
  String get watchesEmptyBody =>
      'Find a route and choose \"Watch this price\". We will check it every day.';

  @override
  String watchesLimit(int active, int max) {
    return '$active of $max active';
  }

  @override
  String get statusActive => 'Active';

  @override
  String get statusPaused => 'Paused';

  @override
  String get statusExpired => 'Dates passed';

  @override
  String get statusError => 'Error';

  @override
  String lastCheck(String ago) {
    return 'Checked $ago';
  }

  @override
  String get neverChecked => 'Not checked yet';

  @override
  String get lastCheckFailed => 'The last check failed';

  @override
  String get noPriceYet => 'No price yet';

  @override
  String get checkNow => 'Check now';

  @override
  String get checking => 'Checking…';

  @override
  String get checkTooSoon => 'Checked just now. Try again in 15 minutes.';

  @override
  String get checkDone => 'Done: prices updated';

  @override
  String get checkNoData => 'No new prices found';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get deleteWatch => 'Delete watch';

  @override
  String get deleteWatchConfirm =>
      'The watch and its price history will be deleted for good.';

  @override
  String watchCreated(String route) {
    return 'Watching $route';
  }

  @override
  String get watchLimitReached =>
      'You can have up to 5 active watches. Pause or delete one.';

  @override
  String get watchSettings => 'When to alert';

  @override
  String get maxPrice => 'Urgent alert at or below';

  @override
  String get maxPriceHint =>
      'Total for all passengers. Leave empty to turn off.';

  @override
  String get maxPriceInvalid => 'Enter an amount such as 4500 or 120.50';

  @override
  String get dropThreshold => 'Regular alert when the price drops by';

  @override
  String percent(String value) {
    return '$value%';
  }

  @override
  String get alternativeDates => 'Suggest cheaper dates ±1 day';

  @override
  String get alternativeDatesHint => 'Round trips with a max price only';

  @override
  String get priceHistory => 'Price history';

  @override
  String get historyKept => 'Kept for 15 days. You can pin up to 3 entries.';

  @override
  String get historyEmpty => 'History appears after the first check';

  @override
  String get lowest => 'Lowest';

  @override
  String get latest => 'Latest';

  @override
  String yourLimit(String price) {
    return 'Your limit $price';
  }

  @override
  String get pin => 'Pin';

  @override
  String get unpin => 'Unpin';

  @override
  String get pinLimit => '3 entries are pinned already. Unpin one.';

  @override
  String get addManualPrice => 'Enter a price';

  @override
  String get manualPriceTitle => 'What price did you see?';

  @override
  String get manualPriceHint =>
      'Total for all passengers on the seller\'s site';

  @override
  String get manualSeller => 'Where you saw it';

  @override
  String get manualDates => 'For which dates';

  @override
  String get manualAdded => 'Price added to history';

  @override
  String dropPercent(String value) {
    return '−$value%';
  }

  @override
  String risePercent(String value) {
    return '+$value%';
  }

  @override
  String get alertsEmptyTitle => 'No alerts yet';

  @override
  String get alertsEmptyBody =>
      'Price drops and urgent alerts will show up here.';

  @override
  String get alertUrgent => 'Price within your limit';

  @override
  String get alertDrop => 'Price dropped';

  @override
  String get alertAlternative => 'Cheaper a day earlier or later';

  @override
  String notifyUrgentTitle(String price, String route) {
    return '$route: $price, within your limit';
  }

  @override
  String notifyDropTitle(String price, String route) {
    return '$route: price dropped to $price';
  }

  @override
  String notifyAlternativeTitle(String price, String route) {
    return '$route: $price on other dates';
  }

  @override
  String notifyBody(String dates, String found) {
    return '$dates. $found. The price may have changed, check the site.';
  }

  @override
  String notifyWas(String price) {
    return 'Was $price.';
  }

  @override
  String notifyMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more dates fit.',
      one: '1 more date fits.',
    );
    return '$_temp0';
  }

  @override
  String get deliverySent => 'Sent';

  @override
  String get deliveryPending => 'Pending';

  @override
  String get deliveryFailed => 'Not delivered';

  @override
  String get channelSystem => 'Device notifications';

  @override
  String get channelSystemHint =>
      'Work while the app is running (on Windows it can sit in the tray)';

  @override
  String get channelTelegram => 'Telegram';

  @override
  String get channelEmail => 'Email';

  @override
  String get channelEmailHint =>
      'Not available in the free version: sending mail needs an own domain';

  @override
  String get telegramSoon => 'Sign in to connect';

  @override
  String get telegramConnect => 'Connect';

  @override
  String get telegramDisconnect => 'Disconnect';

  @override
  String get telegramConnected => 'Connected';

  @override
  String get telegramStep1 =>
      'Open the bot and press Start. It sends a 6-digit code.';

  @override
  String get telegramOpenBot => 'Open the bot';

  @override
  String get telegramCode => 'Code from Telegram';

  @override
  String get telegramConfirm => 'Confirm';

  @override
  String telegramWrongCode(int count) {
    return 'Wrong code. Attempts left: $count';
  }

  @override
  String get telegramExpired => 'The code is no longer valid. Start again.';

  @override
  String get testNotification => 'Send a test notification';

  @override
  String get testNotificationBody =>
      'Notifications work. This is how a price alert will look.';

  @override
  String get testSent => 'Test notification sent';

  @override
  String get notificationsBlocked =>
      'Allow notifications in the system settings';

  @override
  String get quietHours => 'Quiet hours';

  @override
  String get quietOff => 'Off';

  @override
  String quietRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get quietHint => 'Alerts wait until quiet hours end';

  @override
  String get language => 'Language';

  @override
  String get languageUk => 'Українська';

  @override
  String get languageEn => 'English';

  @override
  String get currency => 'Currency';

  @override
  String get market => 'Country of purchase';

  @override
  String get monitorTitle => 'Price checks';

  @override
  String get monitorActive => 'Daily checks are on';

  @override
  String monitorLast(String ago) {
    return 'Last check: $ago';
  }

  @override
  String get monitorNever => 'No checks yet';

  @override
  String get monitorWindowsHint =>
      'While the PC is on and the app runs in the background';

  @override
  String get monitorAndroidHint =>
      'Android picks the time and may delay checks to save battery';

  @override
  String get runInTray => 'Keep running after the window is closed';

  @override
  String get launchAtStartup => 'Start with Windows';

  @override
  String get sourcesTitle => 'Price sources';

  @override
  String get sourceAviasales =>
      'Aviasales: prices found by its users in the last 7 days';

  @override
  String get sourceOk => 'Working';

  @override
  String get sourceIdle => 'Not used yet';

  @override
  String get sourcePaused => 'Paused after errors';

  @override
  String get sourceProblem => 'Has errors';

  @override
  String get sourceNotConfigured => 'Not connected';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountGuest =>
      'You are in guest mode. Watches and history stay on this device; for prices, Google and our server receive only the search itself.';

  @override
  String accountSignedIn(String email) {
    return 'Signed in as $email';
  }

  @override
  String get signInGoogle => 'Sign in with Google';

  @override
  String get signInEmail => 'Sign in with email';

  @override
  String get signUpEmail => 'Create account';

  @override
  String get agoUnknown => 'at an unknown time';

  @override
  String get signOutBody =>
      'Watches and history of this account are also stored on this device. If others use it, delete them here; they stay in the cloud and come back when you sign in again.';

  @override
  String get signOutUnsynced =>
      'Some changes have not reached the cloud yet. If you delete the copy here, they will be lost.';

  @override
  String get signOutKeep => 'Keep the copy';

  @override
  String get signOutDelete => 'Sign out and delete';

  @override
  String priceAsOf(String time) {
    return 'Price as of $time';
  }

  @override
  String get signOut => 'Sign out';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get passwordHint => 'At least 10 characters';

  @override
  String get signInFailed =>
      'Could not sign in. Check your details and try again.';

  @override
  String get signInCancelled => 'Sign-in cancelled';

  @override
  String get confirmEmailSent =>
      'Check your inbox, confirm the address, then sign in.';

  @override
  String get invalidEmail => 'Enter a valid address';

  @override
  String get moveGuestTitle => 'Move watches to your account?';

  @override
  String moveGuestBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count watches',
      one: '1 watch',
    );
    return '$_temp0 from this device will sync with your other devices.';
  }

  @override
  String get moveGuestYes => 'Move';

  @override
  String get moveGuestNo => 'Keep here';

  @override
  String get syncTitle => 'Sync';

  @override
  String syncOk(String ago) {
    return 'Synced $ago';
  }

  @override
  String get syncNever => 'Not synced yet';

  @override
  String get syncFailed =>
      'The cloud is unreachable. Data on this device is safe.';

  @override
  String get syncNow => 'Sync now';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountConfirm =>
      'Your account, watches and history will be deleted from the cloud and this device. This cannot be undone.';

  @override
  String get dataTitle => 'Data';

  @override
  String get exportData => 'Export data';

  @override
  String exportDone(String path) {
    return 'Saved: $path';
  }

  @override
  String get exportHint =>
      'An unencrypted JSON file with your watches and history';

  @override
  String get exportFailed => 'Could not save the file';

  @override
  String get clearData => 'Delete all data on this device';

  @override
  String get clearDataConfirm =>
      'All watches, history and alerts on this device will be deleted, also those of accounts used here before. Copies in the cloud stay.';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutBody =>
      'Air Monitor only shows prices and opens sellers\' sites. You buy and pay there.';

  @override
  String get aboutData =>
      'Airports: OurAirports (public domain) and Wikidata (CC0). Exchange rates: National Bank of Ukraine, bank.gov.ua.';

  @override
  String get privacy => 'Privacy';

  @override
  String get privacyBody =>
      'On this device: routes, dates, number and ages of passengers, prices. The database is encrypted. We never collect names, passports or payment data.\n\nTo show the current price, the app opens Google Flights on your device: Google receives the route, dates, number of passengers and your IP address. You can switch this off in Settings.\n\nSearches send only airport codes, the travel month and currency to our server (Cloudflare), which asks Aviasales (Travelpayouts) without passing on anything about you. To limit abuse, the server keeps an anonymised fingerprint of the IP address for up to 2 days. Exchange rates come from the National Bank of Ukraine, which sees your IP address.\n\nIf you sign in, your email, watches and 15 days of history are copied to the cloud (Supabase, EU). Prices you pinned stay until you unpin them, and up to 60 days more so that your other devices learn of it. You can delete everything in Settings.\n\nIf you connect Telegram, we store your chat number, and the text of an alert waits in the cloud until it is sent. Disconnecting in Settings or sending /stop to the bot removes both.';

  @override
  String get licenses => 'Licences';

  @override
  String get linkFailed => 'Could not open the site';

  @override
  String get trayShow => 'Open Air Monitor';

  @override
  String get trayCheck => 'Check prices';

  @override
  String get trayExit => 'Exit';

  @override
  String soldBy(String seller) {
    return 'sold by $seller';
  }

  @override
  String get splitTicket => 'Two separate tickets';

  @override
  String get splitTicketNote =>
      'The sum of two one-way tickets. They are bought separately, so a change to one flight does not affect the other.';

  @override
  String allAirports(String codes) {
    return 'All airports: $codes';
  }

  @override
  String get olderPrices => 'Found over 2 days ago, the price may have changed';

  @override
  String get liveNow => 'Price now on Google Flights';

  @override
  String get liveChecking => 'Getting the current price…';

  @override
  String liveSource(String ago) {
    return 'Checked $ago';
  }

  @override
  String get liveCheck => 'Check now';

  @override
  String get liveNone => 'Google Flights shows no flights on these dates.';

  @override
  String liveGroupTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passengers',
      one: '$count passenger',
    );
    return 'Total for $_temp0';
  }

  @override
  String get liveReturnOpen =>
      'Round trip. You choose the return flight on the site.';

  @override
  String liveMore(int count) {
    return 'Show $count more';
  }

  @override
  String liveSame(String price) {
    return 'Price confirmed: $price';
  }

  @override
  String liveChanged(String price) {
    return 'This flight now costs $price';
  }

  @override
  String liveOther(String price, String airline, String time) {
    return 'This flight is not available now. Cheapest: $price, $airline, $time';
  }

  @override
  String get liveConsentTitle => 'Google asks about cookies';

  @override
  String get liveConsentBody =>
      'Answer once on Google\'s page and current prices will appear here.';

  @override
  String get liveConsentAction => 'Answer';

  @override
  String get livePaused =>
      'Google asked us to pause. Current prices return within a day.';

  @override
  String get liveDailyLimit => 'Today\'s limit of live checks is used up.';

  @override
  String get liveOffline =>
      'Could not open Google Flights. Check your internet connection.';

  @override
  String get liveUnreadable =>
      'Could not read the price. Open Google Flights to see it.';

  @override
  String get liveUnsupported => 'No current price for a group like this.';

  @override
  String get liveOffNotice => 'Current prices are switched off in settings.';

  @override
  String get foundEarlier => 'Found earlier on Aviasales';

  @override
  String get sourceGoogle => 'Google Flights: prices at this moment';

  @override
  String get sourceGoogleHint =>
      'The app opens the Google Flights page on your device. Google receives the route, dates, number of passengers and your IP address.';

  @override
  String get checkDoneLive => 'Done: this is the current price';

  @override
  String get watchFlight => 'Watch this flight';

  @override
  String get flightMissing =>
      'Google Flights does not list this flight now. We will check again later.';

  @override
  String get liveNoPrices =>
      'There are flights, but Google Flights shows no prices for them. Try the site.';

  @override
  String get liveNoDirect => 'No direct flights on these dates.';

  @override
  String get liveShowAll => 'Show all';

  @override
  String liveEarlier(String ago) {
    return 'Google Flights, checked $ago';
  }

  @override
  String get liveRefresh => 'Refresh';

  @override
  String liveBest(String price, String airline, String time) {
    return 'Cheapest now: $price, $airline, $time';
  }

  @override
  String liveBestRound(String price, String airline, String time) {
    return 'Cheapest round trip on one ticket: $price, $airline, $time';
  }
}
