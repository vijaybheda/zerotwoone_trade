sealed class WatchlistEvent {
  const WatchlistEvent();
}

final class WatchlistLoadRequested extends WatchlistEvent {
  const WatchlistLoadRequested();
}

/// Persist any debounced change now (app paused or closing).
final class WatchlistFlushRequested extends WatchlistEvent {
  const WatchlistFlushRequested();
}

/// Edits are processed strictly in order, one at a time.
sealed class WatchlistEdit extends WatchlistEvent {
  const WatchlistEdit();
}

final class WatchlistCreated extends WatchlistEdit {
  const WatchlistCreated(this.name);

  final String name;
}

final class WatchlistRenamed extends WatchlistEdit {
  const WatchlistRenamed({required this.id, required this.name});

  final String id;
  final String name;
}

final class WatchlistDeleted extends WatchlistEdit {
  const WatchlistDeleted(this.id);

  final String id;
}

final class WatchlistSelected extends WatchlistEdit {
  const WatchlistSelected(this.id);

  final String id;
}

final class WatchlistSymbolsAdded extends WatchlistEdit {
  const WatchlistSymbolsAdded({required this.id, required this.symbols});

  final String id;
  final List<String> symbols;
}

final class WatchlistSymbolRemoved extends WatchlistEdit {
  const WatchlistSymbolRemoved({required this.id, required this.symbol});

  final String id;
  final String symbol;
}

/// Undo of a removal: puts the symbol back where it was.
final class WatchlistSymbolRestored extends WatchlistEdit {
  const WatchlistSymbolRestored({
    required this.id,
    required this.symbol,
    required this.index,
  });

  final String id;
  final String symbol;
  final int index;
}

/// [toIndex] is the final position after removal from [fromIndex].
final class WatchlistSymbolMoved extends WatchlistEdit {
  const WatchlistSymbolMoved({
    required this.id,
    required this.fromIndex,
    required this.toIndex,
  });

  final String id;
  final int fromIndex;
  final int toIndex;
}
