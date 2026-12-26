import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_core/demo.dart';
import 'package:air_monitor_services/air_monitor_services.dart';

import 'app_config.dart';

/// Builds the provider registry for this build. Without a configured price
/// Worker there is no live source and the UI says so.
ProviderRegistry buildProviderRegistry({
  required bool allowDemo,
  String pricesUrl = '',
  QuotaStore? quota,
  DateTime Function()? clock,
}) {
  final now = clock ?? DateTime.now;
  final url = pricesUrl.isEmpty ? null : Uri.tryParse(pricesUrl);
  return ProviderRegistry([
    if (url != null && url.scheme == 'https' && url.host.isNotEmpty)
      GuardedProvider(
        AviasalesProvider(
          baseUrl: url,
          http: RestrictedHttp(allowedHosts: {url.host}, userAgent: 'AirMonitor/${AppConfig.version}'),
          clock: now,
        ),
        // One call is one pair of dates; the provider turns the dates of a
        // month into a single request, and the Worker has its own limits.
        limits: const ExecutionLimits(
          maxConcurrent: 4,
          minInterval: Duration(milliseconds: 5),
          dailyQuota: 4000,
          timeout: Duration(seconds: 30),
        ),
        quota: quota,
        clock: now,
      ),
    if (allowDemo) FakeProvider(clock: () => now().toUtc()),
  ], allowDemo: allowDemo);
}
