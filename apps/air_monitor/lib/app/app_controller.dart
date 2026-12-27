import 'dart:async';

import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:air_monitor_services/air_monitor_services.dart';
import 'package:flutter/foundation.dart';

import '../infrastructure/account/account_service.dart';
import '../infrastructure/account/telegram_service.dart';
import '../infrastructure/background/desktop_shell.dart';
import '../infrastructure/notifications/alert_dispatcher.dart';
import '../infrastructure/notifications/local_notifier.dart';
import 'app_services.dart';

/// UI-facing state: the active profile and the monitor. Data itself is read
/// from repository streams.
final class AppController extends ChangeNotifier {
  AppController({
    required this.services,
    required this._profile,
    required this.dispatcher,
    this.account,
    this.notifier,
    this.telegram,
    this.forgetBrowser,
  });

  final AppServices services;
  final AlertDispatcher dispatcher;

  /// `null` when the cloud is not available; guest mode only.
  final AccountService? account;
  final LocalNotifier? notifier;
  final TelegramService? telegram;

  /// Removes everything the built-in browser keeps on this device.
  final Future<void> Function()? forgetBrowser;

  /// Windows tray integration; `null` elsewhere.
  DesktopShell? desktop;

  StoredProfile _profile;
  bool _checking = false;
  bool _syncing = false;
  bool _syncFailed = false;
  Timer? _timer;
  Timer? _syncSoon;
  StreamSubscription<String?>? _accountChanges;
  StreamSubscription<Object?>? _queueChanges;

  bool get isSyncing => _syncing;
  bool get syncFailed => _syncFailed;
  bool get isSignedIn => account?.userId != null && _profile.kind == ProfileKind.account;

  StoredProfile get profile => _profile;
  bool get isChecking => _checking;
  bool get isUkrainian => _profile.locale == 'uk';

  /// How often the running app looks for watches that are due. Each watch is
  /// still checked about once a day.
  static const Duration tick = Duration(minutes: 30);

  void startBackgroundTimer() {
    _timer ??= Timer.periodic(tick, (_) => unawaited(_tick()));
    unawaited(_tick());
  }

  Future<void> _tick() async {
    await sync();
    await runMonitor();
  }

  /// Follows sign-in and sign-out, also those that finish in the browser.
  void listenToAccount() {
    final account = this.account;
    if (account == null) return;
    _accountChanges = account.changes.listen((userId) => unawaited(_accountChanged(userId)));
    _queueChanges = services.database.select(services.database.syncQueue).watch().listen((rows) {
      if (rows.isEmpty || !isSignedIn) return;
      _syncSoon?.cancel();
      _syncSoon = Timer(const Duration(seconds: 3), () => unawaited(sync()));
    });
  }

  Future<void> _accountChanged(String? userId) async {
    if (userId == null) {
      if (_profile.kind == ProfileKind.account) {
        await switchProfile(
          await services.profiles.ensureGuest(
            locale: _profile.locale,
            displayCurrency: _profile.displayCurrency,
            market: _profile.market,
          ),
        );
      }
      return;
    }
    if (_profile.authUserId == userId) {
      notifyListeners();
      return;
    }
    await switchProfile(await services.profiles.ensureAccount(authUserId: userId, template: _profile));
    await sync();
  }

  /// People whose watches this device checks and shows: the active profile
  /// and the guest one. An account that signed out stays silent.
  Future<Set<String>> _present() async => {
    _profile.id,
    for (final p in await services.profiles.list())
      if (p.kind == ProfileKind.guest) p.id,
  };

  /// Sends waiting alerts of the people using this device now.
  Future<void> deliver() async => dispatcher.flush(profileIds: await _present());

  /// Changes that have not reached the cloud yet.
  Future<bool> hasUnsyncedChanges() async {
    final db = services.database;
    return (await (db.select(db.syncQueue)..where((q) => q.profileId.equals(_profile.id))).get()).isNotEmpty;
  }

  /// Signs out; with [deleteLocal] the account's copy on this device goes too.
  Future<void> signOut({required bool deleteLocal}) async {
    final account = this.account;
    if (account == null) return;
    final old = _profile;
    await account.signOut();
    await _accountChanged(null);
    if (deleteLocal && old.kind == ProfileKind.account) {
      await services.profiles.delete(old.id);
      await forgetBrowser?.call();
      notifyListeners();
    }
  }

  /// Watches kept in guest mode that could move into the account.
  Future<int> guestWatchCount() async {
    final guest = (await services.profiles.list()).where((p) => p.kind == ProfileKind.guest).firstOrNull;
    return guest == null ? 0 : (await services.watches.listForProfile(guest.id)).length;
  }

  Future<void> moveGuestWatches() async {
    final guest = (await services.profiles.list()).where((p) => p.kind == ProfileKind.guest).firstOrNull;
    if (guest == null || !isSignedIn) return;
    await services.profiles.moveWatches(from: guest.id, to: _profile.id);
    notifyListeners();
    await sync();
  }

  /// Two-way sync; quiet on failure except for the status in settings.
  Future<void> sync() async {
    final account = this.account;
    if (account == null || _syncing || !isSignedIn || _profile.authUserId != account.userId) return;
    _syncing = true;
    notifyListeners();
    try {
      await CloudSync(
        queue: SyncQueueRepository(services.database, clock: services.clock),
        records: SyncRepository(services.database, clock: services.clock),
        device: services.device,
        gateway: SupabaseGateway(account.client, userId: _profile.authUserId!),
      ).run(_profile.id);
      await services.device.writeTime(DeviceStateRepository.lastSyncSuccess, services.clock());
      _syncFailed = false;
    } on Object {
      _syncFailed = true;
    } finally {
      _syncing = false;
      notifyListeners();
    }
  }

  /// Removes all local data, also of accounts that signed out here earlier,
  /// and starts a fresh guest.
  Future<void> deleteProfileData() async {
    final old = _profile;
    for (final profile in await services.profiles.list()) {
      await services.profiles.delete(profile.id);
    }
    await switchProfile(
      await services.profiles.ensureGuest(locale: old.locale, displayCurrency: old.displayCurrency, market: old.market),
    );
    await forgetBrowser?.call();
  }

  Future<bool> deleteAccount() async {
    final account = this.account;
    if (account == null || !isSignedIn) return false;
    final accountProfile = _profile;
    if (!await account.deleteAccount()) return false;
    await services.profiles.delete(accountProfile.id);
    await switchProfile(
      await services.profiles.ensureGuest(
        locale: accountProfile.locale,
        displayCurrency: accountProfile.displayCurrency,
        market: accountProfile.market,
      ),
    );
    await forgetBrowser?.call();
    return true;
  }

  Future<void> switchProfile(StoredProfile profile) async {
    _profile = profile;
    await services.device.write(DeviceStateRepository.activeProfile, profile.id);
    notifyListeners();
  }

  Future<void> updateSettings({String? locale, DisplayCurrency? displayCurrency, MarketCode? market}) async {
    await services.profiles.updateSettings(
      _profile.id,
      locale: locale,
      displayCurrency: displayCurrency,
      market: market,
    );
    _profile = (await services.profiles.find(_profile.id))!;
    notifyListeners();
  }

  /// Checks due watches and delivers pending alerts. Never throws.
  Future<List<WatchCheckResult>> runMonitor({bool force = false}) async {
    if (_checking) return const [];
    _checking = true;
    notifyListeners();
    var results = const <WatchCheckResult>[];
    try {
      final now = services.clock();
      final present = await _present();
      results = await services.monitor.runDue(force: force, profileIds: present);
      if (results.isNotEmpty) await services.device.writeTime(DeviceStateRepository.lastMonitorRun, now);
      // With nothing to check the monitor is as healthy as it can be.
      final isHealthy =
          results.any((r) => r.error == null) || (await services.watches.listActive(profileIds: present)).isEmpty;
      if (isHealthy) {
        await services.device.writeTime(DeviceStateRepository.lastMonitorSuccess, now);
      }
    } on Object {
      // Details stay out of the UI; the last successful check time does not
      // move, so the user sees that something is wrong.
    }
    try {
      // Also after a failed check: earlier alerts may still be waiting.
      await deliver();
    } on Object {
      // Tried again on the next pass.
    } finally {
      _checking = false;
      notifyListeners();
    }
    return results;
  }

  Future<(WatchCheckResult?, CheckRefusal?)> checkNow(String watchId, {bool retry = false}) async {
    final result = await services.monitor.checkNow(profileId: _profile.id, watchId: watchId, retry: retry);
    await deliver();
    return result;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _syncSoon?.cancel();
    unawaited(_accountChanges?.cancel());
    unawaited(_queueChanges?.cancel());
    super.dispose();
  }
}
