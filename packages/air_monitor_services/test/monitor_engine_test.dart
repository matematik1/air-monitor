import 'dart:io';

import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:air_monitor_services/air_monitor_services.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

/// Test double with real-source semantics; prices are set per date pair.
final class ScriptedSource implements FlightSearchProvider {
  ScriptedSource(this.clock);

  final DateTime Function() clock;
  Map<String, String> prices = {};
  Duration? uncertainty;
  ProviderErrorCode? failure;
  final List<String> asked = [];

  @override
  final ProviderDescriptor descriptor = AviasalesProvider(baseUrl: Uri.parse('https://prices.example.workers.dev'))
      .descriptor;

  @override
  Future<SearchOutcome> search(ProviderQuery query) async {
    asked.add(query.dates.signature);
    final code = failure;
    if (code != null) return SearchFailure(descriptor.id, query, ProviderError(code));
    final price = prices[query.dates.signature];
    return SearchSuccess(
      SearchBatch(
        providerId: descriptor.id,
        dataKind: ProviderDataKind.live,
        query: query,
        requestedAt: clock(),
        receivedAt: clock(),
        offers: [if (price != null) _offer(query, price)],
      ),
    );
  }

  FareOffer _offer(ProviderQuery q, String price, {String? number}) {
    Leg leg(String from, String to, TravelDate d) {
      final t = DateTime.utc(d.year, d.month, d.day, 8);
      return Leg.summary(
        Segment(
          carrier: 'W6',
          flightNumber: number,
          from: from,
          to: to,
          departure: ScheduledTime(utc: t, utcOffsetMinutes: 0),
          arrival: ScheduledTime(utc: t.add(const Duration(hours: 2)), utcOffsetMinutes: 0),
        ),
        stops: 0,
      );
    }

    final back = q.dates.inbound;
    return FareOffer(
      providerId: descriptor.id,
      dataKind: ProviderDataKind.live,
      nature: PriceNature.cachedObservation,
      granularity: PriceGranularity.cheapestForDates,
      itinerary: Itinerary(
        outbound: leg('KRK', 'BCN', q.dates.outbound),
        inbound: back == null ? null : leg('BCN', 'KRK', back),
      ),
      price: FarePrice(total: Money.parse(price, Currency.eur), passengerCount: 1),
      conditions: const FareConditions(cabin: CabinClass.economy),
      seller: SellerLink.parse(
        'https://www.aviasales.com/search/x',
        sellerName: 'Aviasales',
        allowedHosts: descriptor.sellerHosts,
      ),
      observedAt: clock().subtract(const Duration(hours: 2)),
      ageUncertainty: uncertainty,
    );
  }
}

/// Live answers per date pair; other dates have no flights.
final class ScriptedLive implements LivePrices {
  ScriptedLive(this.source, this.clock);

  final ScriptedSource source;
  final DateTime Function() clock;
  Map<String, String> prices = {};

  /// Prices per flight number of W6, whatever the dates.
  Map<String, String> flights = {};
  LiveProblem? problem;
  final List<String> asked = [];

  @override
  Future<LiveResult> check(ProviderQuery query) async {
    asked.add(query.dates.signature);
    if (problem case final p?) return LiveFailed(p);
    final price = prices[query.dates.signature];
    final seen = [
      if (price != null) source._offer(query, price),
      for (final MapEntry(key: number, value: total) in flights.entries) source._offer(query, total, number: number),
    ];
    return LiveFound(
      query: query,
      observedAt: clock(),
      page: Uri.parse('https://www.google.com/travel/flights'),
      fares: [
        for (final o in seen)
          FoundFare(
            query,
            FareOffer(
              providerId: GoogleFlightsLive.providerId,
              dataKind: ProviderDataKind.live,
              granularity: PriceGranularity.cheapestForDates,
              itinerary: o.itinerary,
              price: o.price,
              conditions: o.conditions,
              seller: o.seller,
              observedAt: clock(),
            ),
          ),
      ],
    );
  }
}

void main() {
  late Directory dir;
  late AppDatabase db;
  late DateTime now;
  late ScriptedSource source;
  late MonitorEngine engine;
  late MonitorEngine Function(LivePrices? live) build;
  late StoredProfile profile;

  setUp(() async {
    now = DateTime.utc(2026, 12, 26, 10);
    DateTime clock() => now;
    dir = await Directory.systemTemp.createTemp('air_monitor_mon_');
    db = await openEncryptedDatabase(File('${dir.path}${Platform.pathSeparator}t.db'), DatabaseKey.generate());
    profile = await ProfileRepository(
      db,
      clock: clock,
    ).createGuest(locale: 'uk', displayCurrency: DisplayCurrency.eur, market: MarketCode('UA'));
    source = ScriptedSource(clock);
    build = (live) => MonitorEngine(
      live: live,
      watches: WatchRepository(db, clock: clock),
      observations: ObservationRepository(db, clock: clock),
      deliveries: DeliveryRepository(db, clock: clock),
      preferences: PreferencesRepository(db, clock: clock),
      search: SearchService(ProviderRegistry([source], allowDemo: false), clock: clock),
      rates: ExchangeRateService(
        ExchangeRateRepository(db),
        clock: clock,
        http: RestrictedHttp(
          allowedHosts: {ExchangeRateService.host},
          client: MockClient((_) async => http.Response('[{"cc":"EUR","rate":50,"exchangedate":"26.12.2026"}]', 200)),
        ),
      ),
      clock: clock,
    );
    engine = build(null);
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  Future<StoredWatch> newWatch({
    bool roundTrip = false,
    String? max,
    DisplayCurrency currency = DisplayCurrency.eur,
    int flex = 0,
    FlightChoice? flight,
  }) async => (await engine.watches.create(
    profileId: profile.id,
    criteria: SearchCriteria(
      origin: PlaceCode.airport('KRK'),
      destination: PlaceCode.airport('BCN'),
      tripType: roundTrip ? TripType.roundTrip : TripType.oneWay,
      outbound: DateWindow(TravelDate(2027, 2, 10), flexDays: flex),
      inbound: roundTrip ? DateWindow(TravelDate(2027, 2, 17)) : null,
      passengers: Passengers(adults: 1),
      market: MarketCode('UA'),
      displayCurrency: currency,
    ),
    rule: AlertRule(urgentMaxTotal: max == null ? null : Money.parse(max, currency.currency)),
    flight: flight,
    today: TravelDate(2026, 12, 26),
  ) as WatchCreated).watch;

  Future<WatchCheckResult> nextDay() async {
    now = now.add(const Duration(days: 1));
    return (await engine.runDue()).single;
  }

  test('a drop of 4% or more alerts once, a smaller one does not', () async {
    await newWatch();
    source.prices = {'2027-02-10': '100.00'};
    expect((await engine.runDue()).single.alert, isNull, reason: 'first price has nothing to compare with');
    source.prices = {'2027-02-10': '97.00'};
    expect((await nextDay()).alert, isNull);
    source.prices = {'2027-02-10': '93.00'};
    expect((await nextDay()).alert, AlertKind.priceDrop);
    expect((await engine.deliveries.due(channels: NotificationChannel.values.toSet())).single.previousMinor, 9700);
  });

  test('checks each watch once a day', () async {
    await newWatch();
    expect(await engine.runDue(), hasLength(1));
    now = now.add(const Duration(hours: 5));
    expect(await engine.runDue(), isEmpty);
  });

  test('a clock that jumps ahead and back costs neither the watch nor its history', () async {
    final id = (await newWatch()).id;
    source.prices = {'2027-02-10': '100.00'};
    await engine.runDue();
    final right = now;
    now = DateTime.utc(2027, 9, 1);
    await engine.runDue();
    now = right.add(const Duration(minutes: 30));
    expect(await engine.runDue(force: true), hasLength(1));
    final watch = (await engine.watches.find(profileId: profile.id, watchId: id))!;
    expect(watch.status, WatchStatus.active);
    expect(await engine.observations.history(profileId: profile.id, watchId: id), isNotEmpty);
  });

  test('a clock that jumps leaves paused watches paused', () async {
    final id = (await newWatch()).id;
    await engine.watches.setStatus(profileId: profile.id, watchId: id, status: WatchStatus.paused);
    final right = now;
    now = DateTime.utc(2027, 9, 1);
    await engine.runDue();
    now = right;
    await engine.runDue();
    expect((await engine.watches.find(profileId: profile.id, watchId: id))!.status, WatchStatus.paused);
  });

  test('devices in two time zones agree that a trip is over', () async {
    final id = (await newWatch()).id;
    Future<WatchStatus> on(int day) async {
      await engine.watches.expireOutdated(today: TravelDate(2027, 2, day));
      return (await engine.watches.find(profileId: profile.id, watchId: id))!.status;
    }

    expect([await on(11), await on(10), await on(9), await on(8)], [
      WatchStatus.expired,
      WatchStatus.expired,
      WatchStatus.expired,
      WatchStatus.active,
    ]);
  });

  test('a time left in the future does not block checks', () async {
    final id = (await newWatch()).id;
    source.prices = {'2027-02-10': '100.00'};
    await engine.watches.recordCheck(
      profileId: profile.id,
      watchId: id,
      checkedAt: now.add(const Duration(days: 90)),
    );
    expect(await engine.runDue(), hasLength(1));
  });

  test('old history still goes once a new date has proved to be right', () async {
    final id = (await newWatch()).id;
    source.prices = {'2027-02-10': '100.00'};
    await engine.runDue();
    source.prices = {};
    now = now.add(const Duration(days: 20));
    await engine.runDue();
    expect(await engine.observations.history(profileId: profile.id, watchId: id), hasLength(1));
    now = now.add(const Duration(days: 4));
    await engine.runDue();
    expect(await engine.observations.history(profileId: profile.id, watchId: id), isEmpty);
  });

  test('a price of unknown age that returns to an earlier value is news', () async {
    final id = (await newWatch()).id;
    source.uncertainty = const Duration(days: 7);
    source.prices = {'2027-02-10': '100.00'};
    await engine.runDue();
    source.prices = {'2027-02-10': '90.00'};
    await nextDay();
    source.prices = {'2027-02-10': '100.00'};
    await nextDay();
    final history = await engine.observations.history(profileId: profile.id, watchId: id);
    expect([for (final o in history) o.total.minorUnits], [10000, 9000, 10000]);
  });

  test('a price of unknown age causes no alert and is stored once', () async {
    final id = (await newWatch(max: '100.00')).id;
    source
      ..prices = {'2027-02-10': '50.00'}
      ..uncertainty = const Duration(days: 7);
    expect((await engine.runDue()).single.alert, isNull);
    expect((await nextDay()).alert, isNull);
    expect(await engine.observations.history(profileId: profile.id, watchId: id), hasLength(1));
  });

  test('only people using the device now are checked and notified', () async {
    await newWatch(max: '100.00');
    source.prices = {'2027-02-10': '50.00'};
    expect(await engine.runDue(profileIds: {'someone-else'}), isEmpty);
    expect((await engine.runDue(profileIds: {profile.id})).single.alert, AlertKind.urgent);
    final channels = NotificationChannel.values.toSet();
    expect(await engine.deliveries.due(channels: channels, profileIds: {'someone-else'}), isEmpty);
    expect(await engine.deliveries.due(channels: channels, profileIds: {profile.id}), isNotEmpty);
  });

  test('urgent alert fires on crossing the max price, not every day', () async {
    await newWatch(max: '60');
    source.prices = {'2027-02-10': '59.00'};
    expect((await engine.runDue()).single.alert, AlertKind.urgent);
    expect((await nextDay()).alert, isNull);
    source.prices = {'2027-02-10': '80.00'};
    expect((await nextDay()).alert, isNull);
    source.prices = {'2027-02-10': '60.00'};
    expect((await nextDay()).alert, AlertKind.urgent, reason: 'crossed again');
  });

  test('max price in hryvnia is compared through the NBU rate', () async {
    await newWatch(max: '3000', currency: DisplayCurrency.uah);
    source.prices = {'2027-02-10': '60.00'}; // 60 EUR * 50 = 3000 UAH
    expect((await engine.runDue()).single.alert, AlertKind.urgent);
  });

  test('a flexible window sends one message for all cheap dates', () async {
    await newWatch(max: '60', flex: 2);
    source.prices = {'2027-02-08': '55.00', '2027-02-09': '41.00', '2027-02-10': '58.00', '2027-02-11': '70.00'};
    expect((await engine.runDue()).single.alert, AlertKind.urgent);
    final sent = (await engine.deliveries.due(channels: NotificationChannel.values.toSet())).single;
    expect(sent.extraDates, 2);
    final o = await engine.observations.find(profileId: profile.id, observationId: sent.observationId!);
    expect(o!.total, Money.parse('41.00', Currency.eur));
  });

  test('round trip looks one day around and reports a cheaper neighbour', () async {
    await newWatch(roundTrip: true, max: '100');
    source.prices = {'2027-02-10/2027-02-17': '120.00', '2027-02-11/2027-02-17': '90.00'};
    final result = (await engine.runDue()).single;
    expect(source.asked, hasLength(9));
    expect(result.alert, AlertKind.alternativeDate);
  });

  test('a failed check keeps the last success and stores nothing', () async {
    final w = await newWatch();
    source.prices = {'2027-02-10': '100.00'};
    await engine.runDue();
    source.failure = ProviderErrorCode.timeout;
    final result = await nextDay();
    expect(result.error, ProviderErrorCode.timeout);
    final stored = (await engine.watches.find(profileId: profile.id, watchId: w.id))!;
    expect(stored.lastSuccessAt, DateTime.utc(2026, 12, 26, 10));
    expect(stored.lastErrorCode, 'timeout');
    expect(await engine.observations.history(profileId: profile.id, watchId: w.id), hasLength(1));
  });

  test('manual check is limited and scoped to the owner', () async {
    final w = await newWatch();
    expect((await engine.checkNow(profileId: 'someone-else', watchId: w.id)).$2, CheckRefusal.notFound);
    expect((await engine.checkNow(profileId: profile.id, watchId: w.id)).$1, isNotNull);
    now = now.add(const Duration(minutes: 5));
    expect((await engine.checkNow(profileId: profile.id, watchId: w.id)).$2, CheckRefusal.tooSoon);
  });

  test('a failed check is repeated after an hour, not on every pass', () async {
    await newWatch();
    source.failure = ProviderErrorCode.timeout;
    expect(await engine.runDue(), hasLength(1));
    now = now.add(const Duration(minutes: 30));
    expect(await engine.runDue(), isEmpty);
    now = now.add(const Duration(minutes: 31));
    expect(await engine.runDue(), hasLength(1));
  });

  group('with live prices', () {
    late ScriptedLive live;

    setUp(() {
      live = ScriptedLive(source, () => now);
      engine = build(live);
    });

    test('the live price replaces what others found earlier', () async {
      final watch = await newWatch(max: '100');
      final day = watch.criteria.outbound.date.toIso();
      source.prices = {day: '40.00'};
      live.prices = {day: '120.00'};
      final result = (await engine.runDue()).single;
      expect((result.isLive, result.alert), (true, null));
      final stored = await engine.observations.history(profileId: profile.id, watchId: watch.id);
      expect(stored.map((o) => (o.providerId, o.total.toDecimalString())), [('google_flights', '120.00')]);
    });

    test('alerts on a live price and checks again after six hours', () async {
      final watch = await newWatch(max: '100');
      final day = watch.criteria.outbound.date.toIso();
      live.prices = {day: '99.00'};
      expect((await engine.runDue()).single.alert, AlertKind.urgent);
      now = now.add(const Duration(hours: 5));
      expect(await engine.runDue(), isEmpty);
      now = now.add(const Duration(hours: 2));
      expect(await engine.runDue(), hasLength(1));
    });

    test('confirms the cheapest other dates, at most three pages', () async {
      final watch = await newWatch(flex: 3);
      final d = watch.criteria.outbound.date;
      source.prices = {for (var i = -3; i <= 3; i++) d.addDays(i).toIso(): '${50 + i}.00'};
      await engine.runDue();
      expect(live.asked, [d.toIso(), d.addDays(-3).toIso(), d.addDays(-2).toIso()]);
    });

    test('falls back to cached prices and says why', () async {
      final watch = await newWatch();
      source.prices = {watch.criteria.outbound.date.toIso(): '40.00'};
      live.problem = LiveProblem.consentNeeded;
      final result = (await engine.runDue()).single;
      expect((result.recorded, result.isLive, result.liveProblem), (1, false, LiveProblem.consentNeeded));
    });

    test('a watch of one flight ignores cheaper other flights', () async {
      final watch = await newWatch(max: '100', flight: FlightChoice(['W62003']));
      live.flights = {'2005': '40.00', '2003': '130.00'};
      expect((await engine.runDue()).single.alert, isNull);
      now = now.add(const Duration(hours: 7));
      live.flights = {'2005': '40.00', '2003': '95.00'};
      expect((await engine.runDue()).single.alert, AlertKind.urgent);
      final stored = await engine.observations.history(profileId: profile.id, watchId: watch.id);
      expect(stored.map((o) => o.total.toDecimalString()), ['95.00', '130.00']);
    });

    test('says when the followed flight is gone', () async {
      await newWatch(flight: FlightChoice(['W62003']));
      live.flights = {'2005': '40.00'};
      final result = (await engine.runDue()).single;
      expect((result.flightMissing, result.recorded, result.error), (true, 0, null));
    });

    test('what stops the live search for one watch stops it for the pass', () async {
      await newWatch();
      await newWatch(flex: 1);
      live.problem = LiveProblem.offline;
      final results = await engine.runDue();
      expect(live.asked, hasLength(1));
      expect(results.map((r) => r.liveProblem), [LiveProblem.offline, LiveProblem.offline]);
    });
  });
}
