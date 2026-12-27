import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';

import 'price_chart.dart';

/// Facts about a watch derived from its stored history.
final class WatchSummary {
  WatchSummary._(this.latest, this.lowest, this.points, {this.changePercent});

  /// Cheapest observation of the most recent day with data.
  final StoredObservation? latest;
  final StoredObservation? lowest;
  final List<PricePoint> points;

  /// Change of the latest day against the day before, in percent (rounded).
  /// `null` when the two came from different sources: the gap between a price
  /// found by others and a live one is not a change of the fare.
  final int? changePercent;

  static int? _change(StoredObservation now, StoredObservation before) {
    if (now.providerId != before.providerId || now.total == before.total) return null;
    return ((now.total.minorUnits - before.total.minorUnits) * 100 / before.total.minorUnits).round();
  }

  /// [history] is newest first. Only the currency of the newest entry is
  /// used, so different quote currencies are never mixed in one line.
  factory WatchSummary.of(List<StoredObservation> history, {required Set<DateCombination> ownDates, DateTime? now}) {
    // A time from the future was written by a wrong clock and would stay
    // "the latest price" until then.
    final latestTime = (now ?? DateTime.now()).add(clockTolerance);
    final own = history.where((o) => ownDates.contains(o.dates) && !o.observedAt.isAfter(latestTime)).toList();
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
    final latest = byDay[days.last]!;
    // One line, one source: with confirmed prices the found ones stay in the
    // list below the chart only.
    final drawn = _confirmed(latest) ? days.where((d) => _confirmed(byDay[d]!)) : days;
    return WatchSummary._(
      latest,
      lowest,
      [for (final d in drawn) PricePoint(DateTime(d.year, d.month, d.day), byDay[d]!.total)],
      changePercent: days.length < 2 ? null : _change(latest, byDay[days[days.length - 2]]!),
    );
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
