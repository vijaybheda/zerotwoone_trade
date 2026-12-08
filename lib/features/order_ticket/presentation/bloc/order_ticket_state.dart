import 'package:equatable/equatable.dart';
import 'package:zerotwoone_trade/core/money/money.dart';
import 'package:zerotwoone_trade/core/money/quantity.dart';
import 'package:zerotwoone_trade/shared/market/models/instrument.dart';
import 'package:zerotwoone_trade/shared/market/models/quote.dart';
import 'package:zerotwoone_trade/shared/portfolio/models/order.dart';
import 'package:zerotwoone_trade/shared/portfolio/models/order_result.dart';

/// Why the ticket cannot be submitted right now.
enum TicketIssue {
  quantityEmpty,
  quantityNotANumber,
  quantityZero,
  quantityTooLarge,
  priceUnavailable,
  notTradable,
  insufficientFunds,
  insufficientHoldings,
}

class OrderTicketState extends Equatable {
  const OrderTicketState({
    required this.instrument,
    required this.side,
    required this.wallet,
    required this.heldQuantity,
    this.quantityText = '',
    this.quote,
    this.submitAttempted = false,
    this.isSubmitting = false,
    this.result,
    this.saveFailed = false,
  });

  final Instrument instrument;
  final OrderSide side;
  final String quantityText;
  final Quote? quote;
  final Money wallet;
  final int heldQuantity;
  final bool submitAttempted;
  final bool isSubmitting;

  /// Set once when the order completes; the view navigates on it.
  final OrderResult? result;

  /// Set when the order could not be saved; nothing was executed.
  final bool saveFailed;

  QuantityInput get _parsed => QuantityInput.parse(quantityText);

  int? get quantity => switch (_parsed) {
    ValidQuantity(:final value) => value,
    InvalidQuantity() => null,
  };

  /// Value at the current live price. Recomputed on every tick.
  Money? get estimatedValue {
    final q = quantity;
    final ltp = quote?.ltp;
    return q == null || ltp == null ? null : ltp.times(q);
  }

  /// The single most relevant problem, derived from current inputs, so it can
  /// never be stale: a price tick or a balance change re-evaluates it.
  TicketIssue? get issue {
    if (!instrument.isTradable) return TicketIssue.notTradable;
    switch (_parsed) {
      case InvalidQuantity(:final error):
        return switch (error) {
          QuantityError.empty => TicketIssue.quantityEmpty,
          QuantityError.notANumber => TicketIssue.quantityNotANumber,
          QuantityError.zero => TicketIssue.quantityZero,
          QuantityError.tooLarge => TicketIssue.quantityTooLarge,
        };
      case ValidQuantity(:final value):
        if (quote == null) return TicketIssue.priceUnavailable;
        if (side == OrderSide.sell && value > heldQuantity) {
          return TicketIssue.insufficientHoldings;
        }
        if (side == OrderSide.buy && estimatedValue! > wallet) {
          return TicketIssue.insufficientFunds;
        }
        return null;
    }
  }

  /// Errors appear once the user has typed or tried to submit, never on an
  /// untouched form.
  TicketIssue? get visibleIssue {
    final current = issue;
    if (current == TicketIssue.quantityEmpty && !submitAttempted) return null;
    return current;
  }

  bool get canSubmit => issue == null && !isSubmitting;

  OrderTicketState copyWith({
    OrderSide? side,
    String? quantityText,
    Quote? quote,
    Money? wallet,
    int? heldQuantity,
    bool? submitAttempted,
    bool? isSubmitting,
    OrderResult? result,
    bool? saveFailed,
  }) => OrderTicketState(
    instrument: instrument,
    side: side ?? this.side,
    quantityText: quantityText ?? this.quantityText,
    quote: quote ?? this.quote,
    wallet: wallet ?? this.wallet,
    heldQuantity: heldQuantity ?? this.heldQuantity,
    submitAttempted: submitAttempted ?? this.submitAttempted,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    result: result ?? this.result,
    saveFailed: saveFailed ?? this.saveFailed,
  );

  @override
  List<Object?> get props => [
    instrument,
    side,
    quantityText,
    quote,
    wallet,
    heldQuantity,
    submitAttempted,
    isSubmitting,
    result,
    saveFailed,
  ];
}
