/// Every user-facing string. Widgets never contain literals, which keeps copy
/// reviewable in one place and makes localisation a mechanical change.
abstract final class AppStrings {
  static const String appName = '021 Trade';

  // Navigation
  static const String tabWatchlist = 'Watchlist';
  static const String tabMarkets = 'Markets';
  static const String tabHoldings = 'Holdings';
  static const String orders = 'Orders';
  static const String settings = 'Settings';

  // Common
  static const String retry = 'Try again';
  static const String cancel = 'Cancel';
  static const String save = 'Save';
  static const String create = 'Create';
  static const String delete = 'Delete';
  static const String rename = 'Rename';
  static const String undo = 'Undo';
  static const String done = 'Done';
  static const String close = 'Close';
  static const String buy = 'Buy';
  static const String sell = 'Sell';
  static const String live = 'Live';
  static const String paused = 'Paused';
  static const String somethingWentWrong = 'Something went wrong';
  static const String loading = 'Loading';
  static const String noValue = '—';

  // Markets
  static const String marketsEyebrow = 'LIVE PRICES';
  static const String marketsTitle = 'Markets';
  static const String marketsSubtitle =
      'Simulated NSE feed, updated in real time.';
  static const String searchHint = 'Search stocks, banks, sectors';
  static const String marketsNow = 'MARKETS NOW';
  static const String topGainers = 'TOP GAINERS';
  static const String topLosers = 'TOP LOSERS';
  static const String allStocks = 'ALL STOCKS';
  static const String noSearchResults = 'No stocks match your search';
  static const String noSearchResultsHint = 'Try a symbol, company or sector.';
  static const String catalogLoadFailed = 'Could not load the market';

  // Feed settings
  static const String feedSpeed = 'Feed speed';
  static const String feedSpeedHint = 'Ticks per second for each stock';
  static const String measuredRate = 'Measured';
  static const String ticksPerSecondSuffix = '/s';
  static const String pauseFeed = 'Pause feed';
  static const String resumeFeed = 'Resume feed';
  static const String feedSettings = 'Feed settings';
  static String ticksOption(double rate) => '${rate.toStringAsFixed(0)}/s';
  static String measuredTicks(double rate, int symbols) =>
      '${rate.toStringAsFixed(1)} ticks/s across $symbols instruments';
  static String measuredLine(double rate, int symbols) =>
      '$measuredRate: ${measuredTicks(rate, symbols)}';
  static String feedRateShort(double rate) =>
      '${rate.toStringAsFixed(0)} ticks/s';
  static const String addToWatchlist = 'Add to watchlist';
  static const String removeFromWatchlist = 'Remove from watchlist';
  static String addedToWatchlist(String symbol, String list) =>
      '$symbol added to $list';

  // Watchlist
  static const String watchlistEyebrow = 'YOUR LISTS';
  static const String newWatchlist = 'New watchlist';
  static const String renameWatchlist = 'Rename watchlist';
  static const String deleteWatchlist = 'Delete watchlist';
  static const String watchlistName = 'Watchlist name';
  static const String defaultWatchlistName = 'My Watchlist';
  static const String addStocks = 'Add stocks';
  static const String emptyWatchlistTitle = 'This watchlist is empty';
  static const String emptyWatchlistMessage =
      'Add stocks to follow their live prices here.';
  static const String watchlistFull = 'A watchlist can hold up to 50 stocks.';
  static const String watchlistLimit = 'You can have up to 10 watchlists.';
  static const String lastWatchlist = 'Keep at least one watchlist.';
  static const String nameRequired = 'Enter a name';
  static const String nameTaken = 'A watchlist with this name exists';
  static const String reorderHint = 'Drag to reorder';
  static String deleteWatchlistMessage(String name) =>
      'Delete "$name"? Its stocks stay available in Markets.';
  static String removedFromWatchlist(String symbol) =>
      '$symbol removed from watchlist';
  static String addSelected(int count) =>
      count == 0 ? 'Select stocks' : 'Add $count';

  // Order ticket
  static const String marketOrder = 'Market order';
  static const String quantity = 'Quantity';
  static const String quantityHint = 'Shares';
  static const String lastPrice = 'Last price';
  static const String estimatedValue = 'Estimated value';
  static const String availableBalance = 'Available balance';
  static const String sharesHeld = 'Shares held';
  static const String marketOrderNote =
      'Market orders fill at the live price at the moment you submit. '
      'The value above updates with every tick.';
  static const String placingOrder = 'Placing order';
  static const String qtyEmpty = 'Enter a quantity';
  static const String qtyNotANumber = 'Use whole numbers only';
  static const String qtyZero = 'Quantity must be at least 1';
  static const String qtyTooLarge = 'Maximum 1,00,000 shares per order';
  static const String priceUnavailable = 'Waiting for a live price';
  static const String notTradable = 'Indices cannot be traded';
  static String insufficientFunds(String need, String have) =>
      'Insufficient balance. Need $need, have $have.';
  static String insufficientHoldings(int held) => held == 0
      ? 'You do not hold this stock'
      : 'You hold only $held ${held == 1 ? 'share' : 'shares'}';
  static String submitLabel(String side, String symbol) => '$side $symbol';

  // Confirmation
  static const String orderFilled = 'Order executed';
  static const String orderRejected = 'Order rejected';
  static const String executedPrice = 'Executed price';
  static const String orderValue = 'Order value';
  static const String balanceAfter = 'Balance after';
  static const String holdingAfter = 'Holding after';
  static const String viewHoldings = 'View holdings';
  static const String viewOrders = 'View orders';
  static const String backToTicket = 'Back to ticket';
  static String priceMoved(String shown, String executed) =>
      'Price moved from $shown to $executed while you submitted.';
  static String filledSummary(String side, int qty, String symbol) =>
      '$side $qty × $symbol';

  // Holdings
  static const String holdingsEyebrow = 'PORTFOLIO';
  static const String holdingsTitle = 'Holdings';
  static const String currentValue = 'Current value';
  static const String invested = 'Invested';
  static const String totalPnl = 'Total P&L';
  static const String daysPnl = "Day's P&L";
  static const String cashBalance = 'Cash balance';
  static const String realisedPnl = 'Realised P&L';
  static const String avgCost = 'Avg';
  static const String valueLabel = 'Value';
  static const String ltp = 'LTP';
  static const String sortBy = 'Sort';
  static const String sortPnl = 'P&L';
  static const String sortValue = 'Value';
  static const String sortName = 'Name';
  static const String emptyHoldingsTitle = 'No holdings yet';
  static const String emptyHoldingsMessage =
      'Buy a stock from Markets or your watchlist to start.';
  static const String browseMarkets = 'Browse markets';
  static String sharesCount(int qty) => '$qty ${qty == 1 ? 'share' : 'shares'}';

  // Orders
  static const String ordersEyebrow = 'HISTORY';
  static const String ordersTitle = 'Orders';
  static const String emptyOrdersTitle = 'No orders yet';
  static const String emptyOrdersMessage = 'Orders you place appear here.';
  static const String executed = 'Executed';
  static const String rejected = 'Rejected';
  static const String rejectedFunds = 'Insufficient balance at execution';
  static const String rejectedHoldings = 'Not enough shares at execution';
  static const String rejectedMarket = 'No live price at execution';
  static const String rejectedOther = 'Could not be executed';

  // Settings
  static const String appearance = 'APPEARANCE';
  static const String market = 'MARKET';
  static const String data = 'DATA';
  static const String about = 'ABOUT';
  static const String theme = 'Theme';
  static const String themeSystem = 'System';
  static const String themeLight = 'Light';
  static const String themeDark = 'Dark';
  static const String clearImageCache = 'Clear logo cache';
  static const String clearImageCacheHint = 'Logos download again on demand';
  static const String imageCacheCleared = 'Logo cache cleared';
  static const String resetPortfolio = 'Reset portfolio';
  static const String resetPortfolioHint =
      'Restore ₹10,00,000 and clear orders';
  static const String resetPortfolioConfirm =
      'This clears all holdings and orders and restores the starting balance.';
  static const String portfolioReset = 'Portfolio reset';
  static const String simulateCorruption = 'Simulate corrupted storage';
  static const String simulateCorruptionHint =
      'Debug only. Restart to see backup recovery';
  static const String corruptionArmed =
      'Storage corrupted. Restart the app to see recovery.';
  static const String resetFailed = 'Could not reset. Try again.';
  static const String licenses = 'Open-source licences';
  static const String version = 'Version';
  static const String brandAttribution =
      '021 brand assets belong to 021 Trade. Prices are simulated.';

  // Storage notices
  static const String restoredFromBackup =
      'Your data was restored from the last good backup.';
  static const String dataReset = 'Saved data could not be read and was reset.';
  static const String saveFailed =
      'Could not save. Your last change may be lost.';
}
