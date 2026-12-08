import 'package:zerotwoone_trade/app/home_tab_cubit.dart';
import 'package:zerotwoone_trade/core/constants/app_assets.dart';
import 'package:zerotwoone_trade/core/constants/app_strings.dart';
import 'package:zerotwoone_trade/core/navigation/app_navigator.dart';
import 'package:zerotwoone_trade/core/storage/load_notice.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/features/holdings/presentation/views/holdings_screen.dart';
import 'package:zerotwoone_trade/features/markets/presentation/views/markets_screen.dart';
import 'package:zerotwoone_trade/features/orders/presentation/views/orders_screen.dart';
import 'package:zerotwoone_trade/features/settings/presentation/views/settings_screen.dart';
import 'package:zerotwoone_trade/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:zerotwoone_trade/features/watchlist/presentation/bloc/watchlist_event.dart';
import 'package:zerotwoone_trade/features/watchlist/presentation/views/watchlist_screen.dart';
import 'package:zerotwoone_trade/shared/market/bloc/market_bloc.dart';
import 'package:zerotwoone_trade/shared/market/repositories/market_data_repository.dart';
import 'package:zerotwoone_trade/ui/atoms/app_icon.dart';
import 'package:zerotwoone_trade/ui/organisms/state_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Top bar, bottom navigation and app lifecycle handling.
///
/// Only the visible tab is built, so off-screen lists never rebuild on ticks.
/// The feed pauses while the app is in the background and resumes on return,
/// unless the user paused it themselves.
class HomeShell extends StatefulWidget {
  const HomeShell({this.portfolioNotice = LoadNotice.none, super.key});

  final LoadNotice portfolioNotice;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final AppLifecycleListener _lifecycle;
  bool _pausedByLifecycle = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: _onBackground,
      onShow: _onForeground,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _showStartupNotice());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _onBackground() {
    context.read<WatchlistBloc>().add(const WatchlistFlushRequested());
    if (context.read<MarketDataRepository>().config.isPaused) return;
    _pausedByLifecycle = true;
    context.read<MarketBloc>().add(const MarketPaused());
  }

  void _onForeground() {
    if (!_pausedByLifecycle) return;
    _pausedByLifecycle = false;
    context.read<MarketBloc>().add(const MarketResumed());
  }

  void _showStartupNotice() {
    final message = switch (widget.portfolioNotice) {
      LoadNotice.none => null,
      LoadNotice.restoredFromBackup => AppStrings.restoredFromBackup,
      LoadNotice.reset => AppStrings.dataReset,
    };
    if (message == null || !mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeTabCubit, HomeTab>(
      builder: (context, tab) => Scaffold(
        appBar: AppBar(
          titleSpacing: AppSpacing.lg,
          title: Row(
            children: [
              Image.asset(
                AppAssets.logo,
                width: 28,
                height: 28,
                semanticLabel: AppStrings.appName,
              ),
              const SizedBox(width: AppSpacing.sm),
              const Text(AppStrings.appName),
            ],
          ),
          actions: [
            IconButton(
              tooltip: AppStrings.orders,
              onPressed: () => context.pushScreen<void>(const OrdersScreen()),
              icon: const AppIcon(AppIcons.orders),
            ),
            IconButton(
              tooltip: AppStrings.settings,
              onPressed: () => context.pushScreen<void>(const SettingsScreen()),
              icon: const AppIcon(AppIcons.settings),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
        ),
        body: SafeArea(
          bottom: false,
          child: BlocBuilder<MarketBloc, MarketState>(
            buildWhen: (a, b) => a.runtimeType != b.runtimeType,
            builder: (context, market) => switch (market) {
              MarketLoading() => const StateView.loading(),
              MarketFailure() => StateView.error(
                title: AppStrings.catalogLoadFailed,
                onAction: () =>
                    context.read<MarketBloc>().add(const MarketStarted()),
              ),
              MarketLive() => switch (tab) {
                HomeTab.watchlist => const WatchlistScreen(),
                HomeTab.markets => const MarketsScreen(),
                HomeTab.holdings => const HoldingsScreen(),
              },
            },
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab.index,
          onDestinationSelected: (i) =>
              context.read<HomeTabCubit>().select(HomeTab.values[i]),
          destinations: const [
            NavigationDestination(
              icon: AppIcon(AppIcons.watchlist),
              label: AppStrings.tabWatchlist,
            ),
            NavigationDestination(
              icon: AppIcon(AppIcons.markets),
              label: AppStrings.tabMarkets,
            ),
            NavigationDestination(
              icon: AppIcon(AppIcons.holdings),
              label: AppStrings.tabHoldings,
            ),
          ],
        ),
      ),
    );
  }
}
