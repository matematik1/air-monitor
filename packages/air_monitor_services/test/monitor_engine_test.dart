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
  ProviderErrorCode? failure;
  final List<String> asked = [];

  @override
  final ProviderDescriptor descriptor =
      AviasalesProvider(baseUrl: Uri.parse('https://prices.example.workers.dev')).descriptor;

  @override
  Future<SearchOutcome> search(ProviderQuery query) async {
    asked.add(query.dates.signature);
    final code = failure;
    if (code != null) return SearchFailure(descriptor.id, query, ProviderError(code));
    final price = prices[query.dates.signature];
    return SearchSuccess(SearchBatch(
      providerId: descriptor.id,
      dataKind: ProviderDataKind.live,
      query: query,
      requestedAt: clock(),
      receivedAt: clock(),
      offers: [if (price != null) _offer(query, price)],
    ));
  }

  FareOffer _offer(ProviderQuery q, String price) {
    Leg leg(String from, String to, TravelDate d) {
      final t = DateTime.utc(d.year, d.month, d.day, 8);
      return Leg.summary(
        Segment(
          carrier: 'W6',
          flightNumber: null,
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
      seller: SellerLink.parse('https://www.aviasales.com/search/x',
          sellerName: 'Aviasales', allowedHosts: descriptor.sellerHosts),
      observedAt: clock().subtract(const Duration(hours: 2)),
    );
  }
}

void main() {
  late Directory dir;
  late AppDatabase db;
  late DateTime now;
  late ScriptedSource source;
  late MonitorEngine engine;
  late StoredProfile profile;

  setUp(() async {
    now = DateTime.utc(2026, 12, 26, 10);
    DateTime clock() => now;
    dir = await Directory.systemTemp.createTemp('air_monitor_mon_');
    db = await openEncryptedDatabase(File('${dir.path}${Platform.pathSeparator}t.db'), DatabaseKey.generate());
    profile = await ProfileRepository(db, clock: clock)
        .createGuest(locale: 'uk', displayCurrency: DisplayCurrency.eur, market: MarketCode('UA'));
    source = ScriptedSource(clock);
    engine = MonitorEngine(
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
  }) async =>
      (await engine.watches.create(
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
        today: TravelDate(2026, 12, 26),
      ) as WatchCreated)
          .watch;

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
    expect((await engine.deliveries.due()).single.previousMinor, 9700);
  });

  test('checks each watch once a day', () async {
    await newWatch();
    expect(await engine.runDue(), hasLength(1));
    now = now.add(const Duration(hours: 5));
    expect(await engine.runDue(), isEmpty);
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
    source.prices = {
      '2027-02-08': '55.00',
      '2027-02-09': '41.00',
      '2027-02-10': '58.00',
      '2027-02-11': '70.00',
    };
    expect((await engine.runDue()).single.alert, AlertKind.urgent);
    final sent = (await engine.deliveries.due()).single;
    expect(sent.extraDates, 2);
    final o = await engine.observations.find(profileId: profile.id, observationId: sent.observationId!);
    expect(o!.total, Money.parse('41.00', Currency.eur));
  });

  test('round trip looks one day around and reports a cheaper neighbour', () async {
    await newWatch(roundTrip: true, max: '100');
    source.prices = {
      '2027-02-10/2027-02-17': '120.00',
      '2027-02-11/2027-02-17': '90.00',
    };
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
}
