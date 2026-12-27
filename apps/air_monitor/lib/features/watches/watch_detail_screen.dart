import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:air_monitor_services/air_monitor_services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../ui/format.dart';
import '../../ui/links.dart';
import '../../ui/widgets.dart';
import '../live/live_views.dart';
import 'manual_price_dialog.dart';
import 'price_chart.dart';
import 'rule_editor.dart';
import 'watch_summary.dart';

class WatchDetailScreen extends StatefulWidget {
  const WatchDetailScreen({super.key, required this.watchId, this.checkOnOpen = false});

  final String watchId;
  final bool checkOnOpen;

  @override
  State<WatchDetailScreen> createState() => _WatchDetailScreenState();
}

class _WatchDetailScreenState extends State<WatchDetailScreen> {
  bool _checking = false;
  LiveProblem? _liveProblem;

  @override
  void initState() {
    super.initState();
    if (widget.checkOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final services = mounted ? context.services : null;
        if (services != null && (services.live != null || services.registry.providers.isNotEmpty)) _check(silent: true);
      });
    }
  }

  void _say(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _check({bool silent = false, bool retry = false}) async {
    if (_checking) return;
    final l10n = context.l10n;
    setState(() => _checking = true);
    final (result, refusal) = await AppScope.read(context).checkNow(widget.watchId, retry: retry);
    if (!mounted) return;
    setState(() {
      _checking = false;
      if (result != null) _liveProblem = result.liveProblem == LiveProblem.off ? null : result.liveProblem;
    });
    if (silent) return;
    _say(switch ((result, refusal)) {
      (_, CheckRefusal.tooSoon) => l10n.checkTooSoon,
      (_, CheckRefusal.noProvider) => l10n.errorSourceOff,
      (WatchCheckResult(:final error?), _) => Formats(l10n).providerError(error),
      (WatchCheckResult(flightMissing: true), _) => l10n.flightMissing,
      (WatchCheckResult(recorded: 0), _) => l10n.checkNoData,
      (WatchCheckResult(isLive: true), _) => l10n.checkDoneLive,
      _ => l10n.checkDone,
    });
  }

  Future<void> _addManual(StoredWatch watch) async {
    final fare = await askManualPrice(context, watch);
    if (fare == null || !mounted) return;
    final app = AppScope.read(context);
    await app.services.monitor.addManualPrice(watch: watch, fare: fare);
    await app.deliver();
    if (mounted) _say(context.l10n.manualAdded);
  }

  Future<void> _toggle(StoredWatch watch) async {
    final next = watch.status == WatchStatus.active ? WatchStatus.paused : WatchStatus.active;
    final ok = await context.services.watches.setStatus(profileId: watch.profileId, watchId: watch.id, status: next);
    if (!ok && mounted) _say(context.l10n.watchLimitReached);
  }

  Future<void> _delete(StoredWatch watch) async {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final services = context.services;
    final ok = await confirm(
      context,
      title: l10n.deleteWatch,
      body: l10n.deleteWatchConfirm,
      action: l10n.delete,
      destructive: true,
    );
    if (!ok) return;
    await services.watches.delete(profileId: watch.profileId, watchId: watch.id);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formats = Formats(l10n);
    final app = context.app;
    final services = app.services;
    return StreamBuilder<List<StoredWatch>>(
      stream: services.watches.watchForProfile(app.profile.id),
      builder: (context, snapshot) {
        final watch = snapshot.data?.where((w) => w.id == widget.watchId).firstOrNull;
        if (watch == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final expired = watch.status == WatchStatus.expired;
        final dates = DateCombination(watch.criteria.outbound.date, watch.criteria.inbound?.date);
        return Scaffold(
          appBar: AppBar(
            title: Text(formats.route(services.airports, watch.criteria)),
            actions: [
              if (!expired)
                IconButton(
                  onPressed: () => _toggle(watch),
                  icon: Icon(watch.status == WatchStatus.active ? Icons.pause : Icons.play_arrow),
                  tooltip: watch.status == WatchStatus.active ? l10n.pause : l10n.resume,
                ),
              IconButton(
                onPressed: () => _delete(watch),
                icon: const Icon(Icons.delete_outline),
                tooltip: l10n.deleteWatch,
              ),
              const SizedBox(width: 8),
            ],
          ),
          extendBodyBehindAppBar: true,
          body: SkyBackdrop(
            child: SafeArea(
              child: StreamBuilder<List<StoredObservation>>(
                stream: services.observations.watchHistory(profileId: watch.profileId, watchId: watch.id),
                builder: (context, history) {
                  final all = history.data ?? const <StoredObservation>[];
                  final summary = WatchSummary.of(
                    all,
                    ownDates: WatchSummary.ownDates(watch.criteria),
                    now: services.clock(),
                  );
                  final max = watch.rule.urgentMaxTotal;
                  final sameCurrency = summary.latest != null && max?.currency == summary.latest!.total.currency;
                  return PageBody(
                    children: [
                      Text(
                        '${formats.criteriaDates(watch.criteria)} · '
                        '${l10n.passengerCount(watch.criteria.passengers.total)} · ${formats.cabin(watch.criteria.cabin)}',
                        style: context.text.bodyLarge?.copyWith(color: context.colors.onSurfaceVariant),
                      ),
                      if (watch.flight case final flight?) ...[
                        const SizedBox(height: 8),
                        Align(alignment: Alignment.centerLeft, child: FlightTag(flight)),
                      ],
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (!expired)
                            FilledButton.icon(
                              key: const Key('check-now'),
                              onPressed: _checking ? null : _check,
                              icon: _checking
                                  ? const SizedBox.square(
                                      dimension: 18,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Icon(Icons.refresh),
                              label: Text(_checking ? l10n.checking : l10n.checkNow),
                            ),
                          if (!expired)
                            OutlinedButton.icon(
                              key: const Key('manual-price'),
                              onPressed: () => _addManual(watch),
                              icon: const Icon(Icons.edit_outlined),
                              label: Text(l10n.addManualPrice),
                            ),
                          OutlinedButton.icon(
                            onPressed: () =>
                                SiteLinks.open(context, ManualSearchLinks.aviasales(watch.criteria, dates)),
                            icon: const Icon(Icons.open_in_new, size: 18),
                            label: const Text('Aviasales'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => SiteLinks.open(
                              context,
                              ManualSearchLinks.googleFlights(watch.criteria, dates, language: app.profile.locale),
                            ),
                            icon: const Icon(Icons.open_in_new, size: 18),
                            label: const Text('Google Flights'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (_liveProblem == null)
                        LiveStatusNotice(criteria: watch.criteria, onRetry: () => _check(retry: true)),
                      if (_liveProblem case final problem?) ...[
                        LiveProblemNotice(
                          problem: problem,
                          criteria: watch.criteria,
                          onRetry: () => _check(retry: true),
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (watch.lastErrorCode case final code?) ...[
                        Notice(
                          formats.providerError(
                            ProviderErrorCode.values.asNameMap()[code] ?? ProviderErrorCode.internal,
                          ),
                          tone: NoticeTone.warning,
                        ),
                        const SizedBox(height: 16),
                      ],
                      SectionCard(
                        title: l10n.priceHistory,
                        children: [
                          if (summary.latest case final latest?) ...[
                            Wrap(
                              spacing: 28,
                              runSpacing: 10,
                              children: [
                                _Figure(
                                  label: l10n.latest,
                                  value: formats.money(latest.total),
                                  note: formats.seen(
                                    nature: latest.nature,
                                    observedAt: latest.observedAt,
                                    uncertainty: latest.ageUncertainty,
                                    now: services.clock(),
                                  ),
                                ),
                                if (summary.lowest case final lowest?)
                                  _Figure(
                                    label: l10n.lowest,
                                    value: formats.money(lowest.total),
                                    note: formats.day(TravelDate.fromDateTime(lowest.observedAt.toLocal())),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            PriceChart(points: summary.points, limit: sameCurrency ? max : null),
                            if (latest.isGroupEstimate)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  l10n.groupEstimate(latest.passengerCount),
                                  style: context.text.bodySmall?.copyWith(color: context.colors.tertiary),
                                ),
                              ),
                          ] else
                            Text(
                              l10n.historyEmpty,
                              style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
                            ),
                        ],
                      ),
                      RuleEditor(key: ValueKey(watch.id), watch: watch),
                      if (all.isNotEmpty)
                        SectionCard(
                          children: [
                            Text(
                              l10n.historyKept,
                              style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
                            ),
                            const SizedBox(height: 6),
                            for (final o in all.take(80)) _HistoryRow(observation: o, onMessage: _say),
                          ],
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, required this.note});

  final String label;
  final String value;
  final String note;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: context.text.labelMedium?.copyWith(color: context.colors.onSurfaceVariant)),
      Text(value, style: context.text.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
      Text(note, style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant)),
    ],
  );
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.observation, required this.onMessage});

  final StoredObservation observation;
  final ValueChanged<String> onMessage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formats = Formats(l10n);
    final o = observation;
    final app = context.app;
    final stops = o.outboundStops + (o.inboundStops ?? 0);
    final detail = [
      formats.seen(
        nature: o.nature,
        observedAt: o.observedAt,
        uncertainty: o.ageUncertainty,
        now: app.services.clock(),
      ),
      if (o.nature == PriceNature.userReported)
        o.sellerName
      else ...[
        o.carriers.map(AirlineDirectory.nameOf).toSet().join(', '),
        // The way back of a live round trip is not chosen yet.
        if (o.inboundStops == null || o.nature != PriceNature.liveQuote) formats.stops(stops),
      ],
    ].join(' · ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text('${formats.money(o.total)}   ${formats.dates(o.dates)}'),
      subtitle: Text(detail),
      onTap: o.nature == PriceNature.userReported ? null : () => SiteLinks.open(context, o.sellerUrl),
      trailing: IconButton(
        icon: Icon(o.isPinned ? Icons.push_pin : Icons.push_pin_outlined),
        color: o.isPinned ? context.colors.tertiary : null,
        tooltip: o.isPinned ? l10n.unpin : l10n.pin,
        onPressed: () async {
          final observations = app.services.observations;
          if (o.isPinned) {
            await observations.unpin(profileId: app.profile.id, observationId: o.id);
          } else if (await observations.pin(profileId: app.profile.id, observationId: o.id) ==
              PinOutcome.limitReached) {
            onMessage(l10n.pinLimit);
          }
        },
      ),
    );
  }
}
