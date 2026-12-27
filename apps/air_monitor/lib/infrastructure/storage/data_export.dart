import 'dart:convert';
import 'dart:io';

import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:path_provider/path_provider.dart';

import '../../app/app_config.dart';
import '../../app/app_services.dart';

/// Newest prices of one watch that fit into the file.
const int _maxHistory = ObservationRepository.maxHistory;

/// Writes the profile's data as readable JSON (GDPR-style export). Returns
/// the file path.
Future<String> exportProfile(AppServices services, String profileId, {Directory? directory}) async {
  final watches = await services.watches.listForProfile(profileId);
  final histories = {
    for (final w in watches)
      w.id: await services.observations.history(profileId: profileId, watchId: w.id, limit: _maxHistory + 1),
  };
  final data = {
    'app': 'Air Monitor',
    'version': AppConfig.version,
    'exportedAt': services.clock().toUtc().toIso8601String(),
    'watches': [
      for (final w in watches)
        {
          'route': '${w.criteria.origin.code}-${w.criteria.destination.code}',
          'tripType': w.criteria.tripType.name,
          'outbound': w.criteria.outbound.date.toIso(),
          'outboundFlexDays': w.criteria.outbound.flexDays,
          'inbound': w.criteria.inbound?.date.toIso(),
          'adults': w.criteria.passengers.adults,
          'childAges': w.criteria.passengers.childAges,
          'cabin': w.criteria.cabin.name,
          'flight': w.flight?.code,
          'status': w.status.name,
          'maxPrice': w.rule.urgentMaxTotal?.toString(),
          'dropPercent': w.rule.dropThresholdBasisPoints / 100,
          'historyIsComplete': histories[w.id]!.length <= _maxHistory,
          'history': [
            for (final o in histories[w.id]!.take(_maxHistory))
              {
                'seenAt': o.observedAt.toIso8601String(),
                'dates': o.dates.signature,
                'total': o.total.toString(),
                'source': o.providerId,
                'nature': o.nature.name,
                'pinned': o.isPinned,
              },
          ],
        },
    ],
  };
  final dir =
      directory ??
      await getDownloadsDirectory() ??
      (Platform.isAndroid ? await getExternalStorageDirectory() : null) ??
      await getApplicationDocumentsDirectory();
  final stamp = services.clock().toLocal().toIso8601String().substring(0, 19).replaceAll(':', '-').replaceAll('T', '_');
  final base = '${dir.path}${Platform.pathSeparator}air-monitor-$stamp';
  var file = File('$base.json');
  // Never over an earlier export or anything else.
  for (var i = 2; await file.exists(); i++) {
    file = File('$base-$i.json');
  }
  await file.create(exclusive: true);
  await file.writeAsString(const JsonEncoder.withIndent('  ').convert(data), flush: true);
  return file.path;
}
