import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:zerotwoone_trade/core/logging/app_logger.dart';
import 'package:zerotwoone_trade/features/order_ticket/presentation/bloc/order_ticket_state.dart';
import 'package:zerotwoone_trade/shared/market/models/instrument.dart';
import 'package:zerotwoone_trade/shared/market/models/quote.dart';
import 'package:zerotwoone_trade/shared/market/repositories/market_data_repository.dart';
import 'package:zerotwoone_trade/shared/portfolio/models/order.dart';
import 'package:zerotwoone_trade/shared/portfolio/models/order_result.dart';
import 'package:zerotwoone_trade/shared/portfolio/models/portfolio.dart';
import 'package:zerotwoone_trade/shared/portfolio/repositories/portfolio_repository.dart';

sealed class OrderTicketEvent {
  const OrderTicketEvent();
}

final class TicketSideChanged extends OrderTicketEvent {
  const TicketSideChanged(this.side);

  final OrderSide side;
}

final class TicketQuantityChanged extends OrderTicketEvent {
  const TicketQuantityChanged(this.text);

  final String text;
}

final class TicketSubmitted extends OrderTicketEvent {
  const TicketSubmitted();
}

final class _TicketQuoteReceived extends OrderTicketEvent {
  const _TicketQuoteReceived(this.quote);

  final Quote quote;
}

final class _TicketPortfolioChanged extends OrderTicketEvent {
  const _TicketPortfolioChanged(this.portfolio);

  final Portfolio portfolio;
}

/// Market order ticket. Validation is live: it re-runs on every price tick
/// and every portfolio change, and submission is droppable so a double tap
/// can never place two orders.
class OrderTicketBloc extends Bloc<OrderTicketEvent, OrderTicketState> {
  OrderTicketBloc({
    required Instrument instrument,
    required OrderSide initialSide,
    required MarketDataRepository market,
    required PortfolioRepository portfolio,
  }) : _portfolio = portfolio,
       super(
         OrderTicketState(
           instrument: instrument,
           side: initialSide,
           wallet: portfolio.current.wallet,
           heldQuantity: portfolio.current.heldQuantity(instrument.symbol),
           quote: market.quote(instrument.symbol),
         ),
       ) {
    on<TicketSideChanged>(
      (e, emit) => emit(state.copyWith(side: e.side, saveFailed: false)),
    );
    on<TicketQuantityChanged>(
      (e, emit) =>
          emit(state.copyWith(quantityText: e.text, saveFailed: false)),
    );
    on<_TicketQuoteReceived>((e, emit) => emit(state.copyWith(quote: e.quote)));
    on<_TicketPortfolioChanged>(
      (e, emit) => emit(
        state.copyWith(
          wallet: e.portfolio.wallet,
          heldQuantity: e.portfolio.heldQuantity(state.instrument.symbol),
        ),
      ),
    );
    on<TicketSubmitted>(_onSubmitted, transformer: droppable());

    _quotes = market
        .watch(instrument.symbol)
        .listen((q) => add(_TicketQuoteReceived(q)));
    _portfolioChanges = portfolio.stream.listen(
      (p) => add(_TicketPortfolioChanged(p)),
    );
  }

  final PortfolioRepository _portfolio;
  late final StreamSubscription<Quote> _quotes;
  late final StreamSubscription<Portfolio> _portfolioChanges;

  Future<void> _onSubmitted(
    TicketSubmitted event,
    Emitter<OrderTicketState> emit,
  ) async {
    if (state.result != null) return;
    final attempted = state.copyWith(submitAttempted: true, saveFailed: false);
    final quantity = attempted.quantity;
    final shown = attempted.quote?.ltp;
    if (!attempted.canSubmit || quantity == null || shown == null) {
      emit(attempted);
      return;
    }
    emit(attempted.copyWith(isSubmitting: true));
    try {
      final result = await _portfolio.placeMarketOrder(
        PlaceOrderRequest(
          symbol: state.instrument.symbol,
          side: state.side,
          quantity: quantity,
          priceShownOnTicket: shown,
        ),
      );
      emit(state.copyWith(isSubmitting: false, result: result));
    } on OrderPersistenceException catch (error, stack) {
      AppLogger.error('Order not saved', error, stack);
      emit(state.copyWith(isSubmitting: false, saveFailed: true));
    }
  }

  @override
  Future<void> close() async {
    await _quotes.cancel();
    await _portfolioChanges.cancel();
    return super.close();
  }
}
