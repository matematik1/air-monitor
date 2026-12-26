import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:test/test.dart';

/// Test-only stub. Clearly synthetic: demo kind, reserved example domain.
final class StubProvider implements FlightSearchProvider {
  StubProvider(this.respond, {ProviderDataKind kind = ProviderDataKind.demo})
      : descriptor = ProviderDescriptor(
          id: 'stub',
          displayName: 'Stub (test data)',
          kind: kind,
          capabilities: const ProviderCapabilities(
            supportsRoundTrip: false,
            maxPassengers: 4,
            cabins: {CabinClass.economy},
            supportsChildren: true,
            supportsInfants: false,
          ),
          sellerHosts: {'example.com'},
          access: kind == ProviderDataKind.live
              ? AccessVerification(
                  method: AccessMethod.officialApi,
                  termsUrl: Uri.parse('https://example.com/terms'),
                  verifiedOn: DateTime.utc(2026, 12, 2),
                  summary: 'test fixture',
                )
              : null,
        );

  @override
  final ProviderDescriptor descriptor;

  final Future<SearchOutcome> Function(ProviderQuery query) respond;

  @override
  Future<SearchOutcome> search(ProviderQuery query) => respond(query);
}

final now = DateTime.utc(2026, 12, 2, 10);

ProviderQuery query() => ProviderQuery(
      criteria: SearchCriteria(
        origin: PlaceCode.airport('KRK'),
        destination: PlaceCode.airport('WAW'),
        tripType: TripType.oneWay,
        outbound: DateWindow(TravelDate(2026, 12, 20)),
        passengers: Passengers(adults: 2),
        market: MarketCode('PL'),
        displayCurrency: DisplayCurrency.eur,
      ),
      dates: DateCombination(TravelDate(2026, 12, 20)),
      requestId: 'req-1',
    );

FareOffer offer({String sellerHost = 'book.example.com', ProviderDataKind kind = ProviderDataKind.demo}) {
  final departure = DateTime.utc(2026, 12, 20, 6);
  return FareOffer(
    providerId: 'stub',
    dataKind: kind,
    itinerary: Itinerary(
      outbound: Leg([
        Segment(
          carrier: 'XX',
          flightNumber: '101',
          from: 'KRK',
          to: 'WAW',
          departure: ScheduledTime(utc: departure, utcOffsetMinutes: 60),
          arrival: ScheduledTime(utc: departure.add(const Duration(hours: 1)), utcOffsetMinutes: 60),
        ),
      ]),
    ),
    price: FarePrice(total: Money.parse('120.00', Currency.eur), passengerCount: 2),
    conditions: const FareConditions(cabin: CabinClass.economy),
    // Built with a permissive list to simulate a buggy adapter.
    seller: SellerLink.parse('https://$sellerHost/x', sellerName: 'Stub', allowedHosts: {sellerHost}),
    observedAt: now,
  );
}

void main() {
  test('demo providers are refused unless explicitly allowed', () {
    final stub = StubProvider((q) async => throw UnimplementedError());
    expect(() => ProviderRegistry([stub], allowDemo: false), throwsStateError);
    expect(ProviderRegistry([stub], allowDemo: true).hasLiveProvider, isFalse);
  });

  test('live provider without documented access cannot be described', () {
    expect(
      () => ProviderDescriptor(
        id: 'nolicense',
        displayName: 'x',
        kind: ProviderDataKind.live,
        capabilities: const ProviderCapabilities(
          supportsRoundTrip: true,
          maxPassengers: 5,
          cabins: {CabinClass.economy},
          supportsChildren: true,
          supportsInfants: true,
        ),
        sellerHosts: {'example.com'},
      ),
      throwsArgumentError,
    );
  });

  test('unsupported criteria are reported, not altered', () {
    final stub = StubProvider((q) async => throw UnimplementedError());
    final registry = ProviderRegistry([stub], allowDemo: true);
    final c = query().criteria;
    final roundTrip = SearchCriteria(
      origin: c.origin,
      destination: c.destination,
      tripType: TripType.roundTrip,
      outbound: c.outbound,
      inbound: DateWindow(TravelDate(2026, 12, 27)),
      passengers: Passengers(adults: 1, childAges: [1]),
      market: c.market,
      displayCurrency: c.displayCurrency,
    );
    expect(
      registry.unsupportedReasons(stub, roundTrip),
      containsAll([UnsupportedReason.roundTrip, UnsupportedReason.infants]),
    );
    expect(registry.eligibleFor(roundTrip), isEmpty);
  });

  test('adapter exceptions become a safe internal error', () async {
    final stub = StubProvider((q) async => throw StateError('secret upstream detail'));
    final registry = ProviderRegistry([stub], allowDemo: true);
    final outcome = await registry.search(stub, query(), now: now);
    expect(outcome, isA<SearchFailure>());
    expect((outcome as SearchFailure).error.code, ProviderErrorCode.internal);
    expect(outcome.error.toString(), isNot(contains('secret')));
  });

  test('offers with disallowed seller host or wrong data kind are dropped', () async {
    late ProviderQuery seen;
    final stub = StubProvider((q) async {
      seen = q;
      return SearchSuccess(SearchBatch(
        providerId: 'stub',
        dataKind: ProviderDataKind.demo,
        query: q,
        requestedAt: now,
        receivedAt: now,
        offers: [
          offer(),
          offer(sellerHost: 'evil.test'),
          offer(kind: ProviderDataKind.live),
        ],
      ));
    });
    final registry = ProviderRegistry([stub], allowDemo: true);
    final q = query();
    final outcome = await registry.search(stub, q, now: now);
    expect(identical(seen, q), isTrue);
    final batch = (outcome as SearchSuccess).batch;
    expect(batch.offers, hasLength(1));
    expect(batch.rejectedOfferCount, 2);
    expect(batch.offers.single.isDemo, isTrue);
  });

  test('comparability key ignores display currency but not passengers', () {
    final q = query();
    final o = offer();
    final key = ComparabilityKey.of(q, o);
    expect(key, contains('A2;C'));
    expect(key, contains('p:stub'));
    expect(key, contains('c:EUR'));
  });

  test('freshness never upgrades an old observation', () {
    const policy = FreshnessPolicy();
    expect(policy.classify(observedAt: now, now: now.add(const Duration(minutes: 10))), FreshnessStatus.current);
    expect(policy.classify(observedAt: now, now: now.add(const Duration(hours: 20))), FreshnessStatus.recent);
    expect(policy.classify(observedAt: now, now: now.add(const Duration(days: 2))), FreshnessStatus.stale);
    expect(policy.classify(observedAt: now.add(const Duration(hours: 1)), now: now), FreshnessStatus.unknown);
  });
}
