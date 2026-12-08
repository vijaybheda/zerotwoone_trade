import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';

/// Label over a value; the value is any widget (price, change, text).
class StatTile extends StatelessWidget {
  const StatTile({
    required this.label,
    required this.value,
    this.alignEnd = false,
    super.key,
  });

  final String label;
  final Widget value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: AppSpacing.xs),
        value,
      ],
    );
  }
}

/// A label/value pair on one line, used in summaries.
class StatLine extends StatelessWidget {
  const StatLine({required this.label, required this.value, super.key});

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 2),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          value,
        ],
      ),
    );
  }
}
