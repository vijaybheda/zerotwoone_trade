/// Tunable limits and timings. Business rules read from here, never from
/// literals scattered through the code.
abstract final class AppConfig {
  /// Must match `version` in pubspec.yaml.
  static const String appVersion = '1.0.0';

  /// ₹10,00,000 virtual balance, in paise.
  static const int startingWalletPaise = 100000000;

  static const int maxOrderQuantity = 100000;
  static const int maxQuantityDigits = 6;

  static const Duration feedInterval = Duration(milliseconds: 50);
  static const Duration snapshotThrottle = Duration(milliseconds: 16);
  static const double defaultTicksPerSecond = 2;
  static const List<double> tickRateOptions = [1, 2, 5, 10, 20];

  /// Prices are clamped to ±20% of the previous close (exchange circuit band).
  static const int circuitBandBps = 2000;

  static const int maxWatchlists = 10;
  static const int maxWatchlistNameLength = 24;
  static const int maxSymbolsPerWatchlist = 50;
  static const Duration watchlistSaveDebounce = Duration(milliseconds: 300);

  static const int documentSchemaVersion = 2;
  static const int catalogSchemaVersion = 2;

  static const String imageCacheDirectory = 'image_cache';
  static const Duration imageCacheRetention = Duration(days: 7);

  static const int moversCount = 4;

  /// Order history is capped so the portfolio document stays small.
  static const int maxStoredOrders = 500;
}
