import 'package:zerotwoone_trade/core/json/json_reader.dart';
import 'package:zerotwoone_trade/core/money/money.dart';
import 'package:equatable/equatable.dart';

/// An open position. Cost is tracked as the exact total paid, so the average
/// cost is derived and never accumulates rounding error.
class Holding extends Equatable {
  const Holding({
    required this.symbol,
    required this.quantity,
    required this.totalCost,
  });

  factory Holding.fromJson(JsonReader json) {
    final quantity = json.integer('quantity');
    if (quantity <= 0) {
      throw JsonFormatException('${json.path}.quantity', 'must be positive');
    }
    return Holding(
      symbol: json.string('symbol'),
      quantity: quantity,
      totalCost: json.paise('totalCostPaise'),
    );
  }

  final String symbol;
  final int quantity;
  final Money totalCost;

  /// Average cost per share, rounded to the nearest paisa for display.
  Money get averageCost => Money((totalCost.paise / quantity).round());

  Money marketValue(Money ltp) => ltp.times(quantity);

  Money pnl(Money ltp) => marketValue(ltp) - totalCost;

  Holding copyWith({int? quantity, Money? totalCost}) => Holding(
    symbol: symbol,
    quantity: quantity ?? this.quantity,
    totalCost: totalCost ?? this.totalCost,
  );

  Map<String, Object?> toJson() => {
    'symbol': symbol,
    'quantity': quantity,
    'totalCostPaise': totalCost.paise,
  };

  @override
  List<Object> get props => [symbol, quantity, totalCost];
}
