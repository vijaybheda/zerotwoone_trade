import 'package:zerotwoone_trade/core/constants/app_strings.dart';
import 'package:zerotwoone_trade/shared/portfolio/models/order.dart';

String orderRejectionText(OrderRejection reason) => switch (reason) {
  OrderRejection.insufficientFunds => AppStrings.rejectedFunds,
  OrderRejection.insufficientHoldings => AppStrings.rejectedHoldings,
  OrderRejection.marketUnavailable => AppStrings.rejectedMarket,
  OrderRejection.notTradable => AppStrings.notTradable,
  OrderRejection.invalidQuantity => AppStrings.rejectedOther,
};
