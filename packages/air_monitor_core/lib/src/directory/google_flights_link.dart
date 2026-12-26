import 'dart:convert';

import '../search/place.dart';
import '../search/search_criteria.dart';
import '../search/travel_date.dart';
import 'airport_directory.dart';

/// Address of a Google Flights result page with route, dates, passengers and
/// cabin filled in. `/travel/flights?tfs=` is the page Google itself opens
/// for a prepared search; its robots.txt closes only `/travel/flights/search`,
/// `/travel/flights/s/` and `/travel/flights/booking`, which are never built
/// here. The parameter carries no personal data.
abstract final class GoogleFlightsLink {
  static const String host = 'www.google.com';
  static const String path = '/travel/flights';

  /// Google sells no more than this many seats in one search.
  static const int maxPassengers = 9;

  static Uri build(SearchCriteria criteria, DateCombination dates, {String language = 'uk'}) => Uri.https(host, path, {
        'tfs': _encode(criteria, dates),
        'hl': language,
        'gl': criteria.market.code,
        'curr': criteria.displayCurrency.currency.code,
      });

  /// Airports that answer [place]: itself, or every airport of the city.
  static List<String> airportsOf(PlaceCode place) =>
      (place.kind == PlaceKind.city ? MetroArea.byCode(place.code)?.airports : null) ?? [place.code];

  static String _encode(SearchCriteria criteria, DateCombination dates) {
    final from = airportsOf(criteria.origin);
    final to = airportsOf(criteria.destination);
    final back = dates.inbound;
    final bytes = [
      ..._bytes(3, _leg(dates.outbound, from, to)),
      if (back != null) ..._bytes(3, _leg(back, to, from)),
      ..._bytes(8, _passengers(criteria)),
      ..._number(9, switch (criteria.cabin) {
        CabinClass.economy => 1,
        CabinClass.premiumEconomy => 2,
        CabinClass.business => 3,
        CabinClass.first => 4,
      }),
      ..._number(19, back == null ? 2 : 1),
    ];
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  static List<int> _leg(TravelDate day, List<String> from, List<String> to) => [
        ..._bytes(2, ascii.encode(day.toIso())),
        for (final code in from) ..._bytes(13, _airport(code)),
        for (final code in to) ..._bytes(14, _airport(code)),
      ];

  static List<int> _airport(String code) => [..._number(1, 1), ..._bytes(2, ascii.encode(code))];

  /// 1 adult (12+), 2 child, 3 infant with a seat, 4 infant on the lap.
  static List<int> _passengers(SearchCriteria criteria) {
    final p = criteria.passengers;
    final adults = p.adults + p.childAges.where((age) => age >= 12).length;
    final children = p.childAges.where((age) => age >= 2 && age < 12).length;
    final laps = p.infants > p.adults ? p.adults : p.infants;
    return [
      for (var i = 0; i < adults; i++) 1,
      for (var i = 0; i < children; i++) 2,
      for (var i = laps; i < p.infants; i++) 3,
      for (var i = 0; i < laps; i++) 4,
    ];
  }

  static List<int> _varint(int value) {
    final out = <int>[];
    var rest = value;
    while (rest > 0x7f) {
      out.add((rest & 0x7f) | 0x80);
      rest >>= 7;
    }
    return out..add(rest);
  }

  static List<int> _number(int field, int value) => [..._varint(field << 3), ..._varint(value)];

  static List<int> _bytes(int field, List<int> value) => [
        ..._varint(field << 3 | 2),
        ..._varint(value.length),
        ...value,
      ];
}
