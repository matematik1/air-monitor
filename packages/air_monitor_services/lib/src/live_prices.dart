import 'dart:async';
import 'dart:convert';

import 'package:air_monitor_core/air_monitor_core.dart';

import 'search_service.dart';

/// Why there is no live answer. Each needs a different hint for the user.
enum LiveProblem {
  /// Google first asks about cookies; only the user may answer.
  consentNeeded,

  /// Google asked automated visitors to stop. Never worked around: live
  /// checks pause for [GoogleFlightsLive.pauseAfterBlock].
  paused,

  /// Our own daily limit of page views is used up.
  dailyLimit,

  offline,

  /// The page opened, but its data was not what we expect.
  unreadable,

  /// Flights are listed, but without prices.
  noPrices,

  unsupported,

  /// Switched off in settings.
  off,
}

sealed class LiveResult {
  const LiveResult();
}

final class LiveFound extends LiveResult {
  const LiveFound({required this.query, required this.fares, required this.observedAt, required this.page});

  final ProviderQuery query;

  /// Cheapest first; empty when nothing flies on these dates.
  final List<FoundFare> fares;
  final DateTime observedAt;
  final Uri page;
}

final class LiveFailed extends LiveResult {
  const LiveFailed(this.problem);

  final LiveProblem problem;
}

/// Asks a seller-side search for the price right now.
abstract interface class LivePrices {
  Future<LiveResult> check(ProviderQuery query);
}

/// Where the browser ended up and the search data embedded in the page.
final class LoadedPage {
  const LoadedPage(this.url, this.data);

  final Uri url;

  /// JSON text `[best, other]`; `null` when the page has none.
  final String? data;
}

/// Opens an address in a real browser view of this device.
abstract interface class PageLoader {
  /// Throws [TimeoutException] or another exception when offline.
  Future<LoadedPage> load(Uri page);
}

/// Remembers until when live checks must rest, also across restarts.
abstract interface class PauseStore {
  Future<DateTime?> read();
  Future<void> write(DateTime until);
}

final class InMemoryPauseStore implements PauseStore {
  DateTime? _until;

  @override
  Future<DateTime?> read() async => _until;

  @override
  Future<void> write(DateTime until) async => _until = until;
}

/// Live prices from the public Google Flights result page.
///
/// The page is opened by the ordinary browser component of the device under
/// its own name, one page at a time, only for what the user searches or
/// watches. Nothing is disguised: no forged headers, no proxies, no CAPTCHA
/// solving. When Google says stop, we stop.
final class GoogleFlightsLive implements LivePrices {
  GoogleFlightsLive({
    required this._loader,
    QuotaStore? quota,
    PauseStore? pause,
    this.isEnabled,
    this.onStatus,
    this.language = _defaultLanguage,
    this.minGap = const Duration(seconds: 4),
    this.cacheFor = const Duration(minutes: 10),
    this.dailyPages = 120,
    DateTime Function()? clock,
    Future<void> Function(Duration)? delay,
  }) : _quota = quota ?? InMemoryQuotaStore(),
       _pause = pause ?? InMemoryPauseStore(),
       _clock = clock ?? DateTime.now,
       _delay = delay ?? Future<void>.delayed;

  static const String providerId = 'google_flights';
  static const String sellerName = 'Google Flights';
  static const Duration pauseAfterBlock = Duration(hours: 24);
  static String _defaultLanguage() => 'uk';

  final PageLoader _loader;
  final QuotaStore _quota;
  final PauseStore _pause;
  final Future<bool> Function()? isEnabled;

  /// Told after every attempt: the problem, or `null` when it worked.
  final Future<void> Function(LiveProblem? problem)? onStatus;
  final String Function() language;
  final Duration minGap;
  final Duration cacheFor;
  final int dailyPages;
  final DateTime Function() _clock;
  final Future<void> Function(Duration) _delay;

  final Map<String, LiveFound> _recent = {};
  final Map<String, Future<LiveResult>> _running = {};
  Future<void> _queue = Future.value();
  DateTime? _lastPage;

  @override
  Future<LiveResult> check(ProviderQuery query) {
    if (query.criteria.passengers.total > GoogleFlightsLink.maxPassengers) {
      return Future.value(const LiveFailed(LiveProblem.unsupported));
    }
    // The currency is not part of comparability, but the page answers in it.
    final key = '${query.comparabilitySignature}|${query.criteria.displayCurrency.name}';
    final known = _recent[key];
    if (known != null && isWithin(known.observedAt, _clock(), cacheFor)) return Future.value(known);
    return _running[key] ??= _enqueue(query, key).whenComplete(() {
      // A block, not an arrow: returning the removed future would make it
      // wait for itself.
      _running.remove(key);
    });
  }

  Future<LiveResult> _enqueue(ProviderQuery query, String key) {
    final result = _queue.then((_) => _open(query, key));
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<LiveResult> _open(ProviderQuery query, String key) async {
    final result = await _attempt(query, key);
    try {
      await onStatus?.call(result is LiveFailed ? result.problem : null);
    } on Exception {
      // The status is only a hint; the answer itself matters more.
    }
    return result;
  }

  Future<LiveResult> _attempt(ProviderQuery query, String key) async {
    try {
      if (!(await isEnabled?.call() ?? true)) return const LiveFailed(LiveProblem.off);
      final until = await _pause.read();
      if (until != null && _clock().isBefore(until)) {
        // Written while the clock was ahead: never longer than a full pause.
        final latest = _clock().add(pauseAfterBlock);
        if (until.isAfter(latest)) await _pause.write(latest);
        return const LiveFailed(LiveProblem.paused);
      }
      final day = _clock().toUtc().toIso8601String().substring(0, 10);
      if (await _quota.used(providerId, day) >= dailyPages) return const LiveFailed(LiveProblem.dailyLimit);
      final last = _lastPage;
      if (last != null) {
        final wait = minGap - _clock().difference(last);
        // A clock set back must not turn a short pause into days.
        if (wait > Duration.zero) await _delay(wait > minGap ? minGap : wait);
      }
      _lastPage = _clock();
      final uri = GoogleFlightsLink.build(query.criteria, query.dates, language: language());
      final page = await _loader.load(uri);
      // Only pages that Google really served count.
      await _quota.increment(providerId, day);
      final problem = _problemOf(page);
      if (problem == LiveProblem.paused) await _pause.write(_clock().add(pauseAfterBlock));
      if (problem != null) return LiveFailed(problem);
      final now = _clock();
      final parsed = GoogleFlightsPage.parse(page.data!, query: query, page: uri, observedAt: now);
      if (parsed == null) return const LiveFailed(LiveProblem.unreadable);
      if (parsed.fares.isEmpty && parsed.unpriced > 0) return const LiveFailed(LiveProblem.noPrices);
      final found = LiveFound(query: query, fares: parsed.fares, observedAt: now, page: uri);
      _recent.removeWhere((_, v) => !isWithin(v.observedAt, now, cacheFor));
      return _recent[key] = found;
    } on Exception {
      return const LiveFailed(LiveProblem.offline);
    } on Error {
      return const LiveFailed(LiveProblem.unreadable);
    }
  }

  static LiveProblem? _problemOf(LoadedPage page) {
    final url = page.url;
    if (url.host == 'consent.google.com') return LiveProblem.consentNeeded;
    if (url.host == GoogleFlightsLink.host && url.path.startsWith('/sorry')) return LiveProblem.paused;
    if (url.host != GoogleFlightsLink.host || url.path != GoogleFlightsLink.path) return LiveProblem.unreadable;
    return page.data == null ? LiveProblem.unreadable : null;
  }
}

/// Reads the flight lists embedded in a result page. The format is not
/// documented, so every field is checked and anything unexpected is dropped:
/// a missing price is better than a wrong one.
abstract final class GoogleFlightsPage {
  static const int maxLength = 4 * 1024 * 1024;
  static final RegExp _carrier = RegExp(r'^[A-Z0-9]{2}$');
  static final RegExp _number = RegExp(r'^\d{1,4}[A-Z]?$');

  /// `null` when the page is not in the expected format. No fares and nothing
  /// `unpriced` means Google answered that there are no flights.
  static ({List<FoundFare> fares, int unpriced})? parse(
    String data, {
    required ProviderQuery query,
    required Uri page,
    required DateTime observedAt,
  }) {
    if (data.length > maxLength) return null;
    final Object? json;
    try {
      json = jsonDecode(data);
    } on FormatException {
      return null;
    }
    if (json is! List || json.length != 2) return null;
    final from = GoogleFlightsLink.airportsOf(query.criteria.origin).toSet();
    final to = GoogleFlightsLink.airportsOf(query.criteria.destination).toSet();
    final fares = <String, FoundFare>{};
    var priced = 0;
    var unpriced = 0;
    for (final group in json) {
      // A list that is absent is null; a present one wraps its rows once more.
      if (group == null) continue;
      if (group is! List) return null;
      final rows = group.isEmpty ? null : group[0];
      if (rows == null) continue;
      if (rows is! List) return null;
      for (final row in rows.take(200)) {
        if (_at(row, [1, 0, 1]) == null) {
          unpriced++; // sold out or price unknown
          continue;
        }
        priced++;
        final fare = _fare(row, query, page, observedAt, from, to);
        if (fare == null) continue;
        final leg = fare.offer.itinerary.outbound;
        final key = '${leg.flights}|${leg.signature}|${leg.duration.inMinutes}';
        final known = fares[key];
        if (known == null || fare.offer.price.total < known.offer.price.total) fares[key] = fare;
      }
    }
    if (priced > 0 && fares.isEmpty) return null;
    return (
      fares: fares.values.toList()..sort((a, b) => a.offer.price.total.compareTo(b.offer.price.total)),
      unpriced: unpriced,
    );
  }

  static FoundFare? _fare(
    Object? row,
    ProviderQuery query,
    Uri page,
    DateTime observedAt,
    Set<String> from,
    Set<String> to,
  ) {
    final currency = query.criteria.displayCurrency.currency;
    final price = _at(row, [1, 0, 1]);
    // The booking token names the currency; without this proof a page that
    // ignored our currency would turn 100 euros into 100 hryvnias.
    if (price is! int || price <= 0 || !_namesCurrency(_at(row, [1, 1]), currency.code)) return null;

    final segments = _at(row, [0, 2]);
    if (segments is! List || segments.isEmpty || segments.length > 6) return null;
    final origin = _at(segments.first, [3]);
    final destination = _at(segments.last, [6]);
    if (origin is! String || destination is! String || !from.contains(origin) || !to.contains(destination)) return null;

    final departure = _local(_at(segments.first, [20]), _at(segments.first, [8]));
    final arrival = _local(_at(segments.last, [21]), _at(segments.last, [10]));
    final minutes = _at(row, [0, 9]);
    final day = query.dates.outbound;
    if (departure == null || arrival == null || minutes is! int || minutes <= 0 || minutes > 6000) return null;
    if (departure.year != day.year || departure.month != day.month || departure.day != day.day) return null;

    final carrier = _at(segments.first, [22, 0]);
    final number = _at(segments.first, [22, 1]);
    if (carrier is! String || !_carrier.hasMatch(carrier)) return null;
    final flight = '$number';
    final flights = _flights(segments);

    // Only local clocks and the duration are given, so only the difference
    // between the two zones is known. It is split so that both offsets are
    // possible ones; the local clocks and the duration stay exact.
    final shift = arrival.difference(departure).inMinutes - minutes;
    if (shift.abs() > _widestShift) return null;
    final fromOffset = shift > _eastmost
        ? _eastmost - shift
        : shift < _westmost
        ? _westmost - shift
        : 0;
    final departureUtc = departure.subtract(Duration(minutes: fromOffset));

    final back = query.dates.inbound;
    return FoundFare(
      query,
      FareOffer(
        providerId: GoogleFlightsLive.providerId,
        dataKind: ProviderDataKind.live,
        nature: PriceNature.liveQuote,
        granularity: PriceGranularity.cheapestForDates,
        itinerary: Itinerary(
          outbound: Leg.summary(
            Segment(
              carrier: carrier,
              flightNumber: _number.hasMatch(flight) ? flight : null,
              from: origin,
              to: destination,
              departure: ScheduledTime(utc: departureUtc, utcOffsetMinutes: fromOffset),
              arrival: ScheduledTime(
                utc: departureUtc.add(Duration(minutes: minutes)),
                utcOffsetMinutes: fromOffset + shift,
              ),
            ),
            stops: segments.length - 1,
            flights: flights,
          ),
          // The total already includes the cheapest way back; which flight
          // that is, the user chooses on the page.
          inbound: back == null ? null : Leg.unspecified(from: destination, to: origin, day: back),
        ),
        price: FarePrice(
          total: Money.parse('$price', currency),
          passengerCount: query.criteria.passengers.total,
          completeness: PriceCompleteness.complete,
        ),
        conditions: FareConditions(cabin: query.criteria.cabin),
        seller: SellerLink.parse(
          page.toString(),
          sellerName: GoogleFlightsLive.sellerName,
          allowedHosts: const {GoogleFlightsLink.host},
        ),
        observedAt: observedAt,
      ),
    );
  }

  static const int _westmost = -12 * 60;
  static const int _eastmost = 14 * 60;
  static const int _widestShift = _eastmost - _westmost;

  /// Designators of all segments, or `null` when one is missing.
  static List<String>? _flights(List<Object?> segments) {
    final result = <String>[];
    for (final segment in segments) {
      final carrier = _at(segment, [22, 0]);
      final number = '${_at(segment, [22, 1])}';
      if (carrier is! String || !_carrier.hasMatch(carrier) || !_number.hasMatch(number)) return null;
      result.add('$carrier$number');
    }
    return result;
  }

  static Object? _at(Object? value, List<int> path) {
    var current = value;
    for (final i in path) {
      if (current is! List || i >= current.length) return null;
      current = current[i];
    }
    return current;
  }

  /// `[2027,1,30]` and `[12,40]`; zeros are left out: `[9]`, `[null,56]`.
  static DateTime? _local(Object? date, Object? time) {
    if (date is! List || date.length != 3 || date.any((v) => v is! int)) return null;
    if (time is! List || time.length > 2 || time.any((v) => v != null && v is! int)) return null;
    final [year, month, day] = date.cast<int>();
    final hour = time.isEmpty ? 0 : (time[0] as int?) ?? 0;
    final minute = time.length < 2 ? 0 : (time[1] as int?) ?? 0;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    final result = DateTime.utc(year, month, day, hour, minute);
    return result.month == month && result.day == day ? result : null;
  }

  static bool _namesCurrency(Object? token, String code) {
    if (token is! String) return false;
    try {
      final bytes = base64.decode(base64.normalize(token));
      return latin1.decode(bytes).contains(code);
    } on FormatException {
      return false;
    }
  }
}
