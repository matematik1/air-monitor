import 'package:material_ui/material_ui.dart';

/// Sky palette: blues from night to midday, one warm accent (the sun) for
/// alerts. No purple and no glow effects.
abstract final class BrandColors {
  static const sky = Color(0xFF5CC3F7);
  static const horizon = Color(0xFFA9DEFA);
  static const sun = Color(0xFFFFC857);
  static const night = Color(0xFF0A1A2C);
  static const day = Color(0xFFF3F9FE);

  /// Evening sky behind page headers.
  static const nightSky = [Color(0xFF14456E), Color(0xFF0E2B47), night];
  static const daySky = [Color(0xFFB9E3FB), Color(0xFFDDF1FD), day];
}

/// Dark by default (required), light follows the same shapes.
abstract final class AppTheme {
  static ThemeData dark() => _build(
    ColorScheme.fromSeed(seedColor: BrandColors.sky, brightness: Brightness.dark).copyWith(
      primary: BrandColors.sky,
      onPrimary: const Color(0xFF05263A),
      primaryContainer: const Color(0xFF16405F),
      onPrimaryContainer: const Color(0xFFD6EFFD),
      secondary: BrandColors.horizon,
      onSecondary: const Color(0xFF0A2B40),
      secondaryContainer: const Color(0xFF1B3F5A),
      onSecondaryContainer: const Color(0xFFD9F0FC),
      tertiary: BrandColors.sun,
      onTertiary: const Color(0xFF33240A),
      tertiaryContainer: const Color(0xFF43351A),
      onTertiaryContainer: const Color(0xFFFFE9BC),
      surface: BrandColors.night,
      surfaceTint: Colors.transparent,
      onSurface: const Color(0xFFEAF3FA),
      onSurfaceVariant: const Color(0xFFA9BED0),
      surfaceContainerLowest: const Color(0xFF081524),
      surfaceContainerLow: const Color(0xFF10253A),
      surfaceContainer: const Color(0xFF142C44),
      surfaceContainerHigh: const Color(0xFF1A3651),
      surfaceContainerHighest: const Color(0xFF22425F),
      outline: const Color(0xFF557189),
      outlineVariant: const Color(0xFF24425C),
    ),
  );

  static ThemeData light() => _build(
    ColorScheme.fromSeed(seedColor: const Color(0xFF0B76B8)).copyWith(
      primary: const Color(0xFF0B6FAE),
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFCFEAFB),
      onPrimaryContainer: const Color(0xFF062C45),
      secondary: const Color(0xFF2B6C93),
      secondaryContainer: const Color(0xFFD7ECF8),
      onSecondaryContainer: const Color(0xFF0A2B40),
      tertiary: const Color(0xFF8A5A00),
      tertiaryContainer: const Color(0xFFFFE6B3),
      onTertiaryContainer: const Color(0xFF3B2700),
      surface: BrandColors.day,
      surfaceTint: Colors.transparent,
      onSurface: const Color(0xFF0E2436),
      onSurfaceVariant: const Color(0xFF46627A),
      surfaceContainerLowest: const Color(0xFFE6F3FC),
      surfaceContainerLow: Colors.white,
      surfaceContainer: const Color(0xFFECF5FC),
      surfaceContainerHigh: const Color(0xFFE1EFF9),
      surfaceContainerHighest: const Color(0xFFD5E8F5),
      outline: const Color(0xFF7C98AD),
      outlineVariant: const Color(0xFFCADFEE),
    ),
  );

  static ThemeData _build(ColorScheme scheme) {
    final radius = BorderRadius.circular(14);
    final label = ThemeData(colorScheme: scheme).textTheme.labelLarge!
        .copyWith(fontWeight: FontWeight.w600, fontSize: 15);
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      visualDensity: VisualDensity.standard,
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scheme.surfaceContainer,
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 50),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: label,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 46),
          shape: RoundedRectangleBorder(borderRadius: radius),
          side: BorderSide(color: scheme.outline),
        ),
      ),
      chipTheme: ChipThemeData(
        showCheckmark: false,
        selectedColor: scheme.primaryContainer,
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent, elevation: 0, scrolledUnderElevation: 0),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      navigationBarTheme: NavigationBarThemeData(backgroundColor: scheme.surfaceContainerLow),
    );
  }
}
