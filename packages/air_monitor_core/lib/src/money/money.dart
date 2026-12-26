import 'currency.dart';

/// Exact monetary amount stored as integer minor units plus a currency.
///
/// Never constructed from or converted to `double`. Arithmetic and comparison
/// are only defined between amounts of the same currency; mixing currencies
/// throws [ArgumentError] instead of producing a meaningless result.
final class Money implements Comparable<Money> {
  const Money._(this.minorUnits, this.currency);

  /// Largest magnitude accepted, so values survive JSON/JS number encoding.
  static const int maxSafeMinorUnits = 9007199254740991; // 2^53 - 1

  /// Creates money from minor units (e.g. kopiyky, cents).
  factory Money.ofMinor(int minorUnits, Currency currency) {
    _checkRange(minorUnits);
    return Money._(minorUnits, currency);
  }

  /// Zero in [currency].
  factory Money.zero(Currency currency) => Money._(0, currency);

  static final RegExp _decimalPattern = RegExp(r'^(-)?(\d{1,16})(?:\.(\d{1,12}))?$');

  /// Parses an exact decimal string such as `"1234.50"` or `"-3"`.
  ///
  /// Extra fraction digits are accepted only when they are zeros
  /// (`"12.500"` for a 2-digit currency); anything that would require
  /// rounding is rejected with [FormatException].
  factory Money.parse(String decimal, Currency currency) {
    final match = _decimalPattern.firstMatch(decimal.trim());
    if (match == null) {
      throw FormatException('Not an exact decimal amount', decimal);
    }
    final negative = match.group(1) != null;
    final whole = match.group(2)!;
    var fraction = match.group(3) ?? '';
    final digits = currency.minorUnitDigits;
    if (fraction.length > digits) {
      final excess = fraction.substring(digits);
      if (excess.replaceAll('0', '').isNotEmpty) {
        throw FormatException(
          'More fraction digits than ${currency.code} allows',
          decimal,
        );
      }
      fraction = fraction.substring(0, digits);
    }
    fraction = fraction.padRight(digits, '0');
    final minor = BigInt.parse('$whole$fraction');
    if (minor > BigInt.from(maxSafeMinorUnits)) {
      throw FormatException('Amount out of range', decimal);
    }
    final value = minor.toInt();
    return Money._(negative ? -value : value, currency);
  }

  final int minorUnits;
  final Currency currency;

  bool get isZero => minorUnits == 0;
  bool get isNegative => minorUnits < 0;
  bool get isPositive => minorUnits > 0;

  Money operator +(Money other) {
    _requireSameCurrency(other);
    return Money.ofMinor(minorUnits + other.minorUnits, currency);
  }

  Money operator -(Money other) {
    _requireSameCurrency(other);
    return Money.ofMinor(minorUnits - other.minorUnits, currency);
  }

  /// Multiplies by a whole number (e.g. a passenger count).
  Money times(int factor) {
    final product = BigInt.from(minorUnits) * BigInt.from(factor);
    if (product.abs() > BigInt.from(maxSafeMinorUnits)) {
      throw ArgumentError.value(factor, 'factor', 'Result out of range');
    }
    return Money._(product.toInt(), currency);
  }

  /// Divides into [parts] and rounds half away from zero to the minor unit.
  ///
  /// The result is an approximation for display (e.g. an average price per
  /// passenger); [exact] reports whether no rounding happened.
  ({Money amount, bool exact}) dividedBy(int parts) {
    if (parts <= 0) {
      throw ArgumentError.value(parts, 'parts', 'Must be positive');
    }
    final magnitude = minorUnits.abs();
    final quotient = magnitude ~/ parts;
    final remainder = magnitude % parts;
    final rounded = remainder * 2 >= parts ? quotient + 1 : quotient;
    final signed = minorUnits < 0 ? -rounded : rounded;
    return (amount: Money._(signed, currency), exact: remainder == 0);
  }

  bool operator <(Money other) => compareTo(other) < 0;
  bool operator <=(Money other) => compareTo(other) <= 0;
  bool operator >(Money other) => compareTo(other) > 0;
  bool operator >=(Money other) => compareTo(other) >= 0;

  @override
  int compareTo(Money other) {
    _requireSameCurrency(other);
    return minorUnits.compareTo(other.minorUnits);
  }

  /// Exact decimal representation without grouping, e.g. `"-1234.05"`.
  String toDecimalString() {
    final digits = currency.minorUnitDigits;
    final magnitude = minorUnits.abs().toString().padLeft(digits + 1, '0');
    final sign = minorUnits < 0 ? '-' : '';
    if (digits == 0) return '$sign$magnitude';
    final split = magnitude.length - digits;
    return '$sign${magnitude.substring(0, split)}.${magnitude.substring(split)}';
  }

  void _requireSameCurrency(Money other) {
    if (other.currency != currency) {
      throw ArgumentError(
        'Currency mismatch: ${currency.code} vs ${other.currency.code}',
      );
    }
  }

  static void _checkRange(int minorUnits) {
    if (minorUnits.abs() > maxSafeMinorUnits) {
      throw ArgumentError.value(minorUnits, 'minorUnits', 'Out of range');
    }
  }

  @override
  bool operator ==(Object other) =>
      other is Money &&
      other.minorUnits == minorUnits &&
      other.currency == currency;

  @override
  int get hashCode => Object.hash(minorUnits, currency);

  @override
  String toString() => '${toDecimalString()} ${currency.code}';
}
