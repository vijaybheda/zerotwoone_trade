import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/shared/market/models/instrument.dart';
import 'package:zerotwoone_trade/ui/molecules/instrument_avatar.dart';
import 'package:material_ui/material_ui.dart';

/// One instrument row: [leading] · logo · symbol and name · [price] ·
/// [trailing]. Stateless and price-agnostic; callers supply the live price
/// widget so only that part rebuilds on a tick.
class QuoteRow extends StatelessWidget {
  const QuoteRow({
    required this.instrument,
    required this.price,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    super.key,
  });

  final Instrument instrument;
  final Widget price;

  /// Second line under the symbol; defaults to the company name.
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    final leading = this.leading;
    final trailing = this.trailing;
    return Material(
      color: colors.background,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.quoteRowHeight,
          ),
          child: Padding(
            padding: AppSpacing.row,
            child: Row(
              children: [
                if (leading != null) ...[
                  leading,
                  const SizedBox(width: AppSpacing.sm),
                ],
                InstrumentAvatar(instrument: instrument),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        instrument.symbol,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        subtitle ?? instrument.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                price,
                if (trailing != null) ...[
                  const SizedBox(width: AppSpacing.xs),
                  trailing,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
