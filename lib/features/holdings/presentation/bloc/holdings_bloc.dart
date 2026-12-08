import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:zerotwoone_trade/core/money/basis_points.dart';
import 'package:zerotwoone_trade/core/money/money.dart';
import 'package:zerotwoone_trade/features/holdings/presentation/bloc/holdings_state.dart';
import 'package:zerotwoone_trade/shared/market/models/market_snapshot.dart';
import 'package:zerotwoone_trade/shared/market/repositories/market_data_repository.dart';
import 'package:zerotwoone_trade/shared/portfolio/models/portfolio.dart';
import 'package:zerotwoone_trade/shared/portfolio/repositories/portfolio_repository.dart';

sealed class HoldingsEvent {
  const HoldingsEvent();
}

final class HoldingsStarted extends HoldingsEvent {
  const HoldingsStarted();
}

final class HoldingsSortChanged extends HoldingsEvent {
  const HoldingsSortChanged(this.sort);

  final HoldingsSort sort;
}

final class _HoldingsInputsChanged extends HoldingsEvent {
  const _HoldingsInputsChanged();
}

/// Joins the portfolio with live prices. Rows and the summary are always
/// computed from the same snapshot, so the totals equal the sum of the rows
/// on screen at every instant.
class HoldingsBloc extends Bloc<HoldingsEvent, HoldingsState> {
  HoldingsBloc({
    required this._portfolio,
    required this._market,
  }) : super(const HoldingsLoading()) {
    on<HoldingsStarted>(_onStarted);
    on<HoldingsSortChanged>((e, emit) {
      _sort = e.sort;
      _recompute(emit);
    });
    on<_HoldingsInputsChanged>((_, emit) => _recompute(emit));
  }

  final PortfolioRepository _portfolio;
  final MarketDataRepository _market;
  final List<StreamSubscription<Object>> _subscriptions = [];
  HoldingsSort _sort = HoldingsSort.pnl;
  Portfolio? _latest;
  MarketSnapshot? _snapshot;

  void _onStarted(HoldingsStarted event, Emitter<HoldingsState> emit) {
    if (_subscriptions.isNotEmpty) return;
    _latest = _portfolio.current;
    _snapshot = _market.latestSnapshot;
    _subscriptions
      ..add(
        _portfolio.stream.listen((p) {
          _latest = p;
          add(const _HoldingsInputsChanged());
        }),
      )
      ..add(
        _market.snapshots.listen((s) {
          _snapshot = s;
          if (_latest?.holdings.isNotEmpty ?? false) {
            add(const _HoldingsInputsChanged());
          }
        }),
      );
    _recompute(emit);
  }

  void _recompute(Emitter<HoldingsState> emit) {
    final portfolio = _latest;
    final snapshot = _snapshot;
    if (portfolio == null || snapshot == null) return;
    final catalog = _market.catalogOrNull;
    if (catalog == null) return;
    final rows = <HoldingRowData>[];
    var invested = Money.zero;
    var current = Money.zero;
    var dayPnl = Money.zero;
    for (final holding in portfolio.holdings) {
      final instrument = catalog[holding.symbol];
      final quote = snapshot.quoteFor(holding.symbol);
      if (instrument == null || quote == null) continue;
      final value = holding.marketValue(quote.ltp);
      final pnl = value - holding.totalCost;
      invested += holding.totalCost;
      current += value;
      dayPnl += quote.change.times(holding.quantity);
      rows.add(
        HoldingRowData(
          instrument: instrument,
          quantity: holding.quantity,
          averageCost: holding.averageCost,
          invested: holding.totalCost,
          ltp: quote.ltp,
          value: value,
          pnl: pnl,
          pnlBps: BasisPoints.of(pnl, holding.totalCost),
          dayChangeBps: quote.changeBps,
          direction: quote.direction,
          seq: quote.seq,
        ),
      );
    }
    rows.sort(_comparator(_sort));
    emit(
      HoldingsLoaded(
        rows: rows,
        sort: _sort,
        summary: HoldingsSummary(
          invested: invested,
          currentValue: current,
          dayPnl: dayPnl,
          cash: portfolio.wallet,
          realisedPnl: portfolio.realisedPnl,
        ),
      ),
    );
  }

  static int Function(HoldingRowData, HoldingRowData) _comparator(
    HoldingsSort sort,
  ) => switch (sort) {
    HoldingsSort.pnl => (a, b) {
      final byPnl = b.pnl.compareTo(a.pnl);
      return byPnl != 0 ? byPnl : a.symbol.compareTo(b.symbol);
    },
    HoldingsSort.value => (a, b) {
      final byValue = b.value.compareTo(a.value);
      return byValue != 0 ? byValue : a.symbol.compareTo(b.symbol);
    },
    HoldingsSort.name => (a, b) => a.symbol.compareTo(b.symbol),
  };

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    return super.close();
  }
}
