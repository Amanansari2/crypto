import 'package:crypto_app/core/utils/helpers/logger_helper.dart';
import 'package:crypto_app/features/trade/ui/widgets/position/position_tp_sl_header.dart';
import 'package:crypto_app/features/trade/ui/widgets/text_field/trade_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/utils/constants/app_colors.dart';
import '../../../../../shared/widgets/custom_trade_slider.dart';
import '../../../data/models/position/position_model.dart';
import '../../../data/providers/position/position_protection_provider.dart';

class AdditionalTPSLBottomSheet extends ConsumerStatefulWidget {
  const AdditionalTPSLBottomSheet({
    super.key,
    required this.position,
    this.protection,
    this.showHeader = true,
  });
  final bool showHeader;
  final PositionModel position;
  final PositionProtectionModel? protection;

  @override
  ConsumerState<AdditionalTPSLBottomSheet> createState() =>
      _AdditionalProtectionBottomSheetState();
}

class _AdditionalProtectionBottomSheetState
    extends ConsumerState<AdditionalTPSLBottomSheet> {
  late final TextEditingController _quantityController;
  late final TextEditingController _tpController;
  late final TextEditingController _slController;
  late final TextEditingController _tpLimitController;
  late final TextEditingController _slLimitController;

  late final TextEditingController _tpOrderController;
  late final TextEditingController _slOrderController;

  double _amountPercentage = 0;

  String _tpPriceType = 'Last';
  String _slPriceType = 'Last';

  late String _tpOrderType;
  late String _slOrderType;

  late String _tpSource;
  late String _slSource;

  MainProtectionModel? get _mainProtection => widget.position.mainProtection;

  double get _availableQuantity {
    final currentProtectionId = widget.protection?.id;

    final reservedByOtherProtections = widget.position.protections
        .where((protection) =>
    protection.status.toUpperCase() == 'ACTIVE' &&
        protection.id != currentProtectionId)
        .fold<double>(
      0.0,
          (total, protection) => total + protection.quantity,
    );

    return (widget.position.quantity - reservedByOtherProtections)
        .clamp(0.0, widget.position.quantity)
        .toDouble();
  }

  String _normalizeOrderType(String? value) {
    switch (value?.trim().toUpperCase()) {
      case 'MARKET':
        return 'Market';
      case 'LIMIT':
        return 'Limit';
      default:
        return '--';
    }
  }

  String _normalizePriceSource(String? value) {
    switch (value?.trim().toUpperCase()) {
      case 'MARK':
      case 'MARK_PRICE':
        return 'Mark';
      case 'LAST':
      case 'LAST_PRICE':
      case 'CONTRACT_PRICE':
        return 'Last';
      case 'INDEX':
      case 'INDEX_PRICE':
        return 'Index';
      default:
        return 'Last';
    }
  }

  @override
  void initState() {
    super.initState();

    final p = widget.protection;
    final main = _mainProtection;


    _quantityController = TextEditingController(
      text: p?.quantity.toStringAsFixed(5) ?? '',
    );

    _tpController = TextEditingController(
      text: p?.takeProfit?.toString() ?? '',
    );

    _slController = TextEditingController(
      text: p?.stopLoss?.toString() ?? '',
    );

    _tpLimitController = TextEditingController(
      text: p?.takeProfitLimitPrice?.toString() ?? '',
    );

    _slLimitController = TextEditingController(
      text: p?.stopLossLimitPrice?.toString() ?? '',
    );

    _tpOrderType = _normalizeOrderType(
      p?.takeProfitOrderType ?? main?.takeProfitOrderType,
    );

    _slOrderType = _normalizeOrderType(
      p?.stopLossOrderType ?? main?.stopLossOrderType,
    );

    if (_tpOrderType == '--') _tpOrderType = 'Market';
    if (_slOrderType == '--') _slOrderType = 'Market';

    // API limit prices
    _tpOrderController = TextEditingController(text: _tpLimitController.text);

    _slOrderController = TextEditingController(text: _slLimitController.text);

    // API trigger sources
    _tpSource =
        (p?.takeProfitTriggerSource ?? main?.takeProfitTriggerSource ?? 'MARK')
            .toUpperCase();

    _slSource =
        (p?.stopLossTriggerSource ?? main?.stopLossTriggerSource ?? 'LAST')
            .toUpperCase();

    _tpPriceType = _normalizePriceSource(_tpSource);
    _slPriceType = _normalizePriceSource(_slSource);

    final totalQuantity = _availableQuantity;
    final currentQuantity = p?.quantity ?? totalQuantity;

    _amountPercentage = 0;

    if (p != null && _availableQuantity > 0) {
      _amountPercentage =
          ((p.quantity / _availableQuantity) * 100)
              .clamp(0.0, 100.0);
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _tpController.dispose();
    _slController.dispose();
    _tpLimitController.dispose();
    _slLimitController.dispose();
    _tpOrderController.dispose();
    _slOrderController.dispose();

    super.dispose();
  }

  double? _number(TextEditingController controller) {
    final text = controller.text.trim();

    if (text.isEmpty) return null;

    final value = double.tryParse(text);

    if (value == null || !value.isFinite || value <= 0) {
      return null;
    }

    return value;
  }




  Future<void> _submitProtection() async {
    final quantity = _number(_quantityController);
    final tp = _number(_tpController);
    final sl = _number(_slController);

    if (quantity == null) {
      _showError('Enter a valid quantity');
      return;
    }

    if (quantity > _availableQuantity) {
      _showError(
        'Amount cannot exceed remaining quantity '
            '(${_availableQuantity.toStringAsFixed(5)})',
      );
      return;
    }

    if (tp == null && sl == null) {
      _showError('Enter at least one TP or SL price');
      return;
    }

    final tpOrderType = _tpOrderType == '--'
        ? 'MARKET'
        : _tpOrderType.toUpperCase();

    final slOrderType = _slOrderType == '--'
        ? 'MARKET'
        : _slOrderType.toUpperCase();

    final tpLimit = tpOrderType == 'LIMIT'
        ? _number(_tpLimitController)
        : null;

    final slLimit = slOrderType == 'LIMIT'
        ? _number(_slLimitController)
        : null;

    if (tpOrderType == 'LIMIT' && tpLimit == null) {
      _showError('Enter TP limit price');
      return;
    }

    if (slOrderType == 'LIMIT' && slLimit == null) {
      _showError('Enter SL limit price');
      return;
    }

    final notifier = ref.read(positionProtectionProvider.notifier);

    if (widget.protection == null) {
      await notifier.createProtection(
        accountId: widget.position.accountId,
        positionId: widget.position.id,
        quantity: quantity,
        takeProfit: tp,
        stopLoss: sl,
        takeProfitOrderType: tpOrderType,
        takeProfitLimitPrice: tpLimit,
        stopLossOrderType: slOrderType,
        stopLossLimitPrice: slLimit,
        takeProfitTriggerSource: _tpSource,
        stopLossTriggerSource: _slSource,
      );
    } else {
      await notifier.modifyProtection(
        accountId: widget.position.accountId,
        positionId: widget.position.id,
        protectionId: widget.protection!.id,
        quantity: quantity,
        takeProfit: tp,
        stopLoss: sl,
        takeProfitOrderType: tpOrderType,
        takeProfitLimitPrice: tpLimit,
        stopLossOrderType: slOrderType,
        stopLossLimitPrice: slLimit,
        takeProfitTriggerSource: _tpSource,
        stopLossTriggerSource: _slSource,
      );
    }

    if (!mounted) return;

    final state = ref.read(positionProtectionProvider);

    if (state.error != null) {
      _showError(state.error!);
      return;
    }

    Navigator.pop(context, true);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }


  @override
  Widget build(BuildContext context) {
    ref.watch(positionProtectionProvider);


    final tp = _parsePrice(_tpController.text);
    final sl = _parsePrice(_slController.text);

    final tpPnl = tp == null ? 0.0 : _calculatePnl(tp);
    final slPnl = sl == null ? 0.0 : _calculatePnl(sl);

    final dark = Theme.of(context).brightness == Brightness.dark;

    final background = dark ? AppColors.darkBg : AppColors.white;
    final textColor =
    dark ? AppColors.white : AppColors.black;

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.70,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(18.r),
            ),
          ),
          child: Column(
            children: [
              if (widget.showHeader)...[
              PositionTpSlHeader(position: widget.position),

              SizedBox(height: 10.h),
              ],

              Expanded(
                child: SingleChildScrollView(
                  padding: widget.showHeader ? EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 20.h) : EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildTriggerSection(
                        _tpController,
                        dark: dark,
                        isTp: true,
                        triggerPrice: tp ?? 0,
                        pnl: tpPnl,
                      ),

                      SizedBox(height: 12.h),

                      _buildOrderSection(isTp: true, dark: dark),

                      SizedBox(height: 22.h),

                      _buildTriggerSection(
                        _slController,
                        dark: dark,
                        isTp: false,
                        triggerPrice: sl ?? 0,
                        pnl: slPnl,
                      ),

                      SizedBox(height: 12.h),

                      _buildOrderSection(isTp: false, dark: dark),

                      SizedBox(height: 18.h),

                      _buildAmountSection(dark: dark),

                      SizedBox(height: 18.h),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Position ${(_number(_quantityController) ?? 0).toStringAsFixed(5)} BTC',
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: dark ? AppColors.white : AppColors.black,
                          ),
                        ),
                      ),

                      SizedBox(height: 18.h),

                      Consumer(
                        builder: (context, ref, child) {
                          final loading = ref.watch(
                            positionProtectionProvider.select(
                                  (state) => state.isLoading,
                            ),
                          );

                          return Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 48.h,
                                  child: ElevatedButton(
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
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Cancel'),
                                  ),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: SizedBox(
                                  height: 48.h,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      elevation: 0,
                                      backgroundColor: Colors.blue,
                                      foregroundColor: AppColors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10.r),
                                      ),
                                    ),
                                    onPressed:
                                    loading ? null : _submitProtection,
                                    child: loading
                                        ? const CircularProgressIndicator(
                                      color: Colors.white,
                                    )
                                        : const Text('Confirm'),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool get _isLong => widget.position.side.toUpperCase() == 'LONG';

  double? _parsePrice(String value) {
    final price = double.tryParse(value.trim());

    if (price == null || !price.isFinite || price <= 0) {
      return null;
    }

    return price;
  }

  double _calculatePercentage(double pnl) {
    final margin = widget.position.margin;

    if (margin <= 0) return 0;

    return (pnl / margin) * 100;
  }

  double _calculatePnl(double triggerPrice) {
    final position = widget.position;

    if (_isLong) {
      return (triggerPrice - position.entryPrice) * position.quantity;
    }

    return (position.entryPrice - triggerPrice) * position.quantity;
  }



  Widget _buildAmountSection({required bool dark}) {
    final textColor = dark ? AppColors.white : AppColors.black;



    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTextField(
          dark: dark,
          controller: _quantityController,
          height: 54.h,
          hintText: 'Amount',
          labelText: 'Amount',
          onChanged: (value) {
            final parts = value.split('.');
            String formattedValue = value;

            if (parts.length > 1 && parts[1].length > 5) {
              formattedValue = '${parts[0]}.${parts[1].substring(0, 5)}';

              _quantityController.value = TextEditingValue(
                text: formattedValue,
                selection: TextSelection.collapsed(
                  offset: formattedValue.length,
                ),
              );
            }

            final amount = double.tryParse(formattedValue);
            final total = _availableQuantity;

            setState(() {
              if (amount == null || total <= 0) {
                _amountPercentage = 0;
              } else {
                _amountPercentage =
                    ((amount / total) * 100).clamp(0.0, 100.0);
              }
            });
          },
          suffix: Text(
            'BTC',
            style: TextStyle(
              fontSize: 13.sp,
              color: textColor,
            ),
          ),
        ),

        SizedBox(height: 8.h),


        CustomTradeSlider(
          value: _amountPercentage,
          divisions: 4,
          onChanged: (value) {
            final amount = _availableQuantity * (value / 100);

            setState(() {
              _amountPercentage = value;
              _quantityController.text = amount.toStringAsFixed(5);
            });
          },
        ),
      ],
    );
  }


  // TP ORDER / SL ORDER
  // Editable text field with API value in suffix.
  // Suffix is display-only and has no tap action.

  Widget _buildOrderSection({required bool isTp, required bool dark}) {
    final textColor = dark ? AppColors.white : AppColors.black;

    final controller = isTp ? _tpOrderController : _slOrderController;

    final orderType = isTp ? _tpOrderType : _slOrderType;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 7,
          child: AppTextField(
            dark: dark,
            controller: controller,
            height: 54.h,
            hintText: isTp ? 'TP Order' : 'SL Order',
            labelText: isTp ? 'TP Order' : 'SL Order',
            onChanged: (value) {
              if (isTp) {
                _tpLimitController.text = value;
              } else {
                _slLimitController.text = value;
              }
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
              color: dark ? AppColors.blue.withOpacity(0.08) : AppColors.white,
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
                  fontSize: 13.sp,
                  color: textColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTriggerSection(
    TextEditingController controller, {
    required bool isTp,
    required bool dark,
    required double triggerPrice,
    required double pnl,
  }) {
    final textColor = dark ? AppColors.white : AppColors.black;

    final priceType = isTp ? _tpPriceType : _slPriceType;

    final priceValid = _parsePrice(controller.text) != null;

    final percentage = priceValid ? _calculatePercentage(pnl) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isTp ? 'Take Profit' : 'Stop Loss',
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),

        SizedBox(height: 10.h),

        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 7,
              child: AppTextField(
                dark: dark,
                controller: controller,
                height: 54.h,
                hintText: isTp ? 'TP Trigger (USDT)' : 'SL Trigger (USDT)',
                labelText: isTp ? 'TP Trigger' : 'SL Trigger ',
                onChanged: (_) {},
                suffix: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      priceType,
                      style: TextStyle(fontSize: 12.sp, color: textColor),
                    ),
                    Icon(Icons.arrow_drop_down, size: 18.sp, color: textColor),
                  ],
                ),
                onSuffixTap: () {
                  _showPriceTypeSheet(isTp: isTp, dark: dark);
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
                        style: TextStyle(fontSize: 13.sp, color: textColor),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '%',
                      style: TextStyle(color: textColor, fontSize: 14.sp),
                    ),
                  ],
                ),
              ),
            ),
          ],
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
            borderRadius: BorderRadius.vertical(top: Radius.circular(18.r)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Trigger Price Type',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),

              SizedBox(height: 16.h),

              ...['Last Price', 'Mark Price', 'Index Price'].map(
                (type) => ListTile(
                  title: Text(type),
                  trailing:
                      (isTp ? _tpPriceType : _slPriceType) ==
                          _normalizePriceSource(type)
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
        _tpPriceType = _normalizePriceSource(selected);
      } else {
        _slPriceType = _normalizePriceSource(selected);
      }
    });
  }
}
