
import 'package:crypto_app/features/trade/ui/widgets/position/additional_tp_sl_bottom_sheet.dart';
import 'package:crypto_app/features/trade/ui/widgets/position/position_tp_sl_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/utils/constants/app_colors.dart';
import '../../../data/models/position/position_model.dart';
import '../../../data/providers/position/tp_sl_provider.dart';
import '../text_field/trade_text_field.dart';

class TpSlBottomSheet extends ConsumerStatefulWidget {
  const TpSlBottomSheet({
    super.key,
    required this.position,
    this.showTabs = true,
  });

  final PositionModel position;
  final bool showTabs;

  @override
  ConsumerState<TpSlBottomSheet> createState() =>
      _TpSlBottomSheetState();
}

class _TpSlBottomSheetState
    extends ConsumerState<TpSlBottomSheet> {

  late final TextEditingController _takeProfitController;
  late final TextEditingController _stopLossController;

  String _tpPriceType = 'Last';
  String _slPriceType = 'Last';

  String _tpOrderType = 'Market';
  String _slOrderType = 'Market';

  int _selectedPositionTab = 0;

  late final TextEditingController _partialAmountController;


  @override
  void initState() {
    super.initState();

    _takeProfitController = TextEditingController(
      text:widget.showTabs
          ? ''
          :  widget.position.takeProfit?.toString() ?? '',
    );

    _stopLossController = TextEditingController(
      text:  widget.showTabs
          ? ''
          :widget.position.stopLoss?.toString() ?? '',
    );

    _takeProfitController.addListener(_refresh);
    _stopLossController.addListener(_refresh);

    _partialAmountController = TextEditingController();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _takeProfitController.removeListener(_refresh);
    _stopLossController.removeListener(_refresh);

    _takeProfitController.dispose();
    _stopLossController.dispose();
    _partialAmountController.dispose();

    super.dispose();
  }

  bool get _isLong =>
      widget.position.side.toUpperCase() == 'LONG';

  double? _parsePrice(String value) {
    final price = double.tryParse(value.trim());

    if (price == null || !price.isFinite || price <= 0) {
      return null;
    }

    return price;
  }

  double _calculatePnl(double triggerPrice) {
    final position = widget.position;

    if (_isLong) {
      return (triggerPrice - position.entryPrice) *
          position.quantity;
    }

    return (position.entryPrice - triggerPrice) *
        position.quantity;
  }

  double _calculatePercentage(double pnl) {
    final margin = widget.position.margin;

    if (margin <= 0) return 0;

    return (pnl / margin) * 100;
  }

  String _formatPrice(double value) {
    return value.toStringAsFixed(2);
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

  @override
  Widget build(BuildContext context) {
    final dark =
        Theme.of(context).brightness == Brightness.dark;

    final position = widget.position;



    final tpSlState = ref.watch(tpSlProvider);

    final textColor =
    dark ? AppColors.white : AppColors.black;

    final background =
    dark ? AppColors.darkBg : AppColors.white;



    final tp = _parsePrice(_takeProfitController.text);
    final sl = _parsePrice(_stopLossController.text);

    final tpPnl = tp == null ? 0.0 : _calculatePnl(tp);
    final slPnl = sl == null ? 0.0 : _calculatePnl(sl);



    return  SizedBox(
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
          mainAxisSize: MainAxisSize.min,
          children: [

            PositionTpSlHeader(
              position: position,
            ),
            SizedBox(height: 10.h),
            if (widget.showTabs) ...[
              _buildPositionTabs(textColor),
              SizedBox(height: 10.h),
            ],

            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 20.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [



                    if (!widget.showTabs || _selectedPositionTab == 0) ...[
                      // TAKE PROFIT
                      _buildTriggerSection(
                        isTp: true,
                        dark: dark,
                        triggerPrice: tp ?? 0,
                        pnl: tpPnl,
                      ),

                      SizedBox(height: 10.h),

                      // STOP LOSS
                      _buildTriggerSection(
                        isTp: false,
                        dark: dark,
                        triggerPrice: sl ?? 0,
                        pnl: slPnl,
                      ),
                    ] else ...[
                      AdditionalTPSLBottomSheet(position: position, showHeader: false,)
                    ],

                    if (!widget.showTabs || _selectedPositionTab == 0) ...[
                      SizedBox(height: 20.h),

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
                              height: 48.h,
                              child: ElevatedButton(
                                onPressed: tpSlState.isLoading
                                    ? null
                                    : _confirmTpSl,
                                style: ElevatedButton.styleFrom(
                                  elevation: 0,
                                  backgroundColor: Colors.blue,
                                  foregroundColor: AppColors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10.r),
                                  ),
                                ),
                                child: tpSlState.isLoading
                                    ? SizedBox(
                                  width: 20.w,
                                  height: 20.w,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                                    : const Text(
                                  'Confirm',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),

      ],
    ),
    ),
    )
    );
  }

  Future<void> _confirmTpSl() async {
    final position = widget.position;

    final tpText = _takeProfitController.text.trim();
    final slText = _stopLossController.text.trim();

    final tp = tpText.isEmpty ? null : double.tryParse(tpText);
    final sl = slText.isEmpty ? null : double.tryParse(slText);

    if (tpText.isNotEmpty &&
        (tp == null || !tp.isFinite || tp <= 0)) {
      _showError('Enter a valid Take Profit price');
      return;
    }

    if (slText.isNotEmpty &&
        (sl == null || !sl.isFinite || sl <= 0)) {
      _showError('Enter a valid Stop Loss price');
      return;
    }

    if (tp == null && sl == null) {
      _showError('Enter at least one TP or SL price');
      return;
    }

    await ref.read(tpSlProvider.notifier).updateTpSl(
      accountId: position.accountId,
      tradeId: position.tradeId,
      takeProfit: tp,
      stopLoss: sl,
      takeProfitOrderType: _tpOrderType.toUpperCase(),
      takeProfitTriggerSource: _tpPriceType.toUpperCase(),
      stopLossOrderType: _slOrderType.toUpperCase(),
      stopLossTriggerSource: _slPriceType.toUpperCase(),
    );

    if (!mounted) return;

    final state = ref.read(tpSlProvider);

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




  Widget _buildPositionTabs(Color textColor) {
    return Row(
      children: [
        _buildPositionTab(
          title: 'Entire Position',
          index: 0,
          textColor: textColor,
        ),
        SizedBox(width: 24.w),
        _buildPositionTab(
          title: 'Partial Position',
          index: 1,
          textColor: textColor,
        ),
      ],
    );
  }

  Widget _buildPositionTab({
    required String title,
    required int index,
    required Color textColor,
  }) {
    final selected = _selectedPositionTab == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPositionTab = index;
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight:
                selected ? FontWeight.w600 : FontWeight.w400,
                color: selected ? textColor : Colors.grey,
              ),
            ),
            SizedBox(height: 8.h),
            Container(
              height: 3.h,
              width: 80.w,
              decoration: BoxDecoration(
                color: selected ? Colors.blue : Colors.transparent,
                borderRadius: BorderRadius.circular(3.r),
              ),
            ),
          ],
        ),
      ),
    );
  }


}
