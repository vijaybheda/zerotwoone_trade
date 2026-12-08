import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/ui/atoms/app_icon.dart';
import 'package:zerotwoone_trade/ui/molecules/icon_tile.dart';
import 'package:zerotwoone_trade/ui/molecules/section_label.dart';

/// Grouped list section from the reference "in-house tools" screen: an
/// uppercase label above a white rounded card of tiles split by hairlines.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({required this.label, required this.children, super.key});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(label),
        Padding(
          padding: AppSpacing.page,
          child: Material(
            color: colors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.large,
              side: BorderSide(color: colors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      indent:
                          AppSpacing.lg +
                          AppSpacing.iconTileSize +
                          AppSpacing.md,
                    ),
                  children[i],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class SettingsTile extends StatelessWidget {
  const SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.below,
    this.onTap,
    this.destructive = false,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  /// Full-width content under the title row (e.g. a segmented toggle).
  final Widget? below;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    final subtitle = this.subtitle;
    final below = this.below;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: AppSpacing.row,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconTile(icon, color: destructive ? colors.loss : null),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: text.bodyLarge?.copyWith(
                          color: destructive ? colors.loss : null,
                        ),
                      ),
                      if (subtitle != null)
                        Text(subtitle, style: text.bodySmall),
                    ],
                  ),
                ),
                trailing ??
                    (onTap == null
                        ? const SizedBox.shrink()
                        : AppIcon(
                            AppIcons.chevron,
                            size: AppSpacing.iconSizeSmall,
                            color: colors.textTertiary,
                          )),
              ],
            ),
            if (below != null) ...[
              const SizedBox(height: AppSpacing.md),
              below,
            ],
          ],
        ),
      ),
    );
  }
}
