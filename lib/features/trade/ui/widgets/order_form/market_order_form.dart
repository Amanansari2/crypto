import 'package:crypto_app/app/router/route_names.dart';
import 'package:crypto_app/features/trade/data/providers/market_order_provider.dart';
import 'package:crypto_app/features/trade/ui/widgets/order_form/trade_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/utils/constants/app_colors.dart';
import '../../../../../shared/providers/app_provider.dart';
import '../../../data/providers/home_ticker_provider.dart';
import '../../../data/providers/order_calculation_provider.dart';
import '../../../data/providers/trade_provider.dart';
import '../bottom_sheets/price_type_sheet.dart';
import '../text_field/trade_text_field.dart';

class MarketOrderForm extends ConsumerStatefulWidget {
  final String symbol;
  const MarketOrderForm({super.key, required this.symbol});

  @override
  ConsumerState<MarketOrderForm> createState() => _MarketOrderFormState();
}

class _MarketOrderFormState extends ConsumerState<MarketOrderForm> {
  bool _isTpSlEnabled = false;
  late final TextEditingController _tpPriceController;
  late final TextEditingController _slPriceController;
  late final TextEditingController _amountController;
  ProviderSubscription<MarketOrderState>? _orderSubscription;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    _tpPriceController = TextEditingController();
    _slPriceController = TextEditingController();
    Future.microtask(() {

      final localStorage = ref.read(localStorageProvider);


      final savedPriceType = localStorage.getPriceType();


      ref
          .read(orderCalculationProvider.notifier)
          .setPriceType(savedPriceType);

      final leverage = ref.read(tradeHomeProvider).leverage;

      ref.read(orderCalculationProvider.notifier).setLeverage(leverage);
    });

    _orderSubscription = ref.listenManual(
      marketOrderProvider,
          (previous, next) {
        if (previous?.isLoading == true &&
            next.isLoading == false &&
            next.response?.success == true) {
          _amountController.clear();
          _tpPriceController.clear();
          _slPriceController.clear();
        }
      },
    );

    _listenToTicker(widget.symbol);
  }

  void _listenToTicker(String symbol) {
    ref.listenManual(
      homeTickerProvider(symbol),
          (previous, next) {
        next.whenData((ticker) {
          ref
              .read(orderCalculationProvider.notifier)
              .setMarketPrice(ticker.lastPrice);
        });
      },
    );
  }




  @override
  void dispose() {
    _orderSubscription?.close();
    _amountController.dispose();
    _tpPriceController.dispose();
    _slPriceController.dispose();
    super.dispose();
  }


  void _onAmountChanged(String value) {
    final amount = double.tryParse(value) ?? 0;
    ref.read(orderCalculationProvider.notifier).setAmount(amount);
  }

  String _formatPrice(double price) {
    return price.toStringAsFixed(2);
  }
  @override
  Widget build(BuildContext context) {
    final isLoggedIn =
        (ref.read(localStorageProvider).getToken() ?? '').isNotEmpty;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final tickerAsync = ref.watch(homeTickerProvider(widget.symbol),);
    final marketOrderState = ref.watch(marketOrderProvider);
    final calculationState = ref.watch(orderCalculationProvider);


    final minimumErrorText =
    calculationState.priceType == 'USDT'
        ? 'Minimum amount is ${calculationState.minimumAmount.toStringAsFixed(2)} USDT'
        : 'Minimum lot size is ${calculationState.minimumLotSize.toStringAsFixed(4)} BTC';


    final hasMinimumError =
        calculationState.amount > 0 &&
            (calculationState.priceType == 'USDT'
                ? calculationState.amount < calculationState.minimumAmount
                : calculationState.amount < calculationState.minimumLotSize);

    return Column(
      children: [
        // Market Price
        Container(
          height: 35,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: dark
                ? AppColors.blue.withOpacity(0.008)
                : AppColors.white,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: dark
                  ? AppColors.blue
                  : Colors.grey.withOpacity(0.4),
            ),
            boxShadow: dark
                ? []
                : [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                spreadRadius: 2,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: tickerAsync.when(
            data: (ticker) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatPrice(ticker.lastPrice),
                    style: TextStyle(
                      color: dark ? AppColors.white : AppColors.black,
                      fontWeight: FontWeight.w300,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    "Market Price",
                    style: TextStyle(
                      color: dark ? AppColors.white : AppColors.black,
                      fontWeight: FontWeight.w300,
                      fontSize: 12,
                    ),
                  ),
                ],
              );
            },
            loading: () {
              return Text(
                'Market Price',
                style: TextStyle(
                  color: dark ? AppColors.white : AppColors.black,
                  fontWeight: FontWeight.w300,
                  fontSize: 12,
                ),
              );
            },
            error: (_, __) {
              return Text(
                'Market Price',
                style: TextStyle(
                  color: dark ? AppColors.white : AppColors.black,
                  fontWeight: FontWeight.w300,
                  fontSize: 12,
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 8),

        // Amount
        AppTextField(
          hideAffixesWhenTyping: true,
          dark: dark,
          controller: _amountController,
          hintText: '0.00',
          labelText: 'Amount (${calculationState.priceType})',
          errorText: hasMinimumError
              ? minimumErrorText
              : null,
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

        const SizedBox(height: 12),

        // Percentage
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '0%',
              style: TextStyle(
                color: dark
                    ? AppColors.white
                    : AppColors.black,
                fontSize: 11,
              ),
            ),
            Text(
              '${calculationState.sliderPercent.toStringAsFixed(0)}%',
              style: TextStyle(
                color: dark
                    ? AppColors.white
                    : AppColors.black,
                fontSize: 11,
              ),
            ),
            Text(
              '100%',
              style: TextStyle(
                color: dark
                    ? AppColors.white
                    : AppColors.black,
                fontSize: 11,
              ),
            ),
          ],
        ),

        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.blue,
            inactiveTrackColor: dark
                ? Colors.white24
                : Colors.grey.withOpacity(0.3),
            thumbColor: Colors.blue,
            overlayColor: AppColors.blue.withOpacity(0.15),

            trackHeight: 2,
            thumbShape: const RoundSliderThumbShape(
              enabledThumbRadius: 6,
            ),
            overlayShape: const RoundSliderOverlayShape(
              overlayRadius: 14,
            ),
          ),
          child: Slider(
            padding: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            value:  calculationState.sliderPercent.clamp(0, 100).toDouble(),
            min: 0,
            max: 100,
            divisions: 100,
            onChanged: (value) {
              ref.read(orderCalculationProvider.notifier).setSlider(value);
              final amount = ref.read(orderCalculationProvider).amount;

              _amountController.text = amount.toStringAsFixed(2);
              },
          ),
        ),



        const SizedBox(height: 6),

        // TP / SL CHECKBOX
        Row(
          children: [
            SizedBox(
              width: 20.w,
              height: 20.h,
              child: Checkbox(
                value: _isTpSlEnabled,
                activeColor: Colors.blue,
                checkColor: Colors.white,
                visualDensity: VisualDensity.compact,
                materialTapTargetSize:
                MaterialTapTargetSize.shrinkWrap,
                onChanged: (value) {
                  setState(() {
                    _isTpSlEnabled = value ?? false;
                  });
                },
              ),
            ),

            SizedBox(width: 5.w),

            Text(
              'TP/SL',
              style: TextStyle(
                fontSize: 12.sp,
                color: dark
                    ? AppColors.white
                    : AppColors.black,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),

        // TP / SL FIELDS
        if (_isTpSlEnabled) ...[
          SizedBox(height: 10.h),

          AppTextField(
            dark: dark,
            controller: _tpPriceController,
            hintText: 'TP Price',
            labelText: 'TP Price',
            onChanged: (String value) {  },
          ),

          SizedBox(height: 10.h),

          AppTextField(
            dark: dark,
            controller: _slPriceController,
            hintText: 'SL Price',
            labelText: 'SL Price',
            onChanged: (String value) {  },
          ),
        ],

        SizedBox(height: 12.h),



        const SizedBox(height: 6),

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
              '${calculationState.displayCost.toStringAsFixed(2)} USDT',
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
          isLoading: marketOrderState.isLoading,
          onBuy: () {
            final tp = _isTpSlEnabled
                ? double.tryParse(_tpPriceController.text.trim())
                : null;

            final sl = _isTpSlEnabled
                ? double.tryParse(_slPriceController.text.trim())
                : null;
           ref.read(marketOrderProvider.notifier).placeBuyOrder(
               widget.symbol,
             takeProfit: tp,
             stopLoss: sl,
           );
          },
          onSell: () {
            final tp = _isTpSlEnabled
                ? double.tryParse(_tpPriceController.text.trim())
                : null;

            final sl = _isTpSlEnabled
                ? double.tryParse(_slPriceController.text.trim())
                : null;

            ref.read(marketOrderProvider.notifier).placeSellOrder(
              widget.symbol,
              takeProfit: tp,
              stopLoss: sl,
            );
          },
        ) else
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

        if (marketOrderState.error != null) ...[
          const SizedBox(height: 8),
          Text(
            marketOrderState.error!,
            style: const TextStyle(
              color: Colors.red,
              fontSize: 12,
            ),
          ),
        ],



      ],
    );
  }
}