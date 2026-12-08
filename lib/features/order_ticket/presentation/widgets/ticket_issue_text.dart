import 'package:zerotwoone_trade/core/constants/app_strings.dart';
import 'package:zerotwoone_trade/core/money/money_formatter.dart';
import 'package:zerotwoone_trade/features/order_ticket/presentation/bloc/order_ticket_state.dart';

/// User-facing explanation for a [TicketIssue], using live figures.
String ticketIssueText(TicketIssue issue, OrderTicketState state) =>
    switch (issue) {
      TicketIssue.quantityEmpty => AppStrings.qtyEmpty,
      TicketIssue.quantityNotANumber => AppStrings.qtyNotANumber,
      TicketIssue.quantityZero => AppStrings.qtyZero,
      TicketIssue.quantityTooLarge => AppStrings.qtyTooLarge,
      TicketIssue.priceUnavailable => AppStrings.priceUnavailable,
      TicketIssue.notTradable => AppStrings.notTradable,
      TicketIssue.insufficientFunds => AppStrings.insufficientFunds(
        MoneyFormatter.format(state.estimatedValue!),
        MoneyFormatter.format(state.wallet),
      ),
      TicketIssue.insufficientHoldings => AppStrings.insufficientHoldings(
        state.heldQuantity,
      ),
    };

extension TicketIssueKind on TicketIssue {
  /// Quantity problems render under the field; the rest under the summary.
  bool get isQuantityIssue => switch (this) {
    TicketIssue.quantityEmpty ||
    TicketIssue.quantityNotANumber ||
    TicketIssue.quantityZero ||
    TicketIssue.quantityTooLarge => true,
    _ => false,
  };
}
