import 'dart:math';

import 'package:zerotwoone_trade/core/constants/app_config.dart';
import 'package:zerotwoone_trade/core/money/money.dart';
import 'package:zerotwoone_trade/shared/market/models/instrument.dart';
import 'package:zerotwoone_trade/shared/market/models/quote.dart';

/// Deterministic price simulator. Pure Dart: no timers, no I/O.
///
/// The caller passes elapsed time; the engine turns it into an exact number
/// of ticks using a fractional carry, so 2.5 ticks/s really yields 2.5 ticks
/// per second on average regardless of how often it is called. Ticks are
/// spread round-robin across symbols.
class MockFeedEngine {
  MockFeedEngine({
    required List<Instrument> instruments,
    Random? random,
    DateTime Function()? clock,
  }) : _random = random ?? Random(),
       _clock = clock ?? DateTime.now,
       _symbols = [for (final i in instruments) i.symbol] {
    final now = _clock();
    for (final instrument in instruments) {
      _states[instrument.symbol] = _SymbolState.open(
        instrument,
        _random,
        now,
      );
    }
  }

  final Random _random;
  final DateTime Function() _clock;
  final List<String> _symbols;
  final Map<String, _SymbolState> _states = {};
  double _carry = 0;
  int _cursor = 0;

  Iterable<String> get symbols => _symbols;

  Quote quote(String symbol) => _states[symbol]!.quote;

  Map<String, Quote> get quotes => {
    for (final entry in _states.entries) entry.key: entry.value.quote,
  };

  /// Advances the simulation by [elapsed] and returns the quotes that ticked.
  List<Quote> advance({
    required Duration elapsed,
    required double ticksPerSecondPerSymbol,
  }) {
    if (_symbols.isEmpty || ticksPerSecondPerSymbol <= 0) return const [];
    if (elapsed <= Duration.zero) return const [];
    final seconds = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    _carry += ticksPerSecondPerSymbol * _symbols.length * seconds;
    final count = _carry.floor();
    _carry -= count;
    final now = _clock();
    final ticked = <Quote>[];
    for (var i = 0; i < count; i++) {
      final symbol = _symbols[_cursor];
      _cursor = (_cursor + 1) % _symbols.length;
      ticked.add(_states[symbol]!.tick(_random, now));
    }
    return ticked;
  }
}

class _SymbolState {
  _SymbolState._(this.instrument, this.quote);

  factory _SymbolState.open(
    Instrument instrument,
    Random random,
    DateTime now,
  ) {
    final close = instrument.prevClose;
    final tick = instrument.tickSize.paise;
    final gapSteps = (close.paise * 30 ~/ 10000) ~/ tick;
    final gap = (random.nextInt(gapSteps * 2 + 1) - gapSteps) * tick;
    final open = _clamp(instrument, close.paise + gap);
    final openMoney = Money(open);
    return _SymbolState._(
      instrument,
      Quote(
        symbol: instrument.symbol,
        ltp: openMoney,
        open: openMoney,
        high: openMoney,
        low: openMoney,
        prevClose: close,
        volume: instrument.isTradable ? 1000 + random.nextInt(50000) : 0,
        bid: Money(open - tick),
        ask: Money(open + tick),
        bidQuantity: _depth(instrument, random),
        askQuantity: _depth(instrument, random),
        direction: PriceDirection.flat,
        seq: 0,
        lastTradedAt: now,
      ),
    );
  }

  final Instrument instrument;
  Quote quote;

  Quote tick(Random random, DateTime now) {
    final tick = instrument.tickSize.paise;
    final current = quote.ltp.paise;
    final close = quote.prevClose.paise;
    // Typical move ≈ 0.04% of price, at least one tick.
    final maxSteps = max(1, current * 4 ~/ 10000 ~/ tick);
    var steps = random.nextInt(maxSteps * 2 + 1) - maxSteps;
    // Gentle pull back toward the close beyond ±3% keeps the walk realistic.
    final driftBps = (current - close) * 10000 ~/ close;
    if (driftBps > 300) steps -= maxSteps ~/ 2;
    if (driftBps < -300) steps += maxSteps ~/ 2;
    final next = _clamp(instrument, current + steps * tick);
    final direction = next > current
        ? PriceDirection.up
        : next < current
        ? PriceDirection.down
        : PriceDirection.flat;
    final ltp = Money(next);
    return quote = Quote(
      symbol: quote.symbol,
      ltp: ltp,
      open: quote.open,
      high: ltp > quote.high ? ltp : quote.high,
      low: ltp < quote.low ? ltp : quote.low,
      prevClose: quote.prevClose,
      volume: instrument.isTradable
          ? quote.volume + instrument.lotSize * (1 + random.nextInt(500))
          : 0,
      bid: Money(next - tick),
      ask: Money(next + tick),
      bidQuantity: _depth(instrument, random),
      askQuantity: _depth(instrument, random),
      direction: direction,
      seq: quote.seq + 1,
      lastTradedAt: now,
    );
  }

  static int _depth(Instrument instrument, Random random) =>
      instrument.isTradable
      ? instrument.lotSize * (1 + random.nextInt(2000))
      : 0;

  /// Keeps the price on the tick grid and inside the circuit band.
  static int _clamp(Instrument instrument, int paise) {
    final tick = instrument.tickSize.paise;
    final close = instrument.prevClose.paise;
    final band = close * AppConfig.circuitBandBps ~/ 10000;
    final lower = ((close - band) / tick).ceil() * tick;
    final upper = ((close + band) / tick).floor() * tick;
    final snapped = (paise / tick).round() * tick;
    return snapped.clamp(max(lower, tick), upper);
  }
}
