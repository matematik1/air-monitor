import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';

import 'exchange_rate_service.dart';
import 'live_prices.dart';
import 'search_service.dart';

final class WatchCheckResult {
  const WatchCheckResult({
    required this.watchId,
    required this.recorded,
    required this.alert,
    required this.error,
    this.liveProblem,
    this.isLive = false,
    this.flightMissing = false,
  });

  final String watchId;
  final int recorded;
  final AlertKind? alert;

  /// `null` when at least one answer came back.
  final ProviderErrorCode? error;

  /// Why the price could not be confirmed live; `null` when it was, or when
  /// this device has no live source.
  final LiveProblem? liveProblem;

  /// At least one price was read from the live search just now.
  final bool isLive;

  /// The live search answered, but without the flight this watch follows.
  final bool flightMissing;

  WatchCheckResult withLiveProblem(LiveProblem problem) => WatchCheckResult(
    watchId: watchId,
    recorded: recorded,
    alert: alert,
    error: error,
    liveProblem: problem,
  );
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
    this.live,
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

  /// Confirms prices at the moment of the check; `null` in the background
  /// worker, which has no browser view.
  final LivePrices? live;
  final AlertEvaluator evaluator;
  final SearchLimits limits;

  /// A single watch may be checked by hand this often (PLAN 4.7).
  final Duration minManualInterval;
  final DateTime Function() _clock;

  static const Duration regularInterval = Duration(hours: 20);

  /// Live prices are asked for more often than cached ones change.
  static const Duration liveInterval = Duration(hours: 6);

  /// Live page views per check of one watch: the chosen dates and the two
  /// cheapest other ones.
  static const int maxLivePages = 3;

  /// A failed check is repeated no sooner than this.
  static const Duration retryInterval = Duration(hours: 1);

  /// Regular pass over all active watches that are due. [force] ignores the
  /// interval, e.g. for tests.
  /// [profileIds] limits it to the people using this device now.
  Future<List<WatchCheckResult>> runDue({bool force = false, Set<String>? profileIds}) async {
    final now = _clock();
    await watches.expireOutdated(today: TravelDate.fromDateTime(now));
    await observations.applyRetention();
    final results = <WatchCheckResult>[];
    LiveProblem? liveProblem;
    if (search.registry.providers.isEmpty && live == null) return results;
    final interval = live == null ? regularInterval : liveInterval;
    for (final watch in await watches.listActive(profileIds: profileIds)) {
      final last = watch.lastSuccessAt;
      if (!force && last != null && isWithin(last, now, interval)) continue;
      final tried = watch.lastCheckedAt;
      final failed = watch.lastErrorCode != null;
      if (!force && failed && tried != null && isWithin(tried, now, retryInterval)) continue;
      // What stopped the live search for one watch stops it for all.
      final result = await _guarded(watch, useLive: liveProblem == null);
      liveProblem ??= switch (result.liveProblem) {
        LiveProblem.unsupported || LiveProblem.noPrices => null,
        final problem => problem,
      };
      results.add(
        result.liveProblem == null && liveProblem != null && !result.isLive
            ? result.withLiveProblem(liveProblem)
            : result,
      );
    }
    return results;
  }

  /// [retry] repeats a check whose live part failed for a reason the user has
  /// just fixed; the live source keeps its own limits.
  Future<(WatchCheckResult?, CheckRefusal?)> checkNow({
    required String profileId,
    required String watchId,
    bool retry = false,
  }) async {
    final watch = await watches.find(profileId: profileId, watchId: watchId);
    if (watch == null) return (null, CheckRefusal.notFound);
    if (live == null && search.registry.eligibleFor(watch.criteria).isEmpty) return (null, CheckRefusal.noProvider);
    final last = watch.lastCheckedAt;
    if (!retry && last != null && isWithin(last, _clock(), minManualInterval)) {
      return (null, CheckRefusal.tooSoon);
    }
    return (await _guarded(watch), null);
  }

  /// Stores a price the user saw on the seller's site and applies the same
  /// alert rules to it.
  Future<WatchCheckResult?> addManualPrice({required StoredWatch watch, required FoundFare fare}) async {
    if (fare.offer.dataKind != ProviderDataKind.manual) throw ArgumentError('Not a manual price');
    return _process(watch, [fare], error: null);
  }

  /// The user's dates plus, for round trips with a max price, neighbours
  /// within the alternative window, bounded by the 31-pair limit.
  List<DateCombination> datesFor(StoredWatch watch) {
    final today = TravelDate.fromDateTime(_clock());
    final criteria = watch.criteria;
    final own = criteria.dateCombinations(today: today).take(limits.maxDateCombinations).toList();
    if (watch.flight != null) return own;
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

  /// One broken watch must not keep the others from being checked.
  Future<WatchCheckResult> _guarded(StoredWatch watch, {bool useLive = true}) async {
    try {
      return await _check(watch, useLive: useLive);
    } on Object {
      const error = ProviderErrorCode.internal;
      await watches.recordCheck(
        profileId: watch.profileId,
        watchId: watch.id,
        checkedAt: _clock().toUtc(),
        errorCode: error.name,
      );
      return WatchCheckResult(watchId: watch.id, recorded: 0, alert: null, error: error);
    }
  }

  Future<WatchCheckResult> _check(StoredWatch watch, {required bool useLive}) async {
    SearchProgress? last;
    await for (final progress in search.search(watch.criteria, datesFor(watch))) {
      last = progress;
    }
    final progress = last;
    final flight = watch.flight;
    bool follows(FoundFare f) => flight == null || flight.matches(f.offer);
    final cached = (progress?.fares ?? const <FoundFare>[]).where(follows).toList();
    final (confirmed, liveProblem) = useLive
        ? await _confirm(watch, cached)
        : (const <DateCombination, LiveFound>{}, null);
    final checkedAt = _clock().toUtc();
    ProviderErrorCode? error;
    if (confirmed.isNotEmpty) {
      error = null;
    } else if (progress == null || progress.total == 0) {
      error = ProviderErrorCode.unavailable;
    } else if (progress.fares.isEmpty && progress.errors.isNotEmpty) {
      error = progress.errors.values.first.code;
    }
    // Where the live search answered, a price somebody saw earlier no longer
    // counts: it must neither enter the history nor cause an alert.
    final fares = [
      ...cached.where((f) => !confirmed.containsKey(f.query.dates)),
      for (final found in confirmed.values) ...found.fares.where(follows),
    ];
    final result = await _process(
      watch,
      _cheapestPerKey(fares),
      error: error,
      liveProblem: liveProblem,
      isLive: confirmed.isNotEmpty,
      flightMissing: flight != null && confirmed.isNotEmpty && fares.isEmpty,
    );
    // Last, so that a check counts as done only when its prices are stored.
    await watches.recordCheck(
      profileId: watch.profileId,
      watchId: watch.id,
      checkedAt: checkedAt,
      errorCode: error?.name,
    );
    return result;
  }

  /// Asks the live search about the dates the user chose and, when a cached
  /// prices for other dates are lower, about those too.
  Future<(Map<DateCombination, LiveFound>, LiveProblem?)> _confirm(StoredWatch watch, List<FoundFare> cached) async {
    final live = this.live;
    if (live == null) return (const <DateCombination, LiveFound>{}, null);
    final today = TravelDate.fromDateTime(_clock());
    final criteria = watch.criteria;
    final chosen = DateCombination(criteria.outbound.date, criteria.inbound?.date);
    final dates = {
      if (!chosen.outbound.isBefore(today)) chosen,
      for (final f in cached)
        if (!f.offer.isSplitTicket && !f.offer.isDemo) f.query.dates,
    }.take(maxLivePages);
    final found = <DateCombination, LiveFound>{};
    LiveProblem? problem;
    for (final d in dates) {
      final result = await live.check(ProviderQuery(criteria: criteria, dates: d, requestId: 'live'));
      switch (result) {
        case LiveFound():
          found[d] = result;
        case LiveFailed(problem: final p):
          problem = p;
      }
      if (problem != null) break; // the next page would fail the same way
    }
    return (found, problem);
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
    LiveProblem? liveProblem,
    bool isLive = false,
    bool flightMissing = false,
  }) async {
    final now = _clock();
    final today = TravelDate.fromDateTime(now);
    // Fetched first: nothing slow may happen inside the transaction.
    final snapshot = fares.isEmpty ? null : await rates.current();
    // A price without its alert would make the drop look old next time.
    return observations.atomically(() => _store(watch, fares, now, today, snapshot, error, liveProblem, isLive, flightMissing));
  }

  Future<WatchCheckResult> _store(
    StoredWatch watch,
    List<FoundFare> fares,
    DateTime now,
    TravelDate today,
    ExchangeRateSnapshot? snapshot,
    ProviderErrorCode? error,
    LiveProblem? liveProblem,
    bool isLive,
    bool flightMissing,
  ) async {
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
          ageUncertainty: offer.ageUncertainty ?? Duration.zero,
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
    // A cached find repeats until somebody searches again; what was already
    // reported must not hide something new.
    AlertKind? alert;
    if (fired.isNotEmpty) {
      final known = await deliveries.knownKeys(watch.id);
      fired.removeWhere((f) => known.contains(f.$1.idempotencyKey));
    }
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
    return WatchCheckResult(
      watchId: watch.id,
      recorded: recorded,
      alert: alert,
      error: error,
      liveProblem: liveProblem,
      isLive: isLive,
      flightMissing: flightMissing,
    );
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
