import 'dart:convert';
import 'dart:io';

import 'package:air_monitor/app/app.dart';
import 'package:air_monitor/app/app_controller.dart';
import 'package:air_monitor/app/app_services.dart';
import 'package:air_monitor/app/provider_setup.dart';
import 'package:air_monitor/infrastructure/notifications/alert_dispatcher.dart';
import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:air_monitor_services/air_monitor_services.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

/// Records messages instead of showing system notifications.
final class RecordingChannel implements AlertChannel {
  final List<AlertMessage> sent = [];

  @override
  Future<void> send(AlertMessage message) async => sent.add(message);
}

final class TestApp {
  TestApp(this.controller, this.channel);

  final AppController controller;
  final RecordingChannel channel;

  AppServices get services => controller.services;
}

final testNow = DateTime(2027, 1, 10, 12);

/// Answers like our price Worker: a fresh ticket, an older one with a stop
/// and cheaper one-way tickets on other days.
http.Response fakePrices(http.Request request) {
  final q = request.url.queryParameters;
  final back = q['return'];
  Map<String, Object?> fare(String day, String price, Map<String, Object?> more) => {
    'departDate': '${q['depart']}-$day',
    'returnDate': back == null ? null : '$back-31',
    'originAirport': q['origin'],
    'destinationAirport': q['destination'],
    'price': price,
    'airline': 'W6',
    'flightNumber': '2003',
    'departureAt': '${q['depart']}-${day}T06:05:00+01:00',
    'returnAt': back == null ? null : '$back-31T21:10:00+01:00',
    'transfers': 0,
    'returnTransfers': back == null ? null : 0,
    'durationMinutes': 165,
    'durationToMinutes': 165,
    'durationBackMinutes': back == null ? null : 170,
    'foundAt': testNow.toUtc().subtract(const Duration(hours: 5)).toIso8601String(),
    'seller': 'Wizz Air',
    'path': '/search/x',
    ...more,
  };
  final fares = [
    fare('24', '1864.00', {}),
    fare('24', '2410.00', {
      'airline': 'LO',
      'transfers': 1,
      'durationMinutes': 420,
      'seller': 'Kiwi.com',
      'foundAt': testNow.toUtc().subtract(const Duration(days: 4)).toIso8601String(),
    }),
    if (back == null)
      for (final day in ['25', '31'])
        fare(day, '930.00', {
          'airline': 'FR',
          'seller': 'Tickets',
        }),
  ];
  return http.Response(
    jsonEncode({
      'source': 'aviasales',
      'fetchedAt': testNow.toUtc().toIso8601String(),
      'cached': false,
      'currency': q['currency']!.toUpperCase(),
      'maxAgeHours': 168,
      'fares': fares,
    }),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

/// Live answers without a browser; [problem] or made-up current flights.
final class FakeLive implements LivePrices {
  LiveProblem? problem;
  bool onlyWithStops = false;
  final List<String> asked = [];

  @override
  Future<LiveResult> check(ProviderQuery query) async {
    asked.add(query.dates.signature);
    if (problem case final p?) return LiveFailed(p);
    final page = GoogleFlightsLink.build(query.criteria, query.dates);
    final day = query.dates.outbound;
    FoundFare fare(String carrier, String number, String price, int hour, {int stops = 0}) {
      final at = DateTime.utc(day.year, day.month, day.day, hour, 5);
      final back = query.dates.inbound;
      return FoundFare(
        query,
        FareOffer(
          providerId: GoogleFlightsLive.providerId,
          dataKind: ProviderDataKind.live,
          granularity: PriceGranularity.cheapestForDates,
          itinerary: Itinerary(
            outbound: Leg.summary(
              Segment(
                carrier: carrier,
                flightNumber: number,
                from: query.criteria.origin.code,
                to: query.criteria.destination.code,
                departure: ScheduledTime(utc: at, utcOffsetMinutes: 0),
                arrival: ScheduledTime(utc: at.add(const Duration(minutes: 165)), utcOffsetMinutes: 0),
              ),
              stops: stops,
              flights: ['$carrier$number', if (stops > 0) '${carrier}600'],
            ),
            inbound: back == null
                ? null
                : Leg.unspecified(from: query.criteria.destination.code, to: query.criteria.origin.code, day: back),
          ),
          price: FarePrice(
            total: Money.parse(price, query.criteria.displayCurrency.currency),
            passengerCount: query.criteria.passengers.total,
          ),
          conditions: FareConditions(cabin: query.criteria.cabin),
          seller: SellerLink.parse(
            page.toString(),
            sellerName: GoogleFlightsLive.sellerName,
            allowedHosts: const {GoogleFlightsLink.host},
          ),
          observedAt: testNow,
        ),
      );
    }

    return LiveFound(
      query: query,
      observedAt: testNow,
      page: page,
      fares: [
        if (!onlyWithStops) fare('W6', '2003', '1990', 6),
        fare('LO', '441', '3120', 14, stops: 1),
      ],
    );
  }
}

Future<TestApp> createTestApp({
  bool demo = false,
  bool prices = false,
  String locale = 'uk',
  LivePrices? live,
  DateTime Function()? clock,
}) async {
  final now = clock ?? () => testNow;
  final database = AppDatabase(NativeDatabase.memory());
  final airports = AirportDirectory.parse(
    airportsTsv: File('assets/data/airports.tsv').readAsStringSync(),
    countriesTsv: File('assets/data/countries.tsv').readAsStringSync(),
  );
  final services = AppServices(
    database: database,
    airports: airports,
    live: (_) => live,
    clock: now,
    registry: prices
        ? ProviderRegistry([
            AviasalesProvider(
              baseUrl: Uri.parse('https://prices.example.workers.dev'),
              http: RestrictedHttp(
                allowedHosts: {'prices.example.workers.dev'},
                client: MockClient((r) async => fakePrices(r)),
              ),
              clock: () => testNow,
            ),
          ], allowDemo: false)
        : buildProviderRegistry(allowDemo: demo, clock: () => testNow),
    rates: ExchangeRateService(
      ExchangeRateRepository(database),
      clock: () => testNow,
      http: RestrictedHttp(
        allowedHosts: {ExchangeRateService.host},
        client: MockClient(
          (_) async => http.Response(
            '[{"cc":"EUR","rate":50,"exchangedate":"10.01.2027"},{"cc":"USD","rate":42,"exchangedate":"10.01.2027"}]',
            200,
          ),
        ),
      ),
    ),
  );
  final profile = await services.profiles.createGuest(
    locale: locale,
    displayCurrency: DisplayCurrency.uah,
    market: MarketCode('UA'),
  );
  final channel = RecordingChannel();
  final controller = AppController(
    services: services,
    profile: profile,
    dispatcher: AlertDispatcher(services, {NotificationChannel.system: channel}),
  );
  return TestApp(controller, channel);
}

SearchCriteria sampleCriteria() => SearchCriteria(
  origin: PlaceCode.airport('KRK'),
  destination: PlaceCode.airport('BCN'),
  tripType: TripType.oneWay,
  outbound: DateWindow(TravelDate(2027, 2, 10)),
  passengers: Passengers(adults: 1),
  market: MarketCode('UA'),
  displayCurrency: DisplayCurrency.uah,
);

extension AppTester on WidgetTester {
  Future<void> showApp(TestApp app, {Size size = const Size(1200, 900), bool welcomeSeen = true}) async {
    view.physicalSize = size;
    view.devicePixelRatio = 1;
    addTearDown(view.reset);
    await pumpWidget(AirMonitorApp(controller: app.controller, welcomeSeen: welcomeSeen));
    await settle();
  }

  /// Lets database streams deliver and animations finish.
  Future<void> settle() async {
    for (var i = 0; i < 12; i++) {
      await runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await pump(const Duration(milliseconds: 60));
    }
  }

  /// Disposes the UI and lets drift's stream clean-up timers fire. The
  /// in-memory database is left to the garbage collector.
  Future<void> close(TestApp app) async {
    await pumpWidget(const SizedBox());
    await pump(const Duration(seconds: 2));
  }

  Future<void> choosePlace(String field, String query, String code) async {
    await tap(find.byKey(Key(field)));
    await settle();
    await enterText(find.byKey(const Key('place-input')), query);
    await settle();
    await tap(find.text(code).last);
    await settle();
  }
}
