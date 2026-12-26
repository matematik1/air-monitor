import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';

import '../../app/app_controller.dart';
import '../../app/app_runtime.dart';

const _taskName = 'air-monitor-check';

/// Runs in its own isolate when Android decides to (PLAN 4.2). Best effort:
/// Doze, battery savers and force-stop may delay or prevent it.
@pragma('vm:entry-point')
void androidWorkerMain() {
  Workmanager().executeTask((task, input) async {
    DartPluginRegistrant.ensureInitialized();
    WidgetsFlutterBinding.ensureInitialized();
    // Two isolates renewing one session would invalidate each other's
    // tokens and sign the user out, so an open app does the cloud part.
    final appIsOpen = await OpenApp._ask(OpenApp._ping, const Duration(seconds: 2));
    final runtime = await AppRuntime.start(background: true, withAccount: !appIsOpen);
    if (runtime is! RuntimeReady) return true;
    try {
      if (!appIsOpen) await runtime.controller.sync();
      await runtime.controller.runMonitor();
      if (!appIsOpen) await runtime.controller.sync();
    } finally {
      await runtime.close();
    }
    if (appIsOpen) await OpenApp._ask(OpenApp._finish, const Duration(minutes: 1));
    return true;
  });
}

/// Lets the background worker find the app in the same process.
abstract final class OpenApp {
  static const _name = 'air-monitor-app';
  static const _ping = 'ping';
  static const _finish = 'finish';

  /// The open app answers the worker: that it is there, and by syncing and
  /// sending what the worker left for the account.
  static void announce(AppController controller) {
    if (!Platform.isAndroid) return;
    final port = ReceivePort();
    IsolateNameServer.removePortNameMapping(_name);
    IsolateNameServer.registerPortWithName(port.sendPort, _name);
    port.listen((message) async {
      if (message is! List || message.length != 2 || message[1] is! SendPort) return;
      if (message[0] == _finish) {
        await controller.sync();
        await controller.dispatcher.flush();
      }
      (message[1] as SendPort).send(true);
    });
  }

  static Future<bool> _ask(String question, Duration patience) async {
    final app = IsolateNameServer.lookupPortByName(_name);
    if (app == null) return false;
    final answer = ReceivePort();
    try {
      app.send([question, answer.sendPort]);
      // An app that was closed leaves its name behind but never answers.
      return await answer.first.timeout(patience) == true;
    } on TimeoutException {
      return false;
    } finally {
      answer.close();
    }
  }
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
