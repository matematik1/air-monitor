import 'dart:async';

import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_services/air_monitor_services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../ui/format.dart';
import '../../ui/links.dart';
import '../../ui/widgets.dart';
import '../live/live_views.dart';
import 'fare_card.dart';

enum _Sort { price, date }

/// Runs one search and shows results as they arrive.
class ResultsView extends StatefulWidget {
  const ResultsView({super.key, required this.criteria, required this.onWatch});

  final SearchCriteria criteria;
  final void Function(SearchCriteria criteria, FoundFare fare) onWatch;

  @override
  State<ResultsView> createState() => _ResultsViewState();
}

class _ResultsViewState extends State<ResultsView> {
  StreamSubscription<SearchProgress>? _subscription;
  SearchProgress? _progress;
  ExchangeRateSnapshot? _rates;
  Duration? _throttled;
  _Sort _sort = _Sort.price;
  bool _directOnly = false;

  /// Dates that have a live answer; cached prices for them are history.
  DateCombination? _confirmed;

  /// Moves the ages on the cards, so that no price stays "just now".
  late final Timer _clock;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void didUpdateWidget(ResultsView old) {
    super.didUpdateWidget(old);
    if (!identical(old.criteria, widget.criteria)) _start();
  }

  @override
  void dispose() {
    _clock.cancel();
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    if (!mounted) return;
    final services = context.services;
    await _subscription?.cancel();
    final wait = services.throttle.tryAcquire();
    if (!mounted) return;
    setState(() {
      _progress = null;
      _throttled = wait;
    });
    if (wait != null) return;
    unawaited(
      services.rates.current().then((r) {
        if (mounted) setState(() => _rates = r);
      }),
    );
    _subscription = services.search
        .search(widget.criteria, widget.criteria.dateCombinations(today: services.today))
        .listen((p) {
          if (mounted) setState(() => _progress = p);
        });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formats = Formats(l10n);
    final throttled = _throttled;
    if (throttled != null) {
      return Notice(
        l10n.throttled(throttled.inSeconds + 1),
        tone: NoticeTone.warning,
        action: TextButton(onPressed: _start, child: Text(l10n.retry)),
      );
    }
    final progress = _progress;
    if (progress == null) {
      return const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final cabinUnsupported = progress.total == 0 && context.services.registry.providers.isNotEmpty;
    final error = progress.errors.values.firstOrNull;
    final hasLive = context.services.live != null;
    final cached = progress.fares.where((f) => f.offer.isSplitTicket || f.query.dates != _confirmed).toList();
    final fares = cached
        .where(
          (f) =>
              !_directOnly || (f.offer.itinerary.outbound.stops == 0 && (f.offer.itinerary.inbound?.stops ?? 0) == 0),
        )
        .toList();
    if (_sort == _Sort.date) {
      fares.sort(
        (a, b) => a.offer.itinerary.outbound.departure.airportLocal.compareTo(
          b.offer.itinerary.outbound.departure.airportLocal,
        ),
      );
    }
    final now = context.services.clock();
    final older = fares.where((f) => FareCard.isOld(f.offer, now)).toList();
    final fresh = fares.where((f) => !FareCard.isOld(f.offer, now)).toList();
    final done = progress.isDone;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          formats.route(context.services.airports, widget.criteria),
          style: context.text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          '${formats.criteriaDates(widget.criteria)} · ${l10n.passengerCount(widget.criteria.passengers.total)}',
          style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
        ),
        const SizedBox(height: 14),
        if (hasLive || cached.isNotEmpty) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: FilterChip(
              label: Text(l10n.directOnly),
              selected: _directOnly,
              onSelected: (v) => setState(() => _directOnly = v),
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (hasLive) ...[
          LiveSection(
            criteria: widget.criteria,
            rates: _rates,
            directOnly: _directOnly,
            onWatch: (fare) => widget.onWatch(widget.criteria, fare),
            onShowAll: () => setState(() => _directOnly = false),
            onAnswer: (dates) {
              if (mounted) setState(() => _confirmed = dates);
            },
          ),
          if (cached.isNotEmpty) ...[
            Semantics(
              header: true,
              child: Text(l10n.foundEarlier, style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 10),
          ],
        ],
        if (!done) ...[
          LinearProgressIndicator(value: progress.total == 0 ? null : progress.completed / progress.total),
          const SizedBox(height: 6),
          Text(l10n.searchProgress(progress.completed, progress.total), style: context.text.bodySmall),
          const SizedBox(height: 12),
        ],
        if (done && progress.total == 0 && !hasLive)
          Notice(cabinUnsupported ? l10n.errorCabin : l10n.errorSourceOff, tone: NoticeTone.warning)
        else if (done && error != null)
          Notice(
            formats.providerError(error.code),
            tone: NoticeTone.warning,
            action: TextButton(onPressed: _start, child: Text(l10n.retry)),
          ),
        if (cached.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(l10n.resultsCount(fares.length), style: context.text.labelLarge),
              const SizedBox(width: 4),
              ChoiceChip(
                label: Text(l10n.sortPrice),
                selected: _sort == _Sort.price,
                onSelected: (_) => setState(() => _sort = _Sort.price),
              ),
              ChoiceChip(
                label: Text(l10n.sortDate),
                selected: _sort == _Sort.date,
                onSelected: (_) => setState(() => _sort = _Sort.date),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(l10n.priceDisclaimer, style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant)),
          const SizedBox(height: 12),
          for (final fare in fresh.take(60)) ...[
            FareCard(fare: fare, rates: _rates, onWatch: () => widget.onWatch(widget.criteria, fare)),
            const SizedBox(height: 12),
          ],
          // An old low price must not outrank a fresh one.
          if (older.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(l10n.olderPrices, style: context.text.titleSmall?.copyWith(color: context.colors.tertiary)),
            const SizedBox(height: 10),
            for (final fare in older.take(60)) ...[
              FareCard(fare: fare, rates: _rates, onWatch: () => widget.onWatch(widget.criteria, fare)),
              const SizedBox(height: 12),
            ],
          ],
        ] else if (done && hasLive)
          // The live part above says what there is and why.
          Wrap(spacing: 10, runSpacing: 10, children: _manualLinks(context))
        else if (done)
          EmptyState(
            icon: Icons.travel_explore,
            title: l10n.noResultsTitle,
            body: l10n.noResultsBody,
            actions: _manualLinks(context),
          ),
      ],
    );
  }

  List<Widget> _manualLinks(BuildContext context) {
    final c = widget.criteria;
    final dates = DateCombination(c.outbound.date, c.inbound?.date);
    return [
      OutlinedButton(
        onPressed: () => SiteLinks.open(context, ManualSearchLinks.aviasales(c, dates)),
        child: Text(context.l10n.openAviasales),
      ),
      OutlinedButton(
        onPressed: () =>
            SiteLinks.open(context, ManualSearchLinks.googleFlights(c, dates, language: context.app.profile.locale)),
        child: Text(context.l10n.openGoogleFlights),
      ),
    ];
  }
}
