import 'dart:async';

import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../ui/format.dart';
import '../../ui/widgets.dart';
import '../live/live_views.dart';
import 'watch_detail_screen.dart';
import 'watch_summary.dart';

class WatchesScreen extends StatelessWidget {
  const WatchesScreen({super.key, required this.onSearch});

  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final app = context.app;
    final max = app.services.watches.maxActiveWatches;
    return StreamBuilder<List<StoredWatch>>(
      key: ValueKey(app.profile.id),
      stream: app.services.watches.watchForProfile(app.profile.id),
      builder: (context, snapshot) {
        final watches = snapshot.data;
        if (watches == null) return const Center(child: CircularProgressIndicator());
        if (watches.isEmpty) {
          return EmptyState(
            icon: Icons.notifications_active_outlined,
            title: l10n.watchesEmptyTitle,
            body: l10n.watchesEmptyBody,
            actions: [
              FilledButton.icon(onPressed: onSearch, icon: const Icon(Icons.search), label: Text(l10n.searchAction)),
            ],
          );
        }
        final active = watches.where((w) => w.status == WatchStatus.active).length;
        return PageBody(
          children: [
            PageTitle(l10n.navWatches, trailing: Tag(l10n.watchesLimit(active, max))),
            LiveStatusNotice(
              criteria: watches.first.criteria,
              onRetry: () => unawaited(AppScope.read(context).runMonitor(force: true)),
            ),
            for (final watch in watches) ...[_WatchCard(watch: watch), const SizedBox(height: 12)],
          ],
        );
      },
    );
  }
}

class _WatchCard extends StatelessWidget {
  const _WatchCard({required this.watch});

  final StoredWatch watch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formats = Formats(l10n);
    final services = context.services;
    final now = services.clock();
    final muted = context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant);
    final failed = watch.lastErrorCode != null;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => WatchDetailScreen(watchId: watch.id))),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: StreamBuilder<List<StoredObservation>>(
            stream: services.observations.watchHistory(profileId: watch.profileId, watchId: watch.id),
            builder: (context, snapshot) {
              final summary = WatchSummary.of(
                snapshot.data ?? const [],
                ownDates: WatchSummary.ownDates(watch.criteria),
                now: services.clock(),
              );
              final latest = summary.latest;
              final change = summary.changePercent;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              formats.route(services.airports, watch.criteria),
                              style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${formats.criteriaDates(watch.criteria)} · '
                              '${l10n.passengerCount(watch.criteria.passengers.total)}',
                              style: muted,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (latest != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              formats.money(latest.total),
                              style: context.text.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                            if (change != null && change != 0)
                              Tag(
                                change < 0 ? l10n.dropPercent('${-change}') : l10n.risePercent('$change'),
                                icon: change < 0 ? Icons.trending_down : Icons.trending_up,
                                color: change < 0 ? context.colors.secondary : null,
                              ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (watch.flight case final flight?) FlightTag(flight),
                      if (watch.status != WatchStatus.active) Tag(formats.watchStatus(watch.status)),
                      if (latest == null) Tag(l10n.noPriceYet),
                      Tag(
                        watch.lastSuccessAt == null
                            ? l10n.neverChecked
                            : l10n.lastCheck(formats.ago(watch.lastSuccessAt!, now)),
                        icon: Icons.schedule,
                      ),
                      if (failed)
                        Tag(l10n.lastCheckFailed, icon: Icons.warning_amber_rounded, color: context.colors.tertiary),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
