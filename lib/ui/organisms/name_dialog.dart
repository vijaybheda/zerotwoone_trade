import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zerotwoone_trade/core/constants/app_strings.dart';

/// Single-field name prompt. Returns the trimmed name, or `null` if
/// cancelled. [validate] returns an error message or `null` when valid.
Future<String?> showNameDialog(
  BuildContext context, {
  required String title,
  required String label,
  required String confirmLabel,
  required String? Function(String name) validate,
  required int maxLength,
  String initialValue = '',
}) => showDialog<String>(
  context: context,
  builder: (_) => _NameDialog(
    title: title,
    label: label,
    confirmLabel: confirmLabel,
    validate: validate,
    maxLength: maxLength,
    initialValue: initialValue,
  ),
);

class _NameDialog extends StatefulWidget {
  const _NameDialog({
    required this.title,
    required this.label,
    required this.confirmLabel,
    required this.validate,
    required this.maxLength,
    required this.initialValue,
  });

  final String title;
  final String label;
  final String confirmLabel;
  final String? Function(String name) validate;
  final int maxLength;
  final String initialValue;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );
  String? _error;
  bool _touched = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    final error = widget.validate(name);
    if (error != null) {
      setState(() {
        _touched = true;
        _error = error;
      });
      return;
    }
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: widget.maxLength,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.done,
        inputFormatters: [
          LengthLimitingTextInputFormatter(widget.maxLength),
          FilteringTextInputFormatter.deny(RegExp(r'[\n\r\t]')),
        ],
        decoration: InputDecoration(
          labelText: widget.label,
          errorText: _error,
        ),
        onChanged: (value) {
          if (_touched) setState(() => _error = widget.validate(value.trim()));
        },
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AppStrings.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.confirmLabel)),
      ],
    );
  }
}
