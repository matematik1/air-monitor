import 'dart:async';

import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/app_runtime.dart';
import 'infrastructure/background/android_worker.dart';
import 'infrastructure/background/desktop_shell.dart';
import 'infrastructure/storage/local_storage.dart';
import 'l10n/app_localizations.dart';

Future<void> main(List<String> arguments) async {
  WidgetsFlutterBinding.ensureInitialized();
  await _launch(startHidden: arguments.contains(DesktopShell.minimizedFlag));
}

Future<void> _launch({bool startHidden = false}) async {
  final navigator = GlobalKey<NavigatorState>();
  final runtime = await AppRuntime.start(onOpenWatch: (id) => openWatch(navigator, id));
  switch (runtime) {
    case RuntimeBlocked(:final problem):
      runApp(
        StorageProblemApp(
          problem: problem,
          onRetry: () => unawaited(_launch()),
          onReset: () async {
            await setAsideUnreadableStorage();
            await _launch();
          },
        ),
      );
    case RuntimeReady(:final controller):
      final device = controller.services.device;
      final welcomeSeen = await device.read(DeviceStateRepository.welcomeSeen) != null;
      final keepRunning = await device.read(DeviceStateRepository.minimizeToTray) != '0';
      runApp(AirMonitorApp(controller: controller, navigatorKey: navigator, welcomeSeen: welcomeSeen));
      controller.desktop = DesktopShell.start(
        l10n: lookupAppLocalizations(Locale(controller.profile.locale)),
        hideOnClose: keepRunning,
        startHidden: startHidden,
        onCheck: () => unawaited(controller.runMonitor(force: true)),
        onExit: runtime.close,
      );
      controller.startBackgroundTimer();
      OpenApp.announce(controller);
      unawaited(scheduleAndroidWorker());
      final opened = await controller.notifier?.launchPayload();
      if (opened != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => openWatch(navigator, opened));
      }
  }
}
