import 'dart:convert';

import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_services/air_monitor_services.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

final now = DateTime.utc(2026, 12, 26, 12);
final base = Uri.parse('https://prices.example.workers.dev');

SearchCriteria criteria({
  bool roundTrip = false,
  Passengers? passengers,
  DisplayCurrency currency = DisplayCurrency.uah,
  PlaceCode? origin,
  PlaceCode? destination,
}) => SearchCriteria(
  origin: origin ?? PlaceCode.airport('KRK'),
  destination: destination ?? PlaceCode.airport('LTN'),
  tripType: roundTrip ? TripType.roundTrip : TripType.oneWay,
  outbound: DateWindow(TravelDate(2027, 2, 10)),
  inbound: roundTrip ? DateWindow(TravelDate(2027, 2, 17)) : null,
  passengers: passengers ?? Passengers(adults: 1),
  market: MarketCode('UA'),
  displayCurrency: currency,
);

ProviderQuery query(SearchCriteria c) => ProviderQuery(
  criteria: c,
  dates: DateCombination(TravelDate(2027, 2, 10), c.inbound == null ? null : TravelDate(2027, 2, 17)),
  requestId: 'q',
);

Map<String, Object?> fare([Map<String, Object?> changes = const {}]) => {
  'departDate': '2027-02-10',
  'returnDate': null,
  'originAirport': 'KRK',
  'destinationAirport': 'LTN',
  'price': '24.99',
  'airline': 'W6',
  'flightNumber': '2003',
  'departureAt': '2027-02-10T06:05:00+01:00',
  'returnAt': null,
  'transfers': 0,
  'returnTransfers': null,
  'durationMinutes': 150,
  'durationToMinutes': 150,
  'durationBackMinutes': null,
  'foundAt': '2026-12-25T20:00:00Z',
  'seller': 'Wizz Air',
  'path': '/search/KRK1002LON1?t=W6',
  ...changes,
};

/// The cheapest price of a day, without a named flight.
Map<String, Object?> dayFare([Map<String, Object?> changes = const {}]) => fare({
  'originAirport': null,
  'destinationAirport': null,
  'price': '19.00',
  'airline': null,
  'flightNumber': null,
  'departureAt': null,
  'durationToMinutes': null,
  'seller': 'Kiwi.com',
  'path': null,
  ...changes,
});

(AviasalesProvider, List<Uri>) provider(Object body, {int status = 200, Map<String, String> headers = const {}}) {
  final seen = <Uri>[];
  final client = MockClient((request) async {
    seen.add(request.url);
    return http.Response(jsonEncode(body is Object Function(Uri) ? body(request.url) : body), status, headers: headers);
  });
  return (
    AviasalesProvider(
      baseUrl: base,
      http: RestrictedHttp(allowedHosts: {base.host}, client: client),
      clock: () => now,
    ),
    seen,
  );
}

Map<String, Object?> ok(List<Object?> fares, {String currency = 'UAH'}) => {
  'source': 'aviasales',
  'fetchedAt': now.toIso8601String(),
  'cached': false,
  'currency': currency,
  'maxAgeHours': 168,
  'fares': fares,
};

Future<SearchBatch> batch(AviasalesProvider p, SearchCriteria c) async {
  final outcome = await ProviderRegistry([p], allowDemo: false).search(p, query(c), now: now);
  expect(outcome, isA<SearchSuccess>());
  return (outcome as SearchSuccess).batch;
}

void main() {
  test('maps a cached fare and passes the registry checks', () async {
    final (p, seen) = provider(ok([fare()]));
    final offer = (await batch(p, criteria())).offers.single;
    expect(seen.single.queryParameters, {
      'origin': 'KRK',
      'destination': 'LTN',
      'depart': '2027-02',
      'currency': 'uah',
    });
    expect(offer.price.total, Money.parse('24.99', Currency.uah));
    expect(offer.nature, PriceNature.cachedObservation);
    expect(offer.observedAt, DateTime.utc(2026, 12, 25, 20));
    expect(offer.ageUncertainty, isNull);
    expect(offer.itinerary.outbound.departure.airportLocal.hour, 6);
    expect(offer.freshness(now: now), FreshnessStatus.recent, reason: 'cached prices are never "current"');
    expect(offer.seller.uri.toString(), 'https://www.aviasales.com/search/KRK1002LON1?t=W6');
    expect(offer.seller.sellerName, 'Wizz Air');
    expect(offer.itinerary.outbound.timeKnown, isTrue);
  });

  test('unknown age is stated instead of guessed', () async {
    final (p, _) = provider(
      ok([
        fare({'foundAt': null}),
      ]),
    );
    final offer = (await batch(p, criteria())).offers.single;
    expect(offer.observedAt, now);
    expect(offer.ageUncertainty, AviasalesProvider.maxAge);
  });

  test('a family total is an estimate and links to a search for the family', () async {
    final (p, _) = provider(ok([fare()]));
    final offer = (await batch(p, criteria(passengers: Passengers(adults: 2, childAges: [7])))).offers.single;
    expect(offer.price.total, Money.parse('74.97', Currency.uah));
    expect(offer.price.isGroupEstimate, isTrue);
    expect(offer.seller.uri.path, '/search/KRK1002LTN21');
  });

  test('another airport, date or currency never slips through', () async {
    final (p, _) = provider(
      ok([
        fare({'destinationAirport': 'STN'}),
        fare({'departDate': '2027-02-11', 'departureAt': '2027-02-11T06:05:00+01:00'}),
        fare({'departureAt': '2027-02-11T06:05:00+01:00'}),
        fare({'price': 'abc'}),
        'garbage',
        fare({'path': '//evil.example/x'}),
      ]),
    );
    final result = await batch(p, criteria());
    expect(result.rejectedOfferCount, 3, reason: 'other airports and dates are skipped, not broken');
    expect(result.offers.single.seller.uri.toString(), 'https://www.aviasales.com/search/KRK1002LTN1');

    final (wrong, _) = provider(ok([fare()], currency: 'RUB'));
    final outcome = await wrong.search(query(criteria()));
    expect((outcome as SearchFailure).error.code, ProviderErrorCode.responseRejected);
  });

  test('a day price is shown for a city, never for one of its airports', () async {
    final (p, _) = provider(ok([dayFare()]));
    expect((await batch(p, criteria())).offers, isEmpty, reason: 'Luton is one of six');
    final offer = (await batch(p, criteria(destination: PlaceCode.city('LON')))).offers.single;
    final leg = offer.itinerary.outbound;
    expect(offer.price.total, Money.parse('19.00', Currency.uah));
    expect(leg.timeKnown, isFalse);
    expect(leg.destination, 'LON');
    expect(leg.segments.single.carrier, AviasalesProvider.unknownCarrier);
    expect(TravelDate.fromDateTime(leg.departure.airportLocal), TravelDate(2027, 2, 10));
    expect(offer.seller.uri.path, '/search/KRK1002LON1');
    // The only airport of its city.
    expect((await batch(p, criteria(destination: PlaceCode.airport('BCN')))).offers, hasLength(1));
  });

  test('round trip offers the pair and two separate tickets', () async {
    final (p, seen) = provider((Uri uri) {
      final q = uri.queryParameters;
      if (q.containsKey('return')) {
        final back = {'returnDate': '2027-02-17', 'returnAt': '2027-02-17T21:00:00+00:00', 'price': '80.00'};
        return ok([
          fare({...back, 'returnTransfers': 1, 'durationBackMinutes': 300}),
          fare({...back, 'returnDate': '2027-02-18', 'returnAt': '2027-02-18T21:00:00+00:00'}),
          fare(),
        ]);
      }
      return q['origin'] == 'KRK'
          ? ok([fare(), fare({'price': '20.00', 'foundAt': '2026-12-24T20:00:00Z'})])
          : ok([
              fare({
                'originAirport': 'LTN',
                'destinationAirport': 'KRK',
                'departDate': '2027-02-17',
                'departureAt': '2027-02-17T10:00:00+00:00',
                'price': '30.50',
              }),
            ]);
    });
    final result = await batch(p, criteria(roundTrip: true));
    expect(seen, hasLength(3));
    expect(result.offers, hasLength(2));
    final [split, pair] = result.offers;
    expect(split.isSplitTicket, isTrue);
    expect(split.price.total, Money.parse('50.50', Currency.uah));
    expect(split.observedAt, DateTime.utc(2026, 12, 24, 20), reason: 'as old as its older half');
    expect(split.itinerary.inbound!.origin, 'LTN');
    expect(split.seller.uri.path, '/search/KRK1002LTN17021');
    expect(pair.isSplitTicket, isFalse);
    expect(pair.itinerary.inbound!.stops, 1);
    expect(pair.itinerary.inbound!.durationKnown, isFalse, reason: 'air time without the transfer');
    final q = query(criteria(roundTrip: true));
    expect(ComparabilityKey.of(q, split), isNot(ComparabilityKey.of(q, pair)));
  });

  test('the dates of a month share one request, failures are retried soon', () async {
    var time = now;
    var calls = 0;
    var status = 500;
    final p = AviasalesProvider(
      baseUrl: base,
      http: RestrictedHttp(
        allowedHosts: {base.host},
        client: MockClient((r) async {
          calls++;
          return http.Response(jsonEncode(ok([fare()])), status);
        }),
      ),
      clock: () => time,
    );
    expect(await p.search(query(criteria())), isA<SearchFailure>());
    status = 200;
    time = time.add(const Duration(seconds: 16));
    await Future.wait([for (var i = 0; i < 5; i++) p.search(query(criteria()))]);
    expect(calls, 2);
    time = time.add(const Duration(minutes: 6));
    expect(await p.search(query(criteria())), isA<SearchSuccess>());
    expect(calls, 3);
  });

  test('error codes are mapped without upstream text', () async {
    for (final (code, status, expected) in [
      ('rate_limited', 429, ProviderErrorCode.rateLimited),
      ('quota_exhausted', 503, ProviderErrorCode.quotaExhausted),
      ('not_configured', 503, ProviderErrorCode.unavailable),
      ('upstream_timeout', 504, ProviderErrorCode.timeout),
      ('whatever', 500, ProviderErrorCode.upstreamError),
    ]) {
      final (p, _) = provider(
        {
          'error': {'code': code},
        },
        status: status,
        headers: {'retry-after': '30'},
      );
      final outcome = await p.search(query(criteria())) as SearchFailure;
      expect(outcome.error.code, expected);
      expect(outcome.error.retryAfter, const Duration(seconds: 30));
    }
  });

  test('restricted client refuses other hosts, redirects and huge bodies', () async {
    final client = RestrictedHttp(
      allowedHosts: {'a.example'},
      maxBytes: 100,
      client: MockClient((r) async => http.Response(r.url.path == '/big' ? '"${'x' * 200}"' : '', 302)),
    );
    expect(() => client.getJson(Uri.parse('https://b.example/')), throwsArgumentError);
    expect(() => client.getJson(Uri.parse('http://a.example/')), throwsArgumentError);
    expect(() => client.getJson(Uri.parse('https://u:p@a.example/')), throwsArgumentError);
    expect((await client.getJson(Uri.parse('https://a.example/'))).status, 302);
    await expectLater(client.getJson(Uri.parse('https://a.example/big')), throwsA(isA<HttpFailure>()));
  });
}
