import '../search/travel_date.dart';
import 'currency.dart';
import 'money.dart';
import 'rational.dart';

/// Official daily rates expressed as UAH per one unit of each currency
/// (NBU convention). Seller prices are never rewritten; conversion is only
/// for display and threshold checks, always shown with [rateDate].
final class ExchangeRateSnapshot {
  ExchangeRateSnapshot({
    required this.source,
    required this.rateDate,
    required DateTime fetchedAt,
    required Map<Currency, Rational> uahPerUnit,
  })  : fetchedAt = fetchedAt.toUtc(),
        _uahPerUnit = Map.unmodifiable({...uahPerUnit, Currency.uah: Rational.fromInt(1)}) {
    for (final entry in uahPerUnit.entries) {
      if (!entry.value.isPositive) {
        throw ArgumentError('Rate for ${entry.key.code} must be positive');
      }
    }
  }

  /// Short source id, e.g. `NBU`.
  final String source;

  /// Date the rates are officially set for.
  final TravelDate rateDate;
  final DateTime fetchedAt;
  final Map<Currency, Rational> _uahPerUnit;

  /// UAH per one unit of each currency, for storage.
  Map<Currency, Rational> get uahPerUnit => _uahPerUnit;

  Set<Currency> get currencies => _uahPerUnit.keys.toSet();

  bool supports(Currency currency) => _uahPerUnit.containsKey(currency);

  /// Rates are published for business days only, so a few days' gap over
  /// weekends/holidays is normal. Older snapshots must not drive alerts.
  bool isUsableOn(TravelDate today, {int maxAgeDays = 4}) {
    final age = rateDate.daysUntil(today);
    return age >= -1 && age <= maxAgeDays;
  }

  Rational? _valueInUah(Money money) {
    final rate = _uahPerUnit[money.currency];
    if (rate == null) return null;
    final scale = BigInt.from(10).pow(money.currency.minorUnitDigits);
    return Rational(BigInt.from(money.minorUnits), scale) * rate;
  }

  /// Exact comparison across currencies (no rounding). `null` if a rate is
  /// missing; callers must then treat the check as "cannot decide".
  int? compare(Money a, Money b) {
    if (a.currency == b.currency) return a.compareTo(b);
    final left = _valueInUah(a);
    final right = _valueInUah(b);
    if (left == null || right == null) return null;
    return left.compareTo(right);
  }

  /// Converts for display, rounding half away from zero to [target]'s minor
  /// unit. `null` if a rate is missing.
  Money? convert(Money amount, Currency target) {
    if (amount.currency == target) return amount;
    final inUah = _valueInUah(amount);
    final targetRate = _uahPerUnit[target];
    if (inUah == null || targetRate == null) return null;
    final scale = Rational(BigInt.from(10).pow(target.minorUnitDigits), BigInt.one);
    final minor = (inUah / targetRate * scale).roundHalfAwayFromZero();
    if (minor.abs() > BigInt.from(Money.maxSafeMinorUnits)) return null;
    return Money.ofMinor(minor.toInt(), target);
  }
}

/// Parses the decoded JSON of the NBU OpenData endpoint
/// `https://bank.gov.ua/NBUStatService/v1/statdirectory/exchangenew?json`:
/// a list of `{"cc": "USD", "rate": 41.2345, "exchangedate": "02.12.2026", ...}`.
///
/// Only currencies known to [Currency] are kept. Network access, host
/// allowlisting and size limits belong to the infrastructure layer.
abstract final class NbuRatesParser {
  static const int maxEntries = 300;
  static final RegExp _datePattern = RegExp(r'^(\d{2})\.(\d{2})\.(\d{4})$');

  static ExchangeRateSnapshot parse(Object? decodedJson, {required DateTime fetchedAt}) {
    if (decodedJson is! List || decodedJson.isEmpty || decodedJson.length > maxEntries) {
      throw const FormatException('Unexpected NBU payload shape');
    }
    TravelDate? date;
    final rates = <Currency, Rational>{};
    for (final item in decodedJson) {
      if (item is! Map) throw const FormatException('Unexpected NBU entry');
      final code = item['cc'];
      final rate = item['rate'];
      final rawDate = item['exchangedate'];
      if (code is! String || rate is! num || rawDate is! String) {
        throw const FormatException('Missing NBU fields');
      }
      final match = _datePattern.firstMatch(rawDate);
      if (match == null) throw FormatException('Bad NBU date', rawDate);
      final TravelDate entryDate;
      try {
        entryDate = TravelDate(
          int.parse(match.group(3)!),
          int.parse(match.group(2)!),
          int.parse(match.group(1)!),
        );
      } on ArgumentError {
        throw FormatException('Bad NBU date', rawDate);
      }
      date ??= entryDate;
      if (entryDate != date) throw const FormatException('Mixed NBU rate dates');

      final currency = Currency.tryParse(code);
      if (currency == null || currency == Currency.uah) continue;
      // JSON numbers arrive as double; NBU rates have few significant digits,
      // so Dart's shortest round-trip representation restores the exact
      // published literal.
      final value = rate is int ? Rational.fromInt(rate) : Rational.parse(rate.toString());
      if (!value.isPositive) throw FormatException('Non-positive rate', code);
      rates[currency] = value;
    }
    return ExchangeRateSnapshot(
      source: 'NBU',
      rateDate: date!,
      fetchedAt: fetchedAt,
      uahPerUnit: rates,
    );
  }
}
