
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/utils/constants/app_colors.dart';
import '../../../data/providers/home_order_book_provider.dart';
import 'current_price_tile.dart';
import 'order_book_row.dart';

class OrderBookWidget extends StatelessWidget {
  final String symbol;
  final VoidCallback? onChartTap;
  final VoidCallback? onMoreTap;

  const OrderBookWidget({
    super.key,
    required this.symbol,
    this.onChartTap,
    this.onMoreTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    final textColor = dark
        ? AppColors.white.withOpacity(.6)
        : AppColors.black.withOpacity(.6);

    final iconColor = dark ? AppColors.white : AppColors.black;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ICONS ROW
        Align(
          alignment: Alignment.centerRight,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeaderIcon(
                icon: Icons.candlestick_chart,
                color: iconColor,
                onTap: onChartTap,
              ),
              SizedBox(width: 5.w),
              _buildHeaderIcon(
                icon: Icons.more_horiz,
                color: iconColor,
                onTap: onMoreTap,
              ),
            ],
          ),
        ),

        SizedBox(height: 8.h),

        // PRICE & AMOUNT ROW
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Price',
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
            Text(
              'Amount',
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
          ],
        ),

        SizedBox(height: 6.h),

        // ONLY THIS SECTION WATCHES ORDER BOOK DATA
        Expanded(
          child: _OrderBookData(symbol: symbol),
        ),
      ],
    );
  }

  Widget _buildHeaderIcon({
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap ?? () {},
        borderRadius: BorderRadius.circular(6.r),
        child: SizedBox(
          width: 25.w,
          height: 25.h,
          child: Icon(
            icon,
            size: 19.sp,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _OrderBookData extends ConsumerWidget {
  final String symbol;

  const _OrderBookData({
    required this.symbol,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderBook = ref.watch(homeOrderBookProvider(symbol));

    return orderBook.when(
      loading: () => const Center(
        child: CircularProgressIndicator(
          color: Colors.blue,
        ),
      ),
      error: (error, stackTrace) => Center(
        child: Text(error.toString()),
      ),
      data: (book) {
        final asks = book.asks.take(10).toList(growable: false);
        final bids = book.bids.take(10).toList(growable: false);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ASKS
            Column(
              children: asks.reversed.map((ask) {
                return OrderBookRow(
                  price: ask.price,
                  quantity: ask.quantity,
                  isAsk: true,
                );
              }).toList(growable: false),
            ),

            // CURRENT PRICE
            Center(
              child: CurrentPriceTile(symbol: symbol),
            ),

            // BIDS
            Column(
              children: bids.map((bid) {
                return OrderBookRow(
                  price: bid.price,
                  quantity: bid.quantity,
                  isAsk: false,
                );
              }).toList(growable: false),
            ),
          ],
        );
      },
    );
  }
}
