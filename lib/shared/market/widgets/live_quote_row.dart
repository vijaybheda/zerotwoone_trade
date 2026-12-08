import 'package:zerotwoone_trade/shared/market/models/instrument.dart';
import 'package:zerotwoone_trade/shared/market/widgets/live_quote_price.dart';
import 'package:zerotwoone_trade/ui/organisms/quote_row.dart';
import 'package:material_ui/material_ui.dart';

/// A [QuoteRow] wired to the live feed. The row itself is static; only the
/// price column listens to the market, and each row paints on its own layer.
class LiveQuoteRow extends StatelessWidget {
  const LiveQuoteRow({
    required this.instrument,
    this.onTap,
    this.leading,
    this.trailing,
    super.key,
  });

  final Instrument instrument;
  final VoidCallback? onTap;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: QuoteRow(
        instrument: instrument,
        onTap: onTap,
        leading: leading,
        trailing: trailing,
        price: LiveQuotePrice(symbol: instrument.symbol),
      ),
    );
  }
}
