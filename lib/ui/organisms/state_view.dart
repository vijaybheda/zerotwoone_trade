import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/core/constants/app_assets.dart';
import 'package:zerotwoone_trade/core/constants/app_strings.dart';
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/ui/atoms/app_illustration.dart';
import 'package:zerotwoone_trade/ui/atoms/app_loader.dart';

/// Loading, error and empty states with one consistent layout.
class StateView extends StatelessWidget {
  const StateView.loading({super.key})
    : _kind = _Kind.loading,
      title = null,
      message = null,
      illustration = null,
      actionLabel = null,
      onAction = null;

  const StateView.error({
    required String this.title,
    required VoidCallback this.onAction,
    this.message,
    super.key,
  }) : _kind = _Kind.error,
       illustration = AppAssets.notFound,
       actionLabel = AppStrings.retry;

  const StateView.empty({
    required String this.title,
    required String this.illustration,
    this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  }) : _kind = _Kind.empty;

  final _Kind _kind;
  final String? title;
  final String? message;
  final String? illustration;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    if (_kind == _Kind.loading) return const Center(child: AppLoader());
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    final title = this.title;
    final message = this.message;
    final illustration = this.illustration;
    final actionLabel = this.actionLabel;
    final onAction = this.onAction;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (illustration != null)
              AppIllustration(
                illustration,
                tint: _kind == _Kind.error ? colors.textTertiary : null,
              ),
            const SizedBox(height: AppSpacing.lg),
            if (title != null)
              Text(title, style: text.titleMedium, textAlign: TextAlign.center),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(message, style: text.bodySmall, textAlign: TextAlign.center),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.lg),
              OutlinedButton(onPressed: onAction, child: Text(actionLabel)),
            ],
          ],
        ),
      ),
    );
  }
}

enum _Kind { loading, error, empty }
