import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

enum SurfaceTone { plain, muted, inverse }

/// 16 px rounded card with a hairline border: the only card chrome in the
/// app. `muted` is the grey info card; `inverse` the black mover card.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    required this.child,
    this.tone = SurfaceTone.plain,
    this.padding = AppSpacing.card,
    this.onTap,
    this.semanticLabel,
    super.key,
  });

  final Widget child;
  final SurfaceTone tone;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (background, border) = switch (tone) {
      SurfaceTone.plain => (colors.surface, colors.border),
      SurfaceTone.muted => (colors.surfaceMuted, colors.border),
      SurfaceTone.inverse => (
        colors.inverseSurface,
        isDark ? colors.accent.withValues(alpha: 0.35) : colors.inverseSurface,
      ),
    };
    final body = Padding(padding: padding, child: child);
    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      container: true,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.large,
          side: BorderSide(color: border),
        ),
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? body : InkWell(onTap: onTap, child: body),
      ),
    );
  }
}
