import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:air_monitor_services/air_monitor_services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../ui/format.dart';
import '../../ui/money_input.dart';

/// Builds an observation from a price the user saw on a seller's site.
FoundFare manualFare({
  required StoredWatch watch,
  required DateCombination dates,
  required Money total,
  required String seller,
  required DateTime now,
}) {
  final criteria = watch.criteria;
  Leg leg(String from, String to, TravelDate day) {
    // Only the date is known; noon is a neutral placeholder never shown.
    final at = DateTime.utc(day.year, day.month, day.day, 12);
    return Leg.summary(
      Segment(
        carrier: 'YY', // IATA pseudo-code for "any airline"
        flightNumber: null,
        from: from,
        to: to,
        departure: ScheduledTime(utc: at, utcOffsetMinutes: 0),
        arrival: ScheduledTime(utc: at.add(const Duration(minutes: 1)), utcOffsetMinutes: 0),
      ),
      stops: 0,
      durationKnown: false,
    );
  }

  final back = dates.inbound;
  return FoundFare(
    ProviderQuery(criteria: criteria, dates: dates, requestId: 'manual'),
    FareOffer(
      providerId: 'manual',
      dataKind: ProviderDataKind.manual,
      nature: PriceNature.userReported,
      granularity: PriceGranularity.cheapestForDates,
      itinerary: Itinerary(
        outbound: leg(criteria.origin.code, criteria.destination.code, dates.outbound),
        inbound: back == null ? null : leg(criteria.destination.code, criteria.origin.code, back),
      ),
      price: FarePrice(total: total, passengerCount: criteria.passengers.total),
      conditions: FareConditions(cabin: criteria.cabin),
      seller: SellerLink.parse(
        ManualSearchLinks.googleFlights(criteria, dates).toString(),
        sellerName: seller,
        allowedHosts: ManualSearchLinks.hosts,
      ),
      observedAt: now,
    ),
  );
}

Future<FoundFare?> askManualPrice(BuildContext context, StoredWatch watch) => showDialog<FoundFare>(
  context: context,
  builder: (context) => _ManualPriceDialog(watch: watch),
);

class _ManualPriceDialog extends StatefulWidget {
  const _ManualPriceDialog({required this.watch});

  final StoredWatch watch;

  @override
  State<_ManualPriceDialog> createState() => _ManualPriceDialogState();
}

class _ManualPriceDialogState extends State<_ManualPriceDialog> {
  final _amount = TextEditingController();
  final _seller = TextEditingController();
  late Currency _currency = widget.watch.criteria.displayCurrency.currency;
  late final List<DateCombination> _dates = widget.watch.criteria.dateCombinations(today: context.services.today);
  late DateCombination? _chosen =
      _dates
          .where(
            (d) =>
                d.outbound == widget.watch.criteria.outbound.date && d.inbound == widget.watch.criteria.inbound?.date,
          )
          .firstOrNull ??
      _dates.firstOrNull;
  bool _invalid = false;

  @override
  void dispose() {
    _amount.dispose();
    _seller.dispose();
    super.dispose();
  }

  void _save() {
    final total = parseTypedAmount(_amount.text, _currency);
    final dates = _chosen;
    if (total == null || dates == null) {
      setState(() => _invalid = true);
      return;
    }
    final seller = _seller.text.trim();
    Navigator.pop(
      context,
      manualFare(
        watch: widget.watch,
        dates: dates,
        total: total,
        seller: seller.isEmpty ? '—' : seller.characters.take(80).toString(),
        now: context.services.clock(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formats = Formats(l10n);
    return AlertDialog(
      title: Text(l10n.manualPriceTitle),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('manual-amount'),
                      controller: _amount,
                      autofocus: true,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setState(() => _invalid = false),
                      decoration: InputDecoration(
                        labelText: l10n.manualPriceTitle.replaceAll('?', ''),
                        helperText: l10n.manualPriceHint,
                        helperMaxLines: 2,
                        errorText: _invalid ? l10n.maxPriceInvalid : null,
                        errorMaxLines: 2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 116,
                    child: DropdownButtonFormField<Currency>(
                      initialValue: _currency,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: l10n.currency),
                      items: [
                        for (final c in DisplayCurrency.values)
                          DropdownMenuItem(value: c.currency, child: Text(c.currency.code)),
                      ],
                      onChanged: (c) => setState(() => _currency = c ?? _currency),
                    ),
                  ),
                ],
              ),
              if (_dates.length > 1) ...[
                const SizedBox(height: 14),
                DropdownButtonFormField<DateCombination>(
                  initialValue: _chosen,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.manualDates),
                  items: [for (final d in _dates) DropdownMenuItem(value: d, child: Text(formats.dates(d)))],
                  onChanged: (d) => setState(() => _chosen = d),
                ),
              ],
              const SizedBox(height: 14),
              TextField(
                controller: _seller,
                maxLength: 80,
                decoration: InputDecoration(labelText: l10n.manualSeller, counterText: ''),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }
}
