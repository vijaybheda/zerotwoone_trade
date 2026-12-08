import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/shared/market/models/instrument.dart';
import 'package:zerotwoone_trade/ui/atoms/app_network_image.dart';

/// Round company logo, or a monogram while it loads, when it fails, or when
/// the instrument has no logo (indices).
class InstrumentAvatar extends StatelessWidget {
  const InstrumentAvatar({
    required this.instrument,
    this.size = AppSpacing.avatarSize,
    super.key,
  });

  final Instrument instrument;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: colors.border),
      ),
      child: AppNetworkImage(
        url: instrument.logoUrl,
        size: size,
        borderRadius: BorderRadius.circular(size / 2),
        semanticLabel: instrument.name,
        placeholder: (context) => _Monogram(
          text: instrument.monogram,
          size: size,
          background: _background(context.colors, instrument.symbol),
        ),
      ),
    );
  }

  static Color _background(AppColors colors, String symbol) {
    final palette = colors.monogramPalette;
    final hash = symbol.codeUnits.fold<int>(0, (h, c) => (h * 31 + c) & 0xFFFF);
    return palette[hash % palette.length];
  }
}

class _Monogram extends StatelessWidget {
  const _Monogram({
    required this.text,
    required this.size,
    required this.background,
  });

  final String text;
  final double size;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ColoredBox(
        color: background,
        child: Center(
          child: Text(
            text,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: size * 0.36,
              color: context.colors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
