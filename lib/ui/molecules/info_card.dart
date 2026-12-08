import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/ui/atoms/app_icon.dart';
import 'package:zerotwoone_trade/ui/molecules/surface_card.dart';

/// Grey explainer card: optional title and a short paragraph.
class InfoCard extends StatelessWidget {
  const InfoCard({required this.message, this.title, this.icon, super.key});

  final String message;
  final String? title;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final title = this.title;
    final icon = this.icon;
    return SurfaceCard(
      tone: SurfaceTone.muted,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            AppIcon(
              icon,
              size: AppSpacing.iconSizeSmall,
              color: context.colors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(title, style: text.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                ],
                Text(message, style: text.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
