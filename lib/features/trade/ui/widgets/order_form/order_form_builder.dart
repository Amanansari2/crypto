import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers/order_calculation_provider.dart';
import '../../../data/providers/trade_provider.dart';
import 'limit_order_form.dart';
import 'market_order_form.dart';

class OrderFormBuilder extends ConsumerStatefulWidget {
  final String symbol;
  const OrderFormBuilder({super.key, required this.symbol});

  @override
  ConsumerState<OrderFormBuilder> createState() =>
      _OrderFormBuilderState();
}

class _OrderFormBuilderState
    extends ConsumerState<OrderFormBuilder> {
  String? _previousOrderType;
  String? _previousSymbol;

  @override
  Widget build(BuildContext context, ) {
    final state = ref.watch(tradeHomeProvider);

    final currentOrderType = state.orderType;
    final currentSymbol = widget.symbol;

    final orderTypeChanged = _previousOrderType != null &&
        _previousOrderType != currentOrderType;

    final symbolChanged = _previousSymbol != null &&
        _previousSymbol != currentSymbol;

    if (orderTypeChanged || symbolChanged) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        ref.read(orderCalculationProvider.notifier).clearAmount();
      });
    }

    _previousOrderType = currentOrderType;
    _previousSymbol = currentSymbol;

    switch (state.orderType) {
      case 'Market':
        return  MarketOrderForm(
          key: ValueKey('market_${widget.symbol}'),
          symbol: widget.symbol,);

      // case 'Advanced Limit':
      //   return const AdvancedLimitForm();
      //
      // case 'Trigger':
      //   return const TriggerOrderForm();
      //
      // case 'Scaled Order':
      //   return const ScaledOrderForm();


      default:
        return  LimitOrderForm(
          key: ValueKey('limit_${widget.symbol}'),
          symbol:widget. symbol,);
    }
  }
}