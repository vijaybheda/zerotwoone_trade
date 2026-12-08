import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';

/// Decorative SVG illustration for empty and error states.
class AppIllustration extends StatelessWidget {
  const AppIllustration(
    this.asset, {
    this.size = AppSpacing.illustrationSize,
    this.tint,
    super.key,
  });

  final String asset;
  final double size;

  /// Recolours single-colour artwork to fit the current theme.
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final tint = this.tint;
    return ExcludeSemantics(
      child: SvgPicture.asset(
        asset,
        width: size,
        height: size,
        colorFilter: tint == null
            ? null
            : ColorFilter.mode(tint, BlendMode.srcIn),
        placeholderBuilder: (_) => SizedBox.square(dimension: size),
      ),
    );
  }
}
