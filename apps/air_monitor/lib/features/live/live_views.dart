import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_services/air_monitor_services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../ui/format.dart';
import '../../ui/links.dart';
import '../../ui/widgets.dart';
import '../search/fare_card.dart';
import 'consent_screen.dart';

ProviderQuery _question(SearchCriteria criteria, DateCombination dates) =>
    ProviderQuery(criteria: criteria, dates: dates, requestId: 'live');

String liveProblemText(BuildContext context, LiveProblem problem) {
  final l10n = context.l10n;
  return switch (problem) {
    LiveProblem.consentNeeded => l10n.liveConsentBody,
    LiveProblem.paused => l10n.livePaused,
    LiveProblem.dailyLimit => l10n.liveDailyLimit,
    LiveProblem.offline => l10n.liveOffline,
    LiveProblem.unreadable => l10n.liveUnreadable,
    LiveProblem.unsupported => l10n.liveUnsupported,
    LiveProblem.off => l10n.liveOffNotice,
  };
}

/// Why there is no live price and what the user can do about it.
class LiveProblemNotice extends StatelessWidget {
  const LiveProblemNotice({super.key, required this.problem, required this.criteria, required this.onRetry});

  final LiveProblem problem;
  final SearchCriteria criteria;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Notice(
      liveProblemText(context, problem),
      tone: problem == LiveProblem.consentNeeded ? NoticeTone.info : NoticeTone.warning,
      action: switch (problem) {
        LiveProblem.consentNeeded => TextButton(
          onPressed: () async {
            if (await answerGoogleConsent(context, criteria)) onRetry();
          },
          child: Text(l10n.liveConsentAction),
        ),
        LiveProblem.offline || LiveProblem.unreadable => TextButton(onPressed: onRetry, child: Text(l10n.retry)),
        _ => null,
      },
    );
  }
}

/// Prices at this moment for the dates the user chose.
class LiveSection extends StatefulWidget {
  const LiveSection({
    super.key,
    required this.criteria,
    required this.rates,
    required this.directOnly,
    required this.onWatch,
    required this.onAnswer,
  });

  final SearchCriteria criteria;
  final ExchangeRateSnapshot? rates;
  final bool directOnly;
  final ValueChanged<FoundFare> onWatch;

  /// The dates whose cached prices are now superseded; `null` while unknown.
  final ValueChanged<DateCombination?> onAnswer;

  @override
  State<LiveSection> createState() => _LiveSectionState();
}

class _LiveSectionState extends State<LiveSection> {
  static const int _step = 5;

  LiveResult? _result;
  int _asked = 0;
  int _shown = _step;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void didUpdateWidget(LiveSection old) {
    super.didUpdateWidget(old);
    if (!identical(old.criteria, widget.criteria)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    }
  }

  Future<void> _check() async {
    if (!mounted) return;
    final live = context.services.live;
    if (live == null) return;
    final turn = ++_asked;
    setState(() {
      _result = null;
      _shown = _step;
    });
    widget.onAnswer(null);
    final criteria = widget.criteria;
    final dates = DateCombination(criteria.outbound.date, criteria.inbound?.date);
    final result = await live.check(_question(criteria, dates));
    if (!mounted || turn != _asked) return;
    setState(() => _result = result);
    if (result is LiveFound) widget.onAnswer(dates);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final result = _result;
    final criteria = widget.criteria;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.liveNow, style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        ),
        const SizedBox(height: 10),
        ...switch (result) {
          null => [
            const LinearProgressIndicator(),
            const SizedBox(height: 6),
            Text(l10n.liveChecking, style: context.text.bodySmall),
          ],
          LiveFailed(:final problem) => [LiveProblemNotice(problem: problem, criteria: criteria, onRetry: _check)],
          LiveFound(:final fares) => _fares(context, fares),
        },
        const SizedBox(height: 20),
      ],
    );
  }

  List<Widget> _fares(BuildContext context, List<FoundFare> all) {
    final l10n = context.l10n;
    final fares = all.where((f) => !widget.directOnly || f.offer.itinerary.outbound.stops == 0).toList();
    if (fares.isEmpty) return [Notice(l10n.liveNone)];
    return [
      for (final fare in fares.take(_shown)) ...[
        FareCard(fare: fare, rates: widget.rates, onWatch: () => widget.onWatch(fare)),
        const SizedBox(height: 12),
      ],
      if (fares.length > _shown)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => setState(() => _shown = fares.length),
            child: Text(l10n.liveMore(fares.length - _shown)),
          ),
        ),
    ];
  }
}

/// Under a price that somebody found earlier: what this flight costs now.
class LiveCheck extends StatefulWidget {
  const LiveCheck({super.key, required this.fare});

  final FoundFare fare;

  @override
  State<LiveCheck> createState() => _LiveCheckState();
}

class _LiveCheckState extends State<LiveCheck> {
  bool _busy = false;
  LiveResult? _result;

  Future<void> _check() async {
    final live = context.services.live;
    if (live == null || _busy) return;
    setState(() => _busy = true);
    final result = await live.check(_question(widget.fare.query.criteria, widget.fare.query.dates));
    if (!mounted) return;
    setState(() {
      _busy = false;
      _result = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_busy) {
      return Row(
        children: [
          const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)),
          const SizedBox(width: 10),
          Expanded(child: Text(l10n.liveChecking, style: context.text.bodyMedium)),
        ],
      );
    }
    return switch (_result) {
      null => Align(
        alignment: Alignment.centerLeft,
        child: FilledButton.icon(
          onPressed: _check,
          icon: const Icon(Icons.bolt, size: 18),
          label: Text(l10n.liveCheck),
        ),
      ),
      LiveFailed(:final problem) => LiveProblemNotice(
        problem: problem,
        criteria: widget.fare.query.criteria,
        onRetry: _check,
      ),
      LiveFound(:final fares, :final page) => Notice(
        _answer(context, fares),
        action: TextButton(
          onPressed: () => SiteLinks.open(context, page),
          child: Text(l10n.openGoogleFlights),
        ),
      ),
    };
  }

  String _answer(BuildContext context, List<FoundFare> fares) {
    final l10n = context.l10n;
    final formats = Formats(l10n);
    if (fares.isEmpty) return l10n.liveNone;
    final then = widget.fare.offer;
    final same = fares.where((f) => _isSameFlight(f.offer, then)).firstOrNull;
    if (same != null) {
      final now = same.offer.price.total;
      // Google rounds to whole units, so a smaller difference is no change.
      final before = then.price.total;
      final equal =
          now.currency == before.currency &&
          (now.minorUnits - before.minorUnits).abs() < _unit(now.currency) * then.price.passengerCount;
      return equal ? l10n.liveSame(formats.money(now)) : l10n.liveChanged(formats.money(now));
    }
    final best = fares.first.offer;
    final leg = best.itinerary.outbound;
    return l10n.liveOther(
      formats.money(best.price.total),
      AirlineDirectory.nameOf(leg.segments.first.carrier),
      formats.clock(leg.departure.airportLocal),
    );
  }

  static int _unit(Currency currency) => Money.parse('1', currency).minorUnits;

  static bool _isSameFlight(FareOffer now, FareOffer then) {
    final a = now.itinerary.outbound;
    final b = then.itinerary.outbound;
    return a.segments.first.carrier == b.segments.first.carrier &&
        a.origin == b.origin &&
        a.destination == b.destination &&
        a.stops == b.stops &&
        a.departure.airportLocal == b.departure.airportLocal;
  }
}
