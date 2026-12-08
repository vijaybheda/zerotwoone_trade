import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/core/constants/app_strings.dart';
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:zerotwoone_trade/features/watchlist/presentation/bloc/watchlist_event.dart';
import 'package:zerotwoone_trade/features/watchlist/presentation/bloc/watchlist_state.dart';
import 'package:zerotwoone_trade/ui/atoms/app_icon.dart';

typedef _Membership = ({String id, String name, bool contains});

/// Adds or removes [symbol] from the selected watchlist.
class WatchlistToggleButton extends StatelessWidget {
  const WatchlistToggleButton({required this.symbol, super.key});

  final String symbol;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<WatchlistBloc, WatchlistState, _Membership?>(
      selector: (state) => switch (state) {
        WatchlistLoaded(:final selected) => (
          id: selected.id,
          name: selected.name,
          contains: selected.symbols.contains(symbol),
        ),
        WatchlistLoading() => null,
      },
      builder: (context, m) {
        if (m == null) return const SizedBox.shrink();
        final colors = context.colors;
        return IconButton(
          tooltip: m.contains
              ? AppStrings.removeFromWatchlist
              : AppStrings.addToWatchlist,
          onPressed: () {
            final bloc = context.read<WatchlistBloc>();
            if (m.contains) {
              bloc.add(WatchlistSymbolRemoved(id: m.id, symbol: symbol));
            } else {
              bloc.add(WatchlistSymbolsAdded(id: m.id, symbols: [symbol]));
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.addedToWatchlist(symbol, m.name)),
                  ),
                );
            }
          },
          icon: AppIcon(
            m.contains ? AppIcons.watchlisted : AppIcons.watchlist,
            color: m.contains ? colors.accent : colors.textTertiary,
          ),
        );
      },
    );
  }
}
