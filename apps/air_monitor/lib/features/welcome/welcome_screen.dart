import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../infrastructure/storage/local_storage.dart';
import '../../l10n/app_localizations.dart';

/// `/welcome` (PLAN 6.2): explains real-price policy, freshness and the
/// honest state of price sources and local storage.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.registry, this.storage});

  final ProviderRegistry registry;
  final LocalStorageState? storage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final liveCount = registry.providers.where((p) => !p.descriptor.isDemo).length;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (registry.allowDemo) _DemoBanner(text: l10n.demoBanner),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Image.asset(
                            'assets/branding/logo_512.png',
                            width: 112,
                            height: 112,
                            semanticLabel: l10n.appTitle,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(l10n.appTitle, style: theme.textTheme.headlineMedium),
                            const SizedBox(width: 12),
                            Chip(label: Text(l10n.betaLabel)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.welcomeTagline,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 24),
                        _InfoTile(icon: Icons.verified_outlined, text: l10n.welcomeRealPricesOnly),
                        _InfoTile(icon: Icons.schedule, text: l10n.freshnessExplainer),
                        _InfoTile(icon: Icons.open_in_new, text: l10n.welcomeNoBooking),
                        const SizedBox(height: 16),
                        _SourcesCard(
                          title: l10n.sourcesTitle,
                          message: liveCount == 0 ? l10n.sourcesNoneLive : l10n.sourcesLiveCount(liveCount),
                          available: liveCount > 0,
                        ),
                        if (storage case StorageUnavailable(:final problem)) ...[
                          const SizedBox(height: 12),
                          _SourcesCard(
                            title: l10n.storageTitle,
                            message: switch (problem) {
                              StorageProblem.keyMissing => l10n.storageKeyMissing,
                              StorageProblem.cannotOpen => l10n.storageCannotOpen,
                              StorageProblem.unavailable => l10n.storageUnavailable,
                            },
                            available: false,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DemoBanner extends StatelessWidget {
  const _DemoBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        color: scheme.tertiary,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(color: scheme.onTertiary, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Theme.of(context).colorScheme.secondary),
      title: Text(text),
    );
  }
}

class _SourcesCard extends StatelessWidget {
  const _SourcesCard({required this.title, required this.message, required this.available});

  final String title;
  final String message;
  final bool available;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              available ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
              color: available ? scheme.secondary : scheme.tertiary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(message),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
