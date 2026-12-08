import 'package:zerotwoone_trade/core/money/basis_points.dart';
import 'package:zerotwoone_trade/core/money/money.dart';

/// Display formatting for money, percentages and counts in Indian notation
/// (`₹12,34,567.89`, `1.2L`, `3.4Cr`). Integer maths only.
abstract final class MoneyFormatter {
  static const String rupee = '₹';
  static const String minus = '−';

  /// `₹2,950.35`; with [signed], `+₹12.30` / `−₹12.30`.
  static String format(Money money, {bool signed = false}) {
    final body = '$rupee${amount(money.abs())}';
    return _withSign(body, money.paise, signed: signed);
  }

  /// `2,950.35` without the currency symbol, for dense price columns.
  static String amount(Money money) {
    final abs = money.paise.abs();
    final rupees = groupDigits(abs ~/ 100);
    final paise = (abs % 100).toString().padLeft(2, '0');
    final body = '$rupees.$paise';
    return money.isNegative ? '$minus$body' : body;
  }

  /// `+1.25%`, `−0.40%`, `0.00%`.
  static String percent(BasisPoints bps, {bool signed = true}) {
    final abs = bps.value.abs();
    final body = '${abs ~/ 100}.${(abs % 100).toString().padLeft(2, '0')}%';
    return _withSign(body, bps.value, signed: signed);
  }

  /// Short form for index tiles: `24.1k`, `1.3L`, `2.5Cr` (no symbol).
  static String compact(Money money) {
    final paise = money.paise.abs();
    final String body;
    if (paise >= 1000000000) {
      body = '${_oneDecimal(paise, 1000000000)}Cr';
    } else if (paise >= 10000000) {
      body = '${_oneDecimal(paise, 10000000)}L';
    } else if (paise >= 100000) {
      body = '${_oneDecimal(paise, 100000)}k';
    } else {
      return amount(money);
    }
    return money.isNegative ? '$minus$body' : body;
  }

  /// Counts such as volume: `9,820`, `1.2L`, `3.4Cr`.
  static String count(int value) {
    if (value >= 10000000) return '${_oneDecimal(value, 10000000)}Cr';
    if (value >= 100000) return '${_oneDecimal(value, 100000)}L';
    return groupDigits(value);
  }

  /// Market capitalisation held in crores: `₹13,12,000 Cr`.
  static String crores(int crores) => '$rupee${groupDigits(crores)} Cr';

  /// Indian digit grouping: 1234567 → `12,34,567`.
  static String groupDigits(int value) {
    final digits = value.abs().toString();
    final sign = value.isNegative ? minus : '';
    if (digits.length <= 3) return '$sign$digits';
    final head = digits.substring(0, digits.length - 3);
    final tail = digits.substring(digits.length - 3);
    final groups = <String>[];
    for (var end = head.length; end > 0; end -= 2) {
      groups.insert(0, head.substring(end - 2 < 0 ? 0 : end - 2, end));
    }
    return '$sign${groups.join(',')},$tail';
  }

  static String _oneDecimal(int value, int divisor) {
    final tenths = (value * 10 + divisor ~/ 2) ~/ divisor;
    return '${tenths ~/ 10}.${tenths % 10}';
  }

  static String _withSign(String body, int raw, {required bool signed}) {
    if (raw < 0) return '$minus$body';
    if (signed && raw > 0) return '+$body';
    return body;
  }
}
