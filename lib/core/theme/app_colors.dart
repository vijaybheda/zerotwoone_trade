import 'package:material_ui/material_ui.dart';

/// Colour tokens for the 021 visual language: neutral zinc surfaces, a single
/// gold accent, and gain/loss colours reserved for numbers.
///
/// Widgets read colours only through `context.colors`; no hex values live
/// outside this file.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.groupedBackground,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.accent,
    required this.onAccent,
    required this.accentMuted,
    required this.gain,
    required this.loss,
    required this.flashGain,
    required this.flashLoss,
    required this.inverseSurface,
    required this.onInverseSurface,
    required this.onInverseSurfaceMuted,
    required this.live,
    required this.scrim,
  });

  final Color background;
  final Color groupedBackground;
  final Color surface;
  final Color surfaceMuted;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color accent;
  final Color onAccent;
  final Color accentMuted;
  final Color gain;
  final Color loss;
  final Color flashGain;
  final Color flashLoss;
  final Color inverseSurface;
  final Color onInverseSurface;
  final Color onInverseSurfaceMuted;
  final Color live;
  final Color scrim;

  static const AppColors light = AppColors(
    background: Color(0xFFFFFFFF),
    groupedBackground: Color(0xFFF2F2F7),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF4F4F5),
    border: Color(0xFFE4E4E7),
    textPrimary: Color(0xFF09090B),
    textSecondary: Color(0xFF71717B),
    textTertiary: Color(0xFFA1A1AA),
    accent: Color(0xFFA57D2D),
    onAccent: Color(0xFFFFFFFF),
    accentMuted: Color(0x1FA57D2D),
    gain: Color(0xFF00796B),
    loss: Color(0xFFD50013),
    flashGain: Color(0x2600796B),
    flashLoss: Color(0x26D50013),
    inverseSurface: Color(0xFF09090B),
    onInverseSurface: Color(0xFFFAFAFA),
    onInverseSurfaceMuted: Color(0xFFA1A1AA),
    live: Color(0xFF16A34A),
    scrim: Color(0x66000000),
  );

  static const AppColors dark = AppColors(
    background: Color(0xFF09090B),
    groupedBackground: Color(0xFF09090B),
    surface: Color(0xFF18181B),
    surfaceMuted: Color(0xFF27272A),
    border: Color(0xFF27272A),
    textPrimary: Color(0xFFFAFAFA),
    textSecondary: Color(0xFFA1A1AA),
    textTertiary: Color(0xFF71717A),
    accent: Color(0xFFC7A35A),
    onAccent: Color(0xFF09090B),
    accentMuted: Color(0x1FC7A35A),
    gain: Color(0xFF2DD4BF),
    loss: Color(0xFFF87171),
    flashGain: Color(0x332DD4BF),
    flashLoss: Color(0x33F87171),
    inverseSurface: Color(0xFF1F1F23),
    onInverseSurface: Color(0xFFFAFAFA),
    onInverseSurfaceMuted: Color(0xFFA1A1AA),
    live: Color(0xFF22C55E),
    scrim: Color(0x99000000),
  );

  @override
  AppColors copyWith({
    Color? background,
    Color? groupedBackground,
    Color? surface,
    Color? surfaceMuted,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? accent,
    Color? onAccent,
    Color? accentMuted,
    Color? gain,
    Color? loss,
    Color? flashGain,
    Color? flashLoss,
    Color? inverseSurface,
    Color? onInverseSurface,
    Color? onInverseSurfaceMuted,
    Color? live,
    Color? scrim,
  }) {
    return AppColors(
      background: background ?? this.background,
      groupedBackground: groupedBackground ?? this.groupedBackground,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentMuted: accentMuted ?? this.accentMuted,
      gain: gain ?? this.gain,
      loss: loss ?? this.loss,
      flashGain: flashGain ?? this.flashGain,
      flashLoss: flashLoss ?? this.flashLoss,
      inverseSurface: inverseSurface ?? this.inverseSurface,
      onInverseSurface: onInverseSurface ?? this.onInverseSurface,
      onInverseSurfaceMuted:
          onInverseSurfaceMuted ?? this.onInverseSurfaceMuted,
      live: live ?? this.live,
      scrim: scrim ?? this.scrim,
    );
  }

  @override
  AppColors lerp(covariant ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      background: mix(background, other.background),
      groupedBackground: mix(groupedBackground, other.groupedBackground),
      surface: mix(surface, other.surface),
      surfaceMuted: mix(surfaceMuted, other.surfaceMuted),
      border: mix(border, other.border),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      textTertiary: mix(textTertiary, other.textTertiary),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      accentMuted: mix(accentMuted, other.accentMuted),
      gain: mix(gain, other.gain),
      loss: mix(loss, other.loss),
      flashGain: mix(flashGain, other.flashGain),
      flashLoss: mix(flashLoss, other.flashLoss),
      inverseSurface: mix(inverseSurface, other.inverseSurface),
      onInverseSurface: mix(onInverseSurface, other.onInverseSurface),
      onInverseSurfaceMuted: mix(
        onInverseSurfaceMuted,
        other.onInverseSurfaceMuted,
      ),
      live: mix(live, other.live),
      scrim: mix(scrim, other.scrim),
    );
  }

  /// Monogram backgrounds for logo placeholders, picked by symbol hash.
  List<Color> get monogramPalette => [
    accentMuted,
    gain.withValues(alpha: 0.14),
    loss.withValues(alpha: 0.12),
    textSecondary.withValues(alpha: 0.14),
  ];
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
