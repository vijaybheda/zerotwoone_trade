import 'package:zerotwoone_trade/core/money/money.dart';
import 'package:zerotwoone_trade/core/money/money_formatter.dart';
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/core/theme/app_typography.dart';
import 'package:zerotwoone_trade/shared/market/models/quote.dart';
import 'package:material_ui/material_ui.dart';

/// A live price in the monospaced ticker face that briefly flashes green or
/// red when [seq] changes. The flash animates only a background colour; the
/// text itself is built once per tick.
class PriceText extends StatefulWidget {
  const PriceText({
    required this.price,
    required this.direction,
    required this.seq,
    this.size = 15,
    this.weight = FontWeight.w400,
    this.showSymbol = false,
    this.color,
    super.key,
  });

  final Money price;
  final PriceDirection direction;
  final int seq;
  final double size;
  final FontWeight weight;
  final bool showSymbol;
  final Color? color;

  @override
  State<PriceText> createState() => _PriceTextState();
}

class _PriceTextState extends State<PriceText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flash = AnimationController(
    vsync: this,
    duration: AppDurations.priceFlash,
    value: 1,
  );

  @override
  void didUpdateWidget(PriceText oldWidget) {
    super.didUpdateWidget(oldWidget);
    final ticked = widget.seq != oldWidget.seq;
    if (ticked &&
        widget.direction != PriceDirection.flat &&
        !MediaQuery.disableAnimationsOf(context)) {
      _flash.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _flash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final flashColor = switch (widget.direction) {
      PriceDirection.up => colors.flashGain,
      PriceDirection.down => colors.flashLoss,
      PriceDirection.flat => colors.flashGain.withValues(alpha: 0),
    };
    final text = Text(
      widget.showSymbol
          ? MoneyFormatter.format(widget.price)
          : MoneyFormatter.amount(widget.price),
      maxLines: 1,
      style: AppTypography.ticker(
        size: widget.size,
        weight: widget.weight,
        color: widget.color ?? colors.textPrimary,
      ),
    );
    return AnimatedBuilder(
      animation: _flash,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xxs,
        ),
        child: text,
      ),
      builder: (context, child) => DecoratedBox(
        decoration: BoxDecoration(
          color: Color.lerp(
            flashColor,
            flashColor.withValues(alpha: 0),
            Curves.easeOut.transform(_flash.value),
          ),
          borderRadius: AppRadius.small,
        ),
        child: child,
      ),
    );
  }
}
