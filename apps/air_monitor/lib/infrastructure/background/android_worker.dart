import 'dart:io';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';

import '../../app/app_runtime.dart';

const _taskName = 'air-monitor-check';

/// Runs in its own isolate when Android decides to (PLAN 4.2). Best effort:
/// Doze, battery savers and force-stop may delay or prevent it.
@pragma('vm:entry-point')
void androidWorkerMain() {
  Workmanager().executeTask((task, input) async {
    DartPluginRegistrant.ensureInitialized();
    WidgetsFlutterBinding.ensureInitialized();
    final runtime = await AppRuntime.start(background: true);
    if (runtime is! RuntimeReady) return true;
    try {
      await runtime.controller.runMonitor();
      await runtime.controller.sync();
    } finally {
      await runtime.close();
    }
    return true;
  });
}

Future<void> scheduleAndroidWorker() async {
  if (!Platform.isAndroid) return;
  try {
    await Workmanager().initialize(androidWorkerMain);
    await Workmanager().registerPeriodicTask(
      _taskName,
      _taskName,
      frequency: const Duration(hours: 6),
      flexInterval: const Duration(hours: 2),
      initialDelay: const Duration(hours: 1),
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      backoffPolicy: BackoffPolicy.exponential,
      backoffPolicyDelay: const Duration(minutes: 15),
    );
  } on Exception {
    // The app still checks prices while it is open.
  }
}
