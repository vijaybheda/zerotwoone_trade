import 'package:equatable/equatable.dart';
import 'package:zerotwoone_trade/core/money/money.dart';

/// A ratio in basis points (100 bps = 1%), computed with integer maths.
class BasisPoints extends Equatable implements Comparable<BasisPoints> {
  const BasisPoints(this.value);

  /// `part / whole`, rounded half away from zero. Zero when [whole] is zero.
  factory BasisPoints.of(Money part, Money whole) {
    if (whole.isZero) return zero;
    final scaled = part.paise * 10000;
    final denominator = whole.paise.abs();
    final quotient = scaled ~/ denominator;
    final remainder = scaled.remainder(denominator).abs() * 2;
    if (remainder < denominator) return BasisPoints(quotient);
    return BasisPoints(scaled.isNegative ? quotient - 1 : quotient + 1);
  }

  final int value;

  static const BasisPoints zero = BasisPoints(0);

  bool get isNegative => value < 0;

  bool get isPositive => value > 0;

  @override
  int compareTo(BasisPoints other) => value.compareTo(other.value);

  @override
  List<Object> get props => [value];
}
