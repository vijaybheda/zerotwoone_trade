import 'package:zerotwoone_trade/core/constants/app_strings.dart';
import 'package:zerotwoone_trade/core/money/money_formatter.dart';
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/core/theme/app_typography.dart';
import 'package:zerotwoone_trade/features/orders/presentation/views/order_rejection_text.dart';
import 'package:zerotwoone_trade/shared/market/models/instrument.dart';
import 'package:zerotwoone_trade/shared/portfolio/models/order.dart';
import 'package:zerotwoone_trade/ui/molecules/instrument_avatar.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// One historical order. Static: orders never change after placement.
class OrderRow extends StatelessWidget {
  const OrderRow({required this.order, required this.instrument, super.key});

  final Order order;

  /// `null` if the instrument left the catalog; the row still renders.
  final Instrument? instrument;

  static final DateFormat _time = DateFormat('d MMM, HH:mm:ss');

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    final isBuy = order.side == OrderSide.buy;
    final instrument = this.instrument;
    final price = order.executedPrice ?? order.priceShownOnTicket;
    final rejection = order.rejection;
    return Padding(
      padding: AppSpacing.row,
      child: Row(
        children: [
          if (instrument != null)
            InstrumentAvatar(instrument: instrument)
          else
            const SizedBox.square(dimension: AppSpacing.avatarSize),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _SideBadge(isBuy: isBuy),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: Text(
                        order.symbol,
                        style: text.titleSmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  rejection == null
                      ? _time.format(order.placedAt.toLocal())
                      : orderRejectionText(rejection),
                  style: text.bodySmall?.copyWith(
                    color: rejection == null ? null : colors.loss,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${order.quantity} × ${MoneyFormatter.amount(price)}',
                style: AppTypography.ticker(
                  size: 14,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                order.isExecuted ? AppStrings.executed : AppStrings.rejected,
                style: text.labelSmall?.copyWith(
                  color: order.isExecuted ? colors.textSecondary : colors.loss,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SideBadge extends StatelessWidget {
  const _SideBadge({required this.isBuy});

  final bool isBuy;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = isBuy ? colors.gain : colors.loss;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: AppRadius.small,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs + 2,
          vertical: AppSpacing.xxs,
        ),
        child: Text(
          (isBuy ? AppStrings.buy : AppStrings.sell).toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
