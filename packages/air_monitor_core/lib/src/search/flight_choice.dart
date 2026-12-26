import '../provider/fare_offer.dart';

/// The one way out a watch follows: a flight such as `FR2204`, or a chain of
/// connecting flights such as `LH1365-LH400`.
///
/// Airlines move departure times by some minutes, so flights are recognised
/// by their designators; the date belongs to the search criteria.
final class FlightChoice {
  FlightChoice(List<String> flights) : flights = List.unmodifiable(flights) {
    if (flights.isEmpty || flights.length > 6 || !flights.every(_flight.hasMatch)) {
      throw FormatException('Not a flight', flights.join('-'));
    }
  }

  /// Reads the stored form, see [code].
  factory FlightChoice.parse(String code) => FlightChoice(code.split('-'));

  /// The flights of [offer], or `null` when its source did not name all of
  /// them or the offer is not one ticket but two.
  static FlightChoice? of(FareOffer offer) {
    final flights = offer.itinerary.outbound.flights;
    return flights == null || offer.isSplitTicket ? null : FlightChoice(flights);
  }

  static final RegExp _flight = RegExp(r'^[A-Z0-9]{2}\d{1,4}[A-Z]?$');

  final List<String> flights;

  String get carrier => flights.first.substring(0, 2);

  String get code => flights.join('-');

  bool matches(FareOffer offer) => of(offer) == this;

  @override
  bool operator ==(Object other) => other is FlightChoice && other.code == code;

  @override
  int get hashCode => code.hashCode;

  /// `FR 2204`, `LH 1365 + LH 400`.
  @override
  String toString() => flights.map((f) => '${f.substring(0, 2)} ${f.substring(2)}').join(' + ');
}
