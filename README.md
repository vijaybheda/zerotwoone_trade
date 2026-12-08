# 021 Trade

A Flutter trading app built for the 021 assignment: multiple watchlists, a
live mock market feed, a Buy/Sell market-order ticket and a live holdings
view. Prices are simulated; everything else behaves like a real app —
persistence survives crashes, money is exact, and the UI stays smooth at
stress tick rates.

<!-- CI badge after first push
[![CI](https://github.com/vijaybheda/zerotwoone_trade/actions/workflows/ci.yml/badge.svg)](https://github.com/vijaybheda/zerotwoone_trade/actions/workflows/ci.yml)
-->

## Walkthrough video

Short end-to-end demo of watchlists, live prices, buy/sell ticket and holdings:

**[021 Trade — assessment walkthrough](https://drive.google.com/file/d/1N5Rkb6VswkffDCj2pRXoL3NXu-NFupEu/view?usp=sharing)**

## Screenshots

| Watchlist | Create list | Markets | Feed settings |
|---|---|---|---|
| <img src="docs/screenshots/watchlist-dark.png" width="180" alt="Watchlist with live prices"> | <img src="docs/screenshots/watchlist-create-dark.png" width="180" alt="New watchlist dialog"> | <img src="docs/screenshots/markets-dark.png" width="180" alt="Markets live overview"> | <img src="docs/screenshots/feed-settings-dark.png" width="180" alt="Feed tick rate settings"> |

| Order ticket | Confirmation | Orders | Holdings |
|---|---|---|---|
| <img src="docs/screenshots/ticket-dark.png" width="180" alt="Buy market order ticket"> | <img src="docs/screenshots/order-confirmation-dark.png" width="180" alt="Order executed confirmation"> | <img src="docs/screenshots/orders-dark.png" width="180" alt="Order history"> | <img src="docs/screenshots/holdings-dark.png" width="180" alt="Holdings with live P and L"> |

## Run

```bash
flutter pub get
flutter run
```

No extra setup, keys or backend. Tested on Android (Pixel 7a, API 37) and
macOS; iOS builds from the same code. Flutter stable 3.50 / Dart 3.14.

```bash
flutter analyze   # very_good_analysis, strict casts/inference/raw types
```

Release APK: `flutter build apk --release --split-per-abi`.

## What is where

| Feature | Screen | Core logic | Tests |
|---|---|---|---|
| Watchlists | `features/watchlist/presentation/views/watchlist_screen.dart` | `WatchlistBloc`, `WatchlistRepository` | `watchlist_bloc_test.dart` |
| Live prices | `features/markets/presentation/views/markets_screen.dart` | `MockFeedEngine`, `MarketDataRepository`, `MarketBloc` | `mock_feed_engine_test.dart`, `live_quote_price_test.dart` |
| Buy/Sell ticket | `features/order_ticket/presentation/views/order_ticket_screen.dart` | `OrderTicketBloc`, `PortfolioRepository.placeMarketOrder` | `order_ticket_state_test.dart`, `portfolio_repository_test.dart` |
| Holdings | `features/holdings/presentation/views/holdings_screen.dart` | `HoldingsBloc` | `holdings_bloc_test.dart` |
| Order history | `features/orders/presentation/views/orders_screen.dart` | `OrdersCubit` | covered by portfolio tests |

The ten required stocks (RELIANCE, TCS, INFY, HDFCBANK, ICICIBANK, SBIN, ITC,
LT, BHARTIARTL, AXISBANK) are the only tradable instruments. NIFTY 50, NIFTY
BANK and SENSEX also tick on the Markets screen for context; they cannot be
added to watchlists or traded. Reference data lives in
`assets/data/instruments.json` (ISIN, sector, tick size, previous close,
52-week range, market cap, logo URL).

## Architecture

```mermaid
flowchart LR
  subgraph UI
    W[Watchlist] --- M[Markets] --- T[Ticket] --- H[Holdings]
  end
  subgraph Blocs
    MB[MarketBloc]
    WB[WatchlistBloc]
    TB[OrderTicketBloc]
    HB[HoldingsBloc]
  end
  subgraph Data
    MDR[MarketDataRepository] --> ENG[MockFeedEngine]
    PR[PortfolioRepository]
    WR[WatchlistRepository]
    DS[(DocumentStore)]
  end
  UI --> Blocs
  MB --> MDR
  TB --> MDR & PR
  HB --> MDR & PR
  WB --> WR
  PR & WR --> DS
  PR -. "LTP at submit" .-> MDR
```

```
lib/
  app/            composition root, home shell, lifecycle
  core/           money, JSON, storage, theme, navigation, strings
  shared/         market feed, portfolio, settings (used by several features)
  features/       watchlist, markets, order_ticket, holdings, orders, settings
  ui/             design system: atoms → molecules → organisms
```

State management is BLoC throughout. Repositories own data and streams;
blocs turn them into UI state; widgets never read repositories for anything
that changes over time.

## Realtime behaviour

- **One feed.** A single `Timer.periodic` drives a pure `MockFeedEngine`.
  Every screen, the ticket and order execution read the same quotes.
- **Exact tick rate.** The engine converts elapsed time into ticks with a
  fractional carry, so 2.5 ticks/s really is 2.5/s; timer drift is absorbed
  through `timer.tick`. The Live chip shows the *measured* rate.
- **Realistic prices.** Moves of about ±0.04% snapped to the tick size, kept
  inside the ±20% circuit band, with a gentle pull back toward the previous
  close beyond ±3%. OHLC, volume and bid/ask are maintained.
- **Conflation.** Snapshots to the UI are throttled to one per frame (16 ms,
  trailing), so a 20 ticks/s × 13 instruments feed (260 ticks/s) still causes
  at most 60 UI updates a second.
- **Rebuild isolation.** Each row selects only its own `Quote`
  (`BlocSelector`). Quotes compare by `(symbol, seq)`, so a tick on RELIANCE
  rebuilds RELIANCE's price column and nothing else. Rows sit behind
  `RepaintBoundary`; the avatar and name are outside the selector. A widget
  test asserts that ticking one symbol never rebuilds another.
- **Reorder safety.** Rows are keyed by symbol and select by symbol, so a
  dragged row carries its own binding — no stale prices on the wrong row.
- **Lifecycle.** The feed pauses when the app is backgrounded and resumes on
  return (unless the user paused it), and the UI reads the latest snapshot,
  so prices are never stale. Only the visible tab is built.

Tick rate: tap the Live chip (or Settings → Feed settings) and choose 1, 2,
5, 10 or 20 ticks/s per instrument. The choice persists.

## Money

All amounts are integer paise (`Money`), percentages are integer basis points
(`BasisPoints`, rounded half away from zero). Prices in the catalog are
decimal strings parsed without floating point. Average cost is derived from
the exact total cost, so it never drifts; a partial sell removes cost pro
rata and a full sell removes all of it. Display uses Indian grouping
(`₹10,00,000.00`) and a true minus sign.

## Orders

The ticket validates live — every tick and every portfolio change re-runs
validation, so "insufficient balance" appears or clears as the price moves.
Submission is `droppable`, so a double tap can never place two orders. The
repository executes under a lock at the LTP read *inside* the lock, checks
funds or holdings again against fresh state, persists, and only then
publishes. If the price moved between the ticket and execution, the
confirmation says so. Rejected orders are recorded in history.

## Persistence and failure handling

`DocumentStore` writes small JSON documents (portfolio, watchlists, settings):

- an envelope with schema version and SHA-256 checksum detects truncated or
  edited files;
- writes go to a temp file, are flushed, then atomically renamed;
- the last verified copy is kept as `.bak` and used if the primary is bad
  (the user is told their data was restored);
- writes to a document are serialised; a failed write never blocks the next.

If an order cannot be saved, nothing changes in memory either and the ticket
shows an error. Watchlist symbols that are no longer in the catalog are
dropped on load. Settings → *Simulate corrupted storage* (debug builds only)
demonstrates backup recovery after a restart.

## Security and privacy

- No secrets, keys or accounts. The only network traffic is HTTPS logo
  downloads; Android forbids cleartext via a network security config, and
  URLs from data are accepted only if they are `https`.
- `allowBackup=false` plus data-extraction rules keep portfolio data off cloud
  backups and device transfers.
- Debug tooling (bloc error logging, the corruption switch) only runs when
  `kDebugMode` is true.

## Design

Colours, type and layout follow the 021 Trade app: warm gold accent, neutral
zinc surfaces, Manrope for UI text and DejaVu Sans Mono with tabular figures
for prices so digits never jitter. Light, dark and system themes are
supported (Settings → Theme, persisted); both palettes are checked for WCAG
AA contrast in tests. Logos load through `fast_cached_network_image` with a
progress ring while loading and a coloured monogram if they fail.

## Trade-offs and next steps

- The feed is simulated in-process; a real feed would sit behind the same
  `MarketDataRepository` interface (WebSocket with reconnection).
- Orders are market-only and fill fully at LTP; limit orders, partial fills
  and brokerage charges would extend `PortfolioRepository`.
- Storage is JSON documents, which suits this size; a large order history
  would move to SQLite.

## Credits

Manrope (SIL OFL) and DejaVu Sans Mono (Bitstream Vera licence) are bundled;
licences are in `assets/fonts/` and shown under Settings → Open-source
licences. 021 brand assets belong to 021 Trade. Prices are simulated.
