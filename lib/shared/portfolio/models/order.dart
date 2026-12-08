import 'package:equatable/equatable.dart';
import 'package:zerotwoone_trade/core/json/json_reader.dart';
import 'package:zerotwoone_trade/core/money/money.dart';

enum OrderSide { buy, sell }

enum OrderStatus { executed, rejected }

enum OrderRejection {
  insufficientFunds,
  insufficientHoldings,
  marketUnavailable,
  notTradable,
  invalidQuantity,
}

/// One market order, executed or rejected, as stored in the order history.
class Order extends Equatable {
  const Order({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.priceShownOnTicket,
    required this.placedAt,
    required this.status,
    required this.walletAfter,
    this.executedPrice,
    this.rejection,
  });

  factory Order.fromJson(JsonReader json) {
    final status = json.enumValue('status', OrderStatus.values);
    return Order(
      id: json.string('id'),
      symbol: json.string('symbol'),
      side: json.enumValue('side', OrderSide.values),
      quantity: json.integer('quantity'),
      priceShownOnTicket: json.paise('priceShownOnTicketPaise'),
      executedPrice: json.has('executedPricePaise')
          ? json.paise('executedPricePaise')
          : null,
      placedAt: DateTime.fromMillisecondsSinceEpoch(
        json.integer('placedAtMs'),
        isUtc: true,
      ),
      status: status,
      rejection: status == OrderStatus.rejected
          ? json.enumValue('rejection', OrderRejection.values)
          : null,
      walletAfter: json.paise('walletAfterPaise'),
    );
  }

  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;
  final Money priceShownOnTicket;

  /// The LTP at the instant of execution; `null` when rejected.
  final Money? executedPrice;
  final DateTime placedAt;
  final OrderStatus status;
  final OrderRejection? rejection;
  final Money walletAfter;

  bool get isExecuted => status == OrderStatus.executed;

  /// Executed value, or the value implied by the ticket price if rejected.
  Money get value => (executedPrice ?? priceShownOnTicket).times(quantity);

  /// Executed minus shown price per share; zero when they match.
  Money get priceMove =>
      executedPrice == null ? Money.zero : executedPrice! - priceShownOnTicket;

  Map<String, Object?> toJson() => {
    'id': id,
    'symbol': symbol,
    'side': side.name,
    'quantity': quantity,
    'priceShownOnTicketPaise': priceShownOnTicket.paise,
    if (executedPrice != null) 'executedPricePaise': executedPrice!.paise,
    'placedAtMs': placedAt.millisecondsSinceEpoch,
    'status': status.name,
    if (rejection != null) 'rejection': rejection!.name,
    'walletAfterPaise': walletAfter.paise,
  };

  @override
  List<Object?> get props => [id, status];
}
