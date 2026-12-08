import 'package:zerotwoone_trade/core/logging/app_logger.dart';
import 'package:zerotwoone_trade/core/storage/document_store.dart';
import 'package:zerotwoone_trade/core/storage/load_notice.dart';
import 'package:zerotwoone_trade/features/watchlist/repositories/watchlist_repository.dart';
import 'package:zerotwoone_trade/shared/market/repositories/market_data_repository.dart';
import 'package:zerotwoone_trade/shared/portfolio/repositories/portfolio_repository.dart';
import 'package:zerotwoone_trade/shared/settings/settings_repository.dart';

/// Every long-lived repository, created once at startup.
class AppDependencies {
  AppDependencies({
    required this.settings,
    required this.market,
    required this.portfolio,
    required this.watchlists,
    this.portfolioNotice = LoadNotice.none,
  });

  final SettingsRepository settings;
  final MarketDataRepository market;
  final PortfolioRepository portfolio;
  final WatchlistRepository watchlists;

  /// Result of reading the saved portfolio, shown once on the home screen.
  final LoadNotice portfolioNotice;

  static Future<AppDependencies> create({DocumentStore? store}) async {
    final documents = store ?? DocumentStore();
    final settings = SettingsRepository(documents);
    await settings.load();
    final market = MarketDataRepository(
      initialTicksPerSecond: settings.current.ticksPerSecond,
    );
    try {
      // Loading the catalog first lets saved data be checked against it.
      // On failure the market bloc shows a retry state.
      await market.start();
    } on CatalogLoadFailure catch (error, stack) {
      AppLogger.error('Catalog unavailable at startup', error, stack);
    }
    final portfolio = PortfolioRepository(store: documents, prices: market);
    final notice = await portfolio.load();
    return AppDependencies(
      settings: settings,
      market: market,
      portfolio: portfolio,
      watchlists: WatchlistRepository(
        documents,
        isKnownSymbol: (symbol) =>
            market.catalogOrNull?.contains(symbol) ?? true,
      ),
      portfolioNotice: notice,
    );
  }

  Future<void> dispose() async {
    await watchlists.flush();
    await Future.wait([market.dispose(), portfolio.dispose()]);
  }
}
