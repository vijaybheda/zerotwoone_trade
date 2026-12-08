import 'package:equatable/equatable.dart';
import 'package:zerotwoone_trade/features/watchlist/models/watchlist.dart';

enum WatchlistNotice {
  restoredFromBackup,
  dataReset,
  tooManyLists,
  listFull,
  lastList,
  saveFailed,
}

sealed class WatchlistState extends Equatable {
  const WatchlistState();

  @override
  List<Object?> get props => [];
}

final class WatchlistLoading extends WatchlistState {
  const WatchlistLoading();
}

final class WatchlistLoaded extends WatchlistState {
  const WatchlistLoaded(this.collection, {this.notice, this.noticeId = 0});

  final WatchlistCollection collection;

  /// One-shot message for a snackbar. [noticeId] changes each time so the
  /// same notice twice in a row is still delivered.
  final WatchlistNotice? notice;
  final int noticeId;

  Watchlist get selected => collection.selected;

  @override
  List<Object?> get props => [collection, notice, noticeId];
}
