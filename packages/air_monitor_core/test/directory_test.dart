import 'dart:io';

import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:test/test.dart';

AirportDirectory load() => AirportDirectory.parse(
      airportsTsv: File('../../apps/air_monitor/assets/data/airports.tsv').readAsStringSync(),
      countriesTsv: File('../../apps/air_monitor/assets/data/countries.tsv').readAsStringSync(),
    );

SearchCriteria criteria({List<int> children = const [], CabinClass cabin = CabinClass.economy}) => SearchCriteria(
      origin: PlaceCode.airport('KRK'),
      destination: PlaceCode.airport('BCN'),
      tripType: TripType.roundTrip,
      outbound: DateWindow(TravelDate(2027, 2, 10)),
      inbound: DateWindow(TravelDate(2027, 2, 17)),
      passengers: Passengers(adults: 2, childAges: children),
      cabin: cabin,
      market: MarketCode('UA'),
      displayCurrency: DisplayCurrency.uah,
    );

void main() {
  final directory = load();

  test('bundled directory finds cities in both languages', () {
    expect(directory.length, greaterThan(4000));
    expect(directory.search('Краків').first.iata, 'KRK');
    expect(directory.search('krakow').first.iata, 'KRK');
    expect(directory.search('krk').first.iata, 'KRK');
    expect(directory.search('Київ').map((a) => a.iata), containsAll(['KBP', 'IEV']));
    expect(directory.search('лондон').map((a) => a.iata), containsAll(['LHR', 'LTN', 'STN']));
    expect(directory.search('Івано').first.iata, 'IFO');
    expect(directory.search('Польща').map((a) => a.countryCode).toSet(), {'PL'});
    expect(directory.search('  '), isEmpty);
    expect(directory.search('zzzzzz'), isEmpty);
  });

  test('cities with several airports can be searched as a whole', () {
    final london = directory.searchPlaces('Лондон');
    expect(london.first.code, 'LON');
    expect(london.first.place.kind, PlaceKind.city);
    expect(london.where((p) => p.isCity), hasLength(1));
    expect(london.map((p) => p.code), containsAll(['LHR', 'LTN', 'STN']));
    expect(directory.searchPlaces('lon').first.code, 'LON');
    expect(directory.placeName(PlaceCode.city('LON'), 'uk'), 'Лондон');
    expect(directory.placeName(PlaceCode.airport('KRK'), 'uk'), 'Краків');
    expect(directory.searchPlaces('Краків').first.isCity, isFalse);
    for (final area in MetroArea.all) {
      for (final code in area.airports) {
        expect(directory.byCode(code), isNotNull, reason: code);
      }
    }
  });

  test('names fall back to English', () {
    const a = Airport(iata: 'XXX', countryCode: 'PL', rank: 2, cityEn: 'Town', cityUk: null, nameEn: 'Town Airport');
    expect(a.city('uk'), 'Town');
    expect(directory.countryName('PL', 'uk'), 'Польща');
  });

  test('every airline link is https on its own site', () {
    for (final host in AirlineDirectory.hosts) {
      expect(host, matches(r'^([a-z0-9-]+\.)+[a-z]{2,}$'));
    }
    expect(AirlineDirectory.byCode('w6')?.officialSite.toString(), 'https://www.wizzair.com/');
    expect(AirlineDirectory.nameOf('Q9'), 'Q9');
  });

  test('manual links carry route, dates and passengers only', () {
    final dates = DateCombination(TravelDate(2027, 2, 10), TravelDate(2027, 2, 17));
    expect(ManualSearchLinks.aviasales(criteria(), dates).path, '/search/KRK1002BCN17022');
    expect(ManualSearchLinks.aviasales(criteria(children: [7]), dates).path, '/search/KRK1002BCN170221');
    expect(
      ManualSearchLinks.aviasales(criteria(children: [1], cabin: CabinClass.business), dates).path,
      '/search/KRK1002BCN1702c201',
    );
    final google = ManualSearchLinks.googleFlights(criteria(), dates);
    expect(google.queryParameters['q'], 'Flights from KRK to BCN on 2027-02-10 through 2027-02-17');
    expect(google.queryParameters['curr'], 'UAH');
  });
}
