import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_services/air_monitor_services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../ui/format.dart';
import '../../ui/links.dart';
import '../../ui/widgets.dart';

/// One offer: what it costs, how old the price is, and where to buy.
class FareCard extends StatelessWidget {
  const FareCard({super.key, required this.fare, required this.rates, required this.onWatch});

  final FoundFare fare;
  final ExchangeRateSnapshot? rates;
  final VoidCallback onWatch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formats = Formats(l10n);
    final offer = fare.offer;
    final price = offer.price;
    final criteria = fare.query.criteria;
    final display = criteria.displayCurrency.currency;
    final converted = price.total.currency == display ? null : rates?.convert(price.total, display);
    final out = offer.itinerary.outbound;
    final back = offer.itinerary.inbound;
    final carrier = out.segments.first.carrier;
    final airline = AirlineDirectory.byCode(carrier);
    final now = context.services.clock();
    final old = FreshnessPolicy.forAlert(offer.nature).classify(observedAt: offer.observedAt, now: now) == FreshnessStatus.stale;

    final priceBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          formats.money(converted ?? price.total),
          style: context.text.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (converted != null)
          Text(
            formats.money(price.total),
            style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
          ),
        if (price.passengerCount > 1)
          Text(
            l10n.perPassenger(formats.money(price.averagePerPassenger.amount)),
            style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
          ),
      ],
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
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
                        formats.dates(fare.query.dates),
                        style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _airlines(formats),
                        style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                priceBlock,
              ],
            ),
            const SizedBox(height: 12),
            _LegLine(leg: out, formats: formats, from: criteria.origin, to: criteria.destination),
            if (back != null) ...[
              const SizedBox(height: 6),
              _LegLine(leg: back, formats: formats, from: criteria.destination, to: criteria.origin),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                Tag(
                  formats.seen(
                    nature: offer.nature,
                    observedAt: offer.observedAt,
                    uncertainty: offer.ageUncertainty,
                    now: now,
                  ),
                  icon: Icons.schedule,
                  color: old ? context.colors.tertiary : null,
                ),
                if (offer.isSplitTicket) Tag(l10n.splitTicket, icon: Icons.call_split),
                if (offer.isDemo) Tag('DEMO', color: context.colors.tertiary),
              ],
            ),
            if (offer.isSplitTicket) ...[
              const SizedBox(height: 8),
              Text(
                l10n.splitTicketNote,
                style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
              ),
            ],
            if (price.isGroupEstimate) ...[
              const SizedBox(height: 8),
              Text(
                l10n.groupEstimate(price.passengerCount),
                style: context.text.bodySmall?.copyWith(color: context.colors.tertiary),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => SiteLinks.open(context, offer.seller.uri),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: Text(offer.isDemo ? offer.seller.sellerName : l10n.openAviasales),
                ),
                if (airline != null)
                  OutlinedButton(
                    onPressed: () => SiteLinks.open(context, airline.officialSite),
                    child: Text(l10n.openAirline(airline.name)),
                  ),
                TextButton.icon(
                  onPressed: onWatch,
                  icon: const Icon(Icons.notifications_active_outlined, size: 18),
                  label: Text(l10n.watchAction),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// The airline and, when it is not Aviasales itself, who sells the ticket.
  String _airlines(Formats formats) {
    final itinerary = fare.offer.itinerary;
    final carriers = {itinerary.outbound.segments.first.carrier, ?itinerary.inbound?.segments.first.carrier};
    final airlines = carriers.map(formats.airline).toSet().join(', ');
    final seller = fare.offer.seller.sellerName;
    return [
      airlines,
      if (seller != 'Aviasales' && seller != airlines && !fare.offer.isDemo) formats.l10n.soldBy(seller),
    ].join(' · ');
  }
}

class _LegLine extends StatelessWidget {
  const _LegLine({required this.leg, required this.formats, required this.from, required this.to});

  final Leg leg;
  final Formats formats;
  final PlaceCode from;
  final PlaceCode to;

  @override
  Widget build(BuildContext context) {
    final muted = context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant);
    final airports = context.services.airports;
    String city(PlaceCode place) => Formats.city(airports, place, formats.locale);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 10,
      children: [
        Text(
          leg.timeKnown
              ? '${formats.clock(leg.departure.airportLocal)}  ${leg.origin} → ${leg.destination}'
              : '${city(from)} → ${city(to)}',
          style: context.text.bodyLarge?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
        Text(formats.stops(leg.stops), style: muted),
        if (leg.durationKnown) Text(formats.duration(leg.duration), style: muted),
        if (!leg.timeKnown) Text(formats.l10n.timeOnSite, style: muted),
      ],
    );
  }
}
