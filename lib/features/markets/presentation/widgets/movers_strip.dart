import 'package:zerotwoone_trade/core/constants/app_config.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/shared/market/bloc/market_bloc.dart';
import 'package:zerotwoone_trade/shared/market/models/instrument.dart';
import 'package:zerotwoone_trade/shared/market/models/instrument_catalog.dart';
import 'package:zerotwoone_trade/shared/market/widgets/live_quote_price.dart';
import 'package:zerotwoone_trade/ui/molecules/instrument_avatar.dart';
import 'package:zerotwoone_trade/ui/molecules/section_label.dart';
import 'package:zerotwoone_trade/ui/molecules/surface_card.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

enum MoverKind { gainers, losers }

/// Top gainers or losers. The strip selects only the ranking (a list of
/// symbols), so it rebuilds when the order changes, not on every tick; each
/// card's price selects its own quote.
class MoversStrip extends StatelessWidget {
  const MoversStrip({
    required this.label,
    required this.kind,
    required this.onTap,
    super.key,
  });

  final String label;
  final MoverKind kind;
  final ValueChanged<Instrument> onTap;

  static const double _height = 128;
  static const double _cardWidth = 148;

  List<String> _rank(MarketState state) {
    if (state is! MarketLive) return const [];
    final quotes = [
      for (final i in state.catalog.equities) ?state.quoteFor(i.symbol),
    ];
    final sign = kind == MoverKind.gainers ? -1 : 1;
    quotes.sort((a, b) => sign * a.changeBps.compareTo(b.changeBps));
    return [
      for (final q in quotes.take(AppConfig.moversCount))
        if (kind == MoverKind.gainers
            ? q.changeBps.isPositive
            : q.changeBps.isNegative)
          q.symbol,
    ];
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MarketBloc, MarketState>(
      buildWhen: (a, b) => !listEquals(_rank(a), _rank(b)),
      builder: (context, state) {
        final symbols = _rank(state);
        if (state is! MarketLive || symbols.isEmpty) {
          return const SizedBox.shrink();
        }
        final catalog = state.catalog;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionLabel(label),
            SizedBox(
              height: _height,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                itemCount: symbols.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (context, index) => _MoverCard(
                  key: ValueKey(symbols[index]),
                  instrument: _instrument(catalog, symbols[index]),
                  onTap: onTap,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  static Instrument _instrument(InstrumentCatalog catalog, String symbol) =>
      catalog[symbol]!;
}

class _MoverCard extends StatelessWidget {
  const _MoverCard({
    required this.instrument,
    required this.onTap,
    super.key,
  });

  final Instrument instrument;
  final ValueChanged<Instrument> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MoversStrip._cardWidth,
      child: RepaintBoundary(
        child: SurfaceCard(
          tone: SurfaceTone.muted,
          padding: const EdgeInsets.all(AppSpacing.md),
          onTap: () => onTap(instrument),
          semanticLabel: instrument.name,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  InstrumentAvatar(instrument: instrument, size: 28),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      instrument.symbol,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: LiveQuotePrice(
                    symbol: instrument.symbol,
                    alignStart: true,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
