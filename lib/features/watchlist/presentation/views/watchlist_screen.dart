import 'dart:async';

import 'package:zerotwoone_trade/core/constants/app_assets.dart';
import 'package:zerotwoone_trade/core/constants/app_config.dart';
import 'package:zerotwoone_trade/core/constants/app_strings.dart';
import 'package:zerotwoone_trade/core/navigation/app_navigator.dart';
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/features/markets/presentation/widgets/feed_settings_sheet.dart';
import 'package:zerotwoone_trade/features/order_ticket/presentation/views/order_ticket_screen.dart';
import 'package:zerotwoone_trade/features/watchlist/models/watchlist.dart';
import 'package:zerotwoone_trade/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:zerotwoone_trade/features/watchlist/presentation/bloc/watchlist_event.dart';
import 'package:zerotwoone_trade/features/watchlist/presentation/bloc/watchlist_state.dart';
import 'package:zerotwoone_trade/features/watchlist/presentation/widgets/stock_picker_sheet.dart';
import 'package:zerotwoone_trade/shared/market/repositories/market_data_repository.dart';
import 'package:zerotwoone_trade/shared/market/widgets/live_quote_row.dart';
import 'package:zerotwoone_trade/ui/atoms/app_icon.dart';
import 'package:zerotwoone_trade/ui/molecules/page_header.dart';
import 'package:zerotwoone_trade/ui/molecules/underline_tabs.dart';
import 'package:zerotwoone_trade/ui/organisms/confirm_dialog.dart';
import 'package:zerotwoone_trade/ui/organisms/name_dialog.dart';
import 'package:zerotwoone_trade/ui/organisms/state_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<WatchlistBloc, WatchlistState>(
      listenWhen: (a, b) =>
          b is WatchlistLoaded &&
          b.notice != null &&
          (a is! WatchlistLoaded || a.noticeId != b.noticeId),
      listener: (context, state) {
        final notice = (state as WatchlistLoaded).notice;
        if (notice == null) return;
        _showSnack(context, _noticeText(notice));
      },
      child: BlocBuilder<WatchlistBloc, WatchlistState>(
        buildWhen: (a, b) => a.runtimeType != b.runtimeType,
        builder: (context, state) => switch (state) {
          WatchlistLoading() => const StateView.loading(),
          WatchlistLoaded() => const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeader(
                eyebrow: AppStrings.watchlistEyebrow,
                title: AppStrings.tabWatchlist,
                trailing: FeedStatusChip(),
              ),
              _ListTabs(),
              Expanded(child: _SymbolList()),
            ],
          ),
        },
      ),
    );
  }

  static String _noticeText(WatchlistNotice notice) => switch (notice) {
    WatchlistNotice.restoredFromBackup => AppStrings.restoredFromBackup,
    WatchlistNotice.dataReset => AppStrings.dataReset,
    WatchlistNotice.tooManyLists => AppStrings.watchlistLimit,
    WatchlistNotice.listFull => AppStrings.watchlistFull,
    WatchlistNotice.lastList => AppStrings.lastWatchlist,
    WatchlistNotice.saveFailed => AppStrings.saveFailed,
  };
}

void _showSnack(
  BuildContext context,
  String message, {
  SnackBarAction? action,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: action,
        duration: action == null
            ? const Duration(seconds: 3)
            : AppDurations.undoWindow,
      ),
    );
}

class _ListTabs extends StatelessWidget {
  const _ListTabs();

  String? _validate(WatchlistCollection c, String name, {String? exceptId}) {
    if (name.isEmpty) return AppStrings.nameRequired;
    if (c.hasName(name, exceptId: exceptId)) return AppStrings.nameTaken;
    return null;
  }

  Future<void> _create(BuildContext context, WatchlistCollection c) async {
    final bloc = context.read<WatchlistBloc>();
    if (c.lists.length >= AppConfig.maxWatchlists) {
      _showSnack(context, AppStrings.watchlistLimit);
      return;
    }
    final name = await showNameDialog(
      context,
      title: AppStrings.newWatchlist,
      label: AppStrings.watchlistName,
      confirmLabel: AppStrings.create,
      maxLength: AppConfig.maxWatchlistNameLength,
      validate: (n) => _validate(c, n),
    );
    if (name != null) bloc.add(WatchlistCreated(name));
  }

  Future<void> _rename(BuildContext context, WatchlistCollection c) async {
    final bloc = context.read<WatchlistBloc>();
    final list = c.selected;
    final name = await showNameDialog(
      context,
      title: AppStrings.renameWatchlist,
      label: AppStrings.watchlistName,
      confirmLabel: AppStrings.save,
      maxLength: AppConfig.maxWatchlistNameLength,
      initialValue: list.name,
      validate: (n) => _validate(c, n, exceptId: list.id),
    );
    if (name != null) bloc.add(WatchlistRenamed(id: list.id, name: name));
  }

  Future<void> _delete(BuildContext context, WatchlistCollection c) async {
    final bloc = context.read<WatchlistBloc>();
    final list = c.selected;
    if (c.lists.length <= 1) {
      _showSnack(context, AppStrings.lastWatchlist);
      return;
    }
    final confirmed = await showConfirmDialog(
      context,
      title: AppStrings.deleteWatchlist,
      message: AppStrings.deleteWatchlistMessage(list.name),
      confirmLabel: AppStrings.delete,
      destructive: true,
    );
    if (confirmed) bloc.add(WatchlistDeleted(list.id));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WatchlistBloc, WatchlistState>(
      builder: (context, state) {
        if (state is! WatchlistLoaded) return const SizedBox.shrink();
        final c = state.collection;
        final selectedIndex = c.lists.indexWhere((l) => l.id == c.selectedId);
        return UnderlineTabs(
          labels: [for (final l in c.lists) l.name],
          selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
          onSelected: (i) => context.read<WatchlistBloc>().add(
            WatchlistSelected(c.lists[i].id),
          ),
          onLongPress: (i) {
            context.read<WatchlistBloc>().add(WatchlistSelected(c.lists[i].id));
            unawaited(_rename(context, c.copyWith(selectedId: c.lists[i].id)));
          },
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: AppStrings.newWatchlist,
                onPressed: () => _create(context, c),
                icon: const AppIcon(AppIcons.add),
              ),
              PopupMenuButton<_ListAction>(
                tooltip: MaterialLocalizations.of(context).showMenuTooltip,
                icon: const AppIcon(AppIcons.more),
                onSelected: (action) => switch (action) {
                  _ListAction.add => _addStocks(context, c.selected),
                  _ListAction.rename => _rename(context, c),
                  _ListAction.delete => _delete(context, c),
                },
                itemBuilder: (context) => [
                  _menuItem(
                    _ListAction.add,
                    AppIcons.add,
                    AppStrings.addStocks,
                  ),
                  _menuItem(
                    _ListAction.rename,
                    AppIcons.rename,
                    AppStrings.renameWatchlist,
                  ),
                  _menuItem(
                    _ListAction.delete,
                    AppIcons.delete,
                    AppStrings.deleteWatchlist,
                    color: context.colors.loss,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  static PopupMenuItem<_ListAction> _menuItem(
    _ListAction value,
    IconData icon,
    String label, {
    Color? color,
  }) => PopupMenuItem(
    value: value,
    child: Row(
      children: [
        AppIcon(icon, color: color),
        const SizedBox(width: AppSpacing.md),
        Text(label, style: TextStyle(color: color)),
      ],
    ),
  );
}

enum _ListAction { add, rename, delete }

Future<void> _addStocks(BuildContext context, Watchlist list) async {
  final bloc = context.read<WatchlistBloc>();
  final catalog = context.read<MarketDataRepository>().catalogOrNull;
  if (catalog == null) return;
  if (list.symbols.length >= AppConfig.maxSymbolsPerWatchlist) {
    _showSnack(context, AppStrings.watchlistFull);
    return;
  }
  final picked = await showStockPicker(
    context,
    catalog: catalog,
    existing: list.symbols.toSet(),
  );
  if (picked != null && picked.isNotEmpty) {
    bloc.add(WatchlistSymbolsAdded(id: list.id, symbols: picked));
  }
}

class _SymbolList extends StatelessWidget {
  const _SymbolList();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WatchlistBloc, WatchlistState>(
      buildWhen: (a, b) =>
          a is! WatchlistLoaded ||
          b is! WatchlistLoaded ||
          a.selected != b.selected,
      builder: (context, state) {
        if (state is! WatchlistLoaded) return const SizedBox.shrink();
        final list = state.selected;
        if (list.symbols.isEmpty) {
          return StateView.empty(
            title: AppStrings.emptyWatchlistTitle,
            message: AppStrings.emptyWatchlistMessage,
            illustration: AppAssets.emptyWatchlist,
            actionLabel: AppStrings.addStocks,
            onAction: () => _addStocks(context, list),
          );
        }
        return _ReorderableSymbols(list: list);
      },
    );
  }
}

class _ReorderableSymbols extends StatelessWidget {
  const _ReorderableSymbols({required this.list});

  final Watchlist list;

  void _remove(BuildContext context, String symbol, int index) {
    final bloc = context.read<WatchlistBloc>()
      ..add(WatchlistSymbolRemoved(id: list.id, symbol: symbol));
    _showSnack(
      context,
      AppStrings.removedFromWatchlist(symbol),
      action: SnackBarAction(
        label: AppStrings.undo,
        onPressed: () => bloc.add(
          WatchlistSymbolRestored(id: list.id, symbol: symbol, index: index),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<MarketDataRepository>().catalog;
    final colors = context.colors;
    final symbols = list.symbols;
    return ReorderableListView.builder(
      key: PageStorageKey(list.id),
      buildDefaultDragHandles: false,
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      itemCount: symbols.length,
      onReorderItem: (from, to) => context.read<WatchlistBloc>().add(
        WatchlistSymbolMoved(id: list.id, fromIndex: from, toIndex: to),
      ),
      footer: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: OutlinedButton.icon(
          onPressed: () => _addStocks(context, list),
          icon: const AppIcon(AppIcons.add),
          label: const Text(AppStrings.addStocks),
        ),
      ),
      itemBuilder: (context, index) {
        final symbol = symbols[index];
        final instrument = catalog[symbol];
        return Dismissible(
          key: ValueKey(symbol),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => _remove(context, symbol, index),
          background: ColoredBox(
            color: colors.loss,
            child: Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: AppSpacing.xl),
                child: AppIcon(AppIcons.delete, color: colors.onAccent),
              ),
            ),
          ),
          child: instrument == null
              ? const SizedBox.shrink()
              : DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: colors.border)),
                  ),
                  child: LiveQuoteRow(
                    instrument: instrument,
                    onTap: () => context.pushScreen<void>(
                      OrderTicketScreen(instrument: instrument),
                    ),
                    trailing: ReorderableDragStartListener(
                      index: index,
                      child: Semantics(
                        label: AppStrings.reorderHint,
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.xs),
                          child: AppIcon(
                            AppIcons.drag,
                            color: colors.textTertiary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}
