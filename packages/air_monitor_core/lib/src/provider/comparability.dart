import 'fare_offer.dart';
import 'flight_search_provider.dart';

/// Stable key: two observations are comparable only if their keys are equal.
///
/// Covers route, trip type, passengers, cabin, market, concrete dates,
/// provider, exact segments, fare conditions and the seller's quote currency.
/// The user's display currency is not part of it, so changing the UI
/// currency never breaks history.
abstract final class ComparabilityKey {
  static const String version = 'v1';

  static String of(ProviderQuery query, FareOffer offer) => [
        query.comparabilitySignature,
        'p:${offer.providerId}',
        offer.itinerary.signature,
        'f:${offer.conditions.signature}',
        'c:${offer.price.total.currency.code}',
      ].join('|');
}
