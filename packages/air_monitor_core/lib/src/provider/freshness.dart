/// How current an observed price is. Derived only from `observedAt`;
/// a failed later check never makes an old price current again.
enum FreshnessStatus {
  /// Observed moments ago (e.g. a manual search just now).
  current,

  /// From the latest regular check window (daily monitoring).
  recent,

  /// Older than the regular window; must be labelled as outdated.
  stale,

  /// Timestamp is in the future beyond clock-skew tolerance; untrusted.
  unknown,
}

/// Working thresholds; tune together with the monitoring schedule.
final class FreshnessPolicy {
  const FreshnessPolicy({
    this.currentFor = const Duration(minutes: 30),
    this.recentFor = const Duration(hours: 26),
    this.clockSkewTolerance = const Duration(minutes: 5),
  });

  final Duration currentFor;

  /// One daily check plus slack for OS scheduling delays.
  final Duration recentFor;
  final Duration clockSkewTolerance;

  FreshnessStatus classify({required DateTime observedAt, required DateTime now}) {
    final age = now.toUtc().difference(observedAt.toUtc());
    if (age.isNegative) {
      return -age > clockSkewTolerance ? FreshnessStatus.unknown : FreshnessStatus.current;
    }
    if (age <= currentFor) return FreshnessStatus.current;
    if (age <= recentFor) return FreshnessStatus.recent;
    return FreshnessStatus.stale;
  }
}
