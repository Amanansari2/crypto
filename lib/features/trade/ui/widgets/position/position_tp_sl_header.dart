
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/utils/constants/app_colors.dart';
import '../../../data/models/position/position_model.dart';
import '../../../data/providers/home_ticker_provider.dart';

class PositionTpSlHeader extends ConsumerWidget {
  const PositionTpSlHeader({
    super.key,
    required this.position,
  });

  final PositionModel position;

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
  Widget build(BuildContext context, WidgetRef ref) {
    final dark =
        Theme.of(context).brightness == Brightness.dark;

    final textColor =
    dark ? AppColors.white : AppColors.black;

    final tickerAsync =
    ref.watch(homeTickerProvider(position.symbol));

    final lastPrice = tickerAsync.value?.lastPrice;
    final markPrice = tickerAsync.value?.markPrice;

    final isLong = position.side.toUpperCase() == 'LONG';

    final symbolName = position.symbol.endsWith('USDT')
        ? position.symbol.replaceAll('USDT', '')
        : position.symbol;

    return Column(
      children: [
        // HEADER
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 12.h),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Modify TP/SL',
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
        ),

        // SYMBOL / SIDE / LEVERAGE
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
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
        ),

        SizedBox(height: 10.h),

        Divider(
          height: 1,
          color: textColor.withOpacity(.12),
        ),

        // MARKET INFORMATION
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 0),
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
                label: 'Entry Price (USDT)',
                value: position.entryPrice.toStringAsFixed(2),
                textColor: textColor,
              ),
              _buildInfoRow(
                label: 'Mark Price (USDT)',
                value: markPrice == null
                    ? '--'
                    : markPrice.toStringAsFixed(2),
                textColor: textColor,
              ),
              _buildInfoRow(
                label: 'Est. Liq. Price (USDT)',
                value: '--',
                textColor: textColor,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
