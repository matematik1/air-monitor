/// Passenger group for one search.
///
/// Children are stored only as their age in full years on the outbound
/// travel date (no birth dates, no names). Each provider maps ages to the
/// categories its seller needs (e.g. infant/child/teen) inside its adapter.
final class Passengers {
  Passengers({required this.adults, List<int> childAges = const []})
      : childAges = List.unmodifiable(List<int>.of(childAges)..sort());

  /// Passengers aged 18+ on the travel date.
  final int adults;

  /// Ages (0..17) of passengers under 18, sorted ascending.
  final List<int> childAges;

  /// Age below which a child normally travels on an adult's lap.
  static const int infantAgeLimit = 2;

  int get total => adults + childAges.length;

  int get infants => childAges.where((age) => age < infantAgeLimit).length;

  /// Stable form used for comparability, e.g. `A2;C1,7`.
  String get signature => 'A$adults;C${childAges.join(',')}';

  @override
  bool operator ==(Object other) => other is Passengers && other.signature == signature;

  @override
  int get hashCode => signature.hashCode;

  @override
  String toString() => signature;
}
