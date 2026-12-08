import 'package:zerotwoone_trade/core/constants/app_strings.dart';
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// "● Live" when the feed runs, "● Paused" in grey when it does not.
class LiveDot extends StatelessWidget {
  const LiveDot({required this.isLive, super.key});

  final bool isLive;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = isLive ? colors.live : colors.textTertiary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: const SizedBox.square(dimension: 6),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          isLive ? AppStrings.live : AppStrings.paused,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: color),
        ),
      ],
    );
  }
}
