import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';

import 'exchange_rate_service.dart';
import 'search_service.dart';

final class WatchCheckResult {
  const WatchCheckResult({
    required this.watchId,
    required this.recorded,
    required this.alert,
    required this.error,
  });

  final String watchId;
  final int recorded;
  final AlertKind? alert;

  /// `null` when at least one answer came back.
  final ProviderErrorCode? error;
}

enum CheckRefusal { notFound, noProvider, tooSoon }

/// Checks watches: asks the providers, stores what they found, evaluates the
/// alert rules and fills the notification outbox. Sending is separate, so a
/// crash in between never loses or duplicates an alert.
final class MonitorEngine {
  MonitorEngine({
    required this.watches,
    required this.observations,
    required this.deliveries,
    required this.preferences,
    required this.search,
    required this.rates,
    this.evaluator = const AlertEvaluator(),
    this.limits = const SearchLimits(),
    this.minManualInterval = const Duration(minutes: 15),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final WatchRepository watches;
  final ObservationRepository observations;
  final DeliveryRepository deliveries;
  final PreferencesRepository preferences;
  final SearchService search;
  final ExchangeRateService rates;
  final AlertEvaluator evaluator;
  final SearchLimits limits;

  /// A single watch may be checked by hand this often (PLAN 4.7).
  final Duration minManualInterval;
  final DateTime Function() _clock;

  static const Duration regularInterval = Duration(hours: 20);

  /// Regular pass over all active watches that are due. [force] ignores the
  /// interval, e.g. for tests.
  Future<List<WatchCheckResult>> runDue({bool force = false}) async {
    final now = _clock();
    await watches.expireOutdated(today: TravelDate.fromDateTime(now));
    await observations.applyRetention();
    final results = <WatchCheckResult>[];
    if (search.registry.providers.isEmpty) return results;
    for (final watch in await watches.listActive()) {
      final last = watch.lastSuccessAt;
      if (!force && last != null && now.toUtc().difference(last) < regularInterval) continue;
      results.add(await _check(watch));
    }
    return results;
  }

  Future<(WatchCheckResult?, CheckRefusal?)> checkNow({required String profileId, required String watchId}) async {
    final watch = await watches.find(profileId: profileId, watchId: watchId);
    if (watch == null) return (null, CheckRefusal.notFound);
    if (search.registry.eligibleFor(watch.criteria).isEmpty) return (null, CheckRefusal.noProvider);
    final last = watch.lastCheckedAt;
    if (last != null && _clock().toUtc().difference(last) < minManualInterval) {
      return (null, CheckRefusal.tooSoon);
    }
    return (await _check(watch), null);
  }

  /// Stores a price the user saw on the seller's site and applies the same
  /// alert rules to it.
  Future<WatchCheckResult?> addManualPrice({
    required StoredWatch watch,
    required FoundFare fare,
  }) async {
    if (fare.offer.dataKind != ProviderDataKind.manual) throw ArgumentError('Not a manual price');
    return _process(watch, [fare], error: null);
  }

  /// The user's dates plus, for round trips with a max price, neighbours
  /// within the alternative window, bounded by the 31-pair limit.
  List<DateCombination> datesFor(StoredWatch watch) {
    final today = TravelDate.fromDateTime(_clock());
    final criteria = watch.criteria;
    final own = criteria.dateCombinations(today: today);
    final inbound = criteria.inbound;
    final extra = watch.rule.alternativeDateDays;
    if (inbound == null || extra == 0 || watch.rule.urgentMaxTotal == null) return own;
    final result = {...own};
    for (final out in DateWindow(criteria.outbound.date, flexDays: criteria.outbound.flexDays + extra).dates) {
      if (out.isBefore(today)) continue;
      for (final back in DateWindow(inbound.date, flexDays: inbound.flexDays + extra).dates) {
        if (result.length >= limits.maxDateCombinations) return result.toList();
        if (!back.isBefore(out)) result.add(DateCombination(out, back));
      }
    }
    return result.toList();
  }

  Future<WatchCheckResult> _check(StoredWatch watch) async {
    SearchProgress? last;
    await for (final progress in search.search(watch.criteria, datesFor(watch))) {
      last = progress;
    }
    final progress = last;
    final checkedAt = _clock().toUtc();
    ProviderErrorCode? error;
    if (progress == null || progress.total == 0) {
      error = ProviderErrorCode.unavailable;
    } else if (progress.fares.isEmpty && progress.errors.isNotEmpty) {
      error = progress.errors.values.first.code;
    }
    await watches.recordCheck(
      profileId: watch.profileId,
      watchId: watch.id,
      checkedAt: checkedAt,
      errorCode: error?.name,
    );
    return _process(watch, _cheapestPerKey(progress?.fares ?? const []), error: error);
  }

  /// One fare per provider, dates and stop pattern: the cheapest.
  static List<FoundFare> _cheapestPerKey(List<FoundFare> fares) {
    final best = <String, FoundFare>{};
    for (final fare in fares) {
      if (fare.offer.isDemo) continue;
      final key = ComparabilityKey.of(fare.query, fare.offer);
      final known = best[key];
      if (known == null || fare.offer.price.total < known.offer.price.total) best[key] = fare;
    }
    return best.values.toList();
  }

  Future<WatchCheckResult> _process(
    StoredWatch watch,
    List<FoundFare> fares, {
    required ProviderErrorCode? error,
  }) async {
    final now = _clock();
    final today = TravelDate.fromDateTime(now);
    final snapshot = fares.isEmpty ? null : await rates.current();
    final history = await deliveries.history(watch.id);
    final ownDates = watch.criteria.dateCombinations(today: today).toSet();
    final bestOwn = _best(fares.where((f) => ownDates.contains(f.query.dates)), snapshot);

    final fired = <(AlertDecision, String, FoundFare)>[];
    final states = <(String, ThresholdState)>[];
    var recorded = 0;
    for (final fare in fares) {
      final offer = fare.offer;
      final key = ComparabilityKey.of(fare.query, offer);
      final previous = await observations.lastComparableTotal(
        profileId: watch.profileId,
        watchId: watch.id,
        comparabilityKey: key,
        before: offer.observedAt,
      );
      final observationId = await observations.record(
        profileId: watch.profileId,
        watchId: watch.id,
        query: fare.query,
        offer: offer,
      );
      if (observationId == null) continue; // the watch was deleted meanwhile
      recorded++;
      final evaluation = evaluator.evaluate(
        watchId: watch.id,
        rule: watch.rule,
        outboundWindow: watch.criteria.outbound,
        inboundWindow: watch.criteria.inbound,
        fare: ObservedFare(
          comparabilityKey: key,
          dates: fare.query.dates,
          total: offer.price.total,
          observedAt: offer.observedAt,
          dataKind: offer.dataKind,
          nature: offer.nature,
        ),
        now: now,
        today: today,
        previousComparableTotal: previous,
        thresholdState: await deliveries.thresholdState(watch.id, key),
        bestExactDateTotal: bestOwn,
        history: history,
        rates: snapshot,
      );
      final next = evaluation.nextThresholdState;
      if (next != null) states.add((key, next));
      final decision = evaluation.decision;
      if (decision != null) fired.add((decision, observationId, fare));
    }

    // One message per check: the most important kind, then the lowest price.
    AlertKind? alert;
    if (fired.isNotEmpty) {
      fired.sort((a, b) {
        final byKind = a.$1.kind.index.compareTo(b.$1.kind.index);
        if (byKind != 0) return byKind;
        return _compare(a.$3.offer.price.total, b.$3.offer.price.total, snapshot);
      });
      final (decision, observationId, _) = fired.first;
      alert = decision.kind;
      final settings = await preferences.notifications(watch.profileId);
      final channels = {
        if (settings.system) NotificationChannel.system,
        if (settings.telegram) NotificationChannel.telegram,
      };
      final local = now.toLocal();
      await deliveries.enqueue(
        profileId: watch.profileId,
        decision: decision,
        observationId: observationId,
        channels: channels,
        extraDates: fired.where((f) => f.$1.kind == decision.kind).length - 1,
        notBefore: settings.isQuietAt(local) ? settings.quietEnd(local) : null,
      );
    }
    // Saved after the outbox so that a crash repeats the alert decision, and
    // the idempotency key then prevents a duplicate message.
    for (final (key, state) in states) {
      await deliveries.saveThresholdState(watch.id, key, state);
    }
    return WatchCheckResult(watchId: watch.id, recorded: recorded, alert: alert, error: error);
  }

  static Money? _best(Iterable<FoundFare> fares, ExchangeRateSnapshot? rates) {
    Money? best;
    for (final fare in fares) {
      final total = fare.offer.price.total;
      if (best == null || _compare(total, best, rates) < 0) best = total;
    }
    return best;
  }

  static int _compare(Money a, Money b, ExchangeRateSnapshot? rates) =>
      a.currency == b.currency ? a.compareTo(b) : rates?.compare(a, b) ?? a.currency.code.compareTo(b.currency.code);
}
