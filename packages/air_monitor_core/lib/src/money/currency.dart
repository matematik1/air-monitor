/// ISO 4217 currency with its minor-unit exponent.
///
/// Only an explicit table of currencies is accepted. A provider that returns
/// an unknown code must be mapped deliberately instead of guessing the
/// exponent (a wrong exponent silently multiplies prices by 10^n).
final class Currency {
  const Currency._(this.code, this.minorUnitDigits);

  /// Upper-case ISO 4217 alphabetic code, e.g. `UAH`.
  final String code;

  /// Number of digits after the decimal point in the minor unit.
  final int minorUnitDigits;

  static const uah = Currency._('UAH', 2);
  static const eur = Currency._('EUR', 2);
  static const usd = Currency._('USD', 2);

  /// Source currencies European/Ukrainian sellers may quote in.
  static const Map<String, Currency> _known = {
    'UAH': uah,
    'EUR': eur,
    'USD': usd,
    'PLN': Currency._('PLN', 2),
    'GBP': Currency._('GBP', 2),
    'CHF': Currency._('CHF', 2),
    'CZK': Currency._('CZK', 2),
    'HUF': Currency._('HUF', 2),
    'RON': Currency._('RON', 2),
    'SEK': Currency._('SEK', 2),
    'NOK': Currency._('NOK', 2),
    'DKK': Currency._('DKK', 2),
    'MDL': Currency._('MDL', 2),
    'GEL': Currency._('GEL', 2),
    'TRY': Currency._('TRY', 2),
  };

  /// Returns the currency for [code], or `null` if it is not in the table.
  static Currency? tryParse(String code) => _known[code.trim().toUpperCase()];

  /// Like [tryParse] but throws [FormatException] for unknown codes.
  static Currency parse(String code) {
    final currency = tryParse(code);
    if (currency == null) {
      throw FormatException('Unsupported currency code', code);
    }
    return currency;
  }

  @override
  bool operator ==(Object other) => other is Currency && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => code;
}

/// Currencies the user can choose for display and thresholds.
enum DisplayCurrency {
  uah(Currency.uah),
  eur(Currency.eur),
  usd(Currency.usd);

  const DisplayCurrency(this.currency);

  final Currency currency;
}
