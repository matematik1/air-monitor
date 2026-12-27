import 'dart:async';
import 'dart:convert';

import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_services/air_monitor_services.dart';
import 'package:test/test.dart';

/// Row in the shape of the page, with made-up flights.
List<Object?> row({
  Object? price = 38,
  String currency = 'EUR',
  List<int> date = const [2027, 1, 30],
  List<Object?> departs = const [12, 40],
  List<Object?> arrives = const [14, 55],
  List<int> arrivalDate = const [2027, 1, 30],
  int minutes = 135,
  String from = 'BUD',
  String to = 'MLA',
  String? via,
  String carrier = 'FR',
  Object? number = '2204',
}) {
  List<Object?> segment(String a, String b) => [
    null, null, null, a, null, null, b, null, departs, null, arrives, minutes, //
    null, null, null, null, null, null, null, null, date, arrivalDate,
    [carrier, number, null, 'Airline'],
  ];
  return [
    [
      carrier,
      ['Airline'],
      via == null ? [segment(from, to)] : [segment(from, via), segment(via, to)],
      from, date, departs, to, arrivalDate, arrives, minutes, //
    ],
    [
      [null, price],
      base64.encode(utf8.encode('\u0008\u0001token$currency\u0010')),
    ],
  ];
}

String page(List<Object?>? best, [List<Object?>? other]) => jsonEncode([
  best == null ? null : [best, null, 0],
  other == null ? null : [other, null, 0],
]);

ProviderQuery query({
  DisplayCurrency currency = DisplayCurrency.eur,
  int adults = 1,
  TravelDate? back,
  PlaceCode? to,
  TravelDate? out,
}) {
  final day = out ?? TravelDate(2027, 1, 30);
  return ProviderQuery(
    criteria: SearchCriteria(
      origin: PlaceCode.airport('BUD'),
      destination: to ?? PlaceCode.airport('MLA'),
      tripType: back == null ? TripType.oneWay : TripType.roundTrip,
      outbound: DateWindow(day),
      inbound: back == null ? null : DateWindow(back),
      passengers: Passengers(adults: adults),
      market: MarketCode('UA'),
      displayCurrency: currency,
    ),
    dates: DateCombination(day, back),
    requestId: 't',
  );
}

final class FakeLoader implements PageLoader {
  FakeLoader(this.answer);

  FutureOr<LoadedPage> Function(Uri) answer;
  final List<Uri> opened = [];

  @override
  Future<LoadedPage> load(Uri page) async {
    opened.add(page);
    return answer(page);
  }
}

void main() {
  final now = DateTime.utc(2026, 12, 26, 18);
  final uri = Uri.parse('https://www.google.com/travel/flights?tfs=x');
  List<FoundFare>? parse(String data, [ProviderQuery? q]) =>
      GoogleFlightsPage.parse(data, query: q ?? query(), page: uri, observedAt: now)?.fares;

  group('page', () {
    test('reads price, flight, local times and duration, cheapest first', () {
      final fares = parse(
        page(
          [row()],
          [row(price: 21, carrier: 'KM', number: '481', via: 'VIE', departs: [7, 50], minutes: 425)],
        ),
      )!;
      expect(fares.map((f) => f.offer.price.total.toDecimalString()), ['21.00', '38.00']);
      final direct = fares.last.offer;
      expect(direct.nature, PriceNature.liveQuote);
      expect(direct.price.completeness, PriceCompleteness.complete);
      final leg = direct.itinerary.outbound;
      expect((leg.segments.first.carrier, leg.segments.first.flightNumber, leg.stops), ('FR', '2204', 0));
      expect(leg.departure.airportLocal, DateTime.utc(2027, 1, 30, 12, 40));
      expect(leg.arrival.airportLocal, DateTime.utc(2027, 1, 30, 14, 55));
      expect(leg.duration, const Duration(minutes: 135));
      expect(fares.first.offer.itinerary.outbound.stops, 1);
    });

    test('keeps local clocks across time zones and midnight', () {
      final leg = parse(
        page([row(departs: [null, 56], arrives: [3], minutes: 184)]),
      )!.single.offer.itinerary.outbound;
      expect(leg.departure.airportLocal, DateTime.utc(2027, 1, 30, 0, 56));
      expect(leg.arrival.airportLocal, DateTime.utc(2027, 1, 30, 3));
      expect(leg.duration.inMinutes, 184);
    });

    test('keeps clocks and duration when the zones are far apart', () {
      for (final (departs, arrives, day, minutes) in [
        ([17], [10], 30, 600), // Tokyo to Los Angeles: lands "before" take-off
        ([22, 30], [8, 40], 32, 910), // Los Angeles to Sydney: two days later
      ]) {
        final arrivalDay = day == 32 ? [2027, 2, 1] : [2027, 1, day];
        final leg = parse(
          page([row(departs: departs, arrives: arrives, arrivalDate: arrivalDay, minutes: minutes)]),
        )!.single.offer.itinerary.outbound;
        expect(leg.departure.airportLocal.hour, departs.first);
        expect(leg.arrival.airportLocal, DateTime.utc(arrivalDay[0], arrivalDay[1], arrivalDay[2], arrives.first, arrives.length > 1 ? arrives[1] : 0));
        expect(leg.duration.inMinutes, minutes);
      }
    });

    test('names every flight of a connection and keeps connections apart', () {
      final fares = parse(page([row(via: 'VIE', number: '10'), row(via: 'VIE', number: '10', minutes: 500, price: 20)]))!;
      expect(fares.map((f) => FlightChoice.of(f.offer)?.code), ['FR10-FR10', 'FR10-FR10']);
      expect(parse(page([row(number: null)]))!.single.offer.itinerary.outbound.flights, isNull);
    });

    test('the total is for the whole group and is not an estimate', () {
      final price = parse(page([row(price: 152)]), query(adults: 4))!.single.offer.price;
      expect((price.total.toDecimalString(), price.passengerCount, price.isGroupEstimate), ('152.00', 4, false));
    });

    test('a round trip leaves the way back open', () {
      final q = query(back: TravelDate(2027, 2, 6));
      final back = parse(page([row()]), q)!.single.offer.itinerary.inbound!;
      expect((back.isUnspecified, back.origin, back.destination), (true, 'MLA', 'BUD'));
    });

    test('refuses prices in another currency, for another day or place', () {
      expect(parse(page([row(currency: 'USD')])), isNull);
      expect(parse(page([row(date: [2027, 1, 31])])), isNull);
      expect(parse(page([row(to: 'LCA')])), isNull);
      expect(parse(page([row(price: '38')])), isNull);
      expect(parse(page([row(price: -5)])), isNull);
      // One bad row does not spoil the good ones.
      expect(parse(page([row(), row(to: 'LCA', price: 5)]))!.single.offer.price.total.toDecimalString(), '38.00');
    });

    test('accepts every airport of a city', () {
      final q = query(to: PlaceCode.city('LON'));
      expect(parse(page([row(to: 'STN'), row(to: 'LTN', number: '1')]), q), hasLength(2));
    });

    test('tells "no flights" from an unknown format', () {
      expect(parse(page(null, null)), isEmpty);
      final unpriced = GoogleFlightsPage.parse(
        page([row(price: null)]),
        query: query(),
        page: uri,
        observedAt: now,
      )!;
      expect((unpriced.fares.length, unpriced.unpriced), (0, 1));
      expect(parse('{}'), isNull);
      expect(parse('not json'), isNull);
      expect(parse('[1,2]'), isNull);
    });
  });

  group('source', () {
    late DateTime clock;
    late InMemoryPauseStore pause;
    final waits = <Duration>[];

    setUp(() {
      clock = now;
      pause = InMemoryPauseStore();
      waits.clear();
    });

    GoogleFlightsLive live(FakeLoader loader, {int dailyPages = 120, Future<bool> Function()? enabled}) =>
        GoogleFlightsLive(
          loader: loader,
          pause: pause,
          dailyPages: dailyPages,
          isEnabled: enabled,
          clock: () => clock,
          delay: (d) async => waits.add(d),
        );

    LoadedPage ok(Uri u) => LoadedPage(u, page([row()]));

    test('opens only the public result page, one at a time and with a gap', () async {
      final loader = FakeLoader(ok);
      final source = live(loader);
      final results = await Future.wait([
        source.check(query()),
        source.check(query(currency: DisplayCurrency.usd)),
      ]);
      expect(results.first, isA<LiveFound>());
      expect(loader.opened.map((u) => (u.host, u.path)).toSet(), {('www.google.com', '/travel/flights')});
      expect(waits, [const Duration(seconds: 4)]);
    });

    test('answers again from memory for ten minutes', () async {
      final loader = FakeLoader(ok);
      final source = live(loader);
      await Future.wait([source.check(query()), source.check(query())]);
      clock = now.add(const Duration(minutes: 9));
      await source.check(query());
      expect(loader.opened, hasLength(1));
      clock = now.add(const Duration(minutes: 11));
      await source.check(query());
      expect(loader.opened, hasLength(2));
    });

    test('stops for a day when Google objects', () async {
      final loader = FakeLoader((_) => LoadedPage(Uri.parse('https://www.google.com/sorry/index?continue=x'), null));
      final source = live(loader);
      expect(((await source.check(query())) as LiveFailed).problem, LiveProblem.paused);
      loader.answer = ok;
      clock = now.add(const Duration(hours: 23));
      expect(((await source.check(query())) as LiveFailed).problem, LiveProblem.paused);
      expect(loader.opened, hasLength(1));
      clock = now.add(const Duration(hours: 25));
      expect(await source.check(query()), isA<LiveFound>());
    });

    test('a clock set back neither blocks the next page nor keeps an old answer', () async {
      final loader = FakeLoader(ok);
      final source = live(loader);
      await source.check(query());
      clock = now.subtract(const Duration(days: 3));
      await source.check(query());
      expect(loader.opened, hasLength(2));
      expect(waits, [const Duration(seconds: 4)]);
      await pause.write(clock.add(const Duration(days: 90)));
      await source.check(query(currency: DisplayCurrency.usd));
      expect(await pause.read(), clock.add(const Duration(hours: 24)));
    });

    test('names each problem', () async {
      Future<LiveProblem> of(FutureOr<LoadedPage> Function(Uri) f) async =>
          ((await live(FakeLoader(f)).check(query())) as LiveFailed).problem;
      expect(
        await of((_) => LoadedPage(Uri.parse('https://consent.google.com/ml?continue=x'), null)),
        LiveProblem.consentNeeded,
      );
      expect(await of((_) => throw TimeoutException('x')), LiveProblem.offline);
      expect(await of((u) => LoadedPage(u, null)), LiveProblem.unreadable);
      expect(await of((u) => LoadedPage(u, '[[[["x"]]]')), LiveProblem.unreadable);
      expect(
        await of((_) => LoadedPage(Uri.parse('https://www.google.com/travel/flights/unsupported'), page([row()]))),
        LiveProblem.unreadable,
      );
    });

    test('failures cost no quota, and lists without prices are named', () async {
      final loader = FakeLoader((_) => throw TimeoutException('x'));
      final source = live(loader, dailyPages: 1);
      await source.check(query());
      await source.check(query());
      loader.answer = (u) => LoadedPage(u, page([row(price: null)]));
      expect(((await source.check(query())) as LiveFailed).problem, LiveProblem.noPrices);
      expect(((await source.check(query())) as LiveFailed).problem, LiveProblem.dailyLimit);
    });

    test('respects the daily limit and the switch', () async {
      final loader = FakeLoader(ok);
      final source = live(loader, dailyPages: 1);
      await source.check(query());
      final second = await source.check(query(currency: DisplayCurrency.usd));
      expect((second as LiveFailed).problem, LiveProblem.dailyLimit);
      final off = await live(loader, enabled: () async => false).check(query());
      expect((off as LiveFailed).problem, LiveProblem.off);
      expect(loader.opened, hasLength(1));
    });
  });
}
