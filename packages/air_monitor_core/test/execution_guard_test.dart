import 'dart:async';
import 'dart:math';

import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_core/demo.dart';
import 'package:test/test.dart';

final class Scripted implements FlightSearchProvider {
  Scripted(this.script);

  final Future<SearchOutcome> Function(int call, ProviderQuery query) script;
  int calls = 0;

  @override
  final ProviderDescriptor descriptor = FakeProvider(clock: DateTime.now).descriptor;

  @override
  Future<SearchOutcome> search(ProviderQuery query) => script(++calls, query);
}

final query = ProviderQuery(
  criteria: SearchCriteria(
    origin: PlaceCode.airport('KRK'),
    destination: PlaceCode.airport('WAW'),
    tripType: TripType.oneWay,
    outbound: DateWindow(TravelDate(2027, 1, 20)),
    passengers: Passengers(adults: 1),
    market: MarketCode('UA'),
    displayCurrency: DisplayCurrency.eur,
  ),
  dates: DateCombination(TravelDate(2027, 1, 20)),
  requestId: 'r',
);

SearchFailure fail(ProviderErrorCode code, {Duration? retryAfter}) =>
    SearchFailure(FakeProvider.providerId, query, ProviderError(code, retryAfter: retryAfter));

SearchSuccess ok(ProviderQuery q) => SearchSuccess(SearchBatch(
      providerId: FakeProvider.providerId,
      dataKind: ProviderDataKind.demo,
      query: q,
      requestedAt: DateTime.utc(2026),
      receivedAt: DateTime.utc(2026),
      offers: const [],
    ));

void main() {
  late DateTime now;
  late List<Duration> waits;

  setUp(() {
    now = DateTime.utc(2026, 12, 26, 10);
    waits = [];
  });

  GuardedProvider guard(Scripted inner, {ExecutionLimits limits = const ExecutionLimits(minInterval: Duration.zero)}) =>
      GuardedProvider(
        inner,
        limits: limits,
        clock: () => now,
        random: Random(1),
        delay: (d) async {
          waits.add(d);
          now = now.add(d);
        },
      );

  test('retries a temporary failure with backoff, then succeeds', () async {
    final inner = Scripted((n, q) async => n < 3 ? fail(ProviderErrorCode.upstreamError) : ok(q));
    final g = guard(inner);
    expect(await g.search(query), isA<SearchSuccess>());
    expect(inner.calls, 3);
    expect(waits, hasLength(2));
    expect(waits[0].inMilliseconds, inInclusiveRange(400, 800));
    expect(waits[1].inMilliseconds, inInclusiveRange(800, 1600));
    expect(g.health.status, ProviderHealthStatus.healthy);
  });

  test('a clock set back does not turn pacing into days of waiting', () async {
    final g = guard(
      Scripted((n, q) async => ok(q)),
      limits: const ExecutionLimits(minInterval: Duration(seconds: 1)),
    );
    await g.search(query);
    now = now.subtract(const Duration(days: 3));
    await g.search(query);
    expect(waits.every((w) => w <= const Duration(seconds: 1)), isTrue);
  });

  test('does not retry a permanent failure', () async {
    final inner = Scripted((n, q) async => fail(ProviderErrorCode.responseRejected));
    await guard(inner).search(query);
    expect(inner.calls, 1);
  });

  test('honours a long Retry-After by pausing instead of blocking', () async {
    final inner = Scripted(
      (n, q) async => fail(ProviderErrorCode.rateLimited, retryAfter: const Duration(minutes: 5)),
    );
    final g = guard(inner);
    await g.search(query);
    expect(inner.calls, 1);
    expect(waits, isEmpty);
    expect(g.health.status, ProviderHealthStatus.paused);

    final second = await g.search(query);
    expect((second as SearchFailure).error.code, ProviderErrorCode.unavailable);
    expect(inner.calls, 1, reason: 'the paused source must not be called');
  });

  test('stops at the daily quota and resumes the next UTC day', () async {
    final inner = Scripted((n, q) async => ok(q));
    final g = guard(inner, limits: const ExecutionLimits(minInterval: Duration.zero, dailyQuota: 2));
    await g.search(query);
    await g.search(query);
    final third = await g.search(query);
    expect((third as SearchFailure).error.code, ProviderErrorCode.quotaExhausted);
    now = now.add(const Duration(days: 1));
    expect(await g.search(query), isA<SearchSuccess>());
  });

  test('opens the circuit after repeated failures and recovers', () async {
    var broken = true;
    final inner = Scripted((n, q) async => broken ? fail(ProviderErrorCode.responseRejected) : ok(q));
    final g = guard(inner, limits: const ExecutionLimits(minInterval: Duration.zero, failuresToOpen: 2));
    await g.search(query);
    await g.search(query);
    expect(g.health.status, ProviderHealthStatus.paused);
    broken = false;
    now = now.add(const Duration(minutes: 16));
    expect(await g.search(query), isA<SearchSuccess>());
    expect(g.health.status, ProviderHealthStatus.healthy);
  });

  test('times out a hanging adapter', () async {
    final inner = Scripted((n, q) => Completer<SearchOutcome>().future);
    final g = guard(inner,
        limits: const ExecutionLimits(
          minInterval: Duration.zero,
          timeout: Duration(milliseconds: 20),
          maxAttempts: 1,
        ));
    expect((await g.search(query) as SearchFailure).error.code, ProviderErrorCode.timeout);
  });

  test('never runs more than maxConcurrent searches', () async {
    var running = 0;
    var peak = 0;
    final inner = Scripted((n, q) async {
      running++;
      peak = max(peak, running);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      running--;
      return ok(q);
    });
    final g = guard(inner);
    await Future.wait([for (var i = 0; i < 7; i++) g.search(query)]);
    expect(inner.calls, 7);
    expect(peak, 2);
  });

  test('manual searches: 3 per minute, 30 per hour', () {
    final throttle = RequestThrottle(clock: () => now);
    expect([for (var i = 0; i < 3; i++) throttle.tryAcquire()], everyElement(isNull));
    expect(throttle.tryAcquire(), const Duration(minutes: 1));
    for (var i = 0; i < 27; i++) {
      now = now.add(const Duration(seconds: 61));
      expect(throttle.tryAcquire(), isNull);
    }
    now = now.add(const Duration(seconds: 61));
    expect(throttle.tryAcquire(), isNotNull);
  });
}
