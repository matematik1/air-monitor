import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:test/test.dart';

final today = TravelDate(2026, 12, 2);

SearchCriteria criteria({
  TripType tripType = TripType.oneWay,
  DateWindow? outbound,
  DateWindow? inbound,
  Passengers? passengers,
  String destination = 'WAW',
}) =>
    SearchCriteria(
      origin: PlaceCode.airport('KRK'),
      destination: PlaceCode.airport(destination),
      tripType: tripType,
      outbound: outbound ?? DateWindow(TravelDate(2026, 12, 20)),
      inbound: inbound,
      passengers: passengers ?? Passengers(adults: 1),
      market: MarketCode('UA'),
      displayCurrency: DisplayCurrency.uah,
    );

void main() {
  const validator = CriteriaValidator();

  test('valid one-way search has no issues', () {
    expect(validator.validate(criteria(), today: today), isEmpty);
  });

  test('same origin and destination is rejected', () {
    expect(
      validator.validate(criteria(destination: 'KRK'), today: today),
      contains(CriteriaIssue.sameOriginAndDestination),
    );
  });

  test('round-trip requires a return window', () {
    expect(
      validator.validate(criteria(tripType: TripType.roundTrip), today: today),
      contains(CriteriaIssue.returnMissing),
    );
  });

  test('flex window wider than 14 days is rejected', () {
    final issues = validator.validate(
      criteria(outbound: DateWindow(TravelDate(2026, 12, 20), flexDays: 7)),
      today: today,
    );
    expect(issues, contains(CriteriaIssue.flexWindowTooWide));
  });

  test('round-trip date pairs are capped at 31', () {
    // 7 x 7 = 49 pairs > 31.
    final issues = validator.validate(
      criteria(
        tripType: TripType.roundTrip,
        outbound: DateWindow(TravelDate(2026, 12, 10), flexDays: 3),
        inbound: DateWindow(TravelDate(2026, 12, 24), flexDays: 3),
      ),
      today: today,
    );
    expect(issues, contains(CriteriaIssue.tooManyDateCombinations));
  });

  test('past days inside a flexible window are skipped, not searched', () {
    final c = criteria(outbound: DateWindow(TravelDate(2026, 12, 3), flexDays: 3));
    final combos = c.dateCombinations(today: today);
    expect(combos.first.outbound, today);
    expect(combos, hasLength(5));
    expect(validator.validate(c, today: today), isEmpty);
  });

  test('passenger rules', () {
    expect(
      validator.validate(criteria(passengers: Passengers(adults: 0, childAges: [8])), today: today),
      contains(CriteriaIssue.noAdults),
    );
    expect(
      validator.validate(criteria(passengers: Passengers(adults: 3, childAges: [4, 6, 9])), today: today),
      contains(CriteriaIssue.tooManyPassengers),
    );
    expect(
      validator.validate(criteria(passengers: Passengers(adults: 1, childAges: [0, 1])), today: today),
      contains(CriteriaIssue.moreInfantsThanAdults),
    );
    expect(
      validator.validate(criteria(passengers: Passengers(adults: 1, childAges: [18])), today: today),
      contains(CriteriaIssue.childAgeOutOfRange),
    );
  });

  test('display currency does not affect comparability', () {
    final a = criteria();
    final b = SearchCriteria(
      origin: a.origin,
      destination: a.destination,
      tripType: a.tripType,
      outbound: a.outbound,
      passengers: a.passengers,
      market: a.market,
      displayCurrency: DisplayCurrency.eur,
    );
    expect(a.comparabilitySignature, b.comparabilitySignature);
  });
}
