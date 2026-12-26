import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../ui/widgets.dart';

/// First run: what the app does and what the prices mean (PLAN 6.2).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SkyBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Image.asset(
                        'assets/branding/logo_512.png',
                        width: 104,
                        height: 104,
                        semanticLabel: l10n.appTitle,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      l10n.welcomeTitle,
                      textAlign: TextAlign.center,
                      style: context.text.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.welcomeTagline,
                      textAlign: TextAlign.center,
                      style: context.text.titleMedium?.copyWith(color: context.colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 28),
                    _Point(icon: Icons.schedule, text: l10n.welcomePoint1),
                    _Point(icon: Icons.open_in_new, text: l10n.welcomePoint2),
                    _Point(icon: Icons.lock_outline, text: l10n.welcomePoint3),
                    const SizedBox(height: 24),
                    FilledButton(onPressed: onStart, child: Text(l10n.welcomeStart)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: context.colors.secondary),
        const SizedBox(width: 14),
        Expanded(child: Text(text, style: context.text.bodyLarge)),
      ],
    ),
  );
}
