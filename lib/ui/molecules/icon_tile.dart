import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/ui/atoms/app_icon.dart';

/// Gold rounded-square icon tile from the reference settings list.
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {this.color, super.key});

  final IconData icon;

  /// Tile colour; defaults to the gold accent.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? colors.accent,
        borderRadius: AppRadius.medium,
      ),
      child: SizedBox.square(
        dimension: AppSpacing.iconTileSize,
        child: Center(
          child: AppIcon(
            icon,
            color: colors.onAccent,
          ),
        ),
      ),
    );
  }
}
