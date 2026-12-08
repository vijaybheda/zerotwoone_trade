# 021 Trade

<p align="center">
  <img src="assets/images/logo_021.png" alt="021 Trade logo" width="120" />
</p>

<p align="center">
  <strong>Watchlists, live mock prices, market orders and holdings — local-first Flutter trading UI</strong>
</p>

<p align="center">
  <a href="https://github.com/vijaybheda/zerotwoone_trade">
    <img src="https://img.shields.io/badge/GitHub-zerotwoone__trade-181717?style=for-the-badge&logo=github&logoColor=white" alt="GitHub Repository" />
  </a>
  <a href="#walkthrough-video">
    <img src="https://img.shields.io/badge/Walkthrough-Video-EA4335?style=for-the-badge" alt="Walkthrough video" />
  </a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.50-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter Version" />
  <img src="https://img.shields.io/badge/Dart-3.14-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart Version" />
  <img src="https://img.shields.io/badge/Architecture-Feature--first-4CAF50?style=for-the-badge" alt="Architecture" />
  <img src="https://img.shields.io/badge/State-BLoC%20%2F%20Cubit-8E24AA?style=for-the-badge" alt="State Management" />
  <img src="https://img.shields.io/badge/Typography-Manrope-A57D2D?style=for-the-badge" alt="Typography" />
  <img src="https://img.shields.io/badge/Platforms-Android%20%7C%20iOS%20%7C%20macOS-FF6F00?style=for-the-badge" alt="Platforms" />
</p>

---

## Overview

**021 Trade** is a Flutter trading assignment app: multiple watchlists, a continuously updating mock market feed, a Buy/Sell market-order ticket, and a live holdings view with P&L.

Built with **Flutter 3.50** (stable) and a **feature-first** layout (`app` / `core` / `shared` / `features` / `ui`). State uses **BLoC + Cubit**. Portfolio, watchlists and settings stay on-device via checksummed JSON documents. No real backend, no accounts, no ads — `flutter pub get && flutter run` is enough.

| Resource | Link |
|---|---|
| **GitHub repository** | [vijaybheda/zerotwoone_trade](https://github.com/vijaybheda/zerotwoone_trade) |
| **Package / application ID** | `com.zerotwoone.trade` |
| **Dart package name** | `zerotwoone_trade` |
| **Walkthrough video** | Embedded below · [`docs/walkthrough.mp4`](docs/walkthrough.mp4) · [full-quality Drive copy](https://drive.google.com/file/d/1N5Rkb6VswkffDCj2pRXoL3NXu-NFupEu/view?usp=sharing) |
| **Support** | `bhedavijay489@gmail.com` |

Display name is **021 Trade**. Prices are simulated; logos load over HTTPS from this repo’s `assets/logos/`.

---

## Walkthrough video

End-to-end demo of watchlists, live prices, buy/sell ticket and holdings (dark first, then light).

https://github.com/vijaybheda/zerotwoone_trade/raw/main/docs/walkthrough.mp4

<video src="https://github.com/vijaybheda/zerotwoone_trade/raw/main/docs/walkthrough.mp4" controls width="360" playsinline>
  <a href="docs/walkthrough.mp4">Download the walkthrough (MP4)</a>
</video>

If the player does not appear on your viewer, open [`docs/walkthrough.mp4`](docs/walkthrough.mp4) directly or use the [Drive original](https://drive.google.com/file/d/1N5Rkb6VswkffDCj2pRXoL3NXu-NFupEu/view?usp=sharing).

---

## Screenshots

Phone captures under [`docs/screenshots/`](docs/screenshots/) — dark and light side by side.

| Scene | Dark | Light |
|---|:---:|:---:|
| Watchlist — live rows | <img src="docs/screenshots/watchlist-dark.png" width="180" alt="Watchlist dark"> | <img src="docs/screenshots/watchlist-light.png" width="180" alt="Watchlist light"> |
| Create watchlist | <img src="docs/screenshots/watchlist-create-dark.png" width="180" alt="Create watchlist dark"> | <img src="docs/screenshots/watchlist-create-light.png" width="180" alt="Create watchlist light"> |
| Markets — indices, movers, list | <img src="docs/screenshots/markets-dark.png" width="180" alt="Markets dark"> | <img src="docs/screenshots/markets-light.png" width="180" alt="Markets light"> |
| Feed settings — tick rate | <img src="docs/screenshots/feed-settings-dark.png" width="180" alt="Feed settings dark"> | <img src="docs/screenshots/feed-settings-light.png" width="180" alt="Feed settings light"> |
| Buy/Sell market ticket | <img src="docs/screenshots/ticket-dark.png" width="180" alt="Ticket dark"> | <img src="docs/screenshots/ticket-light.png" width="180" alt="Ticket light"> |
| Order confirmation | <img src="docs/screenshots/order-confirmation-dark.png" width="180" alt="Confirmation dark"> | <img src="docs/screenshots/order-confirmation-light.png" width="180" alt="Confirmation light"> |
| Order history | <img src="docs/screenshots/orders-dark.png" width="180" alt="Orders dark"> | <img src="docs/screenshots/orders-light.png" width="180" alt="Orders light"> |
| Holdings — summary + P&L | <img src="docs/screenshots/holdings-dark.png" width="180" alt="Holdings dark"> | <img src="docs/screenshots/holdings-light.png" width="180" alt="Holdings light"> |

---

## Feature flow

```
                    ┌───────────────────────┐
                    │      Home shell       │
                    │  Watchlist / Markets  │
                    │      / Holdings       │
                    └───────────┬───────────┘
                                │
          ┌─────────────────────┼─────────────────────┐
          ▼                     ▼                     ▼
   ┌─────────────┐       ┌─────────────┐       ┌─────────────┐
   │  Watchlist  │       │   Markets   │       │  Holdings   │
   │ multi-list  │       │ live feed   │       │ live P&L    │
   └──────┬──────┘       └──────┬──────┘       └──────┬──────┘
          │ tap row             │ tap row             │ tap row
          └─────────────────────┼─────────────────────┘
                                ▼
                    ┌───────────────────────┐
                    │   Buy / Sell ticket   │
                    │  live LTP + validate  │
                    └───────────┬───────────┘
                                │ submit
                                ▼
                    ┌───────────────────────┐
                    │  Confirmation + Orders│
                    │   wallet / holdings   │
                    └───────────────────────┘
```

### What you get on screen

| Surface | Behavior |
|---|---|
| **Watchlist** | Create / rename / delete lists; add from the 10 stocks; drag reorder; remove; live LTP + change; persists across restarts |
| **Markets** | Indices, top movers, searchable list of all 10 stocks; flash on tick; same feed as everywhere else |
| **Feed settings** | 1 / 2 / 5 / 10 / 20 ticks per second per symbol; measured rate chip; pause / resume |
| **Order ticket** | Buy or Sell, quantity, live LTP and estimated value; balance / holdings checks; droppable submit |
| **Confirmation** | Executed price, value, balance and holding after fill |
| **Orders** | History of executed (and rejected) market orders |
| **Holdings** | Qty, avg cost, LTP, value, P&L; sortable summary; empty state when flat |
| **Settings** | Theme (system / light / dark), feed controls, licences |
| **Persistence** | Portfolio, watchlists, settings in `DocumentStore` (checksum + `.bak`) |
| **Money** | Integer paise + basis points — no floating-point drift in totals |

**Tradable stocks:** RELIANCE, TCS, INFY, HDFCBANK, ICICIBANK, SBIN, ITC, LT, BHARTIARTL, AXISBANK.  
NIFTY 50, NIFTY BANK and SENSEX tick on Markets for context only (not tradable).

---

## Architecture & tech stack

Feature-first modules with a shared market/portfolio layer. Widgets never subscribe to repositories for live data — blocs and selectors do.

```
lib/
├── main.dart / bootstrap.dart
├── app/                 # App, home shell, dependencies, tab cubit
├── core/
│   ├── constants/       # Config, strings
│   ├── money/           # Money, basis points, formatter
│   ├── json/            # Path-aware JSON reader
│   ├── storage/         # DocumentStore (checksum + backup)
│   ├── theme/           # Colors, spacing, typography
│   ├── images/          # Cached logo bootstrap
│   ├── navigation/      # AppNavigator
│   └── logging/
├── gen/                 # FlutterGen assets (Assets.*)
├── shared/
│   ├── market/          # Catalog, mock feed, repository, MarketBloc, live rows
│   ├── portfolio/       # Holdings, orders, PortfolioRepository
│   └── settings/        # Theme + feed speed
├── features/
│   ├── watchlist/
│   ├── markets/
│   ├── order_ticket/
│   ├── orders/
│   ├── holdings/
│   └── settings/
└── ui/                  # Atoms → molecules → organisms
```

### Core technologies

| Technology | Purpose | Notes |
|---|---|---|
| **Flutter / Dart** | UI | Stable **3.50** / **3.14** |
| **flutter_bloc** | State | Market, watchlist, ticket, holdings; theme / tabs as Cubits |
| **equatable** | Value equality | Events, states, models |
| **rxdart** | Streams | Feed → snapshot conflation |
| **path_provider + crypto** | Persistence | Atomic JSON docs with SHA-256 envelope |
| **fast_cached_network_image** | Logos | HTTPS only; monogram fallback |
| **flutter_svg / lottie / rive** | Chrome + motion | Empty states, loader, order status |
| **FlutterGen** | Assets | Typed `Assets.*` paths |
| **very_good_analysis** | Lint | Strict casts / inference / raw types |

Application ID: `com.zerotwoone.trade`. Version: **1.0.0+1**.

---

## Design system

Tokens live under `lib/core/theme/` and `lib/core/constants/` — widgets should not invent raw colours, gaps or copy.

| Token | Location |
|---|---|
| **Colors** | `lib/core/theme/app_colors.dart` — gold accent, zinc surfaces, gain / loss |
| **Spacing** | `lib/core/theme/app_spacing.dart` |
| **Type** | `lib/core/theme/app_typography.dart` — **Manrope** UI, **DejaVu Sans Mono** prices |
| **Strings** | `lib/core/constants/app_strings.dart` |
| **Assets** | `lib/gen/assets.gen.dart` (generated) |

Light, dark and system themes are supported and persisted.

---

## Getting started

### Prerequisites

- Flutter **stable** on `PATH` (verified: **3.50.1** / Dart **3.14**)
- Android device or emulator (min SDK **24**) and/or Xcode / macOS

### 1. Clone

```bash
git clone https://github.com/vijaybheda/zerotwoone_trade.git
cd zerotwoone_trade
```

### 2. Dependencies

```bash
flutter pub get
```

### 3. Run

```bash
flutter run                 # default device
flutter run -d android
flutter run -d macos
```

No API keys or backend setup.

### 4. Quality gates

```bash
flutter analyze
dart format .
```

### 5. Release APK

```bash
flutter build apk --release --split-per-abi
```

Regenerate typed assets after adding files under `assets/`:

```bash
dart run build_runner build
```

---

## Realtime notes

- **One feed** — `MockFeedEngine` is the single price source for watchlist, markets, ticket and holdings.
- **Conflation** — UI snapshots throttle to about one per frame so high tick rates stay smooth.
- **Selective rebuilds** — each row selects its own quote; a tick on RELIANCE does not rebuild TCS.
- **Lifecycle** — feed pauses in background and resumes with a fresh snapshot (unless user-paused).

---

## Money & orders

Amounts are integer **paise**; percentages are integer **basis points**. Catalog prices parse as decimal strings without `double` math for money. Average cost comes from exact total cost; partial sells prorate; full sells clear the lot.

The ticket re-validates on every tick and portfolio change. Submit uses `droppable` concurrency. Execution locks, reads LTP inside the lock, checks funds/holdings again, persists, then publishes.

---

## Operator

**Vijay Bheda**  
Support: bhedavijay489@gmail.com  
Repository: https://github.com/vijaybheda/zerotwoone_trade

---

## Credits

Manrope (SIL OFL) and DejaVu Sans Mono (Bitstream Vera) are bundled under `assets/licenses/` and listed in Settings → Open-source licences. 021 brand mark belongs to 021 Trade. Market prices in this app are simulated.
