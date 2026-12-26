/// Official home pages of airlines, so users can buy directly from the
/// carrier. Plain home-page links only: no scraping, no prefilled data.
final class Airline {
  const Airline(this.code, this.name, this._host);

  final String code;
  final String name;
  final String _host;

  Uri get officialSite => Uri.https(_host, '/');
}

abstract final class AirlineDirectory {
  static Airline? byCode(String iataCode) => _byCode[iataCode.toUpperCase()];

  /// Carrier name, or the code itself when unknown.
  static String nameOf(String iataCode) => byCode(iataCode)?.name ?? iataCode;

  static Set<String> get hosts => {for (final a in _airlines) a._host};

  static final Map<String, Airline> _byCode = {for (final a in _airlines) a.code: a};

  static const List<Airline> _airlines = [
    Airline('A3', 'Aegean Airlines', 'www.aegeanair.com'),
    Airline('AA', 'American Airlines', 'www.aa.com'),
    Airline('AC', 'Air Canada', 'www.aircanada.com'),
    Airline('AF', 'Air France', 'www.airfrance.com'),
    Airline('AY', 'Finnair', 'www.finnair.com'),
    Airline('AZ', 'ITA Airways', 'www.ita-airways.com'),
    Airline('BA', 'British Airways', 'www.britishairways.com'),
    Airline('BT', 'airBaltic', 'www.airbaltic.com'),
    Airline('DE', 'Condor', 'www.condor.com'),
    Airline('DL', 'Delta', 'www.delta.com'),
    Airline('DY', 'Norwegian', 'www.norwegian.com'),
    Airline('EI', 'Aer Lingus', 'www.aerlingus.com'),
    Airline('EK', 'Emirates', 'www.emirates.com'),
    Airline('EW', 'Eurowings', 'www.eurowings.com'),
    Airline('EY', 'Etihad', 'www.etihad.com'),
    Airline('FR', 'Ryanair', 'www.ryanair.com'),
    Airline('FZ', 'flydubai', 'www.flydubai.com'),
    Airline('H4', 'HiSky', 'www.hisky.aero'),
    Airline('HV', 'Transavia', 'www.transavia.com'),
    Airline('IB', 'Iberia', 'www.iberia.com'),
    Airline('JU', 'Air Serbia', 'www.airserbia.com'),
    Airline('KL', 'KLM', 'www.klm.com'),
    Airline('LH', 'Lufthansa', 'www.lufthansa.com'),
    Airline('LO', 'LOT Polish Airlines', 'www.lot.com'),
    Airline('LS', 'Jet2', 'www.jet2.com'),
    Airline('LX', 'SWISS', 'www.swiss.com'),
    Airline('LY', 'EL AL', 'www.elal.com'),
    Airline('OS', 'Austrian Airlines', 'www.austrian.com'),
    Airline('OU', 'Croatia Airlines', 'www.croatiaairlines.com'),
    Airline('PC', 'Pegasus', 'www.flypgs.com'),
    Airline('PQ', 'SkyUp', 'skyup.aero'),
    Airline('QR', 'Qatar Airways', 'www.qatarairways.com'),
    Airline('RO', 'TAROM', 'www.tarom.ro'),
    Airline('SK', 'SAS', 'www.flysas.com'),
    Airline('SN', 'Brussels Airlines', 'www.brusselsairlines.com'),
    Airline('TK', 'Turkish Airlines', 'www.turkishairlines.com'),
    Airline('TP', 'TAP Air Portugal', 'www.flytap.com'),
    Airline('TO', 'Transavia France', 'www.transavia.com'),
    Airline('U2', 'easyJet', 'www.easyjet.com'),
    Airline('UA', 'United', 'www.united.com'),
    Airline('UX', 'Air Europa', 'www.aireuropa.com'),
    Airline('V7', 'Volotea', 'www.volotea.com'),
    Airline('VF', 'AJet', 'www.ajet.com'),
    Airline('VY', 'Vueling', 'www.vueling.com'),
    Airline('W4', 'Wizz Air Malta', 'www.wizzair.com'),
    Airline('W6', 'Wizz Air', 'www.wizzair.com'),
    Airline('W9', 'Wizz Air UK', 'www.wizzair.com'),
    Airline('XQ', 'SunExpress', 'www.sunexpress.com'),
  ];
}
