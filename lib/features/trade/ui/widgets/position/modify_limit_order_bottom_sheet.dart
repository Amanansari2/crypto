
import 'package:crypto_app/features/trade/ui/widgets/position/position_tp_sl_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/utils/constants/app_colors.dart';
import '../../../data/models/limit_order/limit_open_order.dart';
import '../../../data/providers/home_ticker_provider.dart';
import '../../../data/providers/limit_open_order_provider.dart';
import '../text_field/trade_text_field.dart';

class ModifyLimitOrderBottomSheet extends ConsumerStatefulWidget {
  const ModifyLimitOrderBottomSheet({
    super.key,
    required this.order,
    required this.accountId,
  });

  final LimitOpenOrder order;
  final String accountId;

  @override
  ConsumerState<ModifyLimitOrderBottomSheet> createState() =>
      _ModifyLimitOrderBottomSheetState();
}

class _ModifyLimitOrderBottomSheetState
    extends ConsumerState<ModifyLimitOrderBottomSheet> {
  late final TextEditingController _priceController;
  late final TextEditingController _quantityController;
  late final TextEditingController _takeProfitController;
  late final TextEditingController _stopLossController;
  bool _isTpSlExpanded = false;

  String _tpPriceType = 'Last';
  String _slPriceType = 'Last';

  String _tpOrderType = 'Market';
  String _slOrderType = 'Market';

  String? _errorMessage;

  bool _isSubmitting = false;

  double? _parsePrice(String value) {
    final price = double.tryParse(value.trim());

    if (price == null || !price.isFinite || price <= 0) {
      return null;
    }

    return price;
  }


  double _calculatePnl(double triggerPrice) {
    final entryPrice = _parsePrice(_priceController.text);
    final quantity = _parsePrice(_quantityController.text);

    if (entryPrice == null || quantity == null) return 0;

    final isLong = widget.order.side.toUpperCase() == 'LONG';

    if (isLong) {
      return (triggerPrice - entryPrice) * quantity;
    }

    return (entryPrice - triggerPrice) * quantity;
  }

  double _calculatePercentage(double pnl) {
    final price = _parsePrice(_priceController.text);
    final quantity = _parsePrice(_quantityController.text);
    final leverage = widget.order.leverage;

    if (price == null || quantity == null || leverage <= 0) {
      return 0;
    }

    final margin = (price * quantity) / leverage;

    if (margin <= 0) return 0;

    return (pnl / margin) * 100;
  }


  double get _currentPrice =>
      _parsePrice(_priceController.text) ?? 0;

  double get _currentQuantity =>
      _parsePrice(_quantityController.text) ?? 0;

  double get _orderValue =>
      _currentPrice * _currentQuantity;

  double get _initialMargin {
    if (widget.order.leverage <= 0) return 0;
    return _orderValue / widget.order.leverage;
  }

  String _formatPrice(double value) {
    return value.toStringAsFixed(2);
  }


  @override
  void initState() {
    super.initState();

    _priceController =
        TextEditingController(text: widget.order.price.toString());
    _quantityController =
        TextEditingController(text: widget.order.quantity.toString());
    _takeProfitController = TextEditingController(
      text: widget.order.takeProfit?.toString() ?? '',
    );
    _stopLossController = TextEditingController(
      text: widget.order.stopLoss?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _priceController.dispose();
    _quantityController.dispose();
    _takeProfitController.dispose();
    _stopLossController.dispose();
    super.dispose();
  }

  double? _parse(String value) {
    if (value.trim().isEmpty) return null;
    return double.tryParse(value.trim());
  }


  Future<void> _submit() async {
    final price = _parse(_priceController.text);
    final quantity = _parse(_quantityController.text);

    final isReduceOnly = widget.order.reduceOnly;

    final takeProfit = isReduceOnly
        ? null
        : _parse(_takeProfitController.text);

    final stopLoss = isReduceOnly
        ? null
        : _parse(_stopLossController.text);

    if (price == null ||
        price <= 0 ||
        quantity == null ||
        quantity <= 0) {
      _showMessage('Enter a valid price and quantity.');
      return;
    }

    if (!isReduceOnly) {
      if (_takeProfitController.text.trim().isNotEmpty &&
          (takeProfit == null || takeProfit <= 0)) {
        _showMessage('Enter a valid Take Profit price.');
        return;
      }

      if (_stopLossController.text.trim().isNotEmpty &&
          (stopLoss == null || stopLoss <= 0)) {
        _showMessage('Enter a valid Stop Loss price.');
        return;
      }

      final isLong = widget.order.side.toUpperCase() == 'LONG';

      if (takeProfit != null) {
        if (isLong && takeProfit <= price) {
          _showMessage('Take Profit must be above the order price.');
          return;
        }

        if (!isLong && takeProfit >= price) {
          _showMessage('Take Profit must be below the order price.');
          return;
        }
      }

      if (stopLoss != null) {
        if (isLong && stopLoss >= price) {
          _showMessage('Stop Loss must be below the order price.');
          return;
        }

        if (!isLong && stopLoss <= price) {
          _showMessage('Stop Loss must be above the order price.');
          return;
        }
      }
    }

    setState(() => _isSubmitting = true);

    try {
      final data = <String, dynamic>{
        'accountId': widget.accountId,
        'price': price,
        'quantity': quantity,
      };

      if (!isReduceOnly) {
        data['takeProfit'] = takeProfit;
        data['stopLoss'] = stopLoss;
      }

      final success = await ref
          .read(limitOpenOrderProvider.notifier)
          .modifyLimitOrder(
        tradeId: widget.order.tradeId,
        accountId: widget.accountId,
        data: data,
      );

      if (!mounted) return;

      if (success) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }


  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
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

  Widget _tag(String value, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 7.w,
        vertical: 4.h,
      ),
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



  @override
  Widget build(BuildContext context) {

    final dark = Theme.of(context).brightness == Brightness.dark;

    final textColor =
    dark ? AppColors.white : AppColors.black;

    final symbolName = widget.order.symbol.endsWith('USDT')
        ? widget.order.symbol.replaceAll('USDT', '')
        : widget.order.symbol;

    final background = dark ? AppColors.darkBg : AppColors.white;

    final tickerAsync = ref.watch(homeTickerProvider(widget.order.symbol));

    final isLong = widget.order.side.toUpperCase() == 'LONG';


    final lastPrice = tickerAsync.value?.lastPrice;
    final markPrice = tickerAsync.value?.markPrice;

    final tp = _parsePrice(_takeProfitController.text);
    final sl = _parsePrice(_stopLossController.text);

    final tpPnl = tp == null ? 0.0 : _calculatePnl(tp);
    final slPnl = sl == null ? 0.0 : _calculatePnl(sl);

    return SizedBox(
      height:  MediaQuery.of(context).size.height * 0.70,
      child: Padding(
        padding:  EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(18.r),
            ),
          ),
          child: Padding(
            padding:  EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 6.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                     Text(
                      'Modify Order',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    InkWell(
                      onTap: _isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(false),
                      child: Icon(
                        Icons.close,
                        color: textColor.withOpacity(.6),
                        size: 23.sp,
                      ),
                    ),
                  ],
                ),

                Row(
                  children: [
                    Text(
                      symbolName ,
                      style:  TextStyle(
                        color: textColor.withOpacity(.6),
                        fontSize: 13.sp,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    _tag(isLong ? 'Long' : 'Short',
                        isLong ? AppColors.green : AppColors.red),
                    SizedBox(width: 8.w),
                    _tag(
                      '${widget.order.leverage.toStringAsFixed(0)}X',
                      Colors.grey,
                    ),
                  ],
                ),

                SizedBox(height: 10.h),


                Divider(
                  height: 1,
                  color: textColor.withOpacity(.12),
                ),

                Padding(
                  padding: EdgeInsets.only(top:  6.h, ),
                  child: Column(
                    children: [
                      _buildInfoRow(
                        label: 'Last Price (USDT)',
                        value: lastPrice == null
                            ? '--'
                            : lastPrice.toStringAsFixed(2),
                        textColor: textColor,
                      ),
                      _buildInfoRow(
                        label: 'Mark Price (USDT)',
                        value: markPrice == null
                            ? '--'
                            : markPrice.toStringAsFixed(2),
                        textColor: textColor,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                Flexible(child:
                SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 10),
                      _buildField(
                        dark: dark,
                        label: 'Price',
                        controller: _priceController,
                      ),
                      const SizedBox(height: 10),

                      _buildField(
                        dark: dark,
                        label: 'Quantity',
                        controller: _quantityController,
                      ),


                      if (!widget.order.reduceOnly) ...[
                        SizedBox(height: 10.h),

                        InkWell(
                          onTap: () {
                            setState(() {
                              _isTpSlExpanded = !_isTpSlExpanded;
                            });
                          },
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 10.h),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'TP/SL',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                    color: textColor,
                                  ),
                                ),
                                AnimatedRotation(
                                  turns: _isTpSlExpanded ? 0.5 : 0,
                                  duration: const Duration(milliseconds: 200),
                                  child: Icon(
                                    Icons.keyboard_arrow_down,
                                    color: textColor,
                                    size: 23.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        AnimatedSize(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                          child: _isTpSlExpanded
                              ? Column(
                            children: [
                              _buildTriggerSection(
                                isTp: true,
                                dark: dark,
                                triggerPrice: tp ?? 0,
                                pnl: tpPnl,
                              ),

                              SizedBox(height: 10.h),

                              _buildTriggerSection(
                                isTp: false,
                                dark: dark,
                                triggerPrice: sl ?? 0,
                                pnl: slPnl,
                              ),
                            ],
                          )
                              : const SizedBox.shrink(),
                        ),
                      ],


                      const SizedBox(height: 10),

                      if (_errorMessage != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.red.withOpacity(0.4),
                            ),
                          ),
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),

                    ],
                  ),
                )),





                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48.h,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: dark
                                ? const Color(0xFF383838)
                                : const Color(0xFFE5E5E5),
                            foregroundColor: textColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                          ),
                          child: const Text('Cancel'),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: SizedBox(
                        width: 48.h,
                        height: 46,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: Colors.blue,
                            foregroundColor: AppColors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                          ),
                          onPressed: _isSubmitting ? null : _submit,
                          child: _isSubmitting
                              ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                              : const Text('Update Order',  style: TextStyle(
                            fontWeight: FontWeight.w600,
                          ),),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  Widget _buildTriggerSection({
    required bool isTp,
    required bool dark,
    required double triggerPrice,
    required double pnl,
  }) {
    final controller = isTp
        ? _takeProfitController
        : _stopLossController;

    final priceType = isTp ? _tpPriceType : _slPriceType;

    final orderType = isTp ? _tpOrderType : _slOrderType;

    final textColor = dark ? AppColors.white : AppColors.black;

    final priceValid = _parsePrice(controller.text) != null;

    final pnlColor = pnl >= 0
        ? AppColors.green
        : AppColors.red;

    final percentage = priceValid
        ? _calculatePercentage(pnl)
        : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // SECTION TITLE
        Text(
          isTp ? 'Take Profit' : 'Stop Loss',
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),

        SizedBox(height: 10.h),

        // TRIGGER PRICE + PERCENTAGE
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 7,
              child: AppTextField(
                dark: dark,
                controller: controller,
                height: 54.h,
                hintText: isTp
                    ? 'TP Trigger (USDT)'
                    : 'SL Trigger (USDT)',
                labelText: isTp
                    ? 'TP Trigger'
                    : 'SL Trigger ',
                onChanged: (_) {},
                suffix: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      priceType,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: textColor,
                      ),
                    ),
                    Icon(
                      Icons.arrow_drop_down,
                      size: 18.sp,
                      color: textColor,
                    ),
                  ],
                ),
                onSuffixTap: () {
                  _showPriceTypeSheet(
                    isTp: isTp,
                    dark: dark,
                  );
                },
              ),
            ),

            SizedBox(width: 8.w),

            Expanded(
              flex: 3,
              child: Container(
                height: 46.h,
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
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        percentage.toStringAsFixed(2),
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: textColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '%',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 14.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: 8.h),

        // ORDER TYPE
        Row(
          children: [
            Expanded(
              flex: 7,
              child: Container(
                height: 46.h,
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
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isTp ? 'TP Order' : 'SL Order',
                      style: TextStyle(
                        color: textColor.withOpacity(.55),
                        fontSize: 13.sp,
                      ),
                    ),
                    Text(
                      orderType,
                      style: TextStyle(
                        color: textColor.withOpacity(.65),
                        fontSize: 13.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(width: 8.w),

            Expanded(
              flex: 3,
              child: Container(
                height: 46.h,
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
                    orderType,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: 8.h),

        // ESTIMATED PNL
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: 12.sp,
              height: 1.5,
              color: textColor.withOpacity(.65),
            ),
            children: [
              TextSpan(
                text: 'When $priceType Price reaches ',
              ),
              TextSpan(
                text: priceValid
                    ? '${_formatPrice(triggerPrice)} USDT'
                    : '-- USDT',
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const TextSpan(
                text: ', it will trigger a market order, and the estimated PnL will be ',
              ),
              TextSpan(
                text: priceValid
                    ? '${pnl.toStringAsFixed(2)} USDT'
                    : '-- USDT',
                style: TextStyle(
                  color: priceValid ? pnlColor : textColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const TextSpan(text: '.'),
            ],
          ),
        ),
      ],
    );
  }


  Future<void> _showPriceTypeSheet({
    required bool isTp,
    required bool dark,
  }) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding: EdgeInsets.all(18.w),
          decoration: BoxDecoration(
            color: dark ? AppColors.darkBg : AppColors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(18.r),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Trigger Price Type',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 16.h),
              ...['Last', 'Mark'].map(
                    (type) => ListTile(
                  title: Text(type),
                  trailing: (isTp ? _tpPriceType : _slPriceType) == type
                      ? const Icon(Icons.check, color: Colors.blue)
                      : null,
                  onTap: () {
                    Navigator.pop(sheetContext, type);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );

    if (selected == null || !mounted) return;

    setState(() {
      if (isTp) {
        _tpPriceType = selected;
      } else {
        _slPriceType = selected;
      }
    });
  }

  Widget _buildField({
    required bool dark,
    required String label,
    required TextEditingController controller,
    bool optional = false,
  }) {
    return AppTextField(
      dark: dark,
      controller: controller,
      labelText: label,
      hintText: optional ? 'Leave empty to clear' : 'Enter $label',
      onChanged: (_) {
        setState(() {});
      },
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          RegExp(r'^\d*\.?\d*$'),
        ),
      ],
    );
  }
}
