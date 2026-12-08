import 'package:equatable/equatable.dart';
import 'package:zerotwoone_trade/core/money/basis_points.dart';
import 'package:zerotwoone_trade/core/money/money.dart';

enum PriceDirection { up, down, flat }

/// A point-in-time market quote. [seq] increases with every tick of the
/// symbol, so equality (and therefore widget rebuilds) changes per tick.
class Quote extends Equatable {
  const Quote({
    required this.symbol,
    required this.ltp,
    required this.open,
    required this.high,
    required this.low,
    required this.prevClose,
    required this.volume,
    required this.bid,
    required this.ask,
    required this.bidQuantity,
    required this.askQuantity,
    required this.direction,
    required this.seq,
    required this.lastTradedAt,
  });

  final String symbol;
  final Money ltp;
  final Money open;
  final Money high;
  final Money low;
  final Money prevClose;
  final int volume;
  final Money bid;
  final Money ask;
  final int bidQuantity;
  final int askQuantity;

  /// Direction of the most recent tick, used for the flash animation.
  final PriceDirection direction;
  final int seq;
  final DateTime lastTradedAt;

  /// Day change against the previous close.
  Money get change => ltp - prevClose;

  BasisPoints get changeBps => BasisPoints.of(change, prevClose);

  @override
  List<Object> get props => [symbol, seq];
}
