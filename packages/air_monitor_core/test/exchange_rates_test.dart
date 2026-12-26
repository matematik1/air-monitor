import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:test/test.dart';

final fetchedAt = DateTime.utc(2026, 12, 2, 8);

ExchangeRateSnapshot snapshot() => NbuRatesParser.parse([
      {'r030': 840, 'txt': 'Долар США', 'rate': 41.5, 'cc': 'USD', 'exchangedate': '02.12.2026'},
      {'r030': 978, 'txt': 'Євро', 'rate': 48.2345, 'cc': 'EUR', 'exchangedate': '02.12.2026'},
      {'r030': 999, 'txt': 'Unknown', 'rate': 1.0, 'cc': 'XAU', 'exchangedate': '02.12.2026'},
    ], fetchedAt: fetchedAt);

void main() {
  test('parses NBU payload exactly and skips unknown codes', () {
    final rates = snapshot();
    expect(rates.rateDate, TravelDate(2026, 12, 2));
    expect(rates.supports(Currency.eur), isTrue);
    expect(rates.currencies.map((c) => c.code), isNot(contains('XAU')));
  });

  test('rejects mixed dates and bad shapes', () {
    expect(
      () => NbuRatesParser.parse([
        {'cc': 'USD', 'rate': 41.5, 'exchangedate': '02.12.2026'},
        {'cc': 'EUR', 'rate': 48.0, 'exchangedate': '01.12.2026'},
      ], fetchedAt: fetchedAt),
      throwsFormatException,
    );
    expect(() => NbuRatesParser.parse({'cc': 'USD'}, fetchedAt: fetchedAt), throwsFormatException);
  });

  test('converts with one rounding step', () {
    final rates = snapshot();
    // 100.00 EUR * 48.2345 = 4823.45 UAH
    expect(rates.convert(Money.parse('100', Currency.eur), Currency.uah), Money.parse('4823.45', Currency.uah));
    // 100.00 EUR -> USD = 4823.45 / 41.5 = 116.2277... -> 116.23
    expect(rates.convert(Money.parse('100', Currency.eur), Currency.usd), Money.parse('116.23', Currency.usd));
  });

  test('compares across currencies without rounding', () {
    final rates = snapshot();
    expect(rates.compare(Money.parse('4823.45', Currency.uah), Money.parse('100', Currency.eur)), 0);
    expect(rates.compare(Money.parse('4823.44', Currency.uah), Money.parse('100', Currency.eur)), lessThan(0));
    expect(rates.compare(Money.parse('1', Currency.parse('PLN')), Money.parse('1', Currency.eur)), isNull);
  });

  test('old snapshots are not usable', () {
    final rates = snapshot();
    expect(rates.isUsableOn(TravelDate(2026, 12, 5)), isTrue);
    expect(rates.isUsableOn(TravelDate(2026, 12, 10)), isFalse);
  });

  test('Rational.parse handles exponent form', () {
    expect(Rational.parse('1.5e-7'), Rational(BigInt.from(15), BigInt.from(100000000)));
    expect(Rational.parse('41.5'), Rational(BigInt.from(83), BigInt.two));
  });
}
