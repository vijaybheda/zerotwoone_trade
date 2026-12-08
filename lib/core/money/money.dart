import 'package:equatable/equatable.dart';

/// An amount of Indian rupees held as integer paise (₹1 = 100 paise).
///
/// Floating point never touches money: every price, value and balance in the
/// app is a [Money], so sums and averages are exact.
class Money extends Equatable implements Comparable<Money> {
  const Money(this.paise);

  final int paise;

  static const Money zero = Money(0);

  static final RegExp _decimal = RegExp(r'^(\d{1,13})(?:\.(\d{1,2}))?$');

  /// Parses a non-negative decimal rupee string such as `"2950.35"`.
  ///
  /// Returns `null` for anything else: signs, exponents, more than two
  /// decimals, separators or values too large to hold safely.
  static Money? tryParse(String raw) {
    final match = _decimal.firstMatch(raw.trim());
    if (match == null) return null;
    final rupees = int.parse(match.group(1)!);
    final fraction = (match.group(2) ?? '').padRight(2, '0');
    return Money(rupees * 100 + int.parse(fraction));
  }

  Money operator +(Money other) => Money(paise + other.paise);

  Money operator -(Money other) => Money(paise - other.paise);

  Money operator -() => Money(-paise);

  bool operator >(Money other) => paise > other.paise;

  bool operator <(Money other) => paise < other.paise;

  bool operator >=(Money other) => paise >= other.paise;

  bool operator <=(Money other) => paise <= other.paise;

  Money times(int quantity) => Money(paise * quantity);

  Money abs() => Money(paise.abs());

  bool get isNegative => paise < 0;

  bool get isPositive => paise > 0;

  bool get isZero => paise == 0;

  @override
  int compareTo(Money other) => paise.compareTo(other.paise);

  @override
  List<Object> get props => [paise];

  @override
  String toString() => 'Money($paise)';
}
