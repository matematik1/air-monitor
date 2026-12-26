/// Whether a code identifies one airport or a metropolitan area (city code).
enum PlaceKind { airport, city }

/// IATA location code chosen by the user, e.g. airport `KRK` or city `LON`.
final class PlaceCode {
  const PlaceCode._(this.kind, this.code);

  static final RegExp _iata = RegExp(r'^[A-Z]{3}$');

  factory PlaceCode.airport(String code) => PlaceCode._(PlaceKind.airport, _check(code));

  factory PlaceCode.city(String code) => PlaceCode._(PlaceKind.city, _check(code));

  final PlaceKind kind;
  final String code;

  static String _check(String code) {
    final normalized = code.trim().toUpperCase();
    if (!_iata.hasMatch(normalized)) {
      throw FormatException('Expected a 3-letter IATA code', code);
    }
    return normalized;
  }

  /// Stable form used in signatures, e.g. `A:KRK`, `C:LON`.
  String get signature => '${kind == PlaceKind.airport ? 'A' : 'C'}:$code';

  @override
  bool operator ==(Object other) =>
      other is PlaceCode && other.kind == kind && other.code == code;

  @override
  int get hashCode => Object.hash(kind, code);

  @override
  String toString() => signature;
}

/// ISO 3166-1 alpha-2 point-of-sale market, e.g. `UA`, `PL`.
final class MarketCode {
  const MarketCode._(this.code);

  static final RegExp _alpha2 = RegExp(r'^[A-Z]{2}$');

  factory MarketCode(String code) {
    final normalized = code.trim().toUpperCase();
    if (!_alpha2.hasMatch(normalized)) {
      throw FormatException('Expected an ISO 3166-1 alpha-2 code', code);
    }
    return MarketCode._(normalized);
  }

  final String code;

  @override
  bool operator ==(Object other) => other is MarketCode && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => code;
}
