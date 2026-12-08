import 'package:bloc/bloc.dart';
import 'package:zerotwoone_trade/core/logging/app_logger.dart';

/// Debug-only: logs bloc errors. Transitions are not logged because the
/// market bloc emits up to 60 states a second.
class AppBlocObserver extends BlocObserver {
  const AppBlocObserver();

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    AppLogger.error('${bloc.runtimeType} failed', error, stackTrace);
    super.onError(bloc, error, stackTrace);
  }
}
