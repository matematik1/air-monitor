import 'fare_offer.dart';
import 'flight_search_provider.dart';
import 'provider_descriptor.dart';

/// Stable key: two observations are comparable only if their keys are equal.
///
/// Covers route, trip type, passengers, cabin, market, concrete dates,
/// provider, exact segments, fare conditions and the seller's quote currency.
/// The user's display currency is not part of it, so changing the UI
/// currency never breaks history.
///
/// For cached sources ([PriceGranularity.cheapestForDates]) the exact flight
/// changes from check to check, so the itinerary part becomes the airports
/// and the number of stops: "the cheapest direct fare on these dates".
abstract final class ComparabilityKey {
  static const String version = 'v1';

  static String of(ProviderQuery query, FareOffer offer) => [
        query.comparabilitySignature,
        'p:${offer.providerId}',
        switch (offer.granularity) {
          PriceGranularity.itinerary => offer.itinerary.signature,
          PriceGranularity.cheapestForDates => 'cheapest:${_stops(offer.itinerary)}',
        },
        'f:${offer.conditions.signature}',
        'c:${offer.price.total.currency.code}',
      ].join('|');

  static String _stops(Itinerary itinerary) {
    final out = itinerary.outbound;
    final back = itinerary.inbound;
    final outPart = '${out.origin}>${out.destination}:${out.stops}';
    return back == null ? outPart : '$outPart/${back.origin}>${back.destination}:${back.stops}';
  }
}
