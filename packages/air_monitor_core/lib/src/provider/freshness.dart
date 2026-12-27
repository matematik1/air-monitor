import 'provider_descriptor.dart';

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
/// How far a time may lie ahead of the device clock and still count as "now".
const Duration clockTolerance = Duration(minutes: 5);

/// Whether [past] is less than [limit] ago. A time from the future is never
/// "a moment ago": the device clock was wrong then or is wrong now, and
/// nothing may stay blocked until that moment comes.
bool isWithin(DateTime past, DateTime now, Duration limit) {
  final age = now.toUtc().difference(past.toUtc());
  return age < limit && age >= -clockTolerance;
}

final class FreshnessPolicy {
  const FreshnessPolicy({
    this.currentFor = const Duration(minutes: 30),
    this.recentFor = const Duration(hours: 26),
    this.clockSkewTolerance = const Duration(minutes: 5),
  });

  /// For prices found by earlier searches: never "current", and "recent"
  /// for as long as the source itself keeps them (7 days for Aviasales).
  static const cachedObservation = FreshnessPolicy(
    currentFor: Duration.zero,
    recentFor: Duration(days: 7, hours: 2),
  );

  /// Alerts ask the user to act, so they need younger prices than search
  /// results, which only state their age.
  static const cachedAlert = FreshnessPolicy(
    currentFor: Duration.zero,
    recentFor: Duration(hours: 48),
  );

  static FreshnessPolicy forAlert(PriceNature nature) =>
      nature == PriceNature.cachedObservation ? cachedAlert : forNature(nature);

  static FreshnessPolicy forNature(PriceNature nature) => switch (nature) {
        PriceNature.cachedObservation => cachedObservation,
        PriceNature.liveQuote || PriceNature.userReported => const FreshnessPolicy(),
      };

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
