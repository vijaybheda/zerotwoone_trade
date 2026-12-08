import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/core/theme/app_typography.dart';

/// Small uppercase label above a group (`TOP GAINERS`, `APPEARANCE`).
class SectionLabel extends StatelessWidget {
  const SectionLabel(
    this.label, {
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.lg,
      AppSpacing.lg,
      AppSpacing.sm,
    ),
    super.key,
  });

  final String label;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                label,
                style: AppTypography.eyebrow(context.colors.textSecondary),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
