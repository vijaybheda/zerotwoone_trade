import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/core/constants/app_strings.dart';
import 'package:zerotwoone_trade/core/navigation/app_navigator.dart';
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/features/order_ticket/presentation/bloc/order_ticket_bloc.dart';
import 'package:zerotwoone_trade/features/order_ticket/presentation/bloc/order_ticket_state.dart';
import 'package:zerotwoone_trade/features/order_ticket/presentation/views/order_confirmation_screen.dart';
import 'package:zerotwoone_trade/features/order_ticket/presentation/widgets/quantity_field.dart';
import 'package:zerotwoone_trade/features/order_ticket/presentation/widgets/ticket_header.dart';
import 'package:zerotwoone_trade/features/order_ticket/presentation/widgets/ticket_summary.dart';
import 'package:zerotwoone_trade/shared/market/models/instrument.dart';
import 'package:zerotwoone_trade/shared/market/repositories/market_data_repository.dart';
import 'package:zerotwoone_trade/shared/portfolio/models/order.dart';
import 'package:zerotwoone_trade/shared/portfolio/repositories/portfolio_repository.dart';
import 'package:zerotwoone_trade/ui/atoms/app_icon.dart';
import 'package:zerotwoone_trade/ui/molecules/info_card.dart';
import 'package:zerotwoone_trade/ui/molecules/primary_button.dart';
import 'package:zerotwoone_trade/ui/molecules/segmented_toggle.dart';

/// Buy/Sell market order ticket for one instrument.
class OrderTicketScreen extends StatelessWidget {
  const OrderTicketScreen({
    required this.instrument,
    this.initialSide = OrderSide.buy,
    super.key,
  });

  final Instrument instrument;
  final OrderSide initialSide;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => OrderTicketBloc(
        instrument: instrument,
        initialSide: initialSide,
        market: context.read<MarketDataRepository>(),
        portfolio: context.read<PortfolioRepository>(),
      ),
      child: _OrderTicketView(instrument: instrument),
    );
  }
}

class _OrderTicketView extends StatelessWidget {
  const _OrderTicketView({required this.instrument});

  final Instrument instrument;

  void _submit(BuildContext context) {
    FocusScope.of(context).unfocus();
    context.read<OrderTicketBloc>().add(const TicketSubmitted());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OrderTicketBloc, OrderTicketState>(
      listenWhen: (a, b) =>
          (a.result == null && b.result != null) ||
          (!a.saveFailed && b.saveFailed),
      listener: (context, state) {
        final result = state.result;
        if (result != null) {
          unawaited(
            context.replaceScreen<void>(
              OrderConfirmationScreen(instrument: instrument, result: result),
            ),
          );
        } else if (state.saveFailed) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(content: Text(AppStrings.saveFailed)),
            );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => context.popScreen<void>(),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: const AppIcon(AppIcons.back),
          ),
          title: const Text(AppStrings.marketOrder),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  children: [
                    TicketHeader(instrument: instrument),
                    const SizedBox(height: AppSpacing.xl),
                    const _SideToggle(),
                    const SizedBox(height: AppSpacing.lg),
                    QuantityField(onSubmitted: () => _submit(context)),
                    const SizedBox(height: AppSpacing.lg),
                    const TicketSummary(),
                    const SizedBox(height: AppSpacing.md),
                    const InfoCard(
                      icon: AppIcons.info,
                      message: AppStrings.marketOrderNote,
                    ),
                  ],
                ),
              ),
              _SubmitBar(onSubmit: () => _submit(context)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SideToggle extends StatelessWidget {
  const _SideToggle();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return BlocSelector<OrderTicketBloc, OrderTicketState, (OrderSide, bool)>(
      selector: (state) => (state.side, state.isSubmitting),
      builder: (context, value) => SegmentedToggle<OrderSide>(
        selected: value.$1,
        onChanged: value.$2
            ? null
            : (side) =>
                  context.read<OrderTicketBloc>().add(TicketSideChanged(side)),
        options: [
          SegmentOption(
            value: OrderSide.buy,
            label: AppStrings.buy,
            color: colors.gain,
          ),
          SegmentOption(
            value: OrderSide.sell,
            label: AppStrings.sell,
            color: colors.loss,
          ),
        ],
      ),
    );
  }
}

class _SubmitBar extends StatelessWidget {
  const _SubmitBar({required this.onSubmit});

  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.colors.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: BlocBuilder<OrderTicketBloc, OrderTicketState>(
          buildWhen: (a, b) =>
              a.canSubmit != b.canSubmit ||
              a.isSubmitting != b.isSubmitting ||
              a.side != b.side,
          builder: (context, state) {
            final isBuy = state.side == OrderSide.buy;
            return PrimaryButton(
              label: AppStrings.submitLabel(
                isBuy ? AppStrings.buy : AppStrings.sell,
                state.instrument.symbol,
              ),
              tone: isBuy ? ButtonTone.buy : ButtonTone.sell,
              isBusy: state.isSubmitting,
              onPressed: state.canSubmit ? onSubmit : null,
            );
          },
        ),
      ),
    );
  }
}
