import '../money/money.dart';
import '../search/search_criteria.dart';
import '../search/travel_date.dart';
import 'freshness.dart';
import 'provider_descriptor.dart';
import 'seller_link.dart';

/// An instant plus the airport's UTC offset at that instant, so local times
/// are shown correctly and durations are computed from UTC, not by
/// subtracting two different local clocks.
final class ScheduledTime {
  ScheduledTime({required DateTime utc, required this.utcOffsetMinutes}) : utc = utc.toUtc() {
    if (utcOffsetMinutes < -12 * 60 || utcOffsetMinutes > 14 * 60) {
      throw ArgumentError.value(utcOffsetMinutes, 'utcOffsetMinutes');
    }
  }

  final DateTime utc;
  final int utcOffsetMinutes;

  /// Wall-clock time at the airport (fields only; the zone is not attached).
  DateTime get airportLocal => utc.add(Duration(minutes: utcOffsetMinutes));
}

/// One flight segment.
final class Segment {
  Segment({
    required this.carrier,
    required this.flightNumber,
    required this.from,
    required this.to,
    required this.departure,
    required this.arrival,
  }) {
    if (!_carrierPattern.hasMatch(carrier)) {
      throw ArgumentError.value(carrier, 'carrier', 'Expected IATA designator');
    }
    final number = flightNumber;
    if (number != null && !_flightPattern.hasMatch(number)) {
      throw ArgumentError.value(flightNumber, 'flightNumber');
    }
    if (!_airportPattern.hasMatch(from) || !_airportPattern.hasMatch(to)) {
      throw ArgumentError('Segment airports must be 3-letter IATA codes');
    }
    if (!arrival.utc.isAfter(departure.utc)) {
      throw ArgumentError('Segment arrival must be after departure');
    }
  }

  static final RegExp _carrierPattern = RegExp(r'^[A-Z0-9]{2}$');
  static final RegExp _flightPattern = RegExp(r'^\d{1,4}[A-Z]?$');
  static final RegExp _airportPattern = RegExp(r'^[A-Z]{3}$');

  /// Marketing carrier IATA designator, e.g. `PS`.
  final String carrier;

  /// `null` when the source did not say (e.g. the return flight).
  final String? flightNumber;
  final String from;
  final String to;
  final ScheduledTime departure;
  final ScheduledTime arrival;

  String get signature => '$carrier${flightNumber ?? '?'}:$from>$to@${departure.utc.toIso8601String()}';
}

/// Ordered segments for one direction.
final class Leg {
  Leg(List<Segment> segments)
      : segments = List.unmodifiable(segments),
        _summaryStops = null,
        flights = segments.every((s) => s.flightNumber != null) ? List.unmodifiable(segments.map(_designator)) : null,
        durationKnown = true {
    if (segments.isEmpty) throw ArgumentError('A leg needs at least one segment');
    for (var i = 1; i < segments.length; i++) {
      if (!segments[i].departure.utc.isAfter(segments[i - 1].arrival.utc)) {
        throw ArgumentError('Connecting segment departs before previous arrival');
      }
    }
  }

  /// A leg whose source reports only the end points and the number of stops.
  /// [whole] spans the full journey; its carrier is the first marketing one.
  /// [flights] names every flight when the source does.
  Leg.summary(Segment whole, {required int stops, this.durationKnown = true, List<String>? flights})
      : segments = List.unmodifiable([whole]),
        flights = flights != null
            ? List.unmodifiable(flights)
            : stops == 0 && whole.flightNumber != null
                ? List.unmodifiable([_designator(whole)])
                : null,
        _summaryStops = stops {
    if (flights != null && flights.length != stops + 1) throw ArgumentError.value(flights, 'flights');
    if (stops < 0 || stops > 9) throw ArgumentError.value(stops, 'stops');
  }

  /// A direction whose flight nobody named: only route and date are known.
  /// The carrier is the IATA pseudo-code for "any airline" and the time a
  /// neutral placeholder; neither is shown.
  factory Leg.unspecified({required String from, required String to, required TravelDate day}) {
    final at = DateTime.utc(day.year, day.month, day.day, 12);
    return Leg.summary(
      Segment(
        carrier: anyCarrier,
        flightNumber: null,
        from: from,
        to: to,
        departure: ScheduledTime(utc: at, utcOffsetMinutes: 0),
        arrival: ScheduledTime(utc: at.add(const Duration(minutes: 1)), utcOffsetMinutes: 0),
      ),
      stops: 0,
      durationKnown: false,
    );
  }

  static const String anyCarrier = 'YY';

  static String _designator(Segment s) => '${s.carrier}${s.flightNumber}';

  /// Designators of all flights in order, e.g. `[LH1365, LH400]`; `null`
  /// when the source left some out.
  final List<String>? flights;

  final List<Segment> segments;
  final int? _summaryStops;

  bool get isUnspecified => segments.first.carrier == anyCarrier;

  /// False when the source gave no duration; [arrival] is then a placeholder.
  final bool durationKnown;

  /// True when transfer airports and connecting flights are unknown.
  bool get isSummary => _summaryStops != null;

  int get stops => _summaryStops ?? segments.length - 1;
  String get origin => segments.first.from;
  String get destination => segments.last.to;
  ScheduledTime get departure => segments.first.departure;
  ScheduledTime get arrival => segments.last.arrival;
  Duration get duration => arrival.utc.difference(departure.utc);

  String get signature => segments.map((s) => s.signature).join(',') + (isSummary && stops > 0 ? '+$stops' : '');
}

final class Itinerary {
  Itinerary({required this.outbound, this.inbound});

  final Leg outbound;
  final Leg? inbound;

  String get signature =>
      inbound == null ? 'out:${outbound.signature}' : 'out:${outbound.signature}|in:${inbound!.signature}';
}

/// Fare terms that change what the price buys; part of comparability.
final class FareConditions {
  const FareConditions({
    required this.cabin,
    this.fareBrand,
    this.checkedBagsIncluded,
    this.cabinBagIncluded,
    this.refundable,
  });

  final CabinClass cabin;

  /// Seller's fare family name, e.g. `Basic`, `Value`.
  final String? fareBrand;

  /// `null` means the source did not say.
  final int? checkedBagsIncluded;
  final bool? cabinBagIncluded;
  final bool? refundable;

  String get signature => [
        cabin.name,
        fareBrand?.trim().toLowerCase() ?? '-',
        checkedBagsIncluded?.toString() ?? '-',
        cabinBagIncluded?.toString() ?? '-',
        refundable?.toString() ?? '-',
      ].join(';');
}

/// Whether the quoted total includes everything the seller will charge.
enum PriceCompleteness {
  /// All mandatory taxes and fees for the requested group are included.
  complete,

  /// Known to exclude some mandatory fees (e.g. payment surcharge).
  excludesSomeFees,

  /// The source does not state it.
  unknown,
}

/// Seller-reported price for one passenger type, when the source gives it.
final class PassengerTypeFare {
  PassengerTypeFare({required this.label, required this.count, required this.unitPrice}) {
    if (count < 1) throw ArgumentError.value(count, 'count');
    if (!unitPrice.isPositive) throw ArgumentError.value(unitPrice, 'unitPrice');
  }

  /// Seller's category label as the adapter mapped it, e.g. `adult`, `teen`.
  final String label;
  final int count;
  final Money unitPrice;
}

/// Price for the whole requested group, in the currency the seller quoted.
final class FarePrice {
  FarePrice({
    required this.total,
    required this.passengerCount,
    List<PassengerTypeFare>? breakdown,
    this.completeness = PriceCompleteness.unknown,
    this.isGroupEstimate = false,
  }) : breakdown = breakdown == null ? null : List.unmodifiable(breakdown) {
    if (!total.isPositive) throw ArgumentError.value(total, 'total', 'Must be > 0');
    if (passengerCount < 1) throw ArgumentError.value(passengerCount, 'passengerCount');
    final parts = this.breakdown;
    if (parts != null) {
      if (parts.any((p) => p.unitPrice.currency != total.currency)) {
        throw ArgumentError('Breakdown currency differs from total');
      }
      if (parts.fold<int>(0, (sum, p) => sum + p.count) != passengerCount) {
        throw ArgumentError('Breakdown passenger count differs from group size');
      }
    }
  }

  /// Group total derived from a single quoted price multiplied by the number
  /// of passengers, because the source prices no groups or children. Always
  /// shown to the user as an estimate; the seller's total may differ.
  factory FarePrice.estimatedForGroup({required Money single, required int passengerCount}) => FarePrice(
        total: single.times(passengerCount),
        passengerCount: passengerCount,
        isGroupEstimate: passengerCount > 1,
      );

  /// Total for all passengers; the user's threshold applies to this.
  final Money total;
  final int passengerCount;

  /// Per-type prices if the seller provides them; may not sum exactly to
  /// [total] when booking-level fees exist.
  final List<PassengerTypeFare>? breakdown;
  final PriceCompleteness completeness;

  /// See [FarePrice.estimatedForGroup].
  final bool isGroupEstimate;

  /// Average per passenger for display; `exact` is false when rounded.
  ({Money amount, bool exact}) get averagePerPassenger => total.dividedBy(passengerCount);
}

/// One normalized offer as observed from a provider at [observedAt].
final class FareOffer {
  FareOffer({
    required this.providerId,
    required this.dataKind,
    required this.itinerary,
    required this.price,
    required this.conditions,
    required this.seller,
    required DateTime observedAt,
    this.nature = PriceNature.liveQuote,
    this.ageUncertainty,
    this.granularity = PriceGranularity.itinerary,
    this.isSplitTicket = false,
  }) : observedAt = observedAt.toUtc();

  final String providerId;

  /// Travels with the data so demo prices can never be mistaken for live.
  final ProviderDataKind dataKind;
  final Itinerary itinerary;
  final FarePrice price;
  final FareConditions conditions;
  final SellerLink seller;

  /// When the price was seen (UTC). For cached sources this is the moment it
  /// was found if the source says so, otherwise the moment we fetched it and
  /// [ageUncertainty] tells how much older it may be.
  final DateTime observedAt;
  final PriceNature nature;

  /// `null` when [observedAt] is exact.
  final Duration? ageUncertainty;
  final PriceGranularity granularity;

  /// A round trip made of two separate one-way tickets.
  final bool isSplitTicket;

  bool get isDemo => dataKind == ProviderDataKind.demo;

  FreshnessStatus freshness({required DateTime now, FreshnessPolicy? policy}) =>
      (policy ?? FreshnessPolicy.forNature(nature)).classify(observedAt: observedAt, now: now);
}
