import '../search/place.dart';
import '../search/search_criteria.dart';
import '../search/travel_date.dart';

/// Links that open a prepared search in the user's own browser. The app
/// never reads these pages. Only route, dates and passenger counts are
/// passed; no personal data.
abstract final class ManualSearchLinks {
  static const Set<String> hosts = {'www.aviasales.com', 'www.google.com'};

  /// `https://www.aviasales.com/search/KRK2012WAW27122` + children, infants.
  static Uri aviasales(SearchCriteria criteria, DateCombination dates) =>
      aviasalesFor(criteria.origin, criteria.destination, dates.outbound, dates.inbound, criteria);

  /// Same, for one leg of a trip.
  static Uri aviasalesFor(
    PlaceCode origin,
    PlaceCode destination,
    TravelDate depart,
    TravelDate? back,
    SearchCriteria criteria,
  ) {
    final p = criteria.passengers;
    final children = p.childAges.length - p.infants;
    final cabin = switch (criteria.cabin) {
      CabinClass.economy => '',
      CabinClass.premiumEconomy => 'w',
      CabinClass.business => 'c',
      CabinClass.first => 'f',
    };
    final counts = p.infants > 0
        ? '${p.adults}$children${p.infants}'
        : children > 0
        ? '${p.adults}$children'
        : '${p.adults}';
    final path =
        '${origin.code}${_ddmm(depart)}${destination.code}'
        '${back == null ? '' : _ddmm(back)}$cabin$counts';
    return Uri.https('www.aviasales.com', '/search/$path');
  }

  /// Google Flights with the route and dates filled in; passengers are
  /// chosen on the page.
  static Uri googleFlights(SearchCriteria criteria, DateCombination dates, {String language = 'uk'}) {
    final inbound = dates.inbound;
    final query = 'Flights from ${criteria.origin.code} to ${criteria.destination.code} '
        'on ${dates.outbound.toIso()} ${inbound == null ? 'one way' : 'through ${inbound.toIso()}'}';
    return Uri.https('www.google.com', '/travel/flights', {
      'q': query,
      'hl': language,
      'curr': criteria.displayCurrency.currency.code,
    });
  }

  static String _ddmm(TravelDate d) => '${d.day.toString().padLeft(2, '0')}${d.month.toString().padLeft(2, '0')}';
}
