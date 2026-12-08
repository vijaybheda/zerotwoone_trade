import 'package:zerotwoone_trade/core/theme/app_spacing.dart';
import 'package:zerotwoone_trade/features/order_ticket/presentation/bloc/order_ticket_bloc.dart';
import 'package:zerotwoone_trade/features/order_ticket/presentation/bloc/order_ticket_state.dart';
import 'package:zerotwoone_trade/shared/market/models/instrument.dart';
import 'package:zerotwoone_trade/shared/market/models/quote.dart';
import 'package:zerotwoone_trade/ui/atoms/price_text.dart';
import 'package:zerotwoone_trade/ui/molecules/change_text.dart';
import 'package:zerotwoone_trade/ui/molecules/instrument_avatar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Logo, name and the live price of the instrument being traded.
class TicketHeader extends StatelessWidget {
  const TicketHeader({required this.instrument, super.key});

  final Instrument instrument;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        InstrumentAvatar(
          instrument: instrument,
          size: AppSpacing.avatarSizeLarge,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(instrument.symbol, style: text.titleLarge),
              Text(
                instrument.name,
                style: text.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        BlocSelector<OrderTicketBloc, OrderTicketState, Quote?>(
          selector: (state) => state.quote,
          builder: (context, quote) => quote == null
              ? const SizedBox.shrink()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    PriceText(
                      price: quote.ltp,
                      direction: quote.direction,
                      seq: quote.seq,
                      size: 20,
                      weight: FontWeight.w700,
                      showSymbol: true,
                    ),
                    ChangeText(amount: quote.change, bps: quote.changeBps),
                  ],
                ),
        ),
      ],
    );
  }
}
