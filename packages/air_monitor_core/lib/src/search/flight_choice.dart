import '../provider/fare_offer.dart';

/// The one outbound flight a watch follows, e.g. `FR2204`.
///
/// Airlines move departure times by some minutes, so a flight is recognised
/// by its designator; the date belongs to the search criteria.
final class FlightChoice {
  FlightChoice(this.carrier, this.number) {
    if (!_carrier.hasMatch(carrier)) throw FormatException('Not an airline code', carrier);
    if (!_number.hasMatch(number)) throw FormatException('Not a flight number', number);
  }

  /// Reads the stored form, `FR2204`.
  factory FlightChoice.parse(String code) =>
      code.length < 3 ? throw FormatException('Not a flight', code) : FlightChoice(code.substring(0, 2), code.substring(2));

  /// The flight of [offer], or `null` when its source did not name it or
  /// the offer is not one flight but two separate tickets.
  static FlightChoice? of(FareOffer offer) {
    final leg = offer.itinerary.outbound;
    final number = leg.segments.first.flightNumber;
    if (number == null || leg.isUnspecified || offer.isSplitTicket) return null;
    return FlightChoice(leg.segments.first.carrier, number);
  }

  static final RegExp _carrier = RegExp(r'^[A-Z0-9]{2}$');
  static final RegExp _number = RegExp(r'^\d{1,4}[A-Z]?$');

  final String carrier;
  final String number;

  String get code => '$carrier$number';

  bool matches(FareOffer offer) => of(offer) == this;

  @override
  bool operator ==(Object other) => other is FlightChoice && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => '$carrier $number';
}
