import '../../money/currency.dart';
import '../../money/money.dart';
import '../../search/search_criteria.dart';
import '../../search/travel_date.dart';
import '../fare_offer.dart';
import '../flight_search_provider.dart';
import '../provider_descriptor.dart';
import '../provider_error.dart';
import '../seller_link.dart';

/// What the demo provider should simulate, for UI development.
enum DemoScenario { offers, noFlights, rateLimited, unavailable }

/// SYNTHETIC fares for development and demos only (PLAN 3.2).
///
/// * `kind` is [ProviderDataKind.demo]; `ProviderRegistry` refuses it unless
///   the build explicitly sets `allowDemo: true`.
/// * Seller links point to the IANA-reserved `example.com`, carrier code is
///   `ZZ`, so nothing can be mistaken for a real airline or price.
/// * Output is deterministic for a given query, so screenshots and tests are
///   reproducible. No network access.
final class FakeProvider implements FlightSearchProvider {
  FakeProvider({
    required DateTime Function() clock,
    this.scenario = DemoScenario.offers,
  }) : _clock = clock;

  static const String providerId = 'demo_fixture';
  static const String carrier = 'ZZ';
  static const String sellerHost = 'example.com';

  final DateTime Function() _clock;
  final DemoScenario scenario;

  @override
  final ProviderDescriptor descriptor = ProviderDescriptor(
    id: providerId,
    displayName: 'DEMO — synthetic data',
    kind: ProviderDataKind.demo,
    capabilities: const ProviderCapabilities(
      supportsRoundTrip: true,
      maxPassengers: 5,
      cabins: {CabinClass.economy, CabinClass.premiumEconomy, CabinClass.business, CabinClass.first},
      supportsChildren: true,
      supportsInfants: true,
    ),
    sellerHosts: {sellerHost},
  );

  @override
  Future<SearchOutcome> search(ProviderQuery query) async {
    final requestedAt = _clock();
    switch (scenario) {
      case DemoScenario.rateLimited:
        return SearchFailure(
          providerId,
          query,
          const ProviderError(ProviderErrorCode.rateLimited, retryAfter: Duration(minutes: 1)),
        );
      case DemoScenario.unavailable:
        return SearchFailure(providerId, query, const ProviderError(ProviderErrorCode.unavailable));
      case DemoScenario.noFlights:
        return SearchSuccess(_batch(query, requestedAt, const []));
      case DemoScenario.offers:
        final seed = _fnv1a(query.comparabilitySignature);
        final observedAt = _clock();
        final offers = [
          for (var variant = 0; variant < 1 + seed % 3; variant++)
            _offer(query, _fnv1a('$seed/$variant'), variant, observedAt),
        ];
        return SearchSuccess(_batch(query, requestedAt, offers));
    }
  }

  SearchBatch _batch(ProviderQuery query, DateTime requestedAt, List<FareOffer> offers) => SearchBatch(
        providerId: providerId,
        dataKind: ProviderDataKind.demo,
        query: query,
        requestedAt: requestedAt,
        receivedAt: _clock(),
        offers: offers,
      );

  FareOffer _offer(ProviderQuery query, int seed, int variant, DateTime observedAt) {
    final criteria = query.criteria;
    final passengers = criteria.passengers;
    final adultUnit = 3000 + seed % 25000; // 30.00..279.99 EUR, synthetic
    final cabinFactor = switch (criteria.cabin) {
      CabinClass.economy => 1,
      CabinClass.premiumEconomy => 2,
      CabinClass.business => 4,
      CabinClass.first => 7,
    };
    final adult = Money.ofMinor(adultUnit * cabinFactor, Currency.eur);
    final child = Money.ofMinor(adult.minorUnits * 3 ~/ 4, Currency.eur);
    final infant = Money.ofMinor(adult.minorUnits ~/ 10 + 1, Currency.eur);
    final children = passengers.childAges.where((a) => a >= 2).length;
    final infants = passengers.infants;

    final breakdown = [
      PassengerTypeFare(label: 'adult', count: passengers.adults, unitPrice: adult),
      if (children > 0) PassengerTypeFare(label: 'child', count: children, unitPrice: child),
      if (infants > 0) PassengerTypeFare(label: 'infant', count: infants, unitPrice: infant),
    ];
    final total = breakdown.fold(
      Money.zero(Currency.eur),
      (sum, part) => sum + part.unitPrice.times(part.count),
    );

    final outbound = _leg(
      from: criteria.origin.code,
      to: criteria.destination.code,
      date: query.dates.outbound,
      hour: 6 + (seed >> 4) % 12,
      flight: 100 + variant,
    );
    final inboundDate = query.dates.inbound;
    final inbound = inboundDate == null
        ? null
        : _leg(
            from: criteria.destination.code,
            to: criteria.origin.code,
            date: inboundDate,
            hour: 8 + (seed >> 8) % 12,
            flight: 200 + variant,
          );

    return FareOffer(
      providerId: providerId,
      dataKind: ProviderDataKind.demo,
      itinerary: Itinerary(outbound: outbound, inbound: inbound),
      price: FarePrice(
        total: total,
        passengerCount: passengers.total,
        breakdown: breakdown,
        completeness: PriceCompleteness.unknown,
      ),
      conditions: FareConditions(
        cabin: criteria.cabin,
        fareBrand: 'DEMO',
        checkedBagsIncluded: variant == 0 ? 0 : 1,
        cabinBagIncluded: true,
      ),
      seller: SellerLink.parse(
        'https://$sellerHost/demo',
        sellerName: 'DEMO seller',
        allowedHosts: descriptor.sellerHosts,
      ),
      observedAt: observedAt,
    );
  }

  /// One direct synthetic flight; local times assume UTC+1 at both ends.
  Leg _leg({
    required String from,
    required String to,
    required TravelDate date,
    required int hour,
    required int flight,
  }) {
    const offsetMinutes = 60;
    final departureUtc =
        DateTime.utc(date.year, date.month, date.day, hour).subtract(const Duration(minutes: offsetMinutes));
    final arrivalUtc = departureUtc.add(Duration(minutes: 70 + flight % 7 * 15));
    return Leg([
      Segment(
        carrier: carrier,
        flightNumber: '$flight',
        from: from,
        to: to,
        departure: ScheduledTime(utc: departureUtc, utcOffsetMinutes: offsetMinutes),
        arrival: ScheduledTime(utc: arrivalUtc, utcOffsetMinutes: offsetMinutes),
      ),
    ]);
  }

  /// FNV-1a 32-bit; stable across runs and platforms (unlike String.hashCode).
  static int _fnv1a(String input) {
    var hash = 0x811c9dc5;
    for (final unit in input.codeUnits) {
      hash ^= unit & 0xff;
      hash = (hash * 0x01000193) & 0xffffffff;
      hash ^= unit >> 8;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash;
  }
}
