/// Exact non-negative-denominator fraction on [BigInt], used for exchange
/// rates so conversions and comparisons never go through `double`.
final class Rational implements Comparable<Rational> {
  Rational._(this.numerator, this.denominator);

  factory Rational(BigInt numerator, BigInt denominator) {
    if (denominator == BigInt.zero) throw ArgumentError('Zero denominator');
    if (denominator.isNegative) {
      numerator = -numerator;
      denominator = -denominator;
    }
    final gcd = numerator.gcd(denominator);
    if (gcd > BigInt.one) {
      numerator = numerator ~/ gcd;
      denominator = denominator ~/ gcd;
    }
    return Rational._(numerator, denominator);
  }

  factory Rational.fromInt(int value) => Rational._(BigInt.from(value), BigInt.one);

  static final RegExp _pattern = RegExp(r'^(-)?(\d{1,30})(?:\.(\d{1,30}))?(?:[eE]([+-]?\d{1,3}))?$');

  /// Parses a decimal literal exactly, e.g. `41.2345`, `1.5e-7`.
  factory Rational.parse(String literal) {
    final match = _pattern.firstMatch(literal.trim());
    if (match == null) throw FormatException('Not a decimal literal', literal);
    final fraction = match.group(3) ?? '';
    final exponent = int.parse(match.group(4) ?? '0') - fraction.length;
    var numerator = BigInt.parse('${match.group(2)}$fraction');
    if (match.group(1) != null) numerator = -numerator;
    var denominator = BigInt.one;
    if (exponent >= 0) {
      numerator *= BigInt.from(10).pow(exponent);
    } else {
      denominator = BigInt.from(10).pow(-exponent);
    }
    return Rational(numerator, denominator);
  }

  final BigInt numerator;
  final BigInt denominator;

  bool get isPositive => numerator > BigInt.zero;

  Rational operator *(Rational other) =>
      Rational(numerator * other.numerator, denominator * other.denominator);

  Rational operator /(Rational other) =>
      Rational(numerator * other.denominator, denominator * other.numerator);

  /// Rounds half away from zero to the nearest integer.
  BigInt roundHalfAwayFromZero() {
    final magnitude = numerator.abs();
    final quotient = magnitude ~/ denominator;
    final remainder = magnitude - quotient * denominator;
    final rounded = remainder * BigInt.two >= denominator ? quotient + BigInt.one : quotient;
    return numerator.isNegative ? -rounded : rounded;
  }

  @override
  int compareTo(Rational other) =>
      (numerator * other.denominator).compareTo(other.numerator * denominator);

  @override
  bool operator ==(Object other) =>
      other is Rational && other.numerator == numerator && other.denominator == denominator;

  @override
  int get hashCode => Object.hash(numerator, denominator);

  @override
  String toString() => '$numerator/$denominator';
}
