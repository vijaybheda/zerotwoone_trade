import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';

/// Horizontally scrolling text tabs with a 2 px underline on the active one
/// (`Stocks · F&O · Mutual Funds` on the reference home screen).
class UnderlineTabs extends StatelessWidget {
  const UnderlineTabs({
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    this.onLongPress,
    this.trailing,
    super.key,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final ValueChanged<int>? onLongPress;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: AppSpacing.page,
              itemCount: labels.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xl),
              itemBuilder: (context, index) => _Tab(
                label: labels[index],
                selected: index == selectedIndex,
                onTap: () => onSelected(index),
                onLongPress: onLongPress == null
                    ? null
                    : () => onLongPress!(index),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(
      color: selected ? colors.textPrimary : colors.textSecondary,
      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
    );
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onLongPress: onLongPress,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, style: style),
            const SizedBox(height: AppSpacing.xs),
            AnimatedContainer(
              duration: AppDurations.fast,
              height: AppSpacing.tabUnderline,
              width: selected ? 24 : 0,
              color: colors.textPrimary,
            ),
          ],
        ),
      ),
    );
  }
}
