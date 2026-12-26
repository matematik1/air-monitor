import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';

import 'price_chart.dart';

/// Facts about a watch derived from its stored history.
final class WatchSummary {
  WatchSummary._(this.latest, this.lowest, this.points);

  /// Cheapest observation of the most recent day with data.
  final StoredObservation? latest;
  final StoredObservation? lowest;
  final List<PricePoint> points;

  /// Change of the latest day against the day before, in percent (rounded).
  int? get changePercent {
    if (points.length < 2) return null;
    final now = points.last.price;
    final before = points[points.length - 2].price;
    if (now == before) return null;
    return ((now.minorUnits - before.minorUnits) * 100 / before.minorUnits).round();
  }

  /// [history] is newest first. Only the currency of the newest entry is
  /// used, so different quote currencies are never mixed in one line.
  factory WatchSummary.of(List<StoredObservation> history, {required Set<DateCombination> ownDates}) {
    final own = history.where((o) => ownDates.contains(o.dates)).toList();
    if (own.isEmpty) return WatchSummary._(null, null, const []);
    final currency = own.first.total.currency;
    final byDay = <TravelDate, StoredObservation>{};
    StoredObservation? lowest;
    for (final o in own) {
      if (o.total.currency != currency) continue;
      final day = TravelDate.fromDateTime(o.observedAt.toLocal());
      final known = byDay[day];
      if (known == null || _represents(o, known)) byDay[day] = o;
      if (lowest == null || _isLower(o, lowest)) lowest = o;
    }
    final days = byDay.keys.toList()..sort();
    return WatchSummary._(byDay[days.last], lowest, [
      for (final d in days) PricePoint(DateTime(d.year, d.month, d.day), byDay[d]!.total),
    ]);
  }

  /// Whether [o], which is not newer than [known], describes the day better.
  /// A confirmed price beats one that others found; of confirmed prices the
  /// latest check counts, of the found ones the cheapest.
  static bool _represents(StoredObservation o, StoredObservation known) {
    if (_confirmed(o) != _confirmed(known)) return _confirmed(o);
    final sameCheck = known.observedAt.difference(o.observedAt) < const Duration(minutes: 10);
    return (sameCheck || !_confirmed(o)) && o.total < known.total;
  }

  static bool _isLower(StoredObservation o, StoredObservation known) =>
      _confirmed(o) != _confirmed(known) ? _confirmed(o) : o.total < known.total;

  static bool _confirmed(StoredObservation o) => o.nature != PriceNature.cachedObservation;

  static Set<DateCombination> ownDates(SearchCriteria criteria) =>
      criteria.dateCombinations(today: TravelDate(2000, 1, 1)).toSet();
}
