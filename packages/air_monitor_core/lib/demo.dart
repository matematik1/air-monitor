/// DEV/DEMO ONLY: synthetic flight data.
///
/// Kept out of `air_monitor_core.dart` on purpose so production code has to
/// import it explicitly, and `ProviderRegistry(allowDemo: false)` still
/// refuses it at runtime.
library;

export 'src/provider/demo/fake_provider.dart';
