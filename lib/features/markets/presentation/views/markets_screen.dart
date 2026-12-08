import 'package:zerotwoone_trade/core/constants/app_assets.dart';
import 'package:zerotwoone_trade/core/constants/app_strings.dart';
import 'package:zerotwoone_trade/core/navigation/app_navigator.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/features/markets/presentation/widgets/feed_settings_sheet.dart';
import 'package:zerotwoone_trade/features/markets/presentation/widgets/markets_now_card.dart';
import 'package:zerotwoone_trade/features/markets/presentation/widgets/movers_strip.dart';
import 'package:zerotwoone_trade/features/order_ticket/presentation/views/order_ticket_screen.dart';
import 'package:zerotwoone_trade/features/watchlist/presentation/widgets/watchlist_toggle_button.dart';
import 'package:zerotwoone_trade/shared/market/bloc/market_bloc.dart';
import 'package:zerotwoone_trade/shared/market/models/instrument.dart';
import 'package:zerotwoone_trade/shared/market/models/instrument_catalog.dart';
import 'package:zerotwoone_trade/shared/market/widgets/live_quote_row.dart';
import 'package:zerotwoone_trade/ui/molecules/page_header.dart';
import 'package:zerotwoone_trade/ui/molecules/search_field.dart';
import 'package:zerotwoone_trade/ui/molecules/section_label.dart';
import 'package:zerotwoone_trade/ui/organisms/state_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Live prices for every instrument: indices, movers and the full list.
class MarketsScreen extends StatelessWidget {
  const MarketsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MarketBloc, MarketState>(
      buildWhen: (a, b) => a.runtimeType != b.runtimeType,
      builder: (context, state) => switch (state) {
        MarketLoading() => const StateView.loading(),
        MarketFailure() => StateView.error(
          title: AppStrings.catalogLoadFailed,
          onAction: () => context.read<MarketBloc>().add(const MarketStarted()),
        ),
        MarketLive(:final catalog) => _MarketsBody(catalog: catalog),
      },
    );
  }
}

class _MarketsBody extends StatefulWidget {
  const _MarketsBody({required this.catalog});

  final InstrumentCatalog catalog;

  @override
  State<_MarketsBody> createState() => _MarketsBodyState();
}

class _MarketsBodyState extends State<_MarketsBody> {
  String _query = '';

  void _openTicket(Instrument instrument) =>
      context.pushScreen<void>(OrderTicketScreen(instrument: instrument));

  @override
  Widget build(BuildContext context) {
    final searching = _query.trim().isNotEmpty;
    final stocks = searching
        ? widget.catalog.searchEquities(_query)
        : widget.catalog.equities;
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        const SliverToBoxAdapter(
          child: PageHeader(
            eyebrow: AppStrings.marketsEyebrow,
            title: AppStrings.marketsTitle,
            subtitle: AppStrings.marketsSubtitle,
            trailing: FeedStatusChip(),
          ),
        ),
        SliverPadding(
          padding: AppSpacing.page,
          sliver: SliverToBoxAdapter(
            child: SearchField(
              hint: AppStrings.searchHint,
              onChanged: (q) => setState(() => _query = q),
            ),
          ),
        ),
        if (!searching) ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: MarketsNowCard(indices: widget.catalog.indices),
            ),
          ),
          SliverToBoxAdapter(
            child: MoversStrip(
              label: AppStrings.topGainers,
              kind: MoverKind.gainers,
              onTap: _openTicket,
            ),
          ),
          SliverToBoxAdapter(
            child: MoversStrip(
              label: AppStrings.topLosers,
              kind: MoverKind.losers,
              onTap: _openTicket,
            ),
          ),
          const SliverToBoxAdapter(child: SectionLabel(AppStrings.allStocks)),
        ] else
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),
        if (stocks.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: StateView.empty(
              title: AppStrings.noSearchResults,
              message: AppStrings.noSearchResultsHint,
              illustration: AppAssets.notFound,
            ),
          )
        else
          SliverList.separated(
            itemCount: stocks.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (context, index) {
              final instrument = stocks[index];
              return LiveQuoteRow(
                key: ValueKey(instrument.symbol),
                instrument: instrument,
                onTap: () => _openTicket(instrument),
                trailing: WatchlistToggleButton(symbol: instrument.symbol),
              );
            },
          ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
      ],
    );
  }
}
