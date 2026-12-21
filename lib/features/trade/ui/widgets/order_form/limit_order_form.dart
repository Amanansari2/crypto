import 'package:crypto_app/features/trade/ui/widgets/order_form/trade_buttons.dart';
import 'package:crypto_app/features/trade/ui/widgets/text_field/trade_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../app/router/route_names.dart';
import '../../../../../core/utils/constants/app_colors.dart';
import '../../../../../shared/providers/app_provider.dart';
import '../../../../../shared/widgets/custom_trade_slider.dart';
import '../../../data/providers/home_ticker_provider.dart';
import '../../../data/providers/limit_order_provider.dart';
import '../../../data/providers/order_calculation_provider.dart';
import '../../../data/providers/trade_provider.dart';
import '../bottom_sheets/price_type_sheet.dart';

class LimitOrderForm extends ConsumerStatefulWidget {
  final String symbol;

  const LimitOrderForm({super.key, required this.symbol});

  @override
  ConsumerState<LimitOrderForm> createState() => _LimitOrderFormState();
}

class _LimitOrderFormState extends ConsumerState<LimitOrderForm> {
  late final TextEditingController priceController;
  late final TextEditingController _takeProfitController;
  late final TextEditingController _stopLossController;
  late final TextEditingController _amountController;
  ProviderSubscription<LimitOrderState>? _orderSubscription;

  @override
  void initState() {
    super.initState();
    priceController = TextEditingController();
    _amountController = TextEditingController();
    _takeProfitController = TextEditingController();
    _stopLossController = TextEditingController();
    _orderSubscription = ref.listenManual(
      limitOrderProvider,
          (previous, next) {
        if (previous?.isLoading == true &&
            next.isLoading == false &&
            next.response?.success == true) {
          _amountController.clear();
          _takeProfitController.clear();
          _stopLossController.clear();
        }
      },
    );

    Future.microtask(() {
      final localStorage = ref.read(localStorageProvider);
      final savedPriceType = localStorage.getPriceType();

      ref
          .read(orderCalculationProvider.notifier)
          .setPriceType(savedPriceType);

      final leverage = ref.read(tradeHomeProvider).leverage;

      ref.read(orderCalculationProvider.notifier).setLeverage(leverage);
    });

    _listenToTicker(widget.symbol);
  }

  @override
  void dispose() {
    _orderSubscription?.close();
    priceController.dispose();
    _amountController.dispose();
    _takeProfitController.dispose();
    _stopLossController.dispose();
    super.dispose();
  }

  void _listenToTicker(String symbol) {
    ref.listenManual(homeTickerProvider(symbol), (previous, next) {
      next.whenData((ticker) {
        ref
            .read(orderCalculationProvider.notifier)
            .setMarketPrice(ticker.lastPrice);
      });
    });
  }

  void _setTickerPrice(double price) {
    if (price <= 0) return;

    if (priceController.text.isEmpty) {
      final formattedPrice = price.toStringAsFixed(2);

      priceController.text = formattedPrice;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        ref.read(orderCalculationProvider.notifier).setLimitPrice(price);
      });
    }
  }


  void _onAmountChanged(String value) {
    final amount = double.tryParse(value) ?? 0;

    ref
        .read(orderCalculationProvider.notifier)
        .setLimitAmount(amount);
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn =
        (ref.read(localStorageProvider).getToken() ?? '').isNotEmpty;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final tickerAsync = ref.watch(homeTickerProvider(widget.symbol));
    final calculationState = ref.watch(orderCalculationProvider);
    final limitOrderState = ref.watch(limitOrderProvider);
    final tradeState = ref.watch(tradeHomeProvider);

    final minimumErrorText = calculationState.priceType == 'USDT'
        ? 'Minimum amount is ${calculationState.limitMinimumAmount.toStringAsFixed(2)} USDT'
        : 'Minimum lot size is ${calculationState.limitMinimumAmount.toStringAsFixed(5)} BTC';

    final hasMinimumError =
        calculationState.amount > 0 &&
            calculationState.amount < calculationState.limitMinimumAmount;

    return Column(
      children: [
        SizedBox(height: 6),
        tickerAsync.when(
          data: (ticker) {
            _setTickerPrice(ticker.lastPrice);
            return AppTextField(
              dark: dark,
              labelText: 'Price USDT',
              controller: priceController,
              onChanged: (value) {
                ref.read(orderCalculationProvider.notifier).setLimitPrice(
                  double.tryParse(value) ?? 0,
                );
              },
            );
          },
          error: (_, __) {
            return AppTextField(
              dark: dark,
              labelText: 'Price USDT',
              controller: priceController,
              onChanged: (value) {},
            );
          },
          loading: () {
            return AppTextField(
              dark: dark,
              labelText: 'Price USDT',
              controller: priceController,
              onChanged: (value) {
                final price = double.tryParse(value) ?? 0;
                ref.read(orderCalculationProvider.notifier).setLimitPrice(price);
              },
            );
          },
        ),

        const SizedBox(height: 8),

        AppTextField(
          hideAffixesWhenTyping: true,
          dark: dark,
          controller: _amountController,
          hintText: '0.00',
          labelText: 'Amount (${calculationState.priceType})',
          errorText: hasMinimumError ? minimumErrorText : null,
          suffix: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                calculationState.priceType,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                  color: dark ? AppColors.white : AppColors.black,
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down,
                size: 12,
                color: dark ? AppColors.white : AppColors.black,
              ),
            ],
          ),
          onSuffixTap: () {
            showModalBottomSheet(
              context: context,
              builder: (_) => const PriceTypeSheet(),
            );
          },
          onChanged: _onAmountChanged,
        ),

        const SizedBox(height: 8),

        // slider
        CustomTradeSlider(
          value: calculationState.limitSliderPercent,
          min: 0,
          max: 100,
          divisions: 3,
          showLabels: true,
          activeColor: Colors.blue,
          onChanged: (value) {
            ref.read(orderCalculationProvider.notifier).setLimitSlider(value);

            final calculation = ref.read(orderCalculationProvider);
            final priceType = calculation.priceType;

            _amountController.text = calculation.amount.toStringAsFixed(
              priceType == 'USDT' ? 2 : 5,
            );
          },
        ),

        const SizedBox(height: 12),

        // TP / SL Toggle
        Row(
          children: [
            SizedBox(
              width: 20.w,
              height: 20.h,
              child: Checkbox(
                value: tradeState.tpSl,
                activeColor: Colors.blue,
                checkColor: Colors.white,
                visualDensity: VisualDensity.compact,
                materialTapTargetSize:
                MaterialTapTargetSize.shrinkWrap,
                onChanged: (_) {
                  ref.read(tradeHomeProvider.notifier).toggleTpSl();
                },
              ),
            ),
            SizedBox(width: 5.w),
            Text(
              'TP / SL',
              style: TextStyle(
                color: dark ? AppColors.white : AppColors.black,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),

        if (tradeState.tpSl) ...[
          const SizedBox(height: 12),

          AppTextField(
            dark: dark,
            controller: _takeProfitController,
            labelText: 'Take Profit (USDT)',
            hintText: '0.00',
            onChanged: (_) {},
          ),

          const SizedBox(height: 8),

          AppTextField(
            dark: dark,
            controller: _stopLossController,
            labelText: 'Stop Loss (USDT)',
            hintText: '0.00',
            onChanged: (_) {},
          ),

        ],
        const SizedBox(height: 8),


        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Cost',
              style: TextStyle(
                color: dark ? AppColors.white : AppColors.black,
                fontSize: 12,
              ),
            ),
            Text(
              '${calculationState.limitDisplayCost.toStringAsFixed(2)} USDT',
              style: TextStyle(
                color: dark ? AppColors.white : AppColors.black,
                fontSize: 12,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),
        if (isLoggedIn)
        TradeButtons(
          onBuy: () {
            final price = double.tryParse(priceController.text) ?? 0;

            final takeProfit = tradeState.tpSl
                ? double.tryParse(_takeProfitController.text.trim())
                : null;

            final stopLoss = tradeState.tpSl
                ? double.tryParse(_stopLossController.text.trim())
                : null;

            ref.read(limitOrderProvider.notifier).placeBuyOrder(
              widget.symbol,
              price,
              takeProfit: takeProfit,
              stopLoss: stopLoss,
            );
          },

          onSell: () {
            final price = double.tryParse(priceController.text) ?? 0;

            final takeProfit = tradeState.tpSl
                ? double.tryParse(_takeProfitController.text.trim())
                : null;

            final stopLoss = tradeState.tpSl
                ? double.tryParse(_stopLossController.text.trim())
                : null;

            ref.read(limitOrderProvider.notifier).placeSellOrder(
              widget.symbol,
              price,
              takeProfit: takeProfit,
              stopLoss: stopLoss,
            );
          },
        )
        else
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () => context.goNamed(RouteNames.signInName),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Login',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),


        if (limitOrderState.error != null) ...[
          const SizedBox(height: 8),
          Text(
            limitOrderState.error!,
            style: const TextStyle(color: Colors.red, fontSize: 12),
          ),
        ],
      ],
    );
  }
}
