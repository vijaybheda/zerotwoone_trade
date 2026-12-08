import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/ui/atoms/app_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Pill search box. Owns its controller and focus node and disposes them.
class SearchField extends StatefulWidget {
  const SearchField({
    required this.hint,
    required this.onChanged,
    this.autofocus = false,
    super.key,
  });

  final String hint;
  final ValueChanged<String> onChanged;
  final bool autofocus;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final pill = OutlineInputBorder(
      borderRadius: AppRadius.pillRadius,
      borderSide: BorderSide(color: colors.border),
    );
    return TextField(
      controller: _controller,
      focusNode: _focus,
      autofocus: widget.autofocus,
      onChanged: widget.onChanged,
      onTapOutside: (_) => _focus.unfocus(),
      textInputAction: TextInputAction.search,
      autocorrect: false,
      enableSuggestions: false,
      maxLength: 40,
      decoration: InputDecoration(
        hintText: widget.hint,
        counterText: '',
        isDense: true,
        prefixIcon: AppIcon(
          AppIcons.search,
          size: AppSpacing.iconSizeSmall,
          color: colors.textSecondary,
        ),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (context, value, _) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  onPressed: _clear,
                  tooltip: MaterialLocalizations.of(context)
                      .deleteButtonTooltip,
                  icon: AppIcon(
                    AppIcons.clear,
                    size: AppSpacing.iconSizeSmall,
                    color: colors.textSecondary,
                  ),
                ),
        ),
        border: pill,
        enabledBorder: pill,
        focusedBorder: pill.copyWith(
          borderSide: BorderSide(color: colors.accent),
        ),
      ),
    );
  }
}
