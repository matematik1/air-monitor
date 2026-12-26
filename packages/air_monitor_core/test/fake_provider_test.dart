import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_core/demo.dart';
import 'package:test/test.dart';

final now = DateTime.utc(2026, 12, 2, 10);

ProviderQuery query({TripType tripType = TripType.oneWay}) {
  final inbound = tripType == TripType.roundTrip ? TravelDate(2026, 12, 27) : null;
  return ProviderQuery(
    criteria: SearchCriteria(
      origin: PlaceCode.airport('KBP'),
      destination: PlaceCode.airport('WAW'),
      tripType: tripType,
      outbound: DateWindow(TravelDate(2026, 12, 20)),
      inbound: inbound == null ? null : DateWindow(inbound),
      passengers: Passengers(adults: 2, childAges: [1, 7]),
      market: MarketCode('UA'),
      displayCurrency: DisplayCurrency.uah,
    ),
    dates: DateCombination(TravelDate(2026, 12, 20), inbound),
    requestId: 'demo-1',
  );
}

void main() {
  test('is refused by a production registry', () {
    expect(
      () => ProviderRegistry([FakeProvider(clock: () => now)], allowDemo: false),
      throwsStateError,
    );
  });

  test('offers are marked demo and pass registry integrity checks', () async {
    final fake = FakeProvider(clock: () => now);
    final registry = ProviderRegistry([fake], allowDemo: true);
    for (final tripType in TripType.values) {
      final outcome = await registry.search(fake, query(tripType: tripType), now: now);
      final batch = (outcome as SearchSuccess).batch;
      expect(batch.isDemo, isTrue);
      expect(batch.rejectedOfferCount, 0);
      expect(batch.offers, isNotEmpty);
      for (final offer in batch.offers) {
        expect(offer.isDemo, isTrue);
        expect(offer.seller.host, 'example.com');
        expect(offer.price.passengerCount, 4);
        expect(offer.itinerary.inbound != null, tripType == TripType.roundTrip);
      }
    }
  });

  test('is deterministic for the same query', () async {
    final a = await FakeProvider(clock: () => now).search(query());
    final b = await FakeProvider(clock: () => now).search(query());
    final totalsA = (a as SearchSuccess).batch.offers.map((o) => o.price.total);
    final totalsB = (b as SearchSuccess).batch.offers.map((o) => o.price.total);
    expect(totalsA.toList(), totalsB.toList());
  });

  test('failure scenarios return safe errors', () async {
    final limited = await FakeProvider(clock: () => now, scenario: DemoScenario.rateLimited).search(query());
    expect((limited as SearchFailure).error.code, ProviderErrorCode.rateLimited);
    final empty = await FakeProvider(clock: () => now, scenario: DemoScenario.noFlights).search(query());
    expect((empty as SearchSuccess).batch.offers, isEmpty);
  });
}
