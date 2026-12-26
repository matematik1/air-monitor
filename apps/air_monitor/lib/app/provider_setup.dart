import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_core/demo.dart';

/// Builds the provider registry for this build.
///
/// No live provider is registered yet: PLAN 0.2 (verified, permitted
/// source) is still open, so the UI must say live search is unavailable.
ProviderRegistry buildProviderRegistry({
  required bool allowDemo,
  DateTime Function()? clock,
}) {
  final now = clock ?? DateTime.now;
  return ProviderRegistry(
    [
      if (allowDemo) FakeProvider(clock: () => now().toUtc()),
    ],
    allowDemo: allowDemo,
  );
}
