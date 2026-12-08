import 'package:zerotwoone_trade/core/constants/app_config.dart';

enum QuantityError { empty, notANumber, zero, tooLarge }

sealed class QuantityInput {
  const QuantityInput();

  /// Validates raw text from the quantity field. Input formatters already
  /// restrict typing to digits; this also guards pasted or programmatic text.
  factory QuantityInput.parse(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return const InvalidQuantity(QuantityError.empty);
    if (!_digits.hasMatch(text)) {
      return const InvalidQuantity(QuantityError.notANumber);
    }
    if (text.length > AppConfig.maxQuantityDigits) {
      return const InvalidQuantity(QuantityError.tooLarge);
    }
    final value = int.parse(text);
    if (value == 0) return const InvalidQuantity(QuantityError.zero);
    if (value > AppConfig.maxOrderQuantity) {
      return const InvalidQuantity(QuantityError.tooLarge);
    }
    return ValidQuantity(value);
  }

  static final RegExp _digits = RegExp(r'^\d+$');
}

final class ValidQuantity extends QuantityInput {
  const ValidQuantity(this.value);

  final int value;
}

final class InvalidQuantity extends QuantityInput {
  const InvalidQuantity(this.error);

  final QuantityError error;
}
