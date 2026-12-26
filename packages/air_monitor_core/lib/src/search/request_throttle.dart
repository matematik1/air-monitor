/// Sliding-window limit for searches the user starts by hand
/// (ARCHITECTURE §8: 3 per minute, 30 per hour).
final class RequestThrottle {
  RequestThrottle({
    this.perMinute = 3,
    this.perHour = 30,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final int perMinute;
  final int perHour;
  final DateTime Function() _clock;
  final List<DateTime> _accepted = [];

  /// Registers a request and returns `null`, or returns how long to wait.
  Duration? tryAcquire() {
    final now = _clock().toUtc();
    _accepted.removeWhere((t) => now.difference(t) >= const Duration(hours: 1));
    final wait = _wait(now, const Duration(minutes: 1), perMinute) ??
        _wait(now, const Duration(hours: 1), perHour);
    if (wait != null) return wait;
    _accepted.add(now);
    return null;
  }

  Duration? _wait(DateTime now, Duration window, int limit) {
    final recent = _accepted.where((t) => now.difference(t) < window).toList();
    if (recent.length < limit) return null;
    return window - now.difference(recent[recent.length - limit]);
  }
}
