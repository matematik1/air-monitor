import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:test/test.dart';

final now = DateTime.utc(2026, 12, 2, 10);
final today = TravelDate(2026, 12, 2);
final out = TravelDate(2026, 12, 20);
final back = TravelDate(2026, 12, 27);
const evaluator = AlertEvaluator();

Money eur(String v) => Money.parse(v, Currency.eur);

ObservedFare fare(String total, {DateCombination? dates, ProviderDataKind kind = ProviderDataKind.live}) =>
    ObservedFare(
      comparabilityKey: 'key-${(dates ?? DateCombination(out, back)).signature}',
      dates: dates ?? DateCombination(out, back),
      total: eur(total),
      observedAt: now,
      dataKind: kind,
    );

AlertEvaluation evaluate(
  ObservedFare f, {
  AlertRule? rule,
  Money? previous,
  ThresholdState? state,
  Money? bestExact,
  AlertHistory history = const AlertHistory(),
}) =>
    evaluator.evaluate(
      watchId: 'w1',
      rule: rule ?? AlertRule(),
      outboundWindow: DateWindow(out),
      inboundWindow: DateWindow(back),
      fare: f,
      now: now,
      today: today,
      previousComparableTotal: previous,
      thresholdState: state,
      bestExactDateTotal: bestExact,
      history: history,
    );

void main() {
  group('price drop', () {
    test('exactly 4% fires, 3.99% does not', () {
      expect(evaluate(fare('96.00'), previous: eur('100.00')).decision?.kind, AlertKind.priceDrop);
      expect(evaluate(fare('96.01'), previous: eur('100.00')).decision, isNull);
    });

    test('respects cooldown', () {
      final result = evaluate(
        fare('80.00'),
        previous: eur('100.00'),
        history: AlertHistory(lastDropAlertAt: now.subtract(const Duration(hours: 1))),
      );
      expect(result.decision, isNull);
      expect(result.suppressed, contains((AlertKind.priceDrop, SuppressionReason.cooldown)));
    });

    test('needs a previous comparable observation', () {
      expect(evaluate(fare('50.00')).decision, isNull);
    });
  });

  group('urgent', () {
    final rule = AlertRule(urgentMaxTotal: eur('200.00'));

    test('fires on crossing at or below max and wins over drop', () {
      final result = evaluate(fare('200.00'), rule: rule, previous: eur('300.00'));
      expect(result.decision?.kind, AlertKind.urgent);
      expect(result.nextThresholdState?.atOrBelow, isTrue);
      expect(result.suppressed, contains((AlertKind.priceDrop, SuppressionReason.supersededByHigherPriority)));
    });

    test('does not repeat while it stays below the same max', () {
      final state = ThresholdState(atOrBelow: true, threshold: eur('200.00'));
      final result = evaluate(fare('190.00'), rule: rule, state: state);
      expect(result.decision, isNull);
    });

    test('re-arms after the user changes the max', () {
      final state = ThresholdState(atOrBelow: true, threshold: eur('250.00'));
      expect(evaluate(fare('190.00'), rule: rule, state: state).decision?.kind, AlertKind.urgent);
    });

    test('cannot decide across currencies without rates', () {
      final uahRule = AlertRule(urgentMaxTotal: Money.parse('9000', Currency.uah));
      final result = evaluate(fare('100.00'), rule: uahRule);
      expect(result.decision, isNull);
      expect(result.suppressed, contains((AlertKind.urgent, SuppressionReason.exchangeRateUnavailable)));
    });

    test('daily cap keeps the crossing for later', () {
      final result = evaluate(
        fare('150.00'),
        rule: rule,
        history: const AlertHistory(alertsInLast24h: 3),
      );
      expect(result.decision, isNull);
      expect(result.nextThresholdState, isNull);
    });
  });

  group('alternative date (round-trip)', () {
    final rule = AlertRule(urgentMaxTotal: eur('200.00'));

    test('±1 day, under max and cheaper than exact dates', () {
      final f = fare('150.00', dates: DateCombination(out.addDays(1), back));
      final result = evaluate(f, rule: rule, bestExact: eur('180.00'));
      expect(result.decision?.kind, AlertKind.alternativeDate);
      expect(result.decision?.dayShift, (1, 0));
    });

    test('not cheaper than exact dates is suppressed', () {
      final f = fare('190.00', dates: DateCombination(out, back.addDays(-1)));
      expect(evaluate(f, rule: rule, bestExact: eur('180.00')).decision, isNull);
    });

    test('two days away is outside the window', () {
      final f = fare('100.00', dates: DateCombination(out.addDays(2), back));
      expect(evaluate(f, rule: rule).decision, isNull);
    });
  });

  test('demo data never alerts', () {
    final result = evaluate(fare('10.00', kind: ProviderDataKind.demo), previous: eur('100.00'));
    expect(result.decision, isNull);
    expect(result.suppressed.every((s) => s.$2 == SuppressionReason.demoData), isTrue);
  });
}
