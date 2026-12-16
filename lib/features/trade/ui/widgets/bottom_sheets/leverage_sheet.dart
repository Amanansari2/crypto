import 'package:crypto_app/features/trade/data/providers/order_calculation_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/utils/constants/app_colors.dart';
import '../../../../../shared/providers/app_provider.dart';
import '../../../data/providers/leverage_provider.dart';
import '../../../data/providers/trade_provider.dart';
import '../order_form/leverage_slider.dart';

class LeverageSheet extends ConsumerStatefulWidget {
  final String symbol;
  const LeverageSheet({super.key, required this.symbol});

  @override
  ConsumerState<LeverageSheet> createState() => _LeverageSheetState();
}

class _LeverageSheetState extends ConsumerState<LeverageSheet> {
  late int leverage;

  @override
  void initState() {
    super.initState();

    final localStorage = ref.read(localStorageProvider);

    leverage =localStorage.getLeverage(
      symbol: widget.symbol,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isIsolated = ref.watch(
      tradeHomeProvider.select((state) => state.isIsolated),
    );
    final leverageAsync = ref.watch(
      leverageLimitProvider(widget.symbol),
    );
    final dark = Theme.of(context).brightness == Brightness.dark;

    if (leverageAsync.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(40),
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (leverageAsync.hasError) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Unable to load maximum leverage'),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                ref.invalidate(
                  leverageLimitProvider(widget.symbol),
                );
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    final maxLeverage = leverageAsync.value!.maxLeverage;

    final currentLeverage = leverage.clamp(1, maxLeverage);

    return Container(
      decoration: BoxDecoration(
        color: dark ? AppColors.darkBg : AppColors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            /// Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
            ),

            const SizedBox(height: 16),

            /// Header
            Text(
              'Adjust Leverage',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 4),

            Row(
              children: [
                 Text(
                  '${widget.symbol} Perp',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),

                const SizedBox(width: 8),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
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

                  child: Text(
                    isIsolated ? 'Isolated' : 'Cross',
                    style: const TextStyle(fontSize: 10),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 5),

            /// - 50X +
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () {
                    if (leverage > 1) {
                      setState(() {
                        leverage--;
                      });
                    }
                  },
                  icon: const Icon(Icons.remove, size: 34),
                ),

                const SizedBox(width: 20),

                Text(
                  '${currentLeverage}x',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(width: 20),

                IconButton(
                  onPressed: () {
                    if (leverage < maxLeverage) {
                    setState(() {

                        leverage++;
                    });
    }
                  },
                  icon: const Icon(Icons.add, size: 34),
                ),
              ],
            ),

            const SizedBox(height: 5),

            LeverageSlider(
              value: leverage,
              maxLeverage: maxLeverage,
              onChanged: (value) {
                setState(() {
                  leverage = value;
                });
              },
            ),

            const SizedBox(height: 5),

            /// Info Card
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: dark
                    ? AppColors.blue.withOpacity(0.4)
                    : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    children: const [
                      Expanded(
                        child: Text(
                          'Maximum position:',
                          style: TextStyle(
                            fontWeight: FontWeight.w400,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Text(
                        '2,172,469.88 USDT',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 12),

                  Row(
                    children: const [
                      Expanded(
                        child: Text(
                          'Margin required:',
                          style: TextStyle(
                            fontWeight: FontWeight.w400,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Text(
                        '0.00 USDT',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            if (leverage >= 50) ...[
              const SizedBox(height: 16),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'High leverage. Please trade with caution!',
                  style: TextStyle(color: AppColors.red, fontSize: 13),
                ),
              ),
            ],
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: dark ? AppColors.white : AppColors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () async {
                  final localStorage = ref.read(localStorageProvider);

                  try {
                    await localStorage.saveLeverage(
                      symbol: widget.symbol,
                      leverage: currentLeverage,
                    );

                    if (!mounted) return;

                    ref.read(tradeHomeProvider.notifier).setLeverage(currentLeverage);

                    ref
                        .read(orderCalculationProvider.notifier)
                        .setLeverage(currentLeverage);

                    Navigator.pop(context);
                  } catch (e) {
                    if (!mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Failed to save leverage: $e'),
                      ),
                    );
                  }
                },
                child: const Text(
                  'Confirm',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ),


          ],
        ),
      ),
    );
  }
}
