import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../ui/format.dart';
import '../../ui/widgets.dart';
import '../watches/watch_detail_screen.dart';

/// Alerts that fired, newest first; one row per alert, not per channel.
class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final app = context.app;
    return StreamBuilder<List<StoredDelivery>>(
      key: ValueKey(app.profile.id),
      stream: app.services.deliveries.watchForProfile(app.profile.id),
      builder: (context, snapshot) {
        final rows = snapshot.data;
        if (rows == null) return const Center(child: CircularProgressIndicator());
        if (rows.isEmpty) {
          return EmptyState(
            icon: Icons.mark_email_unread_outlined,
            title: l10n.alertsEmptyTitle,
            body: l10n.alertsEmptyBody,
          );
        }
        final grouped = <(String?, AlertKind), List<StoredDelivery>>{};
        for (final d in rows) {
          (grouped[(d.observationId ?? d.id, d.kind)] ??= []).add(d);
        }
        return PageBody(
          children: [
            PageTitle(l10n.navAlerts),
            for (final group in grouped.values) ...[_AlertCard(deliveries: group), const SizedBox(height: 10)],
          ],
        );
      },
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.deliveries});

  final List<StoredDelivery> deliveries;

  Future<(StoredWatch?, StoredObservation?)> _load(BuildContext context) async {
    final d = deliveries.first;
    final services = context.services;
    final id = d.observationId;
    return (
      await services.watches.find(profileId: d.profileId, watchId: d.watchId),
      id == null ? null : await services.observations.find(profileId: d.profileId, observationId: id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formats = Formats(l10n);
    final d = deliveries.first;
    final color = d.kind == AlertKind.priceDrop ? context.colors.secondary : context.colors.tertiary;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => WatchDetailScreen(watchId: d.watchId))),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FutureBuilder<(StoredWatch?, StoredObservation?)>(
            future: _load(context),
            builder: (context, snapshot) {
              final (watch, fare) = snapshot.data ?? (null, null);
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(d.kind == AlertKind.priceDrop ? Icons.trending_down : Icons.notifications_active, color: color),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          formats.alertKind(d.kind),
                          style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        if (watch != null)
                          Text(
                            '${formats.route(context.services.airports, watch.criteria)}'
                            '${fare == null ? '' : ', ${formats.dates(fare.dates)}'}',
                          ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            Tag(formats.ago(d.createdAt, context.services.clock()), icon: Icons.schedule),
                            for (final delivery in deliveries)
                              Tag('${_channel(context, delivery.channel)}: ${_status(context, delivery.status)}'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (fare != null)
                    Text(
                      formats.money(fare.total),
                      style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  static String _channel(BuildContext context, NotificationChannel channel) => switch (channel) {
    NotificationChannel.system => context.l10n.channelSystem,
    NotificationChannel.telegram => context.l10n.channelTelegram,
    NotificationChannel.email => context.l10n.channelEmail,
  };

  static String _status(BuildContext context, DeliveryStatus status) => switch (status) {
    DeliveryStatus.sent => context.l10n.deliverySent,
    DeliveryStatus.pending || DeliveryStatus.failed => context.l10n.deliveryPending,
    DeliveryStatus.abandoned => context.l10n.deliveryFailed,
  };
}
