import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:air_monitor_services/air_monitor_services.dart';

import '../../app/app_services.dart';
import 'browser_page_loader.dart';

/// Live prices for the running app. The Android background worker has no
/// browser view and keeps to cached prices.
LivePrices createLivePrices(AppServices services, {required String Function() language}) => GoogleFlightsLive(
  loader: BrowserPageLoader(),
  quota: DatabaseQuotaStore(services.database),
  pause: _DevicePause(services.device),
  isEnabled: () async => await services.device.read(DeviceStateRepository.livePrices) != '0',
  onStatus: (problem) => switch (problem) {
    // Gone with the connection or the question; nothing to remind about.
    LiveProblem.offline || LiveProblem.unsupported || LiveProblem.noPrices => Future.value(),
    LiveProblem.off || null => services.device.write(DeviceStateRepository.liveProblem, null),
    _ => services.device.write(DeviceStateRepository.liveProblem, problem.name),
  },
  language: language,
  clock: services.clock,
);

final class _DevicePause implements PauseStore {
  _DevicePause(this._device);

  final DeviceStateRepository _device;

  @override
  Future<DateTime?> read() => _device.readTime(DeviceStateRepository.livePausedUntil);

  @override
  Future<void> write(DateTime until) => _device.writeTime(DeviceStateRepository.livePausedUntil, until);
}
