import 'package:zerotwoone_trade/shared/market/models/quote.dart';

/// What order execution needs from the market: the live price, and whether a
/// symbol may be traded. Lets the portfolio be tested without a feed.
abstract interface class PriceSource {
  Quote? quote(String symbol);

  bool isTradable(String symbol);
}
