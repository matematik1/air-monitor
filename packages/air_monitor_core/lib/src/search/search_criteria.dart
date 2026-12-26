import '../money/currency.dart';
import 'passengers.dart';
import 'place.dart';
import 'travel_date.dart';

enum TripType { oneWay, roundTrip }

enum CabinClass { economy, premiumEconomy, business, first }

/// A travel day plus symmetric flexibility, e.g. 2026-12-20 ±3 days.
final class DateWindow {
  const DateWindow(this.date, {this.flexDays = 0});

  /// The day the user picked.
  final TravelDate date;

  /// Days allowed before and after [date]; 0 means the exact date only.
  final int flexDays;

  /// Number of calendar days the window covers.
  int get lengthInDays => flexDays * 2 + 1;

  /// All days in the window, ascending.
  List<TravelDate> get dates => [
        for (var offset = -flexDays; offset <= flexDays; offset++) date.addDays(offset),
      ];

  @override
  bool operator ==(Object other) =>
      other is DateWindow && other.date == date && other.flexDays == flexDays;

  @override
  int get hashCode => Object.hash(date, flexDays);

  @override
  String toString() => flexDays == 0 ? '$date' : '$date±$flexDays';
}

/// One concrete date pair a provider is asked about.
final class DateCombination {
  const DateCombination(this.outbound, [this.inbound]);

  final TravelDate outbound;
  final TravelDate? inbound;

  String get signature => inbound == null ? outbound.toIso() : '${outbound.toIso()}/${inbound!.toIso()}';

  @override
  bool operator ==(Object other) =>
      other is DateCombination && other.outbound == outbound && other.inbound == inbound;

  @override
  int get hashCode => Object.hash(outbound, inbound);

  @override
  String toString() => signature;
}

/// What the user wants to search or watch. Immutable; validate with
/// `CriteriaValidator` before handing it to any provider.
final class SearchCriteria {
  const SearchCriteria({
    required this.origin,
    required this.destination,
    required this.tripType,
    required this.outbound,
    this.inbound,
    required this.passengers,
    this.cabin = CabinClass.economy,
    required this.market,
    required this.displayCurrency,
  });

  final PlaceCode origin;
  final PlaceCode destination;
  final TripType tripType;
  final DateWindow outbound;

  /// Required for [TripType.roundTrip], must be null for one-way.
  final DateWindow? inbound;
  final Passengers passengers;
  final CabinClass cabin;
  final MarketCode market;

  /// Display/threshold currency only. Source prices are kept as quoted;
  /// conversion is a separate, dated step and never changes comparability.
  final DisplayCurrency displayCurrency;

  /// Date pairs to query, skipping days before [today] and pairs that
  /// return before departing. Same-day return is allowed.
  List<DateCombination> dateCombinations({required TravelDate today}) {
    final outboundDays = outbound.dates.where((d) => !d.isBefore(today));
    final window = inbound;
    if (tripType == TripType.oneWay || window == null) {
      return [for (final day in outboundDays) DateCombination(day)];
    }
    return [
      for (final out in outboundDays)
        for (final back in window.dates)
          if (!back.isBefore(out)) DateCombination(out, back),
    ];
  }

  /// Everything that must match for two prices to be comparable, except the
  /// concrete dates and itinerary (those are added per observation).
  /// The display currency is deliberately excluded.
  String get comparabilitySignature => [
        'v1',
        origin.signature,
        destination.signature,
        tripType.name,
        passengers.signature,
        cabin.name,
        market.code,
      ].join('|');
}
