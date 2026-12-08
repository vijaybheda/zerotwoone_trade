import 'dart:async';
import 'dart:math';

import 'package:zerotwoone_trade/core/constants/app_config.dart';
import 'package:zerotwoone_trade/core/constants/app_strings.dart';
import 'package:zerotwoone_trade/core/json/json_reader.dart';
import 'package:zerotwoone_trade/core/logging/app_logger.dart';
import 'package:zerotwoone_trade/core/storage/document_store.dart';
import 'package:zerotwoone_trade/core/storage/load_notice.dart';
import 'package:zerotwoone_trade/features/watchlist/models/watchlist.dart';

class WatchlistLoad {
  const WatchlistLoad(this.collection, this.notice);

  final WatchlistCollection collection;
  final LoadNotice notice;
}

/// Persists watchlists. Structural edits save immediately; rapid reorders are
/// debounced and flushed when the app goes to the background.
class WatchlistRepository {
  WatchlistRepository(
    this._store, {
    bool Function(String symbol)? isKnownSymbol,
    Random? random,
  }) : _isKnownSymbol = isKnownSymbol ?? _anySymbol,
       _random = random ?? Random.secure();

  static bool _anySymbol(String _) => true;

  static const String document = 'watchlists.json';
  static const List<String> defaultSymbols = [
    'RELIANCE',
    'HDFCBANK',
    'ICICIBANK',
    'SBIN',
    'TCS',
    'INFY',
  ];

  final DocumentStore _store;

  /// Symbols no longer in the catalog are dropped on load.
  final bool Function(String symbol) _isKnownSymbol;
  final Random _random;
  Timer? _debounce;
  WatchlistCollection? _pending;

  Future<WatchlistLoad> load() async {
    try {
      final stored = await _store.read(document);
      if (stored == null) return WatchlistLoad(_seed(), LoadNotice.none);
      return WatchlistLoad(
        WatchlistCollection.fromJson(
          JsonReader(stored.payload),
        ).retainSymbols(_isKnownSymbol),
        stored.restoredFromBackup
            ? LoadNotice.restoredFromBackup
            : LoadNotice.none,
      );
    } on Object catch (error, stack) {
      AppLogger.error('Watchlists unreadable, resetting', error, stack);
      return WatchlistLoad(_seed(), LoadNotice.reset);
    }
  }

  Future<void> save(WatchlistCollection collection) {
    _debounce?.cancel();
    _pending = null;
    return _store.write(document, collection.toJson());
  }

  void saveDebounced(WatchlistCollection collection) {
    _pending = collection;
    _debounce?.cancel();
    _debounce = Timer(AppConfig.watchlistSaveDebounce, flush);
  }

  Future<void> flush() async {
    _debounce?.cancel();
    final pending = _pending;
    _pending = null;
    if (pending != null) await _store.write(document, pending.toJson());
  }

  String newId() => _random.nextInt(1 << 32).toRadixString(36).padLeft(7, '0');

  WatchlistCollection _seed() {
    final id = newId();
    return WatchlistCollection(
      lists: [
        Watchlist(
          id: id,
          name: AppStrings.defaultWatchlistName,
          symbols: defaultSymbols,
        ),
      ],
      selectedId: id,
    );
  }

  Future<void> dispose() async {
    await flush();
  }
}
