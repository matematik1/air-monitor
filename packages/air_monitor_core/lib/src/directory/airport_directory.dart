import '../search/place.dart';

/// One airport of the bundled directory (tools/data/build_airports.py).
final class Airport {
  const Airport({
    required this.iata,
    required this.countryCode,
    required this.rank,
    required this.cityEn,
    required this.cityUk,
    required this.nameEn,
  });

  final String iata;
  final String countryCode;

  /// 0 large, 1 medium, 2 small.
  final int rank;
  final String cityEn;

  /// `null` when no Ukrainian name is known; the UI falls back to English.
  final String? cityUk;
  final String nameEn;

  String city(String locale) => locale == 'uk' ? (cityUk ?? cityEn) : cityEn;
}

/// All airports of one city, searched together under a metropolitan code.
final class MetroArea {
  const MetroArea(this.code, this.airports);

  final String code;

  /// Main airport first; its city name names the area.
  final List<String> airports;

  static const List<MetroArea> all = [
    MetroArea('LON', ['LHR', 'LGW', 'STN', 'LTN', 'LCY', 'SEN']),
    MetroArea('PAR', ['CDG', 'ORY', 'BVA']),
    MetroArea('MIL', ['MXP', 'LIN', 'BGY']),
    MetroArea('ROM', ['FCO', 'CIA']),
    MetroArea('WAW', ['WAW', 'WMI']),
    MetroArea('IST', ['IST', 'SAW']),
    MetroArea('STO', ['ARN', 'NYO', 'BMA']),
    MetroArea('OSL', ['OSL', 'TRF']),
    MetroArea('BRU', ['BRU', 'CRL']),
    MetroArea('BUH', ['OTP', 'BBU']),
    MetroArea('VCE', ['VCE', 'TSF']),
    MetroArea('TCI', ['TFS', 'TFN']),
    MetroArea('NYC', ['JFK', 'EWR', 'LGA']),
    MetroArea('WAS', ['IAD', 'DCA', 'BWI']),
    MetroArea('CHI', ['ORD', 'MDW']),
    MetroArea('TYO', ['HND', 'NRT']),
    MetroArea('SEL', ['ICN', 'GMP']),
    MetroArea('DXB', ['DXB', 'DWC']),
  ];

  /// The area an airport belongs to.
  static MetroArea? of(String airport) => all.where((m) => m.airports.contains(airport)).firstOrNull;

  static MetroArea? byCode(String code) => all.where((m) => m.code == code).firstOrNull;
}

/// Something the user can pick: one airport or a whole city.
final class PlaceOption {
  const PlaceOption.airport(this.airport) : area = null;
  const PlaceOption.city(this.airport, MetroArea this.area);

  /// The airport itself, or the main airport of the city.
  final Airport airport;
  final MetroArea? area;

  bool get isCity => area != null;
  String get code => area?.code ?? airport.iata;
  PlaceCode get place => isCity ? PlaceCode.city(code) : PlaceCode.airport(code);
}

/// Offline airport search by code, city (Ukrainian or English), airport name
/// or country.
final class AirportDirectory {
  AirportDirectory._(this._airports, this._countries)
      : _byCode = {for (final a in _airports) a.iata: a},
        _index = [
          for (final a in _airports)
            _Entry(
              a,
              normalize(a.cityEn),
              normalize(a.cityUk ?? ''),
              normalize(a.nameEn),
              normalize('${_countries[a.countryCode]?.$1 ?? ''} ${_countries[a.countryCode]?.$2 ?? ''}'),
            ),
        ];

  /// Parses the bundled TSV files; malformed rows are skipped.
  factory AirportDirectory.parse({required String airportsTsv, required String countriesTsv}) {
    final countries = <String, (String, String)>{};
    for (final line in countriesTsv.split('\n')) {
      final f = line.trimRight().split('\t');
      if (f.length == 3) countries[f[0]] = (f[1], f[2]);
    }
    final airports = <Airport>[];
    for (final line in airportsTsv.split('\n')) {
      final f = line.replaceAll('\r', '').split('\t');
      if (f.length != 6 || !_iata.hasMatch(f[0])) continue;
      airports.add(Airport(
        iata: f[0],
        countryCode: f[1],
        rank: int.tryParse(f[2]) ?? 2,
        cityEn: f[3],
        cityUk: f[4].isEmpty ? null : f[4],
        nameEn: f[5],
      ));
    }
    return AirportDirectory._(airports, countries);
  }

  static final RegExp _iata = RegExp(r'^[A-Z]{3}$');

  final List<Airport> _airports;
  final Map<String, (String, String)> _countries;
  final Map<String, Airport> _byCode;
  final List<_Entry> _index;

  int get length => _airports.length;

  Airport? byCode(String iata) => _byCode[iata.toUpperCase()];

  /// City name for a chosen place, also for metropolitan codes.
  String placeName(PlaceCode place, String locale) {
    final area = place.kind == PlaceKind.city ? MetroArea.byCode(place.code) : null;
    return byCode(area?.airports.first ?? place.code)?.city(locale) ?? place.code;
  }

  PlaceOption? optionFor(PlaceCode place) {
    final area = place.kind == PlaceKind.city ? MetroArea.byCode(place.code) : null;
    final airport = byCode(area?.airports.first ?? place.code);
    if (airport == null) return null;
    return area == null ? PlaceOption.airport(airport) : PlaceOption.city(airport, area);
  }

  /// Like [search], with "all airports" entries before the first airport of
  /// a city that has several.
  List<PlaceOption> searchPlaces(String query, {int limit = 20}) {
    final result = <PlaceOption>[];
    final added = <String>{};
    final typed = query.trim().toUpperCase();
    if (MetroArea.byCode(typed) case final area?) {
      final main = byCode(area.airports.first);
      if (main != null && added.add(area.code)) result.add(PlaceOption.city(main, area));
    }
    for (final airport in search(query, limit: limit)) {
      for (final area in MetroArea.all) {
        if (!area.airports.contains(airport.iata) || !added.add(area.code)) continue;
        final main = byCode(area.airports.first);
        if (main != null) result.add(PlaceOption.city(main, area));
      }
      result.add(PlaceOption.airport(airport));
    }
    return result.take(limit).toList();
  }

  String countryName(String code, String locale) {
    final names = _countries[code];
    if (names == null) return code;
    return locale == 'uk' ? names.$2 : names.$1;
  }

  /// Best matches first: exact code, then city, airport name, country.
  /// Bigger airports win ties.
  List<Airport> search(String query, {int limit = 12}) {
    final q = normalize(query);
    if (q.isEmpty) return const [];
    final scored = <(int, _Entry)>[];
    for (final entry in _index) {
      final score = entry.score(q);
      if (score != null) scored.add((score, entry));
    }
    scored.sort((a, b) {
      final byScore = a.$1.compareTo(b.$1);
      if (byScore != 0) return byScore;
      final byRank = a.$2.airport.rank.compareTo(b.$2.airport.rank);
      return byRank != 0 ? byRank : a.$2.airport.iata.compareTo(b.$2.airport.iata);
    });
    return [for (final s in scored.take(limit)) s.$2.airport];
  }

  /// Lower-cases, strips Latin diacritics and punctuation so that
  /// `Krakow` finds `Kraków` and `ивано` does not depend on hyphens.
  static String normalize(String input) {
    final buffer = StringBuffer();
    for (final char in input.toLowerCase().split('')) {
      final folded = _folds[char] ?? char;
      if (_separators.contains(folded)) {
        buffer.write(' ');
      } else if (!_dropped.contains(folded)) {
        buffer.write(folded);
      }
    }
    return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static const Set<String> _separators = {'-', '–', '—', '/', ',', '.', '(', ')'};
  static const Set<String> _dropped = {"'", '’', 'ʼ', '`', '"', '«', '»'};
  static const Map<String, String> _folds = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a', 'ă': 'a', 'ą': 'a', 'ā': 'a', //
    'æ': 'ae', 'ç': 'c', 'ć': 'c', 'č': 'c', 'ď': 'd', 'đ': 'd', 'ð': 'd',
    'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', 'ę': 'e', 'ě': 'e', 'ē': 'e', 'ė': 'e',
    'ğ': 'g', 'ģ': 'g', 'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', 'ı': 'i', 'ī': 'i', 'į': 'i',
    'ķ': 'k', 'ł': 'l', 'ľ': 'l', 'ļ': 'l', 'ñ': 'n', 'ń': 'n', 'ň': 'n', 'ņ': 'n',
    'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o', 'ø': 'o', 'ő': 'o', 'œ': 'oe',
    'ř': 'r', 'ś': 's', 'š': 's', 'ş': 's', 'ș': 's', 'ß': 'ss', 'ť': 't', 'ț': 't', 'ţ': 't',
    'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ů': 'u', 'ű': 'u', 'ū': 'u', 'ų': 'u',
    'ý': 'y', 'ÿ': 'y', 'ź': 'z', 'ż': 'z', 'ž': 'z', 'ґ': 'г',
  };
}

final class _Entry {
  _Entry(this.airport, this.cityEn, this.cityUk, this.name, this.country) : code = airport.iata.toLowerCase();

  final Airport airport;
  final String code;
  final String cityEn;
  final String cityUk;
  final String name;
  final String country;

  int? score(String q) {
    if (code == q) return 0;
    if (cityEn == q || cityUk == q) return 1;
    if (cityEn.startsWith(q) || (cityUk.isNotEmpty && cityUk.startsWith(q))) return 2;
    if (_wordStart(cityEn, q) || _wordStart(cityUk, q)) return 3;
    if (_wordStart(name, q)) return 4;
    if (q.length >= 3 && _wordStart(country, q)) return 5;
    return null;
  }

  static bool _wordStart(String text, String q) => text.startsWith(q) || text.contains(' $q');
}
