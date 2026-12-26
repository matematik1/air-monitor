import 'package:air_monitor_core/air_monitor_core.dart';

import 'restricted_http.dart';

/// Aviasales Data API through our own price Worker, which holds the API
/// token. Prices were found by Aviasales users within the last 48 hours:
/// real, but not guaranteed to be bookable now.
final class AviasalesProvider implements FlightSearchProvider {
  AviasalesProvider({required this.baseUrl, RestrictedHttp? http, DateTime Function()? clock})
    : _http = http ?? RestrictedHttp(allowedHosts: {baseUrl.host}),
      _clock = clock ?? DateTime.now;

  static const String providerId = 'aviasales';
  static const String sellerHost = 'www.aviasales.com';
  static const Duration maxAge = Duration(hours: 48);

  final Uri baseUrl;
  final RestrictedHttp _http;
  final DateTime Function() _clock;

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
    final criteria = query.criteria;
    // The source prices in EUR/USD; hryvnia is a dated NBU conversion in UI.
    final currency = criteria.displayCurrency == DisplayCurrency.usd ? Currency.usd : Currency.eur;
    final inbound = query.dates.inbound;
    final uri = baseUrl.replace(
      path: '/v1/fares',
      queryParameters: {
        'origin': criteria.origin.code,
        'destination': criteria.destination.code,
        'depart': query.dates.outbound.toIso(),
        if (inbound != null) 'return': inbound.toIso(),
        'currency': currency.code.toLowerCase(),
      },
    );

    final JsonResponse response;
    try {
      response = await _http.getJson(uri);
    } on HttpFailure catch (e) {
      return _fail(query, switch (e.problem) {
        HttpProblem.timeout => ProviderErrorCode.timeout,
        HttpProblem.network || HttpProblem.tooLarge || HttpProblem.notJson => ProviderErrorCode.upstreamError,
      });
    }
    if (response.status != 200) return _fail(query, _codeFor(response), retryAfter: response.retryAfter);

    final body = response.body;
    if (body is! Map || body['source'] != providerId || body['fares'] is! List) {
      return _fail(query, ProviderErrorCode.responseRejected);
    }
    if (body['currency'] != currency.code) return _fail(query, ProviderErrorCode.responseRejected);
    final fetchedAt = DateTime.tryParse('${body['fetchedAt']}')?.toUtc();
    if (fetchedAt == null) return _fail(query, ProviderErrorCode.responseRejected);

    final offers = <FareOffer>[];
    var rejected = 0;
    for (final item in body['fares'] as List) {
      final offer = item is Map ? _offer(item, query, currency, fetchedAt) : null;
      if (offer == null) {
        rejected++;
      } else {
        offers.add(offer);
      }
    }
    offers.sort((a, b) => a.price.total.compareTo(b.price.total));
    return SearchSuccess(
      SearchBatch(
        providerId: providerId,
        dataKind: ProviderDataKind.live,
        query: query,
        requestedAt: requestedAt,
        receivedAt: _clock().toUtc(),
        offers: offers,
        rejectedOfferCount: rejected,
      ),
    );
  }

  FareOffer? _offer(Map<Object?, Object?> item, ProviderQuery query, Currency currency, DateTime fetchedAt) {
    try {
      final criteria = query.criteria;
      final from = item['originAirport'] as String;
      final to = item['destinationAirport'] as String;
      // A user who picked one airport must not be shown another one of the
      // same city as if it were the same trip.
      if (!_matches(criteria.origin, from) || !_matches(criteria.destination, to)) return null;

      final departure = _time(item['departureAt'] as String);
      if (TravelDate.fromDateTime(departure.airportLocal) != query.dates.outbound) return null;
      final carrier = (item['airline'] as String).toUpperCase();
      final outbound = _leg(
        carrier: carrier,
        flightNumber: _flightNumber(item['flightNumber']),
        from: from,
        to: to,
        departure: departure,
        minutes: item['durationToMinutes'] as int?,
        stops: item['transfers'] as int,
      );

      Leg? inbound;
      final returnAt = item['returnAt'] as String?;
      if (criteria.tripType == TripType.roundTrip) {
        if (returnAt == null) return null;
        final back = _time(returnAt);
        if (TravelDate.fromDateTime(back.airportLocal) != query.dates.inbound) return null;
        inbound = _leg(
          carrier: carrier,
          flightNumber: null,
          from: to,
          to: from,
          departure: back,
          minutes: item['durationBackMinutes'] as int?,
          stops: item['returnTransfers'] as int? ?? 0,
        );
      } else if (returnAt != null) {
        return null;
      }

      final foundAt = DateTime.tryParse('${item['foundAt']}')?.toUtc();
      final exact = foundAt != null && !foundAt.isAfter(fetchedAt);
      final passengers = criteria.passengers;
      final path = item['path'] as String?;
      final link = path != null && path.startsWith('/search/') && passengers.total == 1 && passengers.adults == 1
          ? 'https://$sellerHost$path'
          : ManualSearchLinks.aviasales(criteria, query.dates).toString();

      return FareOffer(
        providerId: providerId,
        dataKind: ProviderDataKind.live,
        nature: PriceNature.cachedObservation,
        granularity: PriceGranularity.cheapestForDates,
        itinerary: Itinerary(outbound: outbound, inbound: inbound),
        price: FarePrice.estimatedForGroup(
          single: Money.parse(item['price'] as String, currency),
          passengerCount: passengers.total,
        ),
        conditions: FareConditions(cabin: criteria.cabin),
        seller: SellerLink.parse(link, sellerName: 'Aviasales', allowedHosts: descriptor.sellerHosts),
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

  static bool _matches(PlaceCode place, String airport) => place.kind == PlaceKind.city || place.code == airport;

  static Leg _leg({
    required String carrier,
    required String? flightNumber,
    required String from,
    required String to,
    required ScheduledTime departure,
    required int? minutes,
    required int stops,
  }) {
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

  static SearchFailure _fail(ProviderQuery query, ProviderErrorCode code, {Duration? retryAfter}) =>
      SearchFailure(providerId, query, ProviderError(code, retryAfter: retryAfter));
}
