import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/core/constants/app_strings.dart';
import 'package:zerotwoone_trade/core/money/money_formatter.dart';
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/core/theme/app_typography.dart';
import 'package:zerotwoone_trade/features/holdings/presentation/bloc/holdings_bloc.dart';
import 'package:zerotwoone_trade/features/holdings/presentation/bloc/holdings_state.dart';
import 'package:zerotwoone_trade/ui/molecules/change_text.dart';
import 'package:zerotwoone_trade/ui/molecules/stat_tile.dart';
import 'package:zerotwoone_trade/ui/molecules/surface_card.dart';

/// Portfolio totals. Rebuilds only when the summary values change.
class HoldingsSummaryCard extends StatelessWidget {
  const HoldingsSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HoldingsBloc, HoldingsState, HoldingsSummary>(
      selector: (state) => switch (state) {
        HoldingsLoaded(:final summary) => summary,
        HoldingsLoading() => HoldingsSummary.empty,
      },
      builder: (context, summary) {
        final colors = context.colors;
        TextStyle figure(double size, [FontWeight w = FontWeight.w400]) =>
            AppTypography.ticker(
              size: size,
              weight: w,
              color: colors.textPrimary,
            );
        return SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.currentValue,
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                MoneyFormatter.format(summary.currentValue),
                style: figure(26, FontWeight.w700),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      label: AppStrings.totalPnl,
                      value: ChangeText(
                        amount: summary.totalPnl,
                        bps: summary.totalPnlBps,
                        size: 13,
                      ),
                    ),
                  ),
                  Expanded(
                    child: StatTile(
                      label: AppStrings.daysPnl,
                      alignEnd: true,
                      value: ChangeText(
                        amount: summary.dayPnl,
                        bps: summary.dayPnlBps,
                        size: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: AppSpacing.xl),
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      label: AppStrings.invested,
                      value: Text(
                        MoneyFormatter.format(summary.invested),
                        style: figure(13),
                      ),
                    ),
                  ),
                  Expanded(
                    child: StatTile(
                      label: AppStrings.cashBalance,
                      alignEnd: true,
                      value: Text(
                        MoneyFormatter.format(summary.cash),
                        style: figure(13),
                      ),
                    ),
                  ),
                ],
              ),
              if (!summary.realisedPnl.isZero) ...[
                const SizedBox(height: AppSpacing.md),
                StatTile(
                  label: AppStrings.realisedPnl,
                  value: Text(
                    MoneyFormatter.format(summary.realisedPnl, signed: true),
                    style: AppTypography.ticker(
                      size: 13,
                      color: summary.realisedPnl.isNegative
                          ? colors.loss
                          : colors.gain,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
