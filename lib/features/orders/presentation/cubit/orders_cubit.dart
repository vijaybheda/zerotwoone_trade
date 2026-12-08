import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:zerotwoone_trade/shared/portfolio/models/order.dart';
import 'package:zerotwoone_trade/shared/portfolio/models/portfolio.dart';
import 'package:zerotwoone_trade/shared/portfolio/repositories/portfolio_repository.dart';

/// Order history, newest first, kept in sync with the portfolio.
class OrdersCubit extends Cubit<List<Order>> {
  OrdersCubit(PortfolioRepository portfolio) : super(portfolio.current.orders) {
    _subscription = portfolio.stream.listen((p) => emit(p.orders));
  }

  late final StreamSubscription<Portfolio> _subscription;

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
