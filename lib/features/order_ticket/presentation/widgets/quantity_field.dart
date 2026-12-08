import 'package:zerotwoone_trade/core/constants/app_config.dart';
import 'package:zerotwoone_trade/core/constants/app_strings.dart';
import 'package:zerotwoone_trade/core/theme/app_colors.dart';
import 'package:zerotwoone_trade/core/theme/app_typography.dart';
import 'package:zerotwoone_trade/features/order_ticket/presentation/bloc/order_ticket_bloc.dart';
import 'package:zerotwoone_trade/features/order_ticket/presentation/bloc/order_ticket_state.dart';
import 'package:zerotwoone_trade/features/order_ticket/presentation/widgets/ticket_issue_text.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Whole-number quantity input. Owns its controller and focus node.
class QuantityField extends StatefulWidget {
  const QuantityField({required this.onSubmitted, super.key});

  final VoidCallback onSubmitted;

  @override
  State<QuantityField> createState() => _QuantityFieldState();
}

class _QuantityFieldState extends State<QuantityField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrderTicketBloc, OrderTicketState>(
      buildWhen: (a, b) =>
          a.visibleIssue != b.visibleIssue || a.isSubmitting != b.isSubmitting,
      builder: (context, state) {
        final issue = state.visibleIssue;
        return TextField(
          controller: _controller,
          focusNode: _focus,
          autofocus: true,
          enabled: !state.isSubmitting,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(AppConfig.maxQuantityDigits),
          ],
          style: AppTypography.ticker(
            size: 22,
            weight: FontWeight.w700,
            color: context.colors.textPrimary,
          ),
          onChanged: (text) =>
              context.read<OrderTicketBloc>().add(TicketQuantityChanged(text)),
          onSubmitted: (_) => widget.onSubmitted(),
          decoration: InputDecoration(
            labelText: AppStrings.quantity,
            hintText: AppStrings.quantityHint,
            errorText: issue != null && issue.isQuantityIssue
                ? ticketIssueText(issue, state)
                : null,
          ),
        );
      },
    );
  }
}
