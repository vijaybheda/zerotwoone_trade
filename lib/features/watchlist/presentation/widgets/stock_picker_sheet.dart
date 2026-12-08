import 'package:zerotwoone_trade/core/constants/app_assets.dart';
import 'package:zerotwoone_trade/core/constants/app_config.dart';
import 'package:zerotwoone_trade/core/constants/app_strings.dart';
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/shared/market/models/instrument_catalog.dart';
import 'package:zerotwoone_trade/ui/molecules/instrument_avatar.dart';
import 'package:zerotwoone_trade/ui/molecules/primary_button.dart';
import 'package:zerotwoone_trade/ui/molecules/search_field.dart';
import 'package:zerotwoone_trade/ui/organisms/state_view.dart';
import 'package:material_ui/material_ui.dart';

/// Multi-select stock search. Returns the chosen symbols in tap order, or
/// `null` if dismissed. Stocks already in the list show as checked and fixed.
Future<List<String>?> showStockPicker(
  BuildContext context, {
  required InstrumentCatalog catalog,
  required Set<String> existing,
}) => showModalBottomSheet<List<String>>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => _StockPicker(catalog: catalog, existing: existing),
);

class _StockPicker extends StatefulWidget {
  const _StockPicker({required this.catalog, required this.existing});

  final InstrumentCatalog catalog;
  final Set<String> existing;

  @override
  State<_StockPicker> createState() => _StockPickerState();
}

class _StockPickerState extends State<_StockPicker> {
  final List<String> _picked = [];
  String _query = '';

  int get _room =>
      AppConfig.maxSymbolsPerWatchlist -
      widget.existing.length -
      _picked.length;

  void _toggle(String symbol) => setState(() {
    if (!_picked.remove(symbol) && _room > 0) _picked.add(symbol);
  });

  @override
  Widget build(BuildContext context) {
    final results = widget.catalog.searchEquities(_query);
    final colors = context.colors;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, controller) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppStrings.addStocks,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                SearchField(
                  hint: AppStrings.searchHint,
                  onChanged: (q) => setState(() => _query = q),
                ),
              ],
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? const StateView.empty(
                    title: AppStrings.noSearchResults,
                    message: AppStrings.noSearchResultsHint,
                    illustration: AppAssets.notFound,
                  )
                : ListView.builder(
                    controller: controller,
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final instrument = results[index];
                      final symbol = instrument.symbol;
                      final fixed = widget.existing.contains(symbol);
                      final checked = fixed || _picked.contains(symbol);
                      final enabled = !fixed && (checked || _room > 0);
                      return CheckboxListTile(
                        key: ValueKey(symbol),
                        value: checked,
                        enabled: enabled,
                        onChanged: enabled ? (_) => _toggle(symbol) : null,
                        secondary: InstrumentAvatar(instrument: instrument),
                        title: Text(symbol),
                        subtitle: Text(
                          instrument.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    },
                  ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.border)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: PrimaryButton(
                  label: AppStrings.addSelected(_picked.length),
                  onPressed: _picked.isEmpty
                      ? null
                      : () => Navigator.of(context).pop(List.of(_picked)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
