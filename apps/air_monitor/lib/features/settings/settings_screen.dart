import 'dart:async';

import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_config.dart';
import '../../app/app_scope.dart';
import '../../infrastructure/account/account_service.dart';
import '../../infrastructure/background/desktop_shell.dart';
import '../../infrastructure/notifications/alert_dispatcher.dart';
import '../../infrastructure/storage/data_export.dart';
import '../../ui/format.dart';
import '../../ui/widgets.dart';
import 'sign_in_dialog.dart';
import 'telegram_tile.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => PageBody(
    maxWidth: 680,
    children: [
      PageTitle(context.l10n.navSettings),
      const _General(),
      const _Notifications(),
      const _Monitor(),
      const _Account(),
      const _Data(),
      const _About(),
    ],
  );
}

void _say(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

class _General extends StatelessWidget {
  const _General();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final app = context.app;
    return SectionCard(
      children: [
        Text(l10n.language, style: context.text.labelLarge),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: [
            ButtonSegment(value: 'uk', label: Text(l10n.languageUk)),
            ButtonSegment(value: 'en', label: Text(l10n.languageEn)),
          ],
          selected: {app.profile.locale},
          showSelectedIcon: false,
          onSelectionChanged: (s) => app.updateSettings(locale: s.first),
        ),
        const SizedBox(height: 18),
        Text(l10n.currency, style: context.text.labelLarge),
        const SizedBox(height: 8),
        SegmentedButton<DisplayCurrency>(
          segments: [for (final c in DisplayCurrency.values) ButtonSegment(value: c, label: Text(c.currency.code))],
          selected: {app.profile.displayCurrency},
          showSelectedIcon: false,
          onSelectionChanged: (s) => app.updateSettings(displayCurrency: s.first),
        ),
      ],
    );
  }
}

class _Notifications extends StatelessWidget {
  const _Notifications();

  Future<void> _test(BuildContext context) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final notifier = AppScope.read(context).notifier;
    var ok = notifier != null && await notifier.requestPermission();
    if (ok) {
      try {
        await notifier.send(
          AlertMessage(title: l10n.appTitle, body: l10n.testNotificationBody, watchId: '', key: 'test'),
        );
      } on Object {
        ok = false;
      }
    }
    messenger.showSnackBar(SnackBar(content: Text(ok ? l10n.testSent : l10n.notificationsBlocked)));
  }

  Future<void> _pickQuiet(BuildContext context, NotificationSettings settings) async {
    final app = AppScope.read(context);
    TimeOfDay at(int minute) => TimeOfDay(hour: minute ~/ 60, minute: minute % 60);
    final from = await showTimePicker(context: context, initialTime: at(settings.quietFromMinute ?? 22 * 60));
    if (from == null || !context.mounted) return;
    final to = await showTimePicker(context: context, initialTime: at(settings.quietToMinute ?? 8 * 60));
    if (to == null) return;
    await app.services.preferences.saveNotifications(
      app.profile.id,
      settings.copyWith(quietHours: (from.hour * 60 + from.minute, to.hour * 60 + to.minute)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final app = context.app;
    final preferences = app.services.preferences;
    return StreamBuilder<NotificationSettings>(
      key: ValueKey(app.profile.id),
      stream: preferences.watchNotifications(app.profile.id),
      builder: (context, snapshot) {
        final settings = snapshot.data ?? const NotificationSettings();
        String time(int minute) =>
            '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';
        return SectionCard(
          title: l10n.navAlerts,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.channelSystem),
              subtitle: Text(l10n.channelSystemHint),
              value: settings.system,
              onChanged: (on) async {
                if (on) await app.notifier?.requestPermission();
                await preferences.saveNotifications(app.profile.id, settings.copyWith(system: on));
              },
            ),
            TelegramTile(settings: settings),
            ListTile(
              contentPadding: EdgeInsets.zero,
              enabled: false,
              title: Text(l10n.channelEmail),
              subtitle: Text(l10n.channelEmailHint),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.quietHours),
              subtitle: Text(
                settings.hasQuietHours
                    ? l10n.quietRange(time(settings.quietFromMinute!), time(settings.quietToMinute!))
                    : l10n.quietHint,
              ),
              value: settings.hasQuietHours,
              onChanged: (on) => on
                  ? _pickQuiet(context, settings)
                  : preferences.saveNotifications(app.profile.id, settings.copyWith(clearQuietHours: true)),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton(onPressed: () => _test(context), child: Text(l10n.testNotification)),
            ),
          ],
        );
      },
    );
  }
}

class _Monitor extends StatefulWidget {
  const _Monitor();

  @override
  State<_Monitor> createState() => _MonitorState();
}

class _MonitorState extends State<_Monitor> {
  late bool _startup = DesktopShell.startsWithSystem;

  /// Checks run once a day; two days without one deserve a look.
  static bool _isOld(DateTime? last, DateTime now) => last != null && !isWithin(last, now, const Duration(days: 2));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formats = Formats(l10n);
    final app = context.app;
    final services = app.services;
    return SectionCard(
      title: l10n.monitorTitle,
      children: [
        StreamBuilder<String?>(
          stream: services.device.watch(DeviceStateRepository.lastMonitorSuccess),
          builder: (context, snapshot) {
            final last = DateTime.tryParse(snapshot.data ?? '');
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: _isOld(last, services.clock())
                  ? Icon(Icons.warning_amber_rounded, color: context.colors.tertiary)
                  : Icon(Icons.check_circle_outline, color: context.colors.secondary),
              title: Text(l10n.monitorActive),
              subtitle: Text(
                [
                  last == null ? l10n.monitorNever : l10n.monitorLast(formats.ago(last, services.clock())),
                  DesktopShell.isSupported ? l10n.monitorWindowsHint : l10n.monitorAndroidHint,
                ].join('\n'),
              ),
              isThreeLine: true,
            );
          },
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton(
            onPressed: app.isChecking
                ? null
                : () async {
                    final results = await app.runMonitor();
                    if (context.mounted) {
                      _say(context, results.isEmpty ? l10n.checkNoData : l10n.checkDone);
                    }
                  },
            child: Text(app.isChecking ? l10n.checking : l10n.checkNow),
          ),
        ),
        if (app.desktop case final desktop?) ...[
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.runInTray),
            value: desktop.hideOnClose,
            onChanged: (on) async {
              setState(() => desktop.hideOnClose = on);
              await services.device.write(DeviceStateRepository.minimizeToTray, on ? '1' : '0');
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.launchAtStartup),
            value: _startup,
            onChanged: (on) {
              DesktopShell.setStartWithSystem(on);
              setState(() => _startup = DesktopShell.startsWithSystem);
            },
          ),
        ],
        const Divider(height: 28),
        Text(l10n.sourcesTitle, style: context.text.labelLarge),
        const SizedBox(height: 4),
        _SourceTile(),
        if (services.live != null) const _LiveTile(),
      ],
    );
  }
}

class _SourceTile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final guarded = context.app.services.registry.providers.whereType<GuardedProvider>().firstOrNull;
    final (label, icon, color) = switch (guarded?.health.status) {
      null => (l10n.sourceNotConfigured, Icons.cloud_off_outlined, context.colors.tertiary),
      ProviderHealthStatus.healthy => (l10n.sourceOk, Icons.cloud_done_outlined, context.colors.secondary),
      ProviderHealthStatus.unknown => (l10n.sourceIdle, Icons.cloud_outlined, context.colors.onSurfaceVariant),
      ProviderHealthStatus.degraded => (l10n.sourceProblem, Icons.warning_amber_rounded, context.colors.tertiary),
      ProviderHealthStatus.paused => (l10n.sourcePaused, Icons.pause_circle_outline, context.colors.tertiary),
    };
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color),
      title: Text(l10n.sourceAviasales),
      subtitle: Text(label),
    );
  }
}

class _LiveTile extends StatelessWidget {
  const _LiveTile();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final device = context.services.device;
    return StreamBuilder<String?>(
      stream: device.watch(DeviceStateRepository.livePrices),
      builder: (context, snapshot) => SwitchListTile(
        key: const Key('live-prices'),
        contentPadding: EdgeInsets.zero,
        secondary: const Icon(Icons.bolt),
        title: Text(l10n.sourceGoogle),
        subtitle: Text(l10n.sourceGoogleHint),
        value: snapshot.data != '0',
        onChanged: (on) => device.write(DeviceStateRepository.livePrices, on ? '1' : '0'),
      ),
    );
  }
}

class _Account extends StatefulWidget {
  const _Account();

  @override
  State<_Account> createState() => _AccountState();
}

class _AccountState extends State<_Account> {
  bool _busy = false;

  Future<void> _signOut(BuildContext context) async {
    final app = AppScope.read(context);
    await app.sync();
    final isUnsynced = await app.hasUnsyncedChanges();
    if (!context.mounted) return;
    final l10n = context.l10n;
    final deleteLocal = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.signOut),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Text(isUnsynced ? '${l10n.signOutBody}\n\n${l10n.signOutUnsynced}' : l10n.signOutBody),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.signOutKeep)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.signOutDelete)),
        ],
      ),
    );
    if (deleteLocal != null) await app.signOut(deleteLocal: deleteLocal);
  }

  Future<void> _run(Future<SignInResult?> Function(AccountService) action) async {
    final l10n = context.l10n;
    final account = AppScope.read(context).account;
    if (account == null || _busy) return;
    setState(() => _busy = true);
    final result = await action(account);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case SignInResult.failed:
        _say(context, l10n.signInFailed);
      case SignInResult.cancelled:
        _say(context, l10n.signInCancelled);
      case SignInResult.confirmEmail:
        _say(context, l10n.confirmEmailSent);
      case SignInResult.success || null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formats = Formats(l10n);
    final app = context.app;
    final account = app.account;
    if (account == null) return const SizedBox.shrink();
    if (!app.isSignedIn) {
      return SectionCard(
        title: l10n.accountTitle,
        children: [
          Text(l10n.accountGuest),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: _busy ? null : () => _run((a) => a.signInWithGoogle()),
                icon: _busy
                    ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.login),
                label: Text(l10n.signInGoogle),
              ),
              OutlinedButton(
                onPressed: _busy ? null : () => _run((a) => showEmailSignIn(context, a)),
                child: Text(l10n.signInEmail),
              ),
            ],
          ),
        ],
      );
    }
    return SectionCard(
      title: l10n.accountTitle,
      children: [
        Text(l10n.accountSignedIn(account.email)),
        const SizedBox(height: 8),
        StreamBuilder<String?>(
          stream: app.services.device.watch(DeviceStateRepository.lastSyncSuccess),
          builder: (context, snapshot) {
            final last = DateTime.tryParse(snapshot.data ?? '');
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                app.syncFailed ? Icons.sync_problem : Icons.sync,
                color: app.syncFailed ? context.colors.tertiary : context.colors.secondary,
              ),
              title: Text(l10n.syncTitle),
              subtitle: Text(
                [
                  if (app.syncFailed) l10n.syncFailed,
                  last == null ? l10n.syncNever : l10n.syncOk(formats.ago(last, app.services.clock())),
                ].join('\n'),
              ),
              trailing: TextButton(
                onPressed: app.isSyncing ? null : () => unawaited(app.sync()),
                child: Text(l10n.syncNow),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(onPressed: () => unawaited(_signOut(context)), child: Text(l10n.signOut)),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: context.colors.error),
              onPressed: () async {
                final ok = await confirm(
                  context,
                  title: l10n.deleteAccount,
                  body: l10n.deleteAccountConfirm,
                  action: l10n.delete,
                  destructive: true,
                );
                if (!ok) return;
                final deleted = await app.deleteAccount();
                if (!deleted && context.mounted) _say(context, l10n.syncFailed);
              },
              child: Text(l10n.deleteAccount),
            ),
          ],
        ),
      ],
    );
  }
}

class _Data extends StatelessWidget {
  const _Data();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final app = context.app;
    return SectionCard(
      title: l10n.dataTitle,
      children: [
        Text(l10n.exportHint, style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: () async {
                String message;
                try {
                  message = l10n.exportDone(await exportProfile(app.services, app.profile.id));
                } on Exception {
                  message = l10n.exportFailed;
                }
                if (context.mounted) _say(context, message);
              },
              child: Text(l10n.exportData),
            ),
            if (!app.isSignedIn)
              TextButton(
                style: TextButton.styleFrom(foregroundColor: context.colors.error),
                onPressed: () async {
                  final ok = await confirm(
                    context,
                    title: l10n.clearData,
                    body: l10n.clearDataConfirm,
                    action: l10n.delete,
                    destructive: true,
                  );
                  if (ok) await app.deleteProfileData();
                },
                child: Text(l10n.clearData),
              ),
          ],
        ),
      ],
    );
  }
}

class _About extends StatelessWidget {
  const _About();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant);
    return SectionCard(
      title: '${l10n.aboutTitle} · ${AppConfig.version}',
      children: [
        Text(l10n.aboutBody),
        const SizedBox(height: 8),
        Text(l10n.aboutData, style: muted),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(l10n.privacy),
                  content: SizedBox(width: 460, child: SingleChildScrollView(child: Text(l10n.privacyBody))),
                  actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.close))],
                ),
              ),
              child: Text(l10n.privacy),
            ),
            OutlinedButton(
              onPressed: () => showLicensePage(
                context: context,
                applicationName: l10n.appTitle,
                applicationVersion: AppConfig.version,
              ),
              child: Text(l10n.licenses),
            ),
          ],
        ),
      ],
    );
  }
}
