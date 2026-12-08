import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';

enum ButtonTone { neutral, buy, sell }

/// Full-width primary action. Shows a spinner and ignores taps while busy.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.tone = ButtonTone.neutral,
    this.isBusy = false,
    super.key,
  });

  final String label;

  /// `null` disables the button.
  final VoidCallback? onPressed;
  final ButtonTone tone;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final background = switch (tone) {
      ButtonTone.neutral => colors.textPrimary,
      ButtonTone.buy => colors.gain,
      ButtonTone.sell => colors.loss,
    };
    final foreground = tone == ButtonTone.neutral
        ? colors.background
        : colors.onAccent;
    return FilledButton(
      onPressed: isBusy ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        disabledBackgroundColor: isBusy
            ? background.withValues(alpha: 0.7)
            : colors.surfaceMuted,
        disabledForegroundColor: isBusy ? foreground : colors.textTertiary,
      ),
      child: AnimatedSwitcher(
        duration: AppDurations.fast,
        child: isBusy
            ? SizedBox.square(
                key: const ValueKey('busy'),
                dimension: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: foreground,
                ),
              )
            : Text(label, key: const ValueKey('label')),
      ),
    );
  }
}
