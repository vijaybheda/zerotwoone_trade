import 'package:zerotwoone_trade/core/constants/app_config.dart';
import 'package:zerotwoone_trade/core/json/json_reader.dart';
import 'package:zerotwoone_trade/core/money/money.dart';
import 'package:zerotwoone_trade/shared/portfolio/models/holding.dart';
import 'package:zerotwoone_trade/shared/portfolio/models/order.dart';
import 'package:equatable/equatable.dart';

/// Wallet, holdings and order history, persisted as one document so they can
/// never disagree with each other after a crash.
class Portfolio extends Equatable {
  const Portfolio({
    required this.wallet,
    required this.holdings,
    required this.orders,
    required this.realisedPnl,
  });

  factory Portfolio.fromJson(JsonReader json) {
    final wallet = json.paise('walletPaise');
    if (wallet.isNegative) {
      throw JsonFormatException('${json.path}.walletPaise', 'negative');
    }
    return Portfolio(
      wallet: wallet,
      holdings: json.list('holdings', Holding.fromJson),
      orders: json.list('orders', Order.fromJson),
      realisedPnl: json.paise('realisedPnlPaise'),
    );
  }

  static const Portfolio initial = Portfolio(
    wallet: Money(AppConfig.startingWalletPaise),
    holdings: [],
    orders: [],
    realisedPnl: Money.zero,
  );

  final Money wallet;

  /// Open positions in the order they were first bought.
  final List<Holding> holdings;

  /// Newest first.
  final List<Order> orders;

  /// Profit or loss booked by sells, measured against average cost.
  final Money realisedPnl;

  Holding? holdingFor(String symbol) {
    for (final holding in holdings) {
      if (holding.symbol == symbol) return holding;
    }
    return null;
  }

  int heldQuantity(String symbol) => holdingFor(symbol)?.quantity ?? 0;

  Portfolio copyWith({
    Money? wallet,
    List<Holding>? holdings,
    List<Order>? orders,
    Money? realisedPnl,
  }) => Portfolio(
    wallet: wallet ?? this.wallet,
    holdings: holdings ?? this.holdings,
    orders: orders ?? this.orders,
    realisedPnl: realisedPnl ?? this.realisedPnl,
  );

  Map<String, Object?> toJson() => {
    'walletPaise': wallet.paise,
    'holdings': [for (final h in holdings) h.toJson()],
    'orders': [for (final o in orders) o.toJson()],
    'realisedPnlPaise': realisedPnl.paise,
  };

  @override
  List<Object> get props => [wallet, holdings, orders, realisedPnl];
}
