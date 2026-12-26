import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../infrastructure/account/telegram_service.dart';
import '../../ui/links.dart';
import '../../ui/widgets.dart';

/// Connects, switches and disconnects the Telegram channel.
class TelegramTile extends StatefulWidget {
  const TelegramTile({super.key, required this.settings});

  final NotificationSettings settings;

  @override
  State<TelegramTile> createState() => _TelegramTileState();
}

class _TelegramTileState extends State<TelegramTile> {
  bool? _linked;
  String? _loadedFor;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = context.app;
    final user = app.isSignedIn ? app.profile.id : null;
    if (user != _loadedFor) {
      _loadedFor = user;
      _linked = null;
      if (user != null) _refresh();
    }
  }

  Future<void> _refresh() async {
    final linked = await AppScope.read(context).telegram?.isLinked();
    if (mounted) setState(() => _linked = linked);
  }

  Future<void> _save(bool on) {
    final app = AppScope.read(context);
    return app.services.preferences.saveNotifications(app.profile.id, widget.settings.copyWith(telegram: on));
  }

  Future<void> _connect(TelegramService telegram) async {
    final messenger = ScaffoldMessenger.of(context);
    final busy = context.l10n.errorSourceBusy;
    final link = await telegram.begin();
    if (!mounted) return;
    if (link == null) {
      messenger.showSnackBar(SnackBar(content: Text(busy)));
      return;
    }
    final linked = await showDialog<bool>(
      context: context,
      builder: (context) => _ConnectDialog(telegram: telegram, link: link),
    );
    if (linked ?? false) {
      await _save(true);
      await _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final app = context.app;
    final telegram = app.telegram;
    if (!app.isSignedIn || telegram == null) {
      return ListTile(
        contentPadding: EdgeInsets.zero,
        enabled: false,
        title: Text(l10n.channelTelegram),
        subtitle: Text(l10n.telegramSoon),
      );
    }
    if (_linked ?? false) {
      return SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(l10n.channelTelegram),
        subtitle: Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () async {
              if (await telegram.unlink()) {
                await _save(false);
                await _refresh();
              }
            },
            child: Text('${l10n.telegramConnected} · ${l10n.telegramDisconnect}'),
          ),
        ),
        value: widget.settings.telegram,
        onChanged: _save,
      );
    }
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(l10n.channelTelegram),
      trailing: OutlinedButton(
        onPressed: _linked == null ? null : () => _connect(telegram),
        child: Text(l10n.telegramConnect),
      ),
    );
  }
}

class _ConnectDialog extends StatefulWidget {
  const _ConnectDialog({required this.telegram, required this.link});

  final TelegramService telegram;
  final Uri link;

  @override
  State<_ConnectDialog> createState() => _ConnectDialogState();
}

class _ConnectDialogState extends State<_ConnectDialog> {
  final _code = TextEditingController();
  String? _problem;
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _problem = null;
    });
    final (result, left) = await widget.telegram.confirm(_code.text.trim());
    if (!mounted) return;
    if (result == TelegramConfirm.ok) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _busy = false;
      _problem = switch (result) {
        TelegramConfirm.wrong => l10n.telegramWrongCode(left),
        TelegramConfirm.notStarted => l10n.telegramStep1,
        TelegramConfirm.failed => l10n.syncFailed,
        TelegramConfirm.expired || TelegramConfirm.ok => l10n.telegramExpired,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.channelTelegram),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.telegramStep1),
            const SizedBox(height: 14),
            FilledButton.tonalIcon(
              onPressed: () => SiteLinks.open(context, widget.link),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text(l10n.telegramOpenBot),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _code,
              keyboardType: TextInputType.number,
              maxLength: 6,
              onSubmitted: (_) => _confirm(),
              decoration: InputDecoration(labelText: l10n.telegramCode, counterText: ''),
            ),
            if (_problem case final problem?) ...[
              const SizedBox(height: 12),
              Notice(problem, tone: NoticeTone.warning),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(onPressed: _busy ? null : _confirm, child: Text(l10n.telegramConfirm)),
      ],
    );
  }
}
