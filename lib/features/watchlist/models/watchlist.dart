import 'package:equatable/equatable.dart';
import 'package:zerotwoone_trade/core/json/json_reader.dart';

class Watchlist extends Equatable {
  const Watchlist({
    required this.id,
    required this.name,
    required this.symbols,
  });

  factory Watchlist.fromJson(JsonReader json) => Watchlist(
    id: json.string('id'),
    name: json.string('name'),
    symbols: json.stringList('symbols'),
  );

  final String id;
  final String name;

  /// User-defined order; each symbol appears at most once.
  final List<String> symbols;

  Watchlist copyWith({String? name, List<String>? symbols}) => Watchlist(
    id: id,
    name: name ?? this.name,
    symbols: symbols ?? this.symbols,
  );

  Map<String, Object?> toJson() => {'id': id, 'name': name, 'symbols': symbols};

  @override
  List<Object> get props => [id, name, symbols];
}

class WatchlistCollection extends Equatable {
  const WatchlistCollection({required this.lists, required this.selectedId});

  factory WatchlistCollection.fromJson(JsonReader json) {
    final lists = json.list('lists', Watchlist.fromJson);
    if (lists.isEmpty) {
      throw JsonFormatException('${json.path}.lists', 'must not be empty');
    }
    final selectedId = json.string('selectedId');
    return WatchlistCollection(
      lists: lists,
      selectedId: lists.any((l) => l.id == selectedId)
          ? selectedId
          : lists.first.id,
    );
  }

  final List<Watchlist> lists;
  final String selectedId;

  Watchlist get selected =>
      lists.firstWhere((l) => l.id == selectedId, orElse: () => lists.first);

  Watchlist? byId(String id) {
    for (final list in lists) {
      if (list.id == id) return list;
    }
    return null;
  }

  bool hasName(String name, {String? exceptId}) {
    final normalised = name.trim().toLowerCase();
    return lists.any(
      (l) => l.id != exceptId && l.name.trim().toLowerCase() == normalised,
    );
  }

  WatchlistCollection copyWith({List<Watchlist>? lists, String? selectedId}) =>
      WatchlistCollection(
        lists: lists ?? this.lists,
        selectedId: selectedId ?? this.selectedId,
      );

  WatchlistCollection update(String id, Watchlist Function(Watchlist) change) =>
      copyWith(
        lists: [
          for (final l in lists)
            if (l.id == id) change(l) else l,
        ],
      );

  /// Drops symbols that fail [keep] and any duplicates, preserving order.
  WatchlistCollection retainSymbols(bool Function(String symbol) keep) =>
      copyWith(
        lists: [
          for (final l in lists)
            l.copyWith(symbols: {...l.symbols.where(keep)}.toList()),
        ],
      );

  Map<String, Object?> toJson() => {
    'lists': [for (final l in lists) l.toJson()],
    'selectedId': selectedId,
  };

  @override
  List<Object> get props => [lists, selectedId];
}
