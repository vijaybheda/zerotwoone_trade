import 'package:zerotwoone_trade/core/money/basis_points.dart';
import 'package:zerotwoone_trade/core/money/money.dart';
import 'package:zerotwoone_trade/shared/market/models/instrument.dart';
import 'package:zerotwoone_trade/shared/market/models/quote.dart';
import 'package:equatable/equatable.dart';

enum HoldingsSort { pnl, value, name }

/// Everything one holding row shows, computed from a single snapshot.
class HoldingRowData extends Equatable {
  const HoldingRowData({
    required this.instrument,
    required this.quantity,
    required this.averageCost,
    required this.invested,
    required this.ltp,
    required this.value,
    required this.pnl,
    required this.pnlBps,
    required this.dayChangeBps,
    required this.direction,
    required this.seq,
  });

  final Instrument instrument;
  final int quantity;
  final Money averageCost;
  final Money invested;
  final Money ltp;
  final Money value;
  final Money pnl;
  final BasisPoints pnlBps;
  final BasisPoints dayChangeBps;
  final PriceDirection direction;

  /// Quote sequence; drives the price flash when the LTP ticks.
  final int seq;

  String get symbol => instrument.symbol;

  @override
  List<Object> get props => [symbol, quantity, invested, seq];
}

class HoldingsSummary extends Equatable {
  const HoldingsSummary({
    required this.invested,
    required this.currentValue,
    required this.dayPnl,
    required this.cash,
    required this.realisedPnl,
  });

  static const HoldingsSummary empty = HoldingsSummary(
    invested: Money.zero,
    currentValue: Money.zero,
    dayPnl: Money.zero,
    cash: Money.zero,
    realisedPnl: Money.zero,
  );

  final Money invested;
  final Money currentValue;
  final Money dayPnl;
  final Money cash;
  final Money realisedPnl;

  Money get totalPnl => currentValue - invested;

  BasisPoints get totalPnlBps => BasisPoints.of(totalPnl, invested);

  /// Day's change relative to the holdings' value at the previous close.
  BasisPoints get dayPnlBps => BasisPoints.of(dayPnl, currentValue - dayPnl);

  @override
  List<Object> get props => [invested, currentValue, dayPnl, cash, realisedPnl];
}

sealed class HoldingsState extends Equatable {
  const HoldingsState();

  @override
  List<Object?> get props => [];
}

final class HoldingsLoading extends HoldingsState {
  const HoldingsLoading();
}

final class HoldingsLoaded extends HoldingsState {
  HoldingsLoaded({
    required this.rows,
    required this.summary,
    required this.sort,
  }) : order = [for (final r in rows) r.symbol],
       _bySymbol = {for (final r in rows) r.symbol: r};

  final List<HoldingRowData> rows;
  final HoldingsSummary summary;
  final HoldingsSort sort;

  /// Symbols in display order; the list rebuilds only when this changes.
  final List<String> order;
  final Map<String, HoldingRowData> _bySymbol;

  HoldingRowData? row(String symbol) => _bySymbol[symbol];

  bool get isEmpty => rows.isEmpty;

  @override
  List<Object?> get props => [rows, summary, sort];
}
