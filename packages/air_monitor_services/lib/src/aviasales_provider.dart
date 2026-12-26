import 'dart:async';

import 'package:air_monitor_core/air_monitor_core.dart';

import 'restricted_http.dart';

/// Aviasales Data API through our own price Worker, which holds the API
/// token. Prices were found by Aviasales users within the last seven days:
/// real, but not guaranteed to be bookable now. Every offer says when.
final class AviasalesProvider implements FlightSearchProvider {
  AviasalesProvider({required this.baseUrl, RestrictedHttp? http, DateTime Function()? clock})
    : _http = http ?? RestrictedHttp(allowedHosts: {baseUrl.host}),
      _clock = clock ?? DateTime.now;

  static const String providerId = 'aviasales';

  /// IATA pseudo-code for "any airline": the source did not name one.
  static const String unknownCarrier = 'YY';
  static const String sellerHost = 'www.aviasales.com';
  static const Duration maxAge = Duration(days: 7);
  static const Duration monthTtl = Duration(minutes: 5);
  static const Duration failureTtl = Duration(seconds: 15);

  final Uri baseUrl;
  final RestrictedHttp _http;
  final DateTime Function() _clock;
  final Map<String, (DateTime, Future<_Month>)> _months = {};

  @override
  final ProviderDescriptor descriptor = ProviderDescriptor(
    id: providerId,
    displayName: 'Aviasales',
    kind: ProviderDataKind.live,
    priceNature: PriceNature.cachedObservation,
    granularity: PriceGranularity.cheapestForDates,
    capabilities: const ProviderCapabilities(
      supportsRoundTrip: true,
      maxPassengers: 9,
      cabins: {CabinClass.economy},
      supportsChildren: true,
      supportsInfants: true,
      supportsCityCodes: true,
    ),
    sellerHosts: {sellerHost},
    access: AccessVerification(
      method: AccessMethod.officialApi,
      termsUrl: Uri.parse('https://support.travelpayouts.com/hc/en-us/articles/41495884574866'),
      verifiedOn: DateTime.utc(2026, 12, 26),
      summary:
          'Official answer: periodic requests, price alerts and stored history are allowed; '
          'users must be told that prices are cached and may change.',
    ),
    manualSearchUrl: Uri.parse('https://www.aviasales.com/'),
  );

  @override
  Future<SearchOutcome> search(ProviderQuery query) async {
    final requestedAt = _clock().toUtc();
    final dates = query.dates;
    final inbound = dates.inbound;
    final criteria = query.criteria;

    final _Answer answer;
    if (inbound == null) {
      answer = await _load(query, criteria.origin, criteria.destination, dates.outbound, null);
    } else {
      answer = await _loadRoundTrip(query, dates.outbound, inbound);
    }
    final error = answer.error;
    if (error != null) return SearchFailure(providerId, query, error);

    final offers = answer.offers..sort((a, b) => a.price.total.compareTo(b.price.total));
    return SearchSuccess(
      SearchBatch(
        providerId: providerId,
        dataKind: ProviderDataKind.live,
        query: query,
        requestedAt: requestedAt,
        receivedAt: _clock().toUtc(),
        offers: offers,
        rejectedOfferCount: answer.rejected,
      ),
    );
  }

  /// People search exact date pairs far less often than single days, so a
  /// round trip is also offered as two one-way tickets.
  Future<_Answer> _loadRoundTrip(ProviderQuery query, TravelDate outbound, TravelDate inbound) async {
    final c = query.criteria;
    final [pair, out, back] = await Future.wait([
      _load(query, c.origin, c.destination, outbound, inbound),
      _load(query, c.origin, c.destination, outbound, null),
      _load(query, c.destination, c.origin, inbound, null),
    ]);
    if (pair.error != null && (out.error != null || back.error != null)) return pair;
    final offers = [...pair.offers];
    final rejected = pair.rejected + out.rejected + back.rejected;
    if (out.offers.isNotEmpty && back.offers.isNotEmpty) {
      FareOffer cheapest(List<FareOffer> list) =>
          list.reduce((a, b) => a.price.total <= b.price.total ? a : b);
      offers.add(_combine(query, cheapest(out.offers), cheapest(back.offers)));
    }
    return _Answer(offers, rejected);
  }

  FareOffer _combine(ProviderQuery query, FareOffer out, FareOffer back) {
    // The pair is only as fresh as its older half.
    final older = out.observedAt.isBefore(back.observedAt) ? out : back;
    return FareOffer(
      providerId: providerId,
      dataKind: ProviderDataKind.live,
      nature: PriceNature.cachedObservation,
      granularity: PriceGranularity.cheapestForDates,
      isSplitTicket: true,
      itinerary: Itinerary(outbound: out.itinerary.outbound, inbound: back.itinerary.outbound),
      price: FarePrice(
        total: out.price.total + back.price.total,
        passengerCount: out.price.passengerCount,
        isGroupEstimate: out.price.isGroupEstimate,
      ),
      conditions: out.conditions,
      seller: SellerLink.parse(
        ManualSearchLinks.aviasales(query.criteria, query.dates).toString(),
        sellerName: out.seller.sellerName == back.seller.sellerName ? out.seller.sellerName : 'Aviasales',
        allowedHosts: descriptor.sellerHosts,
      ),
      observedAt: older.observedAt,
      ageUncertainty: out.ageUncertainty ?? back.ageUncertainty,
    );
  }

  Future<_Answer> _load(
    ProviderQuery query,
    PlaceCode origin,
    PlaceCode destination,
    TravelDate depart,
    TravelDate? back,
  ) async {
    final currency = query.criteria.displayCurrency.currency;
    final month = await _month(
      baseUrl.replace(
        path: '/v1/fares',
        queryParameters: {
          'origin': origin.code,
          'destination': destination.code,
          'depart': depart.toIso().substring(0, 7),
          if (back != null) 'return': back.toIso().substring(0, 7),
          'currency': currency.code.toLowerCase(),
        },
      ),
      currency,
    );
    final error = month.error;
    if (error != null) return _Answer.failed(error);

    final offers = <FareOffer>[];
    var rejected = month.malformed;
    for (final item in month.fares) {
      if (item['departDate'] != depart.toIso() || item['returnDate'] != back?.toIso()) continue;
      if (_isOtherAirport(item, origin, destination)) continue;
      final offer = _offer(item, query, origin, destination, depart, back, month.fetchedAt);
      if (offer == null) {
        rejected++;
      } else {
        offers.add(offer);
      }
    }
    return _Answer(offers, rejected);
  }

  /// The Worker answers with a whole month, so the dates of one flexible
  /// search share a single request.
  Future<_Month> _month(Uri uri, Currency currency) {
    final now = _clock();
    _months.removeWhere((_, entry) => !entry.$1.isAfter(now));
    final known = _months['$uri'];
    if (known != null) return known.$2;
    final loading = _fetchMonth(uri, currency);
    _months['$uri'] = (now.add(monthTtl), loading);
    unawaited(
      loading.then((month) {
        if (month.error != null && identical(_months['$uri']?.$2, loading)) {
          _months['$uri'] = (_clock().add(failureTtl), loading);
        }
      }),
    );
    return loading;
  }

  Future<_Month> _fetchMonth(Uri uri, Currency currency) async {
    final JsonResponse response;
    try {
      response = await _http.getJson(uri);
    } on HttpFailure catch (e) {
      return _Month.failed(switch (e.problem) {
        HttpProblem.timeout => ProviderErrorCode.timeout,
        HttpProblem.network || HttpProblem.tooLarge || HttpProblem.notJson => ProviderErrorCode.upstreamError,
      });
    }
    if (response.status != 200) return _Month.failed(_codeFor(response), retryAfter: response.retryAfter);

    final body = response.body;
    if (body is! Map || body['source'] != providerId || body['currency'] != currency.code) {
      return _Month.failed(ProviderErrorCode.responseRejected);
    }
    final fares = body['fares'];
    final fetchedAt = DateTime.tryParse('${body['fetchedAt']}')?.toUtc();
    if (fares is! List || fetchedAt == null) return _Month.failed(ProviderErrorCode.responseRejected);
    final items = fares.whereType<Map<Object?, Object?>>().toList();
    return _Month(items, fares.length - items.length, fetchedAt);
  }

  /// A user who picked one airport must not be shown another one of the same
  /// city as if it were the same trip. Day prices name no airport and belong
  /// to the whole city.
  static bool _isOtherAirport(Map<Object?, Object?> item, PlaceCode origin, PlaceCode destination) {
    bool other(PlaceCode place, Object? airport) {
      if (place.kind == PlaceKind.city) return false;
      return airport == null ? MetroArea.of(place.code) != null : airport != place.code;
    }

    return other(origin, item['originAirport']) || other(destination, item['destinationAirport']);
  }

  FareOffer? _offer(
    Map<Object?, Object?> item,
    ProviderQuery query,
    PlaceCode origin,
    PlaceCode destination,
    TravelDate depart,
    TravelDate? back,
    DateTime fetchedAt,
  ) {
    try {
      final criteria = query.criteria;
      // Without an airport the price is for the city; the UI then shows the
      // code the user searched for and asks to check the airport.
      final from = item['originAirport'] as String? ?? origin.code;
      final to = item['destinationAirport'] as String? ?? destination.code;

      final carrier = (item['airline'] as String? ?? unknownCarrier).toUpperCase();
      final stops = item['transfers'] as int;
      final outbound = _leg(
        carrier: carrier,
        flightNumber: _flightNumber(item['flightNumber']),
        from: from,
        to: to,
        day: depart,
        departureAt: item['departureAt'] as String?,
        // `durationTo` leaves out transfer time, so it is used for direct
        // flights only; one-way totals include it.
        minutes: back == null
            ? item['durationMinutes'] as int?
            : stops == 0
            ? item['durationToMinutes'] as int?
            : null,
        stops: stops,
      );

      Leg? inbound;
      if (back != null) {
        final returnStops = item['returnTransfers'] as int? ?? 0;
        inbound = _leg(
          carrier: carrier,
          flightNumber: null,
          from: to,
          to: from,
          day: back,
          departureAt: item['returnAt'] as String?,
          minutes: returnStops == 0 ? item['durationBackMinutes'] as int? : null,
          stops: returnStops,
        );
      }

      final foundAt = DateTime.tryParse('${item['foundAt']}')?.toUtc();
      final exact = foundAt != null && !foundAt.isAfter(fetchedAt);
      final passengers = criteria.passengers;
      final path = item['path'] as String?;
      final link =
          path != null && path.startsWith('/search/') && passengers.total == 1 && passengers.adults == 1
          ? 'https://$sellerHost$path'
          : ManualSearchLinks.aviasalesFor(origin, destination, depart, back, criteria).toString();
      final seller = (item['seller'] as String?)?.trim() ?? '';

      return FareOffer(
        providerId: providerId,
        dataKind: ProviderDataKind.live,
        nature: PriceNature.cachedObservation,
        granularity: PriceGranularity.cheapestForDates,
        itinerary: Itinerary(outbound: outbound, inbound: inbound),
        price: FarePrice.estimatedForGroup(
          single: Money.parse(item['price'] as String, criteria.displayCurrency.currency),
          passengerCount: passengers.total,
        ),
        conditions: FareConditions(cabin: criteria.cabin),
        seller: SellerLink.parse(
          link,
          sellerName: seller.isEmpty || seller.length > 60 ? 'Aviasales' : seller,
          allowedHosts: descriptor.sellerHosts,
        ),
        observedAt: exact ? foundAt : fetchedAt,
        ageUncertainty: exact ? null : maxAge,
      );
    } on TypeError {
      return null;
    } on ArgumentError {
      return null;
    } on FormatException {
      return null;
    } on InvalidSellerLink {
      return null;
    }
  }

  static Leg _leg({
    required String carrier,
    required String? flightNumber,
    required String from,
    required String to,
    required TravelDate day,
    required String? departureAt,
    required int? minutes,
    required int stops,
  }) {
    final departure = departureAt == null
        ? ScheduledTime(utc: DateTime.utc(day.year, day.month, day.day, 12), utcOffsetMinutes: 0)
        : _time(departureAt);
    if (TravelDate.fromDateTime(departure.airportLocal) != day) {
      throw const FormatException('Time and date disagree');
    }
    final known = minutes != null && minutes > 0;
    return Leg.summary(
      Segment(
        carrier: carrier,
        flightNumber: flightNumber,
        from: from,
        to: to,
        departure: departure,
        // Local arrival time is unknown; the UI shows only the duration.
        arrival: ScheduledTime(
          utc: departure.utc.add(Duration(minutes: known ? minutes : 1)),
          utcOffsetMinutes: departure.utcOffsetMinutes,
        ),
      ),
      stops: stops,
      durationKnown: known,
      timeKnown: departureAt != null,
    );
  }

  static final RegExp _flight = RegExp(r'^\d{1,4}[A-Z]?$');

  static String? _flightNumber(Object? raw) {
    final text = '${raw ?? ''}'.trim().toUpperCase();
    return _flight.hasMatch(text) ? text : null;
  }

  static final RegExp _offset = RegExp(r'(Z|[+-]\d{2}:?\d{2})$');

  static ScheduledTime _time(String iso) {
    final match = _offset.firstMatch(iso);
    if (match == null) throw FormatException('Time without UTC offset', iso);
    final text = match.group(1)!;
    var minutes = 0;
    if (text != 'Z') {
      final digits = text.replaceAll(':', '');
      minutes = int.parse(digits.substring(1, 3)) * 60 + int.parse(digits.substring(3, 5));
      if (digits.startsWith('-')) minutes = -minutes;
    }
    return ScheduledTime(utc: DateTime.parse(iso), utcOffsetMinutes: minutes);
  }

  static ProviderErrorCode _codeFor(JsonResponse response) {
    final body = response.body;
    final error = body is Map ? body['error'] : null;
    final code = error is Map ? error['code'] : null;
    return switch (code) {
      'rate_limited' || 'upstream_rate_limited' => ProviderErrorCode.rateLimited,
      'quota_exhausted' => ProviderErrorCode.quotaExhausted,
      'not_configured' => ProviderErrorCode.unavailable,
      'upstream_timeout' => ProviderErrorCode.timeout,
      'invalid_request' => ProviderErrorCode.unsupportedCriteria,
      'currency_mismatch' => ProviderErrorCode.responseRejected,
      _ => response.status == 429 ? ProviderErrorCode.rateLimited : ProviderErrorCode.upstreamError,
    };
  }
}

final class _Answer {
  _Answer(this.offers, this.rejected) : error = null;

  _Answer.failed(ProviderError this.error) : offers = [], rejected = 0;

  final List<FareOffer> offers;
  final int rejected;
  final ProviderError? error;
}

final class _Month {
  _Month(this.fares, this.malformed, this.fetchedAt) : error = null;

  _Month.failed(ProviderErrorCode code, {Duration? retryAfter})
    : fares = const [],
      malformed = 0,
      fetchedAt = DateTime.utc(1970),
      error = ProviderError(code, retryAfter: retryAfter);

  final List<Map<Object?, Object?>> fares;
  final int malformed;
  final DateTime fetchedAt;
  final ProviderError? error;
}
