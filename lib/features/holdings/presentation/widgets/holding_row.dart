import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/core/constants/app_strings.dart';
import 'package:zerotwoone_trade/core/money/money_formatter.dart';
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/features/holdings/presentation/bloc/holdings_bloc.dart';
import 'package:zerotwoone_trade/features/holdings/presentation/bloc/holdings_state.dart';
import 'package:zerotwoone_trade/shared/market/models/instrument.dart';
import 'package:zerotwoone_trade/ui/atoms/price_text.dart';
import 'package:zerotwoone_trade/ui/molecules/change_text.dart';
import 'package:zerotwoone_trade/ui/molecules/instrument_avatar.dart';

/// One position: symbol, quantity, average cost, current value, LTP and
/// P&L. The logo is static; the figures select this symbol's row data, so
/// other symbols' ticks never rebuild it.
class HoldingRow extends StatelessWidget {
  const HoldingRow({required this.instrument, required this.onTap, super.key});

  final Instrument instrument;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Material(
        color: context.colors.background,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: AppSpacing.row,
            child: Row(
              children: [
                InstrumentAvatar(instrument: instrument),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _RowData(
                    symbol: instrument.symbol,
                    builder: (row) => _Position(
                      symbol: instrument.symbol,
                      row: row,
                    ),
                  ),
                ),
                _RowData(
                  symbol: instrument.symbol,
                  builder: (row) =>
                      row == null ? const SizedBox.shrink() : _Figures(row),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RowData extends StatelessWidget {
  const _RowData({required this.symbol, required this.builder});

  final String symbol;
  final Widget Function(HoldingRowData? row) builder;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HoldingsBloc, HoldingsState, HoldingRowData?>(
      selector: (state) => switch (state) {
        HoldingsLoaded() => state.row(symbol),
        HoldingsLoading() => null,
      },
      builder: (context, row) => builder(row),
    );
  }
}

class _Position extends StatelessWidget {
  const _Position({required this.symbol, required this.row});

  final String symbol;
  final HoldingRowData? row;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final row = this.row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(symbol, style: text.titleSmall),
        if (row != null) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(
            '${AppStrings.sharesCount(row.quantity)} · ${AppStrings.avgCost} '
            '${MoneyFormatter.amount(row.averageCost)}',
            style: text.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            '${AppStrings.valueLabel} ${MoneyFormatter.format(row.value)}',
            style: text.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }
}

class _Figures extends StatelessWidget {
  const _Figures(this.row);

  final HoldingRowData row;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        PriceText(price: row.ltp, direction: row.direction, seq: row.seq),
        const SizedBox(height: AppSpacing.xxs),
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.xs),
          child: ChangeText(amount: row.pnl, bps: row.pnlBps),
        ),
      ],
    );
  }
}
