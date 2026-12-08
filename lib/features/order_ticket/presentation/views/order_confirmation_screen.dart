import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/app/home_tab_cubit.dart';
import 'package:zerotwoone_trade/core/constants/app_strings.dart';
import 'package:zerotwoone_trade/core/money/money_formatter.dart';
import 'package:zerotwoone_trade/core/navigation/app_navigator.dart';
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/core/theme/app_typography.dart';
import 'package:zerotwoone_trade/features/orders/presentation/views/order_rejection_text.dart';
import 'package:zerotwoone_trade/features/orders/presentation/views/orders_screen.dart';
import 'package:zerotwoone_trade/shared/market/models/instrument.dart';
import 'package:zerotwoone_trade/shared/portfolio/models/order.dart';
import 'package:zerotwoone_trade/shared/portfolio/models/order_result.dart';
import 'package:zerotwoone_trade/ui/atoms/app_icon.dart';
import 'package:zerotwoone_trade/ui/atoms/app_status_animation.dart';
import 'package:zerotwoone_trade/ui/molecules/info_card.dart';
import 'package:zerotwoone_trade/ui/molecules/instrument_avatar.dart';
import 'package:zerotwoone_trade/ui/molecules/primary_button.dart';
import 'package:zerotwoone_trade/ui/molecules/stat_tile.dart';
import 'package:zerotwoone_trade/ui/molecules/surface_card.dart';

/// Result of a submitted order: what executed, at which price, and what it
/// did to the balance and position.
class OrderConfirmationScreen extends StatefulWidget {
  const OrderConfirmationScreen({
    required this.instrument,
    required this.result,
    super.key,
  });

  final Instrument instrument;
  final OrderResult result;

  @override
  State<OrderConfirmationScreen> createState() =>
      _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState extends State<OrderConfirmationScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.result is OrderFilled) {
      unawaited(HapticFeedback.mediumImpact());
    } else {
      unawaited(HapticFeedback.heavyImpact());
    }
  }

  void _viewHoldings() {
    context.read<HomeTabCubit>().select(HomeTab.holdings);
    context.popToRoot();
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final order = result.order;
    final filled = result is OrderFilled;
    final text = Theme.of(context).textTheme;
    final colors = context.colors;
    TextStyle figure() =>
        AppTypography.ticker(size: 15, color: colors.textPrimary);
    final executed = order.executedPrice;
    final moved = executed != null && !order.priceMove.isZero;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () => context.popScreen<void>(),
            tooltip: AppStrings.close,
            icon: const AppIcon(AppIcons.close),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Center(
              child: AppStatusAnimation(
                status: filled
                    ? StatusAnimation.success
                    : StatusAnimation.failure,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              liveRegion: true,
              child: Text(
                filled ? AppStrings.orderFilled : AppStrings.orderRejected,
                style: text.headlineSmall,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              AppStrings.filledSummary(
                order.side == OrderSide.buy ? AppStrings.buy : AppStrings.sell,
                order.quantity,
                order.symbol,
              ),
              style: text.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (result is OrderRejected) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                orderRejectionText(result.reason),
                style: text.bodySmall?.copyWith(color: colors.loss),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            SurfaceCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      InstrumentAvatar(instrument: widget.instrument),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          widget.instrument.name,
                          style: text.titleSmall,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: AppSpacing.xl),
                  if (executed != null) ...[
                    StatLine(
                      label: AppStrings.executedPrice,
                      value: Text(
                        MoneyFormatter.format(executed),
                        style: figure(),
                      ),
                    ),
                    StatLine(
                      label: AppStrings.orderValue,
                      value: Text(
                        MoneyFormatter.format(order.value),
                        style: figure(),
                      ),
                    ),
                  ],
                  StatLine(
                    label: AppStrings.balanceAfter,
                    value: Text(
                      MoneyFormatter.format(order.walletAfter),
                      style: figure(),
                    ),
                  ),
                  if (result is OrderFilled)
                    StatLine(
                      label: AppStrings.holdingAfter,
                      value: Text(
                        AppStrings.sharesCount(result.heldAfter),
                        style: figure(),
                      ),
                    ),
                ],
              ),
            ),
            if (moved) ...[
              const SizedBox(height: AppSpacing.md),
              InfoCard(
                icon: AppIcons.info,
                message: AppStrings.priceMoved(
                  MoneyFormatter.format(order.priceShownOnTicket),
                  MoneyFormatter.format(executed),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: AppStrings.viewHoldings,
              onPressed: _viewHoldings,
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton(
              onPressed: () =>
                  context.replaceScreen<void>(const OrdersScreen()),
              child: const Text(AppStrings.viewOrders),
            ),
            TextButton(
              onPressed: () => context.popScreen<void>(),
              child: const Text(AppStrings.done),
            ),
          ],
        ),
      ),
    );
  }
}
