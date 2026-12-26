// Asks the live source about a few trips through the real browser view of
// this device and prints the answers:
//   flutter build windows --debug -t tool/live_probe.dart
//   PROBE_OUT=<file> build/windows/x64/runner/Debug/air_monitor.exe
import 'dart:io';

import 'package:air_monitor/infrastructure/live/browser_page_loader.dart';
import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_services/air_monitor_services.dart';
import 'package:material_ui/material_ui.dart';

void _say(String line) {
  debugPrint(line);
  final out = Platform.environment['PROBE_OUT'];
  if (out != null) File(out).writeAsStringSync('$line\n', mode: FileMode.append, flush: true);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SizedBox());
  final live = GoogleFlightsLive(loader: BrowserPageLoader());
  final today = TravelDate.fromDateTime(DateTime.now());
  final out = today.addDays(35);

  Future<void> ask(
    String name,
    PlaceCode from,
    PlaceCode to, {
    TravelDate? back,
    List<int> children = const [],
    int adults = 1,
    DisplayCurrency currency = DisplayCurrency.eur,
  }) async {
    final clock = Stopwatch()..start();
    final result = await live.check(
      ProviderQuery(
        criteria: SearchCriteria(
          origin: from,
          destination: to,
          tripType: back == null ? TripType.oneWay : TripType.roundTrip,
          outbound: DateWindow(out),
          inbound: back == null ? null : DateWindow(back),
          passengers: Passengers(adults: adults, childAges: children),
          market: MarketCode('UA'),
          displayCurrency: currency,
        ),
        dates: DateCombination(out, back),
        requestId: 'probe',
      ),
    );
    final text = switch (result) {
      LiveFailed(:final problem) => 'failed: ${problem.name}',
      LiveFound(:final fares) =>
        '${fares.length} fares; '
            '${fares.take(3).map((f) {
              final leg = f.offer.itinerary.outbound;
              final first = leg.segments.first;
              return '${f.offer.price.total.toDecimalString()} ${f.offer.price.total.currency.code} '
                  '${first.carrier}${first.flightNumber} ${leg.origin}-${leg.destination} '
                  '${leg.departure.airportLocal.toIso8601String().substring(0, 16)} stops ${leg.stops}';
            }).join(' | ')}',
    };
    _say('$name (${clock.elapsed.inMilliseconds} ms): $text');
  }

  final a = PlaceCode.airport;
  await ask('one way', a('BUD'), a('MLA'));
  await ask('city, UAH', a('KRK'), PlaceCode.city('LON'), currency: DisplayCurrency.uah);
  await ask(
    'family round trip',
    a('WAW'),
    a('BCN'),
    adults: 2,
    children: [7, 1],
    back: out.addDays(7),
    currency: DisplayCurrency.uah,
  );
  await ask('far away', a('VIE'), a('JFK'), currency: DisplayCurrency.usd);
  await ask('nothing flies', a('KRK'), a('LCJ'));
  _say('done');
  exit(0);
}
