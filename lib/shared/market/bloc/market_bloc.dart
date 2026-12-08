import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:zerotwoone_trade/core/logging/app_logger.dart';
import 'package:zerotwoone_trade/shared/market/models/instrument_catalog.dart';
import 'package:zerotwoone_trade/shared/market/models/market_snapshot.dart';
import 'package:zerotwoone_trade/shared/market/models/quote.dart';
import 'package:zerotwoone_trade/shared/market/repositories/market_data_repository.dart';
import 'package:zerotwoone_trade/shared/settings/settings_repository.dart';

sealed class MarketEvent {
  const MarketEvent();
}

final class MarketStarted extends MarketEvent {
  const MarketStarted();
}

final class MarketPaused extends MarketEvent {
  const MarketPaused();
}

final class MarketResumed extends MarketEvent {
  const MarketResumed();
}

final class MarketTickRateChanged extends MarketEvent {
  const MarketTickRateChanged(this.ticksPerSecond);

  final double ticksPerSecond;
}

sealed class MarketState extends Equatable {
  const MarketState();

  Quote? quoteFor(String symbol) => null;

  @override
  List<Object?> get props => [];
}

final class MarketLoading extends MarketState {
  const MarketLoading();
}

final class MarketFailure extends MarketState {
  const MarketFailure();
}

final class MarketLive extends MarketState {
  const MarketLive({required this.catalog, required this.snapshot});

  final InstrumentCatalog catalog;
  final MarketSnapshot snapshot;

  @override
  Quote? quoteFor(String symbol) => snapshot.quoteFor(symbol);

  @override
  List<Object?> get props => [snapshot];
}

/// App-wide market state. Widgets never listen to the whole state for
/// prices; each row selects its own quote so one tick rebuilds one row.
class MarketBloc extends Bloc<MarketEvent, MarketState> {
  MarketBloc({
    required this._market,
    required this._settings,
  }) : super(const MarketLoading()) {
    on<MarketStarted>(_onStarted, transformer: restartable());
    on<MarketPaused>((_, _) => _market.setPaused(paused: true));
    on<MarketResumed>((_, _) => _market.setPaused(paused: false));
    on<MarketTickRateChanged>(_onTickRateChanged);
  }

  final MarketDataRepository _market;
  final SettingsRepository _settings;

  Future<void> _onStarted(
    MarketStarted event,
    Emitter<MarketState> emit,
  ) async {
    emit(const MarketLoading());
    final InstrumentCatalog catalog;
    try {
      catalog = await _market.start();
    } on CatalogLoadFailure catch (error, stack) {
      AppLogger.error('Market failed to start', error, stack);
      emit(const MarketFailure());
      return;
    }
    await emit.forEach<MarketSnapshot>(
      _market.snapshots,
      onData: (snapshot) => MarketLive(catalog: catalog, snapshot: snapshot),
    );
  }

  Future<void> _onTickRateChanged(
    MarketTickRateChanged event,
    Emitter<MarketState> emit,
  ) async {
    _market.setTicksPerSecond(event.ticksPerSecond);
    await _settings.save(
      _settings.current.copyWith(ticksPerSecond: event.ticksPerSecond),
    );
  }
}
