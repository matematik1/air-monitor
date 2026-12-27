import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';

/// Text for prices, dates and ages. Money is formatted from its exact
/// decimal string; no floating point is involved.
final class Formats {
  const Formats(this.l10n);

  final AppLocalizations l10n;

  String get locale => l10n.localeName;
  bool get _uk => locale == 'uk';

  static const String _nbsp = '\u00A0';

  /// `4 823 ₴`, `120,50 €`; minor units are hidden when they are zero.
  String money(Money amount) {
    final parts = amount.toDecimalString().split('.');
    final negative = parts[0].startsWith('-');
    final digits = negative ? parts[0].substring(1) : parts[0];
    final grouped = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) grouped.write(_uk ? _nbsp : ',');
      grouped.write(digits[i]);
    }
    final fraction = parts.length > 1 && parts[1].replaceAll('0', '').isNotEmpty ? '${_uk ? ',' : '.'}${parts[1]}' : '';
    final number = '${negative ? '−' : ''}$grouped$fraction';
    final code = amount.currency.code;
    final symbol = switch (code) {
      'UAH' => '₴',
      'EUR' => '€',
      'USD' => r'$',
      _ => code,
    };
    return !_uk && (code == 'EUR' || code == 'USD') ? '$symbol$number' : '$number$_nbsp$symbol';
  }

  static DateTime _asDate(TravelDate d) => DateTime(d.year, d.month, d.day);

  /// `10 лют.`, `10 Feb`; the year only when it differs from now.
  String day(TravelDate date) => _withYear(_asDate(date), _uk ? 'd MMM' : 'd MMM');

  String weekday(TravelDate date) => _withYear(_asDate(date), 'EEE, d MMM');

  String fullDay(TravelDate date) => DateFormat('d MMMM y', locale).format(_asDate(date));

  String _withYear(DateTime date, String pattern) {
    final sameYear = date.difference(DateTime.now()).inDays < 300;
    return DateFormat(sameYear ? pattern : '$pattern y', locale).format(date);
  }

  String dates(DateCombination dates) {
    final back = dates.inbound;
    return back == null ? weekday(dates.outbound) : '${weekday(dates.outbound)} – ${weekday(back)}';
  }

  String window(DateWindow window) =>
      window.flexDays == 0 ? weekday(window.date) : '${weekday(window.date)} ${l10n.flexDays(window.flexDays)}';

  String criteriaDates(SearchCriteria c) =>
      c.inbound == null ? window(c.outbound) : '${window(c.outbound)} – ${window(c.inbound!)}';

  String clock(DateTime airportLocal) => DateFormat('HH:mm', locale).format(airportLocal);

  String duration(Duration d) => l10n.duration(d.inHours, d.inMinutes % 60);

  String stops(int count) => count == 0 ? l10n.direct : l10n.stops(count);

  String ago(DateTime instant, DateTime now) {
    final age = now.toUtc().difference(instant.toUtc());
    if (age < -clockTolerance) return l10n.agoUnknown;
    if (age.inMinutes < 1) return l10n.agoNow;
    if (age.inMinutes < 60) return l10n.agoMinutes(age.inMinutes);
    if (age.inHours < 48) return l10n.agoHours(age.inHours);
    return l10n.agoDays(age.inDays);
  }

  /// The same as a moment, for messages that may be read much later.
  String seenAt(DateTime observedAt, {Duration? uncertainty}) => uncertainty != null && uncertainty.inHours >= 24
      ? l10n.foundWithin
      : l10n.priceAsOf(DateFormat('d MMM, HH:mm', locale).format(observedAt.toLocal()));

  /// Where the price comes from in time, e.g. "Found 5 hours ago".
  String seen({
    required PriceNature nature,
    required DateTime observedAt,
    required Duration? uncertainty,
    required DateTime now,
  }) {
    if (nature == PriceNature.userReported) return l10n.enteredAgo(ago(observedAt, now));
    if (nature == PriceNature.liveQuote) return l10n.liveSource(ago(observedAt, now));
    final age = now.toUtc().difference(observedAt.toUtc());
    if (uncertainty != null && age < const Duration(hours: 48)) return l10n.foundWithin;
    return l10n.foundAgo(ago(observedAt, now));
  }

  String cabin(CabinClass cabin) => switch (cabin) {
    CabinClass.economy => l10n.cabinEconomy,
    CabinClass.premiumEconomy => l10n.cabinPremium,
    CabinClass.business => l10n.cabinBusiness,
    CabinClass.first => l10n.cabinFirst,
  };

  String providerError(ProviderErrorCode code) => switch (code) {
    ProviderErrorCode.timeout || ProviderErrorCode.upstreamError => l10n.errorOffline,
    ProviderErrorCode.rateLimited || ProviderErrorCode.quotaExhausted => l10n.errorSourceBusy,
    ProviderErrorCode.unavailable => l10n.errorSourceOff,
    ProviderErrorCode.unsupportedCriteria => l10n.errorCabin,
    ProviderErrorCode.responseRejected || ProviderErrorCode.internal => l10n.errorGeneric,
  };

  String alertKind(AlertKind kind) => switch (kind) {
    AlertKind.urgent => l10n.alertUrgent,
    AlertKind.priceDrop => l10n.alertDrop,
    AlertKind.alternativeDate => l10n.alertAlternative,
  };

  String watchStatus(WatchStatus status) => switch (status) {
    WatchStatus.active => l10n.statusActive,
    WatchStatus.paused => l10n.statusPaused,
    WatchStatus.expired => l10n.statusExpired,
    WatchStatus.error => l10n.statusError,
  };

  static String city(AirportDirectory airports, PlaceCode place, String locale) =>
      airports.placeName(place, locale);

  /// `Краків → Барселона`.
  String route(AirportDirectory airports, SearchCriteria c) =>
      '${city(airports, c.origin, locale)} → ${city(airports, c.destination, locale)}';
}
