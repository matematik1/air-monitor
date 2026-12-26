import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:test/test.dart';

void main() {
  group('Money.parse', () {
    test('parses exact decimals into minor units', () {
      expect(Money.parse('1234.50', Currency.uah).minorUnits, 123450);
      expect(Money.parse('7', Currency.eur).minorUnits, 700);
      expect(Money.parse('-0.05', Currency.usd).minorUnits, -5);
      expect(Money.parse('12.500', Currency.eur).minorUnits, 1250);
    });

    test('rejects values that would need rounding', () {
      expect(() => Money.parse('0.005', Currency.eur), throwsFormatException);
      expect(() => Money.parse('1e3', Currency.eur), throwsFormatException);
      expect(() => Money.parse('1,50', Currency.eur), throwsFormatException);
    });
  });

  test('formats exactly', () {
    expect(Money.ofMinor(5, Currency.uah).toDecimalString(), '0.05');
    expect(Money.ofMinor(-123405, Currency.uah).toDecimalString(), '-1234.05');
  });

  test('refuses to mix currencies', () {
    final uah = Money.ofMinor(100, Currency.uah);
    final eur = Money.ofMinor(100, Currency.eur);
    expect(() => uah + eur, throwsArgumentError);
    expect(() => uah < eur, throwsArgumentError);
  });

  test('dividedBy rounds half away from zero and reports exactness', () {
    final total = Money.ofMinor(1000, Currency.eur);
    expect(total.dividedBy(4).amount.minorUnits, 250);
    expect(total.dividedBy(4).exact, isTrue);
    final odd = total.dividedBy(3);
    expect(odd.amount.minorUnits, 333);
    expect(odd.exact, isFalse);
    expect(Money.ofMinor(5, Currency.eur).dividedBy(2).amount.minorUnits, 3);
  });

  test('unknown currency codes are rejected', () {
    expect(Currency.tryParse('XYZ'), isNull);
    expect(Currency.parse(' pln ').code, 'PLN');
  });
}
