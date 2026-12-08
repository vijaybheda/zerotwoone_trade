import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:zerotwoone_trade/core/constants/app_assets.dart';
import 'package:zerotwoone_trade/core/constants/app_config.dart';
import 'package:zerotwoone_trade/core/json/json_reader.dart';
import 'package:zerotwoone_trade/shared/market/models/instrument_catalog.dart';
import 'package:zerotwoone_trade/shared/market/models/market_snapshot.dart';
import 'package:zerotwoone_trade/shared/market/models/quote.dart';
import 'package:zerotwoone_trade/shared/market/repositories/mock_feed_engine.dart';
import 'package:zerotwoone_trade/shared/market/repositories/price_source.dart';
import 'package:flutter/services.dart';
import 'package:rxdart/rxdart.dart';

/// Raised when the bundled instrument catalog cannot be read.
class CatalogLoadFailure implements Exception {
  const CatalogLoadFailure(this.cause);

  final Object cause;

  @override
  String toString() => 'CatalogLoadFailure($cause)';
}

/// The single source of market prices.
///
/// One periodic timer drives the mock engine. Every subscriber reads from the
/// same quotes, and UI-facing snapshots are conflated to at most one per
/// frame (16 ms) so the feed rate never dictates the rebuild rate.
class MarketDataRepository implements PriceSource {
  MarketDataRepository({
    AssetBundle? bundle,
    this._random,
    double initialTicksPerSecond = AppConfig.defaultTicksPerSecond,
  }) : _bundle = bundle ?? rootBundle,
       _config = BehaviorSubject.seeded(
         FeedConfig(ticksPerSecond: initialTicksPerSecond),
       );

  final AssetBundle _bundle;
  final Random? _random;
  final BehaviorSubject<FeedConfig> _config;
  final BehaviorSubject<MarketSnapshot> _snapshots = BehaviorSubject();
  final Map<String, BehaviorSubject<Quote>> _quoteSubjects = {};
  final Map<String, Quote> _quotes = {};

  InstrumentCatalog? _catalog;
  MockFeedEngine? _engine;
  Timer? _timer;
  int _lastTimerTick = 0;
  int _version = 0;

  // Measured rate over a rolling one-second window of feed time.
  int _windowTicks = 0;
  Duration _windowElapsed = Duration.zero;
  double _measuredRate = 0;

  InstrumentCatalog? get catalogOrNull => _catalog;

  InstrumentCatalog get catalog {
    final catalog = _catalog;
    if (catalog == null) throw StateError('MarketDataRepository not started');
    return catalog;
  }

  FeedConfig get config => _config.value;

  /// Conflated snapshots, at most one per frame, always ending on the latest.
  Stream<MarketSnapshot> get snapshots => _snapshots.stream.throttleTime(
    AppConfig.snapshotThrottle,
    trailing: true,
  );

  MarketSnapshot? get latestSnapshot => _snapshots.valueOrNull;

  @override
  Quote? quote(String symbol) => _quotes[symbol];

  @override
  bool isTradable(String symbol) => _catalog?[symbol]?.isTradable ?? false;

  /// Every tick of one symbol, starting with its current quote.
  Stream<Quote> watch(String symbol) =>
      _quoteSubjects[symbol]?.stream ?? const Stream.empty();

  Future<InstrumentCatalog> start() async {
    final existing = _catalog;
    if (existing != null) return existing;
    final InstrumentCatalog catalog;
    try {
      final raw = await _bundle.loadString(AppAssets.instruments);
      catalog = InstrumentCatalog.fromJson(JsonReader(jsonDecode(raw)));
    } on Object catch (error) {
      throw CatalogLoadFailure(error);
    }
    final engine = MockFeedEngine(
      instruments: catalog.all,
      random: _random,
    );
    _catalog = catalog;
    _engine = engine;
    for (final instrument in catalog.all) {
      final quote = engine.quote(instrument.symbol);
      _quotes[instrument.symbol] = quote;
      _quoteSubjects[instrument.symbol] = BehaviorSubject.seeded(quote);
    }
    _emitSnapshot();
    _timer = Timer.periodic(AppConfig.feedInterval, _onTimer);
    return catalog;
  }

  void setPaused({required bool paused}) {
    if (_config.isClosed || config.isPaused == paused) return;
    _config.add(config.copyWith(isPaused: paused));
    _emitSnapshot();
  }

  void setTicksPerSecond(double ticksPerSecond) {
    if (_config.isClosed || ticksPerSecond <= 0) return;
    _config.add(config.copyWith(ticksPerSecond: ticksPerSecond));
    _emitSnapshot();
  }

  void _onTimer(Timer timer) {
    // `timer.tick` counts intervals including any skipped while the isolate
    // was busy, so elapsed feed time stays accurate under load.
    final intervals = timer.tick - _lastTimerTick;
    _lastTimerTick = timer.tick;
    final engine = _engine;
    if (engine == null || config.isPaused) return;
    final elapsed = AppConfig.feedInterval * intervals;
    final ticked = engine.advance(
      elapsed: elapsed,
      ticksPerSecondPerSymbol: config.ticksPerSecond,
    );
    _measure(ticked.length, elapsed);
    if (ticked.isEmpty) return;
    for (final quote in ticked) {
      _quotes[quote.symbol] = quote;
      _quoteSubjects[quote.symbol]?.add(quote);
    }
    _emitSnapshot();
  }

  void _measure(int ticks, Duration elapsed) {
    _windowTicks += ticks;
    _windowElapsed += elapsed;
    if (_windowElapsed < const Duration(seconds: 1)) return;
    final seconds =
        _windowElapsed.inMicroseconds / Duration.microsecondsPerSecond;
    _measuredRate = _windowTicks / seconds;
    _windowTicks = 0;
    _windowElapsed = Duration.zero;
  }

  void _emitSnapshot() {
    if (_snapshots.isClosed) return;
    _snapshots.add(
      MarketSnapshot(
        quotes: Map.unmodifiable(_quotes),
        version: ++_version,
        config: config,
        measuredTicksPerSecond: config.isPaused ? 0 : _measuredRate,
      ),
    );
  }

  Future<void> dispose() async {
    _timer?.cancel();
    _timer = null;
    await Future.wait([
      for (final subject in _quoteSubjects.values) subject.close(),
      _snapshots.close(),
      _config.close(),
    ]);
    _quoteSubjects.clear();
  }
}
