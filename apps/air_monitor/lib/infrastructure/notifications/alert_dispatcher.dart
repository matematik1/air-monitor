import 'dart:ui' show Locale;

import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';

import '../../app/app_services.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/format.dart';

final class AlertMessage {
  const AlertMessage({required this.title, required this.body, required this.watchId, required this.key});

  final String title;
  final String body;
  final String watchId;

  /// Stable per alert, for de-duplication on the receiving side.
  final String key;
}

/// Sends one message through one channel. Throws [ChannelFailure].
abstract interface class AlertChannel {
  Future<void> send(AlertMessage message);
}

final class ChannelFailure implements Exception {
  const ChannelFailure(this.code, {this.permanent = false});

  /// Stable code, stored locally; never upstream text.
  final String code;
  final bool permanent;
}

/// Empties the outbox: renders each alert in the profile's language and
/// hands it to its channel, recording the outcome.
final class AlertDispatcher {
  AlertDispatcher(this._services, this._channels);

  final AppServices _services;
  final Map<NotificationChannel, AlertChannel> _channels;
  bool _busy = false;

  Future<int> flush() async {
    if (_busy) return 0;
    _busy = true;
    var sent = 0;
    try {
      for (final delivery in await _services.deliveries.due()) {
        final channel = _channels[delivery.channel];
        final message = await _render(delivery);
        if (channel == null || message == null) {
          await _services.deliveries.markFailed(delivery, 'not_available', permanent: true);
          continue;
        }
        try {
          await channel.send(message);
          await _services.deliveries.markSent(delivery.id);
          sent++;
        } on ChannelFailure catch (e) {
          await _services.deliveries.markFailed(delivery, e.code, permanent: e.permanent);
        } on Object {
          await _services.deliveries.markFailed(delivery, 'channel_error');
        }
      }
    } finally {
      _busy = false;
    }
    return sent;
  }

  Future<AlertMessage?> _render(StoredDelivery delivery) async {
    final observationId = delivery.observationId;
    if (observationId == null) return null;
    final watch = await _services.watches.find(profileId: delivery.profileId, watchId: delivery.watchId);
    final fare = await _services.observations.find(profileId: delivery.profileId, observationId: observationId);
    final profile = await _services.profiles.find(delivery.profileId);
    if (watch == null || fare == null || profile == null) return null;

    final l10n = lookupAppLocalizations(Locale(profile.locale));
    final formats = Formats(l10n);
    final price = await displayPrice(_services, fare.total, watch.criteria.displayCurrency.currency, formats);
    final route = formats.route(_services.airports, watch.criteria);
    final previous = delivery.previousMinor;
    final title = switch (delivery.kind) {
      AlertKind.urgent => l10n.notifyUrgentTitle(price, route),
      AlertKind.priceDrop => l10n.notifyDropTitle(price, route),
      AlertKind.alternativeDate => l10n.notifyAlternativeTitle(price, route),
    };
    final body = [
      if (delivery.kind == AlertKind.priceDrop && previous != null)
        l10n.notifyWas(formats.money(Money.ofMinor(previous, fare.total.currency))),
      l10n.notifyBody(
        formats.dates(fare.dates),
        formats.seen(
          nature: fare.nature,
          observedAt: fare.observedAt,
          uncertainty: fare.ageUncertainty,
          now: _services.clock(),
        ),
      ),
      if (delivery.extraDates > 0) l10n.notifyMore(delivery.extraDates),
    ].join(' ');
    return AlertMessage(title: title, body: body, watchId: watch.id, key: delivery.id);
  }

  /// Source price, with the conversion next to it when currencies differ.
  static Future<String> displayPrice(AppServices services, Money total, Currency display, Formats formats) async {
    if (total.currency == display) return formats.money(total);
    final rates = await services.rates.current();
    final converted = rates?.convert(total, display);
    return converted == null ? formats.money(total) : '${formats.money(total)} (≈ ${formats.money(converted)})';
  }
}
