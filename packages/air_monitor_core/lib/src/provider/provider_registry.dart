import '../search/place.dart';
import '../search/search_criteria.dart';
import 'fare_offer.dart';
import 'flight_search_provider.dart';
import 'freshness.dart';
import 'provider_descriptor.dart';
import 'provider_error.dart';
import 'seller_link.dart';

/// Why a provider cannot answer given criteria.
enum UnsupportedReason {
  roundTrip,
  tooManyPassengers,
  cabin,
  children,
  infants,
  market,
  cityCode,
}

/// The single entry point the app uses to reach providers.
///
/// * Demo providers are refused unless [allowDemo] is set (dev/demo builds).
/// * Live providers must carry an [AccessVerification] (enforced by
///   [ProviderDescriptor]).
/// * Every outcome is re-checked so a buggy adapter cannot leak demo data
///   as live, disallowed links, or mismatched results.
final class ProviderRegistry {
  ProviderRegistry(
    List<FlightSearchProvider> providers, {
    required this.allowDemo,
    this.freshnessPolicy = const FreshnessPolicy(),
  }) : providers = List.unmodifiable(providers) {
    final ids = <String>{};
    for (final provider in providers) {
      final descriptor = provider.descriptor;
      if (!ids.add(descriptor.id)) {
        throw ArgumentError('Duplicate provider id "${descriptor.id}"');
      }
      if (descriptor.isDemo && !allowDemo) {
        throw StateError(
          'Demo provider "${descriptor.id}" is not allowed in this build',
        );
      }
    }
  }

  final List<FlightSearchProvider> providers;
  final bool allowDemo;
  final FreshnessPolicy freshnessPolicy;

  /// True when no live source exists; the UI must say so honestly instead
  /// of showing demo data as real prices.
  bool get hasLiveProvider => providers.any((p) => !p.descriptor.isDemo);

  /// Reasons [provider] cannot serve [criteria]; empty means eligible.
  List<UnsupportedReason> unsupportedReasons(
    FlightSearchProvider provider,
    SearchCriteria criteria,
  ) {
    final caps = provider.descriptor.capabilities;
    final passengers = criteria.passengers;
    return [
      if (criteria.tripType == TripType.roundTrip && !caps.supportsRoundTrip) UnsupportedReason.roundTrip,
      if (passengers.total > caps.maxPassengers) UnsupportedReason.tooManyPassengers,
      if (!caps.cabins.contains(criteria.cabin)) UnsupportedReason.cabin,
      if (passengers.childAges.isNotEmpty && !caps.supportsChildren) UnsupportedReason.children,
      if (passengers.infants > 0 && !caps.supportsInfants) UnsupportedReason.infants,
      if (caps.markets != null && !caps.markets!.contains(criteria.market)) UnsupportedReason.market,
      if (!caps.supportsCityCodes &&
          (criteria.origin.kind == PlaceKind.city || criteria.destination.kind == PlaceKind.city))
        UnsupportedReason.cityCode,
    ];
  }

  /// Providers able to answer [criteria] without altering it.
  List<FlightSearchProvider> eligibleFor(SearchCriteria criteria) => [
        for (final p in providers)
          if (unsupportedReasons(p, criteria).isEmpty) p
      ];

  /// Calls [provider] and sanitizes the outcome. Never throws for provider
  /// failures; unexpected exceptions become [ProviderErrorCode.internal].
  Future<SearchOutcome> search(
    FlightSearchProvider provider,
    ProviderQuery query, {
    required DateTime now,
  }) async {
    final descriptor = provider.descriptor;
    if (!providers.contains(provider)) {
      throw ArgumentError('Provider "${descriptor.id}" is not registered');
    }
    if (unsupportedReasons(provider, query.criteria).isNotEmpty) {
      return SearchFailure(
        descriptor.id,
        query,
        const ProviderError(ProviderErrorCode.unsupportedCriteria),
      );
    }

    final SearchOutcome outcome;
    try {
      outcome = await provider.search(query);
    } on Object {
      // Details are intentionally dropped; adapters log redacted context.
      return SearchFailure(
        descriptor.id,
        query,
        const ProviderError(ProviderErrorCode.internal),
      );
    }

    if (outcome.providerId != descriptor.id || !identical(outcome.query, query)) {
      return _rejected(descriptor.id, query);
    }
    if (outcome is! SearchSuccess) return outcome;

    final batch = outcome.batch;
    if (batch.dataKind != descriptor.kind) return _rejected(descriptor.id, query);
    final kept = <FareOffer>[];
    var rejected = batch.rejectedOfferCount;
    for (final offer in batch.offers) {
      if (_isAcceptable(offer, descriptor, query, now)) {
        kept.add(offer);
      } else {
        rejected++;
      }
    }
    return SearchSuccess(SearchBatch(
      providerId: batch.providerId,
      dataKind: batch.dataKind,
      query: batch.query,
      requestedAt: batch.requestedAt,
      receivedAt: batch.receivedAt,
      offers: kept,
      rejectedOfferCount: rejected,
    ));
  }

  bool _isAcceptable(
    FareOffer offer,
    ProviderDescriptor descriptor,
    ProviderQuery query,
    DateTime now,
  ) {
    if (offer.providerId != descriptor.id) return false;
    if (offer.dataKind != descriptor.kind) return false;
    if (offer.nature != descriptor.priceNature) return false;
    if (offer.granularity != descriptor.granularity) return false;
    if (!SellerLink.isHostAllowed(offer.seller.host, descriptor.sellerHosts)) return false;
    if (offer.price.passengerCount != query.criteria.passengers.total) return false;
    if (offer.conditions.cabin != query.criteria.cabin) return false;
    final isRoundTrip = query.criteria.tripType == TripType.roundTrip;
    if (isRoundTrip != (offer.itinerary.inbound != null)) return false;
    final freshness = freshnessPolicy.classify(observedAt: offer.observedAt, now: now);
    if (freshness == FreshnessStatus.unknown) return false;
    return true;
  }

  static SearchFailure _rejected(String providerId, ProviderQuery query) => SearchFailure(
        providerId,
        query,
        const ProviderError(ProviderErrorCode.responseRejected),
      );
}
