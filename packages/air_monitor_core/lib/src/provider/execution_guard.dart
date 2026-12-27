import 'dart:async';
import 'dart:math';

import 'flight_search_provider.dart';
import 'provider_descriptor.dart';
import 'provider_error.dart';

/// Per-provider execution limits (PLAN 3.4).
final class ExecutionLimits {
  const ExecutionLimits({
    this.timeout = const Duration(seconds: 20),
    this.maxAttempts = 3,
    this.baseBackoff = const Duration(milliseconds: 800),
    this.maxBackoff = const Duration(seconds: 20),
    this.maxConcurrent = 2,
    this.minInterval = const Duration(milliseconds: 250),
    this.dailyQuota = 500,
    this.failuresToOpen = 5,
    this.openFor = const Duration(minutes: 15),
  });

  final Duration timeout;
  final int maxAttempts;
  final Duration baseBackoff;
  final Duration maxBackoff;
  final int maxConcurrent;

  /// Minimum gap between two calls to the source.
  final Duration minInterval;

  /// Calls (including retries) allowed per UTC day.
  final int dailyQuota;

  /// Consecutive failed searches before the source is paused.
  final int failuresToOpen;
  final Duration openFor;
}

/// Counts calls per provider and UTC day. Persisted by the app so restarts
/// do not reset the quota.
abstract interface class QuotaStore {
  Future<int> used(String providerId, String utcDay);

  /// Adds one call and returns the new total.
  Future<int> increment(String providerId, String utcDay);
}

final class InMemoryQuotaStore implements QuotaStore {
  final Map<String, int> _counts = {};

  @override
  Future<int> used(String providerId, String utcDay) async => _counts['$providerId|$utcDay'] ?? 0;

  @override
  Future<int> increment(String providerId, String utcDay) async =>
      _counts.update('$providerId|$utcDay', (v) => v + 1, ifAbsent: () => 1);
}

enum ProviderHealthStatus { unknown, healthy, degraded, paused }

final class ProviderHealth {
  const ProviderHealth({
    required this.status,
    this.lastSuccessAt,
    this.lastFailureAt,
    this.lastError,
    this.consecutiveFailures = 0,
    this.pausedUntil,
  });

  final ProviderHealthStatus status;
  final DateTime? lastSuccessAt;
  final DateTime? lastFailureAt;
  final ProviderErrorCode? lastError;
  final int consecutiveFailures;
  final DateTime? pausedUntil;
}

/// Wraps an adapter with timeout, bounded retries with exponential backoff
/// and jitter, a concurrency limit, pacing, a daily quota and a circuit
/// breaker. Adapters stay simple and never retry on their own.
final class GuardedProvider implements FlightSearchProvider {
  GuardedProvider(
    this._inner, {
    this.limits = const ExecutionLimits(),
    QuotaStore? quota,
    DateTime Function()? clock,
    Future<void> Function(Duration)? delay,
    Random? random,
  })  : _quota = quota ?? InMemoryQuotaStore(),
        _clock = clock ?? DateTime.now,
        _delay = delay ?? Future<void>.delayed,
        _random = random ?? Random();

  final FlightSearchProvider _inner;
  final ExecutionLimits limits;
  final QuotaStore _quota;
  final DateTime Function() _clock;
  final Future<void> Function(Duration) _delay;
  final Random _random;

  int _running = 0;
  final List<Completer<void>> _waiting = [];
  DateTime? _nextSlot;
  DateTime? _pacedAt;

  DateTime? _lastSuccessAt;
  DateTime? _lastFailureAt;
  ProviderErrorCode? _lastError;
  int _failures = 0;
  DateTime? _pausedUntil;

  @override
  ProviderDescriptor get descriptor => _inner.descriptor;

  ProviderHealth get health {
    final paused = _pausedUntil;
    final now = _clock().toUtc();
    final ProviderHealthStatus status;
    if (paused != null && now.isBefore(paused)) {
      status = ProviderHealthStatus.paused;
    } else if (_failures > 0) {
      status = ProviderHealthStatus.degraded;
    } else if (_lastSuccessAt != null) {
      status = ProviderHealthStatus.healthy;
    } else {
      status = ProviderHealthStatus.unknown;
    }
    return ProviderHealth(
      status: status,
      lastSuccessAt: _lastSuccessAt,
      lastFailureAt: _lastFailureAt,
      lastError: _lastError,
      consecutiveFailures: _failures,
      pausedUntil: status == ProviderHealthStatus.paused ? paused : null,
    );
  }

  @override
  Future<SearchOutcome> search(ProviderQuery query) async {
    await _acquire();
    try {
      return await _searchWithRetries(query);
    } finally {
      _release();
    }
  }

  Future<SearchOutcome> _searchWithRetries(ProviderQuery query) async {
    ProviderError error = const ProviderError(ProviderErrorCode.internal);
    for (var attempt = 1; attempt <= limits.maxAttempts; attempt++) {
      final now = _clock().toUtc();
      final paused = _pausedUntil;
      if (paused != null && now.isBefore(paused)) {
        return _failure(
          query,
          ProviderError(ProviderErrorCode.unavailable, retryAfter: paused.difference(now)),
        );
      }
      final day = utcDay(now);
      if (await _quota.used(descriptor.id, day) >= limits.dailyQuota) {
        return _failure(query, const ProviderError(ProviderErrorCode.quotaExhausted));
      }
      await _pace();
      await _quota.increment(descriptor.id, day);

      final outcome = await _attempt(query);
      if (outcome is! SearchFailure) {
        _lastSuccessAt = _clock().toUtc();
        _failures = 0;
        _pausedUntil = null;
        return outcome;
      }
      error = outcome.error;
      if (!error.isRetryable || attempt == limits.maxAttempts) break;
      final wait = _backoff(attempt, error.retryAfter);
      if (wait == null) break;
      await _delay(wait);
    }
    _recordFailure(error);
    return _failure(query, error);
  }

  Future<SearchOutcome> _attempt(ProviderQuery query) async {
    try {
      return await _inner.search(query).timeout(limits.timeout);
    } on TimeoutException {
      return _failure(query, const ProviderError(ProviderErrorCode.timeout));
    } on Object {
      return _failure(query, const ProviderError(ProviderErrorCode.internal));
    }
  }

  /// `null` when the source asks for a longer wait than one search should
  /// block; the caller reports the failure and tries on the next schedule.
  Duration? _backoff(int attempt, Duration? retryAfter) {
    if (retryAfter != null) return retryAfter > limits.maxBackoff ? null : retryAfter;
    final ceiling = min(
      limits.maxBackoff.inMilliseconds,
      limits.baseBackoff.inMilliseconds * pow(2, attempt - 1).toInt(),
    );
    // Equal jitter: at least half of the ceiling.
    final half = ceiling ~/ 2;
    return Duration(milliseconds: half + _random.nextInt(half + 1));
  }

  void _recordFailure(ProviderError error) {
    // Unsupported criteria say nothing about the health of the source.
    if (error.code == ProviderErrorCode.unsupportedCriteria) return;
    final now = _clock().toUtc();
    _lastFailureAt = now;
    _lastError = error.code;
    _failures++;
    final retryAfter = error.retryAfter;
    if (_failures >= limits.failuresToOpen) {
      _pausedUntil = now.add(limits.openFor);
    } else if (retryAfter != null && retryAfter > limits.maxBackoff) {
      _pausedUntil = now.add(retryAfter);
    }
  }

  Future<void> _pace() async {
    final now = _clock().toUtc();
    final before = _pacedAt;
    // The clock was set back: the old slot would mean waiting for hours.
    if (before != null && now.isBefore(before)) _nextSlot = null;
    _pacedAt = now;
    final slot = _nextSlot;
    final start = slot == null || slot.isBefore(now) ? now : slot;
    _nextSlot = start.add(limits.minInterval);
    if (start.isAfter(now)) await _delay(start.difference(now));
  }

  Future<void> _acquire() async {
    if (_running < limits.maxConcurrent) {
      _running++;
      return;
    }
    final waiter = Completer<void>();
    _waiting.add(waiter);
    await waiter.future; // the slot is handed over by _release
  }

  void _release() {
    if (_waiting.isNotEmpty) {
      _waiting.removeAt(0).complete();
    } else {
      _running--;
    }
  }

  SearchFailure _failure(ProviderQuery query, ProviderError error) => SearchFailure(descriptor.id, query, error);

  static String utcDay(DateTime instant) => instant.toUtc().toIso8601String().substring(0, 10);
}
