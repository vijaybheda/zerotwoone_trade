import 'package:equatable/equatable.dart';
import 'package:zerotwoone_trade/core/money/money.dart';
import 'package:zerotwoone_trade/shared/portfolio/models/order.dart';

class PlaceOrderRequest extends Equatable {
  const PlaceOrderRequest({
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.priceShownOnTicket,
  });

  final String symbol;
  final OrderSide side;
  final int quantity;

  /// The LTP the user saw when tapping submit; execution may differ.
  final Money priceShownOnTicket;

  @override
  List<Object> get props => [symbol, side, quantity, priceShownOnTicket];
}

sealed class OrderResult {
  const OrderResult(this.order);

  final Order order;
}

final class OrderFilled extends OrderResult {
  const OrderFilled(super.order, {required this.heldAfter});

  final int heldAfter;
}

final class OrderRejected extends OrderResult {
  const OrderRejected(super.order);

  OrderRejection get reason => order.rejection!;
}

/// The order could not be persisted; nothing changed.
class OrderPersistenceException implements Exception {
  const OrderPersistenceException(this.cause);

  final Object cause;
}
