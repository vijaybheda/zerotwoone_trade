import 'package:zerotwoone_trade/core/money/money.dart';

/// Thrown when stored or bundled JSON does not match the expected shape.
class JsonFormatException implements Exception {
  const JsonFormatException(this.path, this.message);

  final String path;
  final String message;

  @override
  String toString() => 'JsonFormatException($path: $message)';
}

/// Strict, typed access to a decoded JSON object.
///
/// Every getter reports the exact path of a bad field, so a malformed asset
/// or document fails loudly instead of producing half-initialised models.
class JsonReader {
  JsonReader(Object? json, [this.path = r'$'])
    : _map = json is Map<String, Object?>
          ? json
          : throw JsonFormatException(path, 'expected an object');

  final Map<String, Object?> _map;
  final String path;

  bool has(String key) => _map[key] != null;

  String string(String key) {
    final value = _map[key];
    if (value is String && value.isNotEmpty) return value;
    throw JsonFormatException('$path.$key', 'expected a non-empty string');
  }

  String? optionalString(String key) {
    final value = _map[key];
    if (value == null) return null;
    if (value is String) return value.isEmpty ? null : value;
    throw JsonFormatException('$path.$key', 'expected a string');
  }

  int integer(String key) {
    final value = _map[key];
    if (value is int) return value;
    throw JsonFormatException('$path.$key', 'expected an integer');
  }

  int? optionalInteger(String key) => has(key) ? integer(key) : null;

  bool boolean(String key) {
    final value = _map[key];
    if (value is bool) return value;
    throw JsonFormatException('$path.$key', 'expected a boolean');
  }

  /// Money is always stored as integer paise inside the app's documents.
  Money paise(String key) => Money(integer(key));

  /// Bundled catalog prices are decimal strings such as `"2950.35"`.
  Money decimal(String key) {
    final money = Money.tryParse(string(key));
    if (money != null) return money;
    throw JsonFormatException('$path.$key', 'expected a decimal amount');
  }

  /// An https URL, or `null` if absent. Any other scheme is rejected.
  Uri? httpsUrl(String key) {
    final raw = optionalString(key);
    if (raw == null) return null;
    final uri = Uri.tryParse(raw);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return null;
    return uri;
  }

  T enumValue<T extends Enum>(String key, List<T> values, {T? fallback}) {
    final raw = _map[key];
    for (final value in values) {
      if (value.name == raw) return value;
    }
    if (fallback != null) return fallback;
    throw JsonFormatException('$path.$key', 'unknown value "$raw"');
  }

  JsonReader object(String key) => JsonReader(_map[key], '$path.$key');

  List<T> list<T>(String key, T Function(JsonReader item) read) {
    final value = _map[key];
    if (value is! List<Object?>) {
      throw JsonFormatException('$path.$key', 'expected a list');
    }
    return [
      for (var i = 0; i < value.length; i++)
        read(JsonReader(value[i], '$path.$key[$i]')),
    ];
  }

  List<String> stringList(String key) {
    final value = _map[key];
    if (value is! List<Object?>) {
      throw JsonFormatException('$path.$key', 'expected a list');
    }
    return [
      for (var i = 0; i < value.length; i++)
        if (value[i] case final String s when s.isNotEmpty)
          s
        else
          throw JsonFormatException('$path.$key[$i]', 'expected a string'),
    ];
  }
}
