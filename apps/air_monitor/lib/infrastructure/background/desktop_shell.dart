import 'dart:io';

import 'package:launch_at_startup/launch_at_startup.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import '../../l10n/app_localizations.dart';

/// Windows tray icon, hide-on-close and start with the system (PLAN 4.1).
/// All calls are no-ops on other platforms or if the native part fails, so
/// the app itself always works.
final class DesktopShell {
  DesktopShell._();

  static const String minimizedFlag = '--minimized';

  TrayIcon? _tray;
  bool hideOnClose = true;

  static bool get isSupported => Platform.isWindows;

  static DesktopShell? start({
    required AppLocalizations l10n,
    required bool hideOnClose,
    required bool startHidden,
    required void Function() onCheck,
    required Future<void> Function() onExit,
  }) {
    if (!isSupported) return null;
    try {
      final shell = DesktopShell._()..hideOnClose = hideOnClose;
      final window = WindowManager.instance.getCurrent();
      if (window == null) return null;
      window.addListener((event) {
        if (event is WindowCloseRequestedEvent && shell.hideOnClose && shell._tray != null) {
          event.request.cancel();
          window.hide();
        }
      });

      void show() {
        window.show();
        window.focus();
      }

      final tray = TrayIcon.create();
      if (tray != null) {
        tray
          ..icon = ImageAsset.fromAsset('assets/branding/logo_512.png')
          ..setTooltip(l10n.appTitle);
        final menu = Menu.create();
        if (menu != null) {
          void add(String label, void Function() action) {
            final item = MenuItem.createWithLabelAndType(label, MenuItemType.normal);
            if (item == null) return;
            item.addListener((event) {
              if (event is MenuItemClickedEvent) action();
            });
            menu.addItem(item);
          }

          add(l10n.trayShow, show);
          add(l10n.trayCheck, onCheck);
          menu.addSeparator();
          add(l10n.trayExit, () async {
            shell.hideOnClose = false;
            tray.setVisible(false);
            await onExit();
            exit(0);
          });
          tray
            ..setContextMenu(menu)
            ..setContextMenuTrigger(ContextMenuTrigger.rightClicked);
        }
        tray
          ..addListener((event) {
            if (event is TrayIconClickedEvent) show();
          })
          ..setVisible(true);
        shell._tray = tray;
      }
      if (startHidden && shell._tray != null) window.hide();
      return shell;
    } on Object {
      return null;
    }
  }

  static LaunchAtLogin? _launcher() {
    if (!isSupported) return null;
    try {
      if (!LaunchAtLogin.isSupported()) return null;
      return LaunchAtLogin.createWithIdAndDisplayName('AirMonitorApp', 'Air Monitor')
        ?..setProgram(Platform.resolvedExecutable, [minimizedFlag]);
    } on Object {
      return null;
    }
  }

  static bool get startsWithSystem {
    final launcher = _launcher();
    try {
      return launcher?.isEnabled ?? false;
    } finally {
      launcher?.dispose();
    }
  }

  static bool setStartWithSystem(bool enabled) {
    final launcher = _launcher();
    if (launcher == null) return false;
    try {
      return enabled ? launcher.enable() : launcher.disable();
    } finally {
      launcher.dispose();
    }
  }
}
