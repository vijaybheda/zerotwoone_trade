import 'package:bloc/bloc.dart';

enum HomeTab { watchlist, markets, holdings }

class HomeTabCubit extends Cubit<HomeTab> {
  HomeTabCubit() : super(HomeTab.watchlist);

  void select(HomeTab tab) {
    if (tab != state) emit(tab);
  }
}
