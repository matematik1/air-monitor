import 'package:material_ui/material_ui.dart';

/// Brand colours taken from the logo (tools/branding/make_logo.py).
abstract final class BrandColors {
  static const sky = Color(0xFF38BDF8);
  static const teal = Color(0xFF2DD4BF);
  static const alert = Color(0xFFFBBF24);
  static const night = Color(0xFF0B1424);
}

/// Dark theme is mandatory and the default; light exists for later settings.
abstract final class AppTheme {
  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: BrandColors.sky,
      brightness: Brightness.dark,
    ).copyWith(
      primary: BrandColors.sky,
      secondary: BrandColors.teal,
      tertiary: BrandColors.alert,
      surface: BrandColors.night,
    );
    return ThemeData(colorScheme: scheme, scaffoldBackgroundColor: BrandColors.night);
  }

  static ThemeData light() => ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: BrandColors.sky),
      );
}
