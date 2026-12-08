import 'package:zerotwoone_trade/core/constants/app_assets.dart';
import 'package:zerotwoone_trade/core/constants/app_strings.dart';
import 'package:zerotwoone_trade/core/navigation/app_navigator.dart';
import 'package:zerotwoone_trade/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:zerotwoone_trade/features/orders/presentation/widgets/order_row.dart';
import 'package:zerotwoone_trade/shared/market/repositories/market_data_repository.dart';
import 'package:zerotwoone_trade/shared/portfolio/models/order.dart';
import 'package:zerotwoone_trade/shared/portfolio/repositories/portfolio_repository.dart';
import 'package:zerotwoone_trade/ui/atoms/app_icon.dart';
import 'package:zerotwoone_trade/ui/molecules/page_header.dart';
import 'package:zerotwoone_trade/ui/organisms/state_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Order history, newest first, including rejected orders.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => OrdersCubit(context.read<PortfolioRepository>()),
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => context.popScreen<void>(),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: const AppIcon(AppIcons.back),
          ),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PageHeader(
              eyebrow: AppStrings.ordersEyebrow,
              title: AppStrings.ordersTitle,
            ),
            Expanded(
              child: BlocBuilder<OrdersCubit, List<Order>>(
                builder: (context, orders) {
                  if (orders.isEmpty) {
                    return const StateView.empty(
                      title: AppStrings.emptyOrdersTitle,
                      message: AppStrings.emptyOrdersMessage,
                      illustration: AppAssets.emptyOrders,
                    );
                  }
                  final catalog = context
                      .read<MarketDataRepository>()
                      .catalogOrNull;
                  return ListView.separated(
                    itemCount: orders.length,
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      return OrderRow(
                        key: ValueKey(order.id),
                        order: order,
                        instrument: catalog?[order.symbol],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
