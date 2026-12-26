import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';

import 'restricted_http.dart';

/// Official NBU rates: fetched at most a few times a day, stored locally,
/// and used only while fresh enough (core `isUsableOn`).
final class ExchangeRateService {
  ExchangeRateService(this._repository, {RestrictedHttp? http, DateTime Function()? clock})
    : _http = http ?? RestrictedHttp(allowedHosts: const {host}),
      _clock = clock ?? DateTime.now;

  static const String host = 'bank.gov.ua';

  final ExchangeRateRepository _repository;
  final RestrictedHttp _http;
  final DateTime Function() _clock;

  /// Stored rates, refreshed when older than 12 hours or for an older day.
  /// Falls back to the stored snapshot when the bank cannot be reached.
  Future<ExchangeRateSnapshot?> current() async {
    final now = _clock();
    final today = TravelDate.fromDateTime(now);
    final stored = await _repository.latest();
    if (stored != null &&
        !stored.rateDate.isBefore(today) &&
        now.toUtc().difference(stored.fetchedAt) < const Duration(hours: 12)) {
      return stored;
    }
    try {
      final response = await _http.getJson(
        Uri.https(host, '/NBUStatService/v1/statdirectory/exchange', {
          'date': today.toIso().replaceAll('-', ''),
          'json': '',
        }),
      );
      if (response.status != 200) return _usable(stored, today);
      final fresh = NbuRatesParser.parse(response.body, fetchedAt: now.toUtc());
      await _repository.save(fresh);
      return _usable(fresh, today);
    } on HttpFailure {
      return _usable(stored, today);
    } on FormatException {
      return _usable(stored, today);
    }
  }

  static ExchangeRateSnapshot? _usable(ExchangeRateSnapshot? s, TravelDate today) =>
      s != null && s.isUsableOn(today) ? s : null;
}
