import 'package:zerotwoone_trade/core/constants/app_strings.dart';
import 'package:zerotwoone_trade/core/money/money_formatter.dart';
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/core/theme/app_typography.dart';
import 'package:zerotwoone_trade/shared/market/bloc/market_bloc.dart';
import 'package:zerotwoone_trade/shared/market/models/instrument.dart';
import 'package:zerotwoone_trade/shared/market/models/quote.dart';
import 'package:zerotwoone_trade/ui/molecules/change_text.dart';
import 'package:zerotwoone_trade/ui/molecules/surface_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Inverse card with the headline indices, mirroring the 021 home screen.
class MarketsNowCard extends StatelessWidget {
  const MarketsNowCard({required this.indices, super.key});

  final List<Instrument> indices;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SurfaceCard(
      tone: SurfaceTone.inverse,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.marketsNow,
            style: AppTypography.eyebrow(colors.onInverseSurfaceMuted),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              for (final (i, index) in indices.indexed) ...[
                if (i > 0) const SizedBox(width: AppSpacing.md),
                Expanded(child: _IndexTile(instrument: index)),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _IndexTile extends StatelessWidget {
  const _IndexTile({required this.instrument});

  final Instrument instrument;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return BlocSelector<MarketBloc, MarketState, Quote?>(
      selector: (state) => state.quoteFor(instrument.symbol),
      builder: (context, quote) => Semantics(
        container: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              instrument.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: colors.onInverseSurfaceMuted,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                quote == null
                    ? AppStrings.noValue
                    : MoneyFormatter.amount(quote.ltp),
                style: AppTypography.ticker(
                  size: 15,
                  weight: FontWeight.w700,
                  color: colors.onInverseSurface,
                ),
              ),
            ),
            if (quote != null)
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: ChangeText(
                  bps: quote.changeBps,
                  // The inverse card is dark in both themes.
                  color: quote.changeBps.isNegative
                      ? AppColors.dark.loss
                      : AppColors.dark.gain,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
