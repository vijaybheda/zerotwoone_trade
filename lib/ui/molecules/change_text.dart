import 'package:zerotwoone_trade/core/money/basis_points.dart';
import 'package:zerotwoone_trade/core/money/money.dart';
import 'package:zerotwoone_trade/core/money/money_formatter.dart';
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// Signed change in gain/loss colour: `+12.35 (+0.42%)` or `−0.40%`.
class ChangeText extends StatelessWidget {
  const ChangeText({
    required this.bps,
    this.amount,
    this.size = 12,
    this.color,
    super.key,
  });

  final BasisPoints bps;

  /// Absolute change; omitted shows the percentage alone.
  final Money? amount;
  final double size;

  /// Overrides the gain/loss colour, e.g. on dark mover cards.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final amount = this.amount;
    final percent = MoneyFormatter.percent(bps);
    final sign = amount?.paise ?? bps.value;
    final tone =
        color ??
        (sign > 0
            ? colors.gain
            : sign < 0
            ? colors.loss
            : colors.textSecondary);
    final text = amount == null
        ? percent
        : '${amount.isPositive ? '+' : ''}'
              '${MoneyFormatter.amount(amount)} ($percent)';
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.fade,
      softWrap: false,
      style: AppTypography.ticker(size: size, color: tone),
    );
  }
}
