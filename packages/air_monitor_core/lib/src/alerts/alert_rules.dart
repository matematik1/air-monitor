import '../money/exchange_rates.dart';
import '../money/money.dart';
import '../provider/freshness.dart';
import '../provider/provider_descriptor.dart';
import '../search/search_criteria.dart';
import '../search/travel_date.dart';

/// User-adjustable alert settings for one watch.
final class AlertRule {
  AlertRule({
    this.dropThresholdBasisPoints = 400,
    this.urgentMaxTotal,
    this.alternativeDateDays = 1,
    this.dropCooldown = const Duration(hours: 12),
    this.maxAlertsPer24h = 3,
  }) {
    if (dropThresholdBasisPoints < 1 || dropThresholdBasisPoints > 9000) {
      throw ArgumentError.value(dropThresholdBasisPoints, 'dropThresholdBasisPoints');
    }
    final max = urgentMaxTotal;
    if (max != null && !max.isPositive) {
      throw ArgumentError.value(max, 'urgentMaxTotal', 'Must be > 0');
    }
    if (alternativeDateDays < 0 || alternativeDateDays > 3) {
      throw ArgumentError.value(alternativeDateDays, 'alternativeDateDays');
    }
    if (maxAlertsPer24h < 1 || maxAlertsPer24h > 20) {
      throw ArgumentError.value(maxAlertsPer24h, 'maxAlertsPer24h');
    }
  }

  /// Ignore drops smaller than this; 400 = 4%.
  final int dropThresholdBasisPoints;

  /// Max price for the whole group, in the user's display currency.
  /// `null` disables urgent and alternative-date alerts.
  final Money? urgentMaxTotal;

  /// Round-trip "nearby date" tolerance per direction; 0 disables.
  final int alternativeDateDays;

  /// Minimum gap between two ordinary price-drop alerts of one watch.
  final Duration dropCooldown;

  /// Hard cap for all alert kinds of one watch.
  final int maxAlertsPer24h;
}

/// One successful observation, reduced to what alerting needs.
final class ObservedFare {
  ObservedFare({
    required this.comparabilityKey,
    required this.dates,
    required this.total,
    required this.observedAt,
    required this.dataKind,
    this.nature = PriceNature.liveQuote,
    this.ageUncertainty = Duration.zero,
  }) {
    if (!total.isPositive) throw ArgumentError.value(total, 'total');
  }

  final String comparabilityKey;
  final DateCombination dates;
  final Money total;
  final DateTime observedAt;
  final ProviderDataKind dataKind;
  final PriceNature nature;

  /// The price may be this much older than [observedAt] says.
  final Duration ageUncertainty;
}

/// Persisted per (watch, comparability key): was the last observation at or
/// below the threshold that was active then? Enables "alert on crossing".
final class ThresholdState {
  const ThresholdState({required this.atOrBelow, required this.threshold});

  final bool atOrBelow;
  final Money threshold;
}

/// What already happened for this watch (from NotificationDelivery rows).
final class AlertHistory {
  const AlertHistory({this.lastDropAlertAt, this.alertsInLast24h = 0});

  final DateTime? lastDropAlertAt;
  final int alertsInLast24h;
}

enum AlertKind {
  /// Full group price is at or below the user's max (exact dates).
  urgent,

  /// A ±N day round-trip alternative is at or below the max and cheaper than
  /// the best exact-date price. Informational; the watch is not changed.
  alternativeDate,

  /// Significant drop versus the last comparable observation.
  priceDrop,
}

enum SuppressionReason {
  demoData,
  notFresh,
  noPreviousComparable,
  dropBelowThreshold,
  priceNotLower,
  aboveMaxPrice,
  alreadyBelowThreshold,
  exchangeRateUnavailable,
  notCheaperThanExactDates,
  outsideAlternativeWindow,

  /// Urgent applies only to dates inside the user's own windows.
  outsideUserDates,
  supersededByHigherPriority,
  cooldown,
  dailyLimit,
  noRule,
}

final class AlertDecision {
  const AlertDecision({
    required this.kind,
    required this.watchId,
    required this.fare,
    required this.idempotencyKey,
    this.previousTotal,
    this.dropBasisPoints,
    this.dayShift,
  });

  final AlertKind kind;
  final String watchId;
  final ObservedFare fare;

  /// Stable per (kind, watch, key, observation): retries never duplicate.
  final String idempotencyKey;
  final Money? previousTotal;

  /// Rounded down, for display only; the decision used exact arithmetic.
  final int? dropBasisPoints;

  /// For [AlertKind.alternativeDate]: shift of (outbound, inbound) in days.
  final (int, int)? dayShift;
}

final class AlertEvaluation {
  const AlertEvaluation({
    this.decision,
    this.suppressed = const [],
    this.nextThresholdState,
  });

  /// At most one alert per observation (highest priority wins).
  final AlertDecision? decision;

  /// Why each other candidate kind did not fire, for diagnostics/UI.
  final List<(AlertKind, SuppressionReason)> suppressed;

  /// Persist for the next run; `null` means keep the existing state.
  final ThresholdState? nextThresholdState;
}

/// Pure alert decision logic (ARCHITECTURE §7). No I/O, no clock.
///
/// The caller evaluates observations one by one and updates [AlertHistory]
/// after each decision so the daily cap holds within one check run.
final class AlertEvaluator {
  const AlertEvaluator({this.freshness});

  /// Overrides the policy that follows from the price nature.
  final FreshnessPolicy? freshness;

  AlertEvaluation evaluate({
    required String watchId,
    required AlertRule rule,
    required DateWindow outboundWindow,
    DateWindow? inboundWindow,
    required ObservedFare fare,
    required DateTime now,
    required TravelDate today,
    Money? previousComparableTotal,
    ThresholdState? thresholdState,
    Money? bestExactDateTotal,
    AlertHistory history = const AlertHistory(),
    ExchangeRateSnapshot? rates,
  }) {
    final suppressed = <(AlertKind, SuppressionReason)>[];

    void suppressAll(SuppressionReason reason) {
      for (final kind in AlertKind.values) {
        suppressed.add((kind, reason));
      }
    }

    if (fare.dataKind == ProviderDataKind.demo) {
      suppressAll(SuppressionReason.demoData);
      return AlertEvaluation(suppressed: suppressed);
    }
    final status =
        (freshness ?? FreshnessPolicy.forAlert(fare.nature)).classify(
      observedAt: fare.observedAt.subtract(fare.ageUncertainty),
      now: now,
    );
    if (status != FreshnessStatus.current && status != FreshnessStatus.recent) {
      suppressAll(SuppressionReason.notFresh);
      return AlertEvaluation(suppressed: suppressed);
    }

    final placement = _placement(outboundWindow, inboundWindow, fare.dates);
    final isExact = placement.inSelection;
    final max = rule.urgentMaxTotal;
    ThresholdState? nextState;
    final candidates = <AlertDecision>[];

    // Threshold comparison (urgent / alternative date).
    if (max == null) {
      suppressed
        ..add((AlertKind.urgent, SuppressionReason.noRule))
        ..add((AlertKind.alternativeDate, SuppressionReason.noRule));
    } else {
      final cmp = _compare(fare.total, max, rates, today);
      if (cmp == null) {
        suppressed
          ..add((AlertKind.urgent, SuppressionReason.exchangeRateUnavailable))
          ..add((AlertKind.alternativeDate, SuppressionReason.exchangeRateUnavailable));
      } else {
        final atOrBelow = cmp <= 0;
        nextState = ThresholdState(atOrBelow: atOrBelow, threshold: max);
        final previouslyBelow = thresholdState != null && thresholdState.atOrBelow && thresholdState.threshold == max;
        final kind = isExact ? AlertKind.urgent : AlertKind.alternativeDate;
        final otherKind = isExact ? AlertKind.alternativeDate : AlertKind.urgent;
        suppressed.add((
          otherKind,
          isExact ? SuppressionReason.outsideAlternativeWindow : SuppressionReason.outsideUserDates,
        ));

        if (!atOrBelow) {
          suppressed.add((kind, SuppressionReason.aboveMaxPrice));
        } else if (previouslyBelow) {
          suppressed.add((kind, SuppressionReason.alreadyBelowThreshold));
        } else if (isExact) {
          candidates.add(_decision(AlertKind.urgent, watchId, fare));
        } else {
          final shift = placement.shift;
          final inWindow = inboundWindow != null &&
              shift != null &&
              rule.alternativeDateDays > 0 &&
              placement.daysOutside <= rule.alternativeDateDays;
          if (!inWindow) {
            suppressed.add((kind, SuppressionReason.outsideAlternativeWindow));
          } else {
            final cheaper =
                bestExactDateTotal == null ? true : (_compare(fare.total, bestExactDateTotal, rates, today) ?? 1) < 0;
            if (!cheaper) {
              suppressed.add((kind, SuppressionReason.notCheaperThanExactDates));
            } else {
              candidates.add(AlertDecision(
                kind: AlertKind.alternativeDate,
                watchId: watchId,
                fare: fare,
                idempotencyKey: _key(AlertKind.alternativeDate, watchId, fare),
                previousTotal: bestExactDateTotal,
                dayShift: shift,
              ));
            }
          }
        }
      }
    }

    // Ordinary drop versus the last comparable observation (same key).
    final previous = previousComparableTotal;
    if (previous == null) {
      suppressed.add((AlertKind.priceDrop, SuppressionReason.noPreviousComparable));
    } else if (previous.currency != fare.total.currency || !previous.isPositive) {
      // Different currency means a different comparability key upstream.
      suppressed.add((AlertKind.priceDrop, SuppressionReason.noPreviousComparable));
    } else if (fare.total >= previous) {
      suppressed.add((AlertKind.priceDrop, SuppressionReason.priceNotLower));
    } else if (!_dropAtLeast(previous, fare.total, rule.dropThresholdBasisPoints)) {
      suppressed.add((AlertKind.priceDrop, SuppressionReason.dropBelowThreshold));
    } else {
      final last = history.lastDropAlertAt;
      if (last != null && isWithin(last, now, rule.dropCooldown)) {
        suppressed.add((AlertKind.priceDrop, SuppressionReason.cooldown));
      } else {
        candidates.add(AlertDecision(
          kind: AlertKind.priceDrop,
          watchId: watchId,
          fare: fare,
          idempotencyKey: _key(AlertKind.priceDrop, watchId, fare),
          previousTotal: previous,
          dropBasisPoints: _dropBasisPoints(previous, fare.total),
        ));
      }
    }

    if (candidates.isEmpty) {
      return AlertEvaluation(suppressed: suppressed, nextThresholdState: nextState);
    }
    candidates.sort((a, b) => a.kind.index.compareTo(b.kind.index));
    final chosen = candidates.first;
    for (final other in candidates.skip(1)) {
      suppressed.add((other.kind, SuppressionReason.supersededByHigherPriority));
    }
    if (history.alertsInLast24h >= rule.maxAlertsPer24h) {
      suppressed.add((chosen.kind, SuppressionReason.dailyLimit));
      // Keep "not yet alerted" so a crossing is not lost to the cap.
      final keepState = chosen.kind == AlertKind.priceDrop ? nextState : thresholdState;
      return AlertEvaluation(suppressed: suppressed, nextThresholdState: keepState);
    }
    return AlertEvaluation(decision: chosen, suppressed: suppressed, nextThresholdState: nextState);
  }

  static int? _compare(Money a, Money b, ExchangeRateSnapshot? rates, TravelDate today) {
    if (a.currency == b.currency) return a.compareTo(b);
    if (rates == null || !rates.isUsableOn(today)) return null;
    return rates.compare(a, b);
  }

  /// Exact: (previous - current) * 10000 >= bp * previous.
  static bool _dropAtLeast(Money previous, Money current, int basisPoints) {
    final drop = BigInt.from(previous.minorUnits - current.minorUnits) * BigInt.from(10000);
    return drop >= BigInt.from(basisPoints) * BigInt.from(previous.minorUnits);
  }

  static int _dropBasisPoints(Money previous, Money current) =>
      ((BigInt.from(previous.minorUnits - current.minorUnits) * BigInt.from(10000)) ~/ BigInt.from(previous.minorUnits))
          .toInt();

  /// Where [actual] sits relative to the user's windows.
  /// `daysOutside` is the larger per-direction distance beyond a window edge.
  static ({bool inSelection, int daysOutside, (int, int)? shift}) _placement(
    DateWindow outbound,
    DateWindow? inbound,
    DateCombination actual,
  ) {
    final outShift = outbound.date.daysUntil(actual.outbound);
    final outOutside = outShift.abs() - outbound.flexDays;
    final actualIn = actual.inbound;
    if (inbound == null || actualIn == null) {
      final outside = outOutside > 0 ? outOutside : 0;
      return (inSelection: outside == 0 && inbound == null && actualIn == null, daysOutside: outside, shift: null);
    }
    final inShift = inbound.date.daysUntil(actualIn);
    final inOutside = inShift.abs() - inbound.flexDays;
    final outside = [outOutside, inOutside, 0].reduce((a, b) => a > b ? a : b);
    return (inSelection: outside == 0, daysOutside: outside, shift: (outShift, inShift));
  }

  static AlertDecision _decision(AlertKind kind, String watchId, ObservedFare fare) => AlertDecision(
        kind: kind,
        watchId: watchId,
        fare: fare,
        idempotencyKey: _key(kind, watchId, fare),
      );

  static String _key(AlertKind kind, String watchId, ObservedFare fare) =>
      '${kind.name}|$watchId|${fare.comparabilityKey}|${fare.observedAt.toUtc().toIso8601String()}';
}
