import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/app/home_tab_cubit.dart';
import 'package:zerotwoone_trade/core/constants/app_strings.dart';
import 'package:zerotwoone_trade/core/navigation/app_navigator.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/features/holdings/presentation/bloc/holdings_bloc.dart';
import 'package:zerotwoone_trade/features/holdings/presentation/bloc/holdings_state.dart';
import 'package:zerotwoone_trade/features/holdings/presentation/widgets/holding_row.dart';
import 'package:zerotwoone_trade/features/holdings/presentation/widgets/holdings_summary_card.dart';
import 'package:zerotwoone_trade/features/order_ticket/presentation/views/order_ticket_screen.dart';
import 'package:zerotwoone_trade/gen/assets.gen.dart';
import 'package:zerotwoone_trade/shared/market/repositories/market_data_repository.dart';
import 'package:zerotwoone_trade/shared/portfolio/models/order.dart';
import 'package:zerotwoone_trade/ui/molecules/page_header.dart';
import 'package:zerotwoone_trade/ui/molecules/section_label.dart';
import 'package:zerotwoone_trade/ui/molecules/segmented_toggle.dart';
import 'package:zerotwoone_trade/ui/organisms/state_view.dart';

class HoldingsScreen extends StatelessWidget {
  const HoldingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HoldingsBloc, HoldingsState>(
      buildWhen: (a, b) =>
          a.runtimeType != b.runtimeType ||
          (a is HoldingsLoaded &&
              b is HoldingsLoaded &&
              (!listEquals(a.order, b.order) || a.sort != b.sort)),
      builder: (context, state) => switch (state) {
        HoldingsLoading() => const StateView.loading(),
        HoldingsLoaded() when state.isEmpty => _Empty(
          onBrowse: () => context.read<HomeTabCubit>().select(HomeTab.markets),
        ),
        HoldingsLoaded() => _HoldingsList(state: state),
      },
    );
  }
}

class _HoldingsList extends StatelessWidget {
  const _HoldingsList({required this.state});

  final HoldingsLoaded state;

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<MarketDataRepository>().catalog;
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(
          child: PageHeader(
            eyebrow: AppStrings.holdingsEyebrow,
            title: AppStrings.holdingsTitle,
          ),
        ),
        const SliverPadding(
          padding: AppSpacing.page,
          sliver: SliverToBoxAdapter(child: HoldingsSummaryCard()),
        ),
        SliverToBoxAdapter(
          child: SectionLabel(
            '${AppStrings.tabHoldings.toUpperCase()} (${state.order.length})',
            trailing: SizedBox(
              width: 200,
              child: SegmentedToggle<HoldingsSort>(
                dense: true,
                selected: state.sort,
                onChanged: (sort) =>
                    context.read<HoldingsBloc>().add(HoldingsSortChanged(sort)),
                options: const [
                  SegmentOption(
                    value: HoldingsSort.pnl,
                    label: AppStrings.sortPnl,
                  ),
                  SegmentOption(
                    value: HoldingsSort.value,
                    label: AppStrings.sortValue,
                  ),
                  SegmentOption(
                    value: HoldingsSort.name,
                    label: AppStrings.sortName,
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverList.separated(
          itemCount: state.order.length,
          separatorBuilder: (_, _) => const Divider(),
          itemBuilder: (context, index) {
            final symbol = state.order[index];
            final instrument = catalog[symbol];
            if (instrument == null) return const SizedBox.shrink();
            return HoldingRow(
              key: ValueKey(symbol),
              instrument: instrument,
              onTap: () => context.pushScreen<void>(
                OrderTicketScreen(
                  instrument: instrument,
                  initialSide: OrderSide.sell,
                ),
              ),
            );
          },
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onBrowse});

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(
          eyebrow: AppStrings.holdingsEyebrow,
          title: AppStrings.holdingsTitle,
        ),
        const Padding(
          padding: AppSpacing.page,
          child: HoldingsSummaryCard(),
        ),
        Expanded(
          child: StateView.empty(
            title: AppStrings.emptyHoldingsTitle,
            message: AppStrings.emptyHoldingsMessage,
            illustration: Assets.illustrations.piggyBank.path,
            actionLabel: AppStrings.browseMarkets,
            onAction: onBrowse,
          ),
        ),
      ],
    );
  }
}
