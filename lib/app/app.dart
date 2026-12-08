import 'package:zerotwoone_trade/app/app_dependencies.dart';
import 'package:zerotwoone_trade/app/home_shell.dart';
import 'package:zerotwoone_trade/app/home_tab_cubit.dart';
import 'package:zerotwoone_trade/core/constants/app_strings.dart';
import 'package:zerotwoone_trade/core/theme/app_theme.dart';
import 'package:zerotwoone_trade/features/holdings/presentation/bloc/holdings_bloc.dart';
import 'package:zerotwoone_trade/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:zerotwoone_trade/features/watchlist/presentation/bloc/watchlist_event.dart';
import 'package:zerotwoone_trade/shared/market/bloc/market_bloc.dart';
import 'package:zerotwoone_trade/shared/settings/theme_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class App extends StatelessWidget {
  const App({required this.dependencies, super.key});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    final d = dependencies;
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: d.settings),
        RepositoryProvider.value(value: d.market),
        RepositoryProvider.value(value: d.portfolio),
        RepositoryProvider.value(value: d.watchlists),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit(d.settings)),
          BlocProvider(create: (_) => HomeTabCubit()),
          BlocProvider(
            create: (_) =>
                MarketBloc(market: d.market, settings: d.settings)
                  ..add(const MarketStarted()),
          ),
          BlocProvider(
            create: (_) =>
                WatchlistBloc(d.watchlists)
                  ..add(const WatchlistLoadRequested()),
          ),
          BlocProvider(
            create: (_) =>
                HoldingsBloc(portfolio: d.portfolio, market: d.market)
                  ..add(const HoldingsStarted()),
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, mode) => MaterialApp(
            title: AppStrings.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: mode,
            home: HomeShell(portfolioNotice: d.portfolioNotice),
          ),
        ),
      ),
    );
  }
}
