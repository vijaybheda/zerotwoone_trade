import 'package:material_ui/material_ui.dart';

/// Two families, each with one job:
///
/// * `AppSans` (Manrope) for every word in the UI.
/// * `TickerMono` (DejaVu Sans Mono) for live numbers only. Fixed-width digits
///   keep a ticking price the same width, so rows never jitter or relayout.
abstract final class AppTypography {
  static const String sans = 'AppSans';
  static const String mono = 'TickerMono';

  static TextTheme textTheme(Color primary, Color secondary) {
    TextStyle style(double size, FontWeight weight, Color color, double h) =>
        TextStyle(
          fontFamily: sans,
          fontSize: size,
          fontWeight: weight,
          color: color,
          height: h,
          letterSpacing: 0,
        );
    return TextTheme(
      displaySmall: style(32, FontWeight.w700, primary, 1.15),
      headlineMedium: style(26, FontWeight.w700, primary, 1.2),
      headlineSmall: style(22, FontWeight.w700, primary, 1.25),
      titleLarge: style(18, FontWeight.w600, primary, 1.3),
      titleMedium: style(16, FontWeight.w600, primary, 1.35),
      titleSmall: style(14, FontWeight.w600, primary, 1.35),
      bodyLarge: style(16, FontWeight.w400, primary, 1.45),
      bodyMedium: style(14, FontWeight.w400, primary, 1.45),
      bodySmall: style(12, FontWeight.w400, secondary, 1.4),
      labelLarge: style(14, FontWeight.w600, primary, 1.2),
      labelMedium: style(12, FontWeight.w500, secondary, 1.2),
      labelSmall: style(11, FontWeight.w500, secondary, 1.2),
    );
  }

  /// Uppercase eyebrow / section label (`MARKETS NOW`, `TRADING`).
  static TextStyle eyebrow(Color color) => TextStyle(
    fontFamily: sans,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.1,
    color: color,
    height: 1.2,
  );

  /// Live numeric text: prices, quantities, P&L.
  static TextStyle ticker({
    required double size,
    required Color color,
    FontWeight weight = FontWeight.w400,
  }) => TextStyle(
    fontFamily: mono,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: 1.2,
    letterSpacing: -0.2,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
