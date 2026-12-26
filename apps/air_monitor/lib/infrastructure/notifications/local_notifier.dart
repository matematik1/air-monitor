import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'alert_dispatcher.dart';

/// Android and Windows system notifications.
final class LocalNotifier implements AlertChannel {
  LocalNotifier._(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;

  /// Starts the plugin. [onOpen] receives the watch id of a tapped alert.
  static Future<LocalNotifier?> start({void Function(String watchId)? onOpen}) async {
    final plugin = FlutterLocalNotificationsPlugin();
    try {
      final ready = await plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
          windows: WindowsInitializationSettings(
            appName: 'Air Monitor',
            appUserModelId: 'AirMonitorApp.AirMonitor',
            guid: '6f1a4b7e-2c0d-4b57-9d2b-5a3c1e7f9042',
            groupName: 'air-monitor',
          ),
        ),
        onDidReceiveNotificationResponse: (response) {
          final id = response.payload;
          if (id != null && id.isNotEmpty) onOpen?.call(id);
        },
      );
      return ready ?? true ? LocalNotifier._(plugin) : null;
    } on Object {
      return null;
    }
  }

  /// Watch id of the notification that launched the app, if any.
  Future<String?> launchPayload() async {
    if (!Platform.isAndroid) return null;
    final details = await _plugin.getNotificationAppLaunchDetails();
    return details?.didNotificationLaunchApp ?? false ? details?.notificationResponse?.payload : null;
  }

  /// Asks on Android 13+; Windows needs no permission.
  Future<bool> requestPermission() async {
    if (!Platform.isAndroid) return true;
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? false;
  }

  Future<bool> isAllowed() async {
    if (!Platform.isAndroid) return true;
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    return await android?.areNotificationsEnabled() ?? false;
  }

  @override
  Future<void> send(AlertMessage message) async {
    if (!await isAllowed()) throw const ChannelFailure('not_allowed');
    await _plugin.show(
      id: message.key.hashCode & 0x7fffffff,
      title: message.title,
      body: message.body,
      payload: message.watchId,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'price_alerts',
          'Price alerts',
          channelDescription: 'Price drops and urgent price alerts',
          importance: Importance.high,
          priority: Priority.high,
          styleInformation: BigTextStyleInformation(message.body),
        ),
        windows: const WindowsNotificationDetails(),
      ),
    );
  }
}
