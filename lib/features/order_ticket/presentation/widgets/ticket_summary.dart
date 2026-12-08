import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/core/constants/app_strings.dart';
import 'package:zerotwoone_trade/core/money/money_formatter.dart';
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/core/theme/app_typography.dart';
import 'package:zerotwoone_trade/features/order_ticket/presentation/bloc/order_ticket_bloc.dart';
import 'package:zerotwoone_trade/features/order_ticket/presentation/bloc/order_ticket_state.dart';
import 'package:zerotwoone_trade/features/order_ticket/presentation/widgets/ticket_issue_text.dart';
import 'package:zerotwoone_trade/shared/portfolio/models/order.dart';
import 'package:zerotwoone_trade/ui/molecules/stat_tile.dart';
import 'package:zerotwoone_trade/ui/molecules/surface_card.dart';

/// Live price, estimated value and the relevant balance, plus any order
/// level problem (insufficient balance or shares). Updates on every tick.
class TicketSummary extends StatelessWidget {
  const TicketSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrderTicketBloc, OrderTicketState>(
      buildWhen: (a, b) =>
          a.quote != b.quote ||
          a.side != b.side ||
          a.quantityText != b.quantityText ||
          a.wallet != b.wallet ||
          a.heldQuantity != b.heldQuantity,
      builder: (context, state) {
        final colors = context.colors;
        TextStyle figure([Color? color]) =>
            AppTypography.ticker(size: 15, color: color ?? colors.textPrimary);
        final ltp = state.quote?.ltp;
        final value = state.estimatedValue;
        final issue = state.issue;
        final orderIssue = issue != null && !issue.isQuantityIssue
            ? issue
            : null;
        return SurfaceCard(
          child: Column(
            children: [
              StatLine(
                label: AppStrings.lastPrice,
                value: Text(
                  ltp == null ? AppStrings.noValue : MoneyFormatter.format(ltp),
                  style: figure(),
                ),
              ),
              StatLine(
                label: AppStrings.estimatedValue,
                value: Text(
                  value == null
                      ? AppStrings.noValue
                      : MoneyFormatter.format(value),
                  style: figure(),
                ),
              ),
              const Divider(height: AppSpacing.lg),
              if (state.side == OrderSide.buy)
                StatLine(
                  label: AppStrings.availableBalance,
                  value: Text(
                    MoneyFormatter.format(state.wallet),
                    style: figure(),
                  ),
                )
              else
                StatLine(
                  label: AppStrings.sharesHeld,
                  value: Text(
                    MoneyFormatter.groupDigits(state.heldQuantity),
                    style: figure(),
                  ),
                ),
              AnimatedSize(
                duration: AppDurations.fast,
                alignment: Alignment.topCenter,
                child: orderIssue == null
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: Semantics(
                          liveRegion: true,
                          child: SizedBox(
                            width: double.infinity,
                            child: Text(
                              ticketIssueText(orderIssue, state),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: colors.loss),
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
