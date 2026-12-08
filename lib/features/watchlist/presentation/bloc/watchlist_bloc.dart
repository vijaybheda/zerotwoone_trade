import 'package:zerotwoone_trade/core/constants/app_config.dart';
import 'package:zerotwoone_trade/core/logging/app_logger.dart';
import 'package:zerotwoone_trade/core/storage/load_notice.dart';
import 'package:zerotwoone_trade/features/watchlist/models/watchlist.dart';
import 'package:zerotwoone_trade/features/watchlist/presentation/bloc/watchlist_event.dart';
import 'package:zerotwoone_trade/features/watchlist/presentation/bloc/watchlist_state.dart';
import 'package:zerotwoone_trade/features/watchlist/repositories/watchlist_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

/// Watchlist CRUD and ordering. Every edit is applied to state first, then
/// persisted; reorders are debounced because a drag can fire many moves.
class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  WatchlistBloc(this._repository) : super(const WatchlistLoading()) {
    on<WatchlistLoadRequested>(_onLoad, transformer: droppable());
    on<WatchlistFlushRequested>((_, _) => _repository.flush());
    on<WatchlistEdit>(_onEdit, transformer: sequential());
  }

  final WatchlistRepository _repository;
  int _noticeId = 0;

  Future<void> _onLoad(
    WatchlistLoadRequested event,
    Emitter<WatchlistState> emit,
  ) async {
    final load = await _repository.load();
    final notice = switch (load.notice) {
      LoadNotice.none => null,
      LoadNotice.restoredFromBackup => WatchlistNotice.restoredFromBackup,
      LoadNotice.reset => WatchlistNotice.dataReset,
    };
    emit(_loaded(load.collection, notice));
    if (load.notice != LoadNotice.none) {
      await _persist(load.collection, emit);
    }
  }

  Future<void> _onEdit(WatchlistEdit event, Emitter<WatchlistState> emit) {
    final current = state;
    if (current is! WatchlistLoaded) return Future.value();
    final collection = current.collection;
    return switch (event) {
      WatchlistCreated(:final name) => _create(collection, name, emit),
      WatchlistRenamed(:final id, :final name) => _apply(
        collection.hasName(name, exceptId: id) || name.trim().isEmpty
            ? collection
            : collection.update(id, (l) => l.copyWith(name: _clean(name))),
        emit,
      ),
      WatchlistDeleted(:final id) => _delete(collection, id, emit),
      WatchlistSelected(:final id) => _apply(
        collection.byId(id) == null
            ? collection
            : collection.copyWith(selectedId: id),
        emit,
      ),
      WatchlistSymbolsAdded(:final id, :final symbols) => _add(
        collection,
        id,
        symbols,
        emit,
      ),
      WatchlistSymbolRemoved(:final id, :final symbol) => _apply(
        collection.update(
          id,
          (l) => l.copyWith(symbols: [...l.symbols]..remove(symbol)),
        ),
        emit,
      ),
      WatchlistSymbolRestored(:final id, :final symbol, :final index) => _apply(
        collection.update(id, (l) {
          if (l.symbols.contains(symbol)) return l;
          final symbols = [...l.symbols]
            ..insert(index.clamp(0, l.symbols.length), symbol);
          return l.copyWith(symbols: symbols);
        }),
        emit,
      ),
      WatchlistSymbolMoved(:final id, :final fromIndex, :final toIndex) =>
        _move(collection, id, fromIndex, toIndex, emit),
    };
  }

  Future<void> _create(
    WatchlistCollection c,
    String name,
    Emitter<WatchlistState> emit,
  ) {
    if (c.lists.length >= AppConfig.maxWatchlists) {
      emit(_loaded(c, WatchlistNotice.tooManyLists));
      return Future.value();
    }
    if (name.trim().isEmpty || c.hasName(name)) return Future.value();
    final list = Watchlist(
      id: _repository.newId(),
      name: _clean(name),
      symbols: const [],
    );
    return _apply(
      c.copyWith(lists: [...c.lists, list], selectedId: list.id),
      emit,
    );
  }

  Future<void> _delete(
    WatchlistCollection c,
    String id,
    Emitter<WatchlistState> emit,
  ) {
    if (c.lists.length <= 1) {
      emit(_loaded(c, WatchlistNotice.lastList));
      return Future.value();
    }
    final index = c.lists.indexWhere((l) => l.id == id);
    if (index < 0) return Future.value();
    final lists = [...c.lists]..removeAt(index);
    final selectedId = c.selectedId == id
        ? lists[index.clamp(0, lists.length - 1)].id
        : c.selectedId;
    return _apply(c.copyWith(lists: lists, selectedId: selectedId), emit);
  }

  Future<void> _add(
    WatchlistCollection c,
    String id,
    List<String> symbols,
    Emitter<WatchlistState> emit,
  ) {
    final list = c.byId(id);
    if (list == null) return Future.value();
    final merged = [...list.symbols];
    var truncated = false;
    for (final symbol in symbols) {
      if (merged.contains(symbol)) continue;
      if (merged.length >= AppConfig.maxSymbolsPerWatchlist) {
        truncated = true;
        break;
      }
      merged.add(symbol);
    }
    return _apply(
      c.update(id, (l) => l.copyWith(symbols: merged)),
      emit,
      notice: truncated ? WatchlistNotice.listFull : null,
    );
  }

  Future<void> _move(
    WatchlistCollection c,
    String id,
    int from,
    int to,
    Emitter<WatchlistState> emit,
  ) async {
    final list = c.byId(id);
    if (list == null || from == to) return;
    if (from < 0 || from >= list.symbols.length) return;
    final symbols = [...list.symbols];
    final moved = symbols.removeAt(from);
    symbols.insert(to.clamp(0, symbols.length), moved);
    final next = c.update(id, (l) => l.copyWith(symbols: symbols));
    emit(_loaded(next, null));
    _repository.saveDebounced(next);
  }

  Future<void> _apply(
    WatchlistCollection next,
    Emitter<WatchlistState> emit, {
    WatchlistNotice? notice,
  }) async {
    final current = state;
    if (current is WatchlistLoaded &&
        current.collection == next &&
        notice == null) {
      return;
    }
    emit(_loaded(next, notice));
    await _persist(next, emit);
  }

  Future<void> _persist(
    WatchlistCollection next,
    Emitter<WatchlistState> emit,
  ) async {
    try {
      await _repository.save(next);
    } on Object catch (error, stack) {
      AppLogger.error('Watchlist save failed', error, stack);
      emit(_loaded(next, WatchlistNotice.saveFailed));
    }
  }

  WatchlistLoaded _loaded(WatchlistCollection c, WatchlistNotice? notice) =>
      WatchlistLoaded(
        c,
        notice: notice,
        noticeId: notice == null ? _noticeId : ++_noticeId,
      );

  static String _clean(String name) {
    final trimmed = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    return trimmed.length > AppConfig.maxWatchlistNameLength
        ? trimmed.substring(0, AppConfig.maxWatchlistNameLength)
        : trimmed;
  }

  @override
  Future<void> close() async {
    await _repository.flush();
    return super.close();
  }
}
