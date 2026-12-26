import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:test/test.dart';

final now = DateTime.utc(2026, 12, 2, 12);

RetainedObservation obs(String id, int daysAgo, {String profile = 'p1', int? pinnedDaysAgo}) => RetainedObservation(
      id: id,
      profileId: profile,
      observedAt: now.subtract(Duration(days: daysAgo)),
      pinnedAt: pinnedDaysAgo == null ? null : now.subtract(Duration(days: pinnedDaysAgo)),
    );

void main() {
  const policy = RetentionPolicy();

  test('deletes unpinned observations older than 15 days', () {
    final plan = policy.plan([obs('new', 3), obs('old', 16), obs('pinned', 40, pinnedDaysAgo: 30)], now: now);
    expect(plan.deleteIds, {'old'});
    expect(plan.unpinIds, isEmpty);
  });

  test('at most 3 pins per profile', () {
    final records = [
      obs('a', 1, pinnedDaysAgo: 1),
      obs('b', 1, pinnedDaysAgo: 2),
      obs('c', 1, pinnedDaysAgo: 3),
      obs('d', 1),
      obs('e', 1, profile: 'p2'),
    ];
    expect(policy.checkPin(records[3], records), PinRefusal.limitReached);
    expect(policy.checkPin(records[4], records), isNull);
    expect(policy.checkPin(records[0], records), PinRefusal.alreadyPinned);
  });

  test('sync merge with 4 pins releases the oldest pin', () {
    final plan = policy.plan([
      obs('a', 1, pinnedDaysAgo: 1),
      obs('b', 1, pinnedDaysAgo: 2),
      obs('c', 1, pinnedDaysAgo: 3),
      obs('d', 20, pinnedDaysAgo: 4),
    ], now: now);
    // 'd' loses its pin and is already expired, so it is deleted directly.
    expect(plan.deleteIds, {'d'});
    expect(plan.unpinIds, isEmpty);
  });
}
