import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';

class SegmentOption<T> {
  const SegmentOption({required this.value, required this.label, this.color});

  final T value;
  final String label;

  /// Fill colour when selected (e.g. green Buy / red Sell); defaults to the
  /// primary text colour for neutral toggles.
  final Color? color;
}

/// Pill-shaped single-choice toggle (Buy/Sell, theme, sort).
class SegmentedToggle<T> extends StatelessWidget {
  const SegmentedToggle({
    required this.options,
    required this.selected,
    required this.onChanged,
    this.dense = false,
    super.key,
  });

  final List<SegmentOption<T>> options;
  final T selected;

  /// `null` disables the toggle.
  final ValueChanged<T>? onChanged;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: AppRadius.medium,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxs + 1),
        child: Row(
          children: [
            for (final option in options)
              Expanded(
                child: _Segment(
                  label: option.label,
                  selected: option.value == selected,
                  color: option.color ?? colors.textPrimary,
                  onTextColor: option.color == null
                      ? colors.background
                      : colors.onAccent,
                  textStyle: dense ? text.labelMedium : text.labelLarge,
                  dense: dense,
                  onTap: onChanged == null
                      ? null
                      : () => onChanged!(option.value),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTextColor,
    required this.textStyle,
    required this.dense,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final Color onTextColor;
  final TextStyle? textStyle;
  final bool dense;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppDurations.fast,
          padding: EdgeInsets.symmetric(
            vertical: dense ? AppSpacing.xs + 2 : AppSpacing.sm + 2,
          ),
          decoration: BoxDecoration(
            color: selected ? color : Colors.transparent,
            borderRadius: AppRadius.small,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: textStyle?.copyWith(
              color: selected ? onTextColor : colors.textSecondary,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
