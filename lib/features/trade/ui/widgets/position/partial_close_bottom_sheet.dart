import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/utils/constants/app_colors.dart';
import '../../../../../shared/providers/balance_refersh_provider.dart';
import '../../../../../shared/widgets/custom_trade_slider.dart';
import '../../../data/models/position/position_model.dart';
import '../../../data/providers/home_ticker_provider.dart';
import '../../../data/providers/limit_open_order_provider.dart';
import '../../../data/providers/position/position_close_provider.dart';
import '../../../data/providers/position/position_provider.dart';
import '../../../data/providers/trading_account_provider.dart';
import '../text_field/trade_text_field.dart';

class PartialCloseBottomSheet extends ConsumerStatefulWidget {
  const PartialCloseBottomSheet({super.key, required this.position});

  final PositionModel position;

  @override
  ConsumerState<PartialCloseBottomSheet> createState() =>
      _PartialCloseBottomSheetState();
}

class _PartialCloseBottomSheetState
    extends ConsumerState<PartialCloseBottomSheet> {
  late final TextEditingController _quantityController;
  late final TextEditingController _priceController;

  String? _quantityError;
  double _percentage = 0;

  @override
  void initState() {
    super.initState();

    _quantityController = TextEditingController();
    _priceController = TextEditingController();
    _quantityController.addListener(_onQuantityChanged);
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _priceController.dispose();
    _quantityController.removeListener(_onQuantityChanged);
    super.dispose();
  }

  void _onQuantityChanged() {
    final quantity = double.tryParse(_quantityController.text);

    if (!mounted) return;

    setState(() {
      _percentage = quantity == null || widget.position.quantity <= 0
          ? 0
          : (quantity / widget.position.quantity * 100).clamp(0.0, 100.0);
    });
  }

  void _updateQuantityFromSlider(double value) {
    final quantity = widget.position.quantity * value / 100;

    setState(() {
      _percentage = value;
      _quantityError = null;
      _quantityController.text = quantity.toStringAsFixed(5);
    });
  }

  Widget _tag(String value, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withOpacity(.15),
        borderRadius: BorderRadius.circular(5.r),
      ),
      child: Text(
        value,
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required String label,
    required String value,
    required Color textColor,
    bool bold = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10.sp,
              color: textColor.withOpacity(.65),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: bold ? FontWeight.w600 : FontWeight.w500,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitPartialClose() async {
    final quantity = double.tryParse(_quantityController.text.trim());

    if (quantity == null || quantity <= 0) {
      setState(() => _quantityError = 'Enter a valid quantity');
      return;
    }

    if (quantity > widget.position.quantity) {
      setState(() => _quantityError = 'Quantity exceeds available position');
      return;
    }

    final priceText = _priceController.text.trim();
    final price = priceText.isEmpty ? null : double.tryParse(priceText);

    if (priceText.isNotEmpty && (price == null || price <= 0)) {
      setState(() => _quantityError = 'Enter a valid price');
      return;
    }

    setState(() => _quantityError = null);

    final notifier = ref.read(positionCloseProvider.notifier);

    await notifier.closePosition(
      accountId: widget.position.accountId,
      tradeId: widget.position.tradeId,
      symbol: widget.position.symbol,
      side: widget.position.side.toUpperCase() == 'LONG'
          ? 'SELL'
          : 'BUY',
      quantity: quantity,
      price: price,
    );

    if (!mounted) return;

    final closeState = ref.read(positionCloseProvider);

    if (closeState.error != null) {
      setState(() => _quantityError = closeState.error);
      return;
    }

    // MARKET partial close ke baad positions refresh karo.
    if (price == null) {
      // MARKET partial close
      await ref
          .read(positionProvider.notifier)
          .getOpenPositions(widget.position.accountId);
    } else {
      // LIMIT partial close
      await ref
          .read(limitOpenOrderProvider.notifier)
          .getOpenLimitOrders(widget.position.accountId);
    }
    await ref
        .read(balanceRefreshProvider.notifier)
        .refresh(widget.position.accountId);
    if (!mounted) return;

    ref.read(positionCloseProvider.notifier).clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      Navigator.of(context).pop(quantity);
    });
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    final textColor = dark ? AppColors.white : AppColors.black;

    final position = widget.position;

    final symbolName = position.symbol.endsWith('USDT')
        ? position.symbol.replaceAll('USDT', '')
        : position.symbol;

    final isLong = position.side.toUpperCase() == 'LONG';
    final tickerAsync = ref.watch(homeTickerProvider(position.symbol));

    final lastPrice = tickerAsync.value?.lastPrice;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: dark ? AppColors.darkBg : Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(18.r)),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Close Position',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Icon(
                        Icons.close,
                        color: textColor.withOpacity(.6),
                        size: 23.sp,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Text(
                      symbolName,
                      style: TextStyle(
                        color: textColor.withOpacity(.6),
                        fontSize: 13.sp,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    _tag(
                      isLong ? 'Long' : 'Short',
                      isLong ? AppColors.green : AppColors.red,
                    ),
                    SizedBox(width: 8.w),
                    _tag(
                      '${position.leverage.toStringAsFixed(0)}X',
                      Colors.grey,
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                Divider(height: 1, color: textColor.withOpacity(.12)),

                const SizedBox(height: 10),

                Column(
                  children: [
                    _buildInfoRow(
                      label: 'Last Price (USDT)',
                      value: lastPrice == null
                          ? '--'
                          : lastPrice.toStringAsFixed(2),
                      textColor: textColor,
                    ),
                    _buildInfoRow(
                      label: 'Entry Price (USDT)',
                      value: position.entryPrice.toStringAsFixed(2),
                      textColor: textColor,
                    ),

                    _buildInfoRow(
                      label: 'Position Size',
                      value: position.quantity.toStringAsFixed(5),
                      textColor: textColor,
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      flex: 7,
                      child: AppTextField(
                        dark: dark,
                        controller: _priceController,
                        labelText: "Price",
                        hintText: 'Price',
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d{0,5}'),
                          ),
                        ],
                        suffix: Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: Text(
                            "position",
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: textColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        onChanged: (value) {},
                      ),
                    ),
                    SizedBox(width: 8.w),

                    Expanded(
                      flex: 3,
                      child: Container(
                        height: 38.h,
                        padding: EdgeInsets.symmetric(horizontal: 10.w),
                        decoration: BoxDecoration(
                          color: dark
                              ? AppColors.blue.withOpacity(0.08)
                              : AppColors.white,
                          borderRadius: BorderRadius.circular(9.r),
                          border: Border.all(
                            color: dark
                                ? Colors.blue.withOpacity(0.4)
                                : Colors.grey.withOpacity(0.4),
                            width: 1.3,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            "market",
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: textColor,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                AppTextField(
                  dark: dark,
                  controller: _quantityController,
                  labelText: "Quantity",
                  hintText: 'Quantity',
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,5}'),
                    ),
                  ],
                  errorText: _quantityError,

                  onChanged: (value) {
                    if (_quantityError != null) {
                      setState(() {
                        _quantityError = null;
                      });
                    }
                  },
                ),

                const SizedBox(height: 10),

                CustomTradeSlider(
                  value: _percentage,
                  onChanged: _updateQuantityFromSlider,
                ),




                const SizedBox(height: 10),

                Text(
                  'Maximum: ${position.quantity.toStringAsFixed(5)}',
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: dark
                          ? Colors.blue
                          : Colors.grey.shade400,
                      foregroundColor: dark ? AppColors.white : AppColors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed:  ref.watch(positionCloseProvider).isLoading
                      ? null
                      : _submitPartialClose,
                    child: const Text('Continue'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


