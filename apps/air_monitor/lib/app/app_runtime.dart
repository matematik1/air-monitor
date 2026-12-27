import 'dart:async';
import 'dart:ui';

import 'package:air_monitor_data/air_monitor_data.dart';

import '../infrastructure/account/account_service.dart';
import '../infrastructure/account/telegram_service.dart';
import '../infrastructure/live/browser_data.dart';
import '../infrastructure/live/live_setup.dart';
import '../infrastructure/notifications/alert_dispatcher.dart';
import '../infrastructure/notifications/local_notifier.dart';
import '../infrastructure/storage/local_storage.dart';
import 'app_controller.dart';
import 'app_services.dart';

sealed class AppRuntime {
  const AppRuntime();

  /// Builds everything the app or the background worker needs.
  /// [withAccount] is false when another isolate already uses the session.
  static Future<AppRuntime> start({
    bool background = false,
    bool withAccount = true,
    void Function(String watchId)? onOpenWatch,
  }) async {
    final storage = await openLocalStorage(locale: PlatformDispatcher.instance.locale.languageCode);
    if (storage is! StorageReady) return RuntimeBlocked((storage as StorageUnavailable).problem);
    var language = storage.activeProfile.locale;
    final services = AppServices(
      database: storage.database,
      airports: await AppServices.loadAirports(),
      live: background ? null : (services) => createLivePrices(services, language: () => language),
    );
    final notifier = await LocalNotifier.start(onOpen: onOpenWatch);
    final account = withAccount ? await AccountService.start() : null;
    final telegram = account == null ? null : TelegramService(account.client);
    final controller = AppController(
      services: services,
      profile: storage.activeProfile,
      dispatcher: AlertDispatcher(services, {
        NotificationChannel.system: ?notifier,
        NotificationChannel.telegram: ?telegram,
      }),
      account: account,
      notifier: notifier,
      telegram: telegram,
      forgetBrowser: BrowserData.forget,
    );
    controller.addListener(() => language = controller.profile.locale);
    if (!background) controller.listenToAccount();
    return RuntimeReady(controller);
  }
}

final class RuntimeReady extends AppRuntime {
  const RuntimeReady(this.controller);

  final AppController controller;

  Future<void> close() async {
    controller.dispose();
    await controller.services.database.close();
  }
}

/// Local data cannot be opened; the app explains why instead of guessing.
final class RuntimeBlocked extends AppRuntime {
  const RuntimeBlocked(this.problem);

  final StorageProblem problem;
}
