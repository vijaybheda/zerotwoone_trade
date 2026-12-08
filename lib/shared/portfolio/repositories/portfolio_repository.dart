import 'dart:async';
import 'dart:math';

import 'package:rxdart/rxdart.dart';
import 'package:zerotwoone_trade/core/constants/app_config.dart';
import 'package:zerotwoone_trade/core/json/json_reader.dart';
import 'package:zerotwoone_trade/core/logging/app_logger.dart';
import 'package:zerotwoone_trade/core/money/money.dart';
import 'package:zerotwoone_trade/core/storage/document_store.dart';
import 'package:zerotwoone_trade/core/storage/load_notice.dart';
import 'package:zerotwoone_trade/shared/market/repositories/price_source.dart';
import 'package:zerotwoone_trade/shared/portfolio/models/holding.dart';
import 'package:zerotwoone_trade/shared/portfolio/models/order.dart';
import 'package:zerotwoone_trade/shared/portfolio/models/order_result.dart';
import 'package:zerotwoone_trade/shared/portfolio/models/portfolio.dart';

/// Owns the wallet, holdings and order history.
///
/// Orders are executed one at a time under a lock, at the LTP read inside the
/// lock, and the new state is persisted before it is published. A failed
/// write leaves both disk and memory unchanged.
class PortfolioRepository {
  PortfolioRepository({
    required this._store,
    required this._prices,
    DateTime Function()? clock,
    Random? random,
  }) : _clock = clock ?? DateTime.now,
       _random = random ?? Random.secure();

  static const String document = 'portfolio.json';

  final DocumentStore _store;
  final PriceSource _prices;
  final DateTime Function() _clock;
  final Random _random;
  final BehaviorSubject<Portfolio> _portfolio = BehaviorSubject.seeded(
    Portfolio.initial,
  );
  Future<void> _lock = Future<void>.value();

  Stream<Portfolio> get stream => _portfolio.stream;

  Portfolio get current => _portfolio.value;

  Future<LoadNotice> load() async {
    try {
      final stored = await _store.read(document);
      if (stored == null) return LoadNotice.none;
      _portfolio.add(Portfolio.fromJson(JsonReader(stored.payload)));
      return stored.restoredFromBackup
          ? LoadNotice.restoredFromBackup
          : LoadNotice.none;
    } on Object catch (error, stack) {
      AppLogger.error('Portfolio unreadable, resetting', error, stack);
      _portfolio.add(Portfolio.initial);
      return LoadNotice.reset;
    }
  }

  /// Executes a market order at the current LTP.
  ///
  /// Returns [OrderFilled] or [OrderRejected]; rejected orders are recorded in
  /// the history too. Throws [OrderPersistenceException] if the result could
  /// not be saved, in which case nothing changed.
  Future<OrderResult> placeMarketOrder(PlaceOrderRequest request) =>
      _synchronized(() async {
        final before = current;
        final quote = _prices.quote(request.symbol);
        final OrderRejection? rejection;
        if (request.quantity <= 0 ||
            request.quantity > AppConfig.maxOrderQuantity) {
          rejection = OrderRejection.invalidQuantity;
        } else if (!_prices.isTradable(request.symbol)) {
          rejection = OrderRejection.notTradable;
        } else if (quote == null) {
          rejection = OrderRejection.marketUnavailable;
        } else if (request.side == OrderSide.buy &&
            quote.ltp.times(request.quantity) > before.wallet) {
          rejection = OrderRejection.insufficientFunds;
        } else if (request.side == OrderSide.sell &&
            request.quantity > before.heldQuantity(request.symbol)) {
          rejection = OrderRejection.insufficientHoldings;
        } else {
          rejection = null;
        }

        if (rejection != null || quote == null) {
          final order = _order(
            request,
            status: OrderStatus.rejected,
            rejection: rejection ?? OrderRejection.marketUnavailable,
            walletAfter: before.wallet,
          );
          await _commit(before.copyWith(orders: _prepend(before, order)));
          return OrderRejected(order);
        }

        final ltp = quote.ltp;
        final after = request.side == OrderSide.buy
            ? _applyBuy(before, request, ltp)
            : _applySell(before, request, ltp);
        final order = _order(
          request,
          status: OrderStatus.executed,
          executedPrice: ltp,
          walletAfter: after.wallet,
        );
        await _commit(after.copyWith(orders: _prepend(after, order)));
        return OrderFilled(
          order,
          heldAfter: current.heldQuantity(request.symbol),
        );
      });

  Future<void> reset() => _synchronized(() => _commit(Portfolio.initial));

  Future<void> debugCorrupt() => _store.debugCorrupt(document);

  Portfolio _applyBuy(Portfolio p, PlaceOrderRequest r, Money ltp) {
    final cost = ltp.times(r.quantity);
    final existing = p.holdingFor(r.symbol);
    final holdings = existing == null
        ? [
            ...p.holdings,
            Holding(symbol: r.symbol, quantity: r.quantity, totalCost: cost),
          ]
        : [
            for (final h in p.holdings)
              if (h.symbol == r.symbol)
                h.copyWith(
                  quantity: h.quantity + r.quantity,
                  totalCost: h.totalCost + cost,
                )
              else
                h,
          ];
    return p.copyWith(wallet: p.wallet - cost, holdings: holdings);
  }

  Portfolio _applySell(Portfolio p, PlaceOrderRequest r, Money ltp) {
    final proceeds = ltp.times(r.quantity);
    final existing = p.holdingFor(r.symbol)!;
    final remaining = existing.quantity - r.quantity;
    // Cost leaves the position pro rata; selling everything removes all of
    // it, so no residual paise are ever stranded.
    final costRemoved = remaining == 0
        ? existing.totalCost
        : Money(
            (existing.totalCost.paise * r.quantity * 2 + existing.quantity) ~/
                (existing.quantity * 2),
          );
    final holdings = [
      for (final h in p.holdings)
        if (h.symbol != r.symbol)
          h
        else if (remaining > 0)
          h.copyWith(
            quantity: remaining,
            totalCost: h.totalCost - costRemoved,
          ),
    ];
    return p.copyWith(
      wallet: p.wallet + proceeds,
      holdings: holdings,
      realisedPnl: p.realisedPnl + (proceeds - costRemoved),
    );
  }

  Order _order(
    PlaceOrderRequest request, {
    required OrderStatus status,
    required Money walletAfter,
    Money? executedPrice,
    OrderRejection? rejection,
  }) => Order(
    id: _newId(),
    symbol: request.symbol,
    side: request.side,
    quantity: request.quantity,
    priceShownOnTicket: request.priceShownOnTicket,
    executedPrice: executedPrice,
    placedAt: _clock().toUtc(),
    status: status,
    rejection: rejection,
    walletAfter: walletAfter,
  );

  List<Order> _prepend(Portfolio p, Order order) =>
      [order, ...p.orders].take(AppConfig.maxStoredOrders).toList();

  Future<void> _commit(Portfolio next) async {
    try {
      await _store.write(document, next.toJson());
    } on Object catch (error) {
      throw OrderPersistenceException(error);
    }
    _portfolio.add(next);
  }

  String _newId() {
    final time = _clock().millisecondsSinceEpoch.toRadixString(36);
    final noise = _random.nextInt(1 << 32).toRadixString(36).padLeft(7, '0');
    return '$time$noise'.toUpperCase();
  }

  Future<T> _synchronized<T>(Future<T> Function() action) {
    final result = _lock.then((_) => action());
    _lock = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<void> dispose() => _portfolio.close();
}
