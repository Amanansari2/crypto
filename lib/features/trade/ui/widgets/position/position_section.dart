import 'package:crypto_app/app/router/route_names.dart';
import 'package:crypto_app/features/trade/data/models/position/position_pnl_model.dart';
import 'package:crypto_app/features/trade/ui/widgets/position/partial_close_bottom_sheet.dart';
import 'package:crypto_app/features/trade/ui/widgets/position/tp_sl_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/utils/constants/app_colors.dart';
import '../../../../../shared/providers/app_provider.dart';
import '../../../data/models/limit_order/limit_open_order.dart';
import '../../../data/models/position/position_model.dart';
import '../../../data/providers/limit_open_order_provider.dart';
import '../../../data/providers/market_order_provider.dart';
import '../../../data/providers/position/position_close_provider.dart';
import '../../../data/providers/position/position_pnl_provider.dart';
import '../../../data/providers/position/position_protection_provider.dart';
import '../../../data/providers/position/position_provider.dart';
import '../../../data/providers/position/tp_sl_provider.dart';
import '../../../data/providers/trading_account_provider.dart';
import 'additional_tp_sl_bottom_sheet.dart';
import 'modify_limit_order_bottom_sheet.dart';

class PositionsSection extends ConsumerStatefulWidget {
  const PositionsSection({super.key, required this.accountId});

  final String accountId;

  @override
  ConsumerState<PositionsSection> createState() => _PositionsSectionState();
}

class _PositionsSectionState extends ConsumerState<PositionsSection> {
  int selectedTab = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final accountId = widget.accountId.trim();
      if (accountId.isEmpty) return;

      ref.read(limitOpenOrderProvider.notifier).getOpenLimitOrders(accountId);

      ref.read(positionProvider.notifier).getOpenPositions(accountId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final positionNotifier = ref.read(positionProvider.notifier);
    final orderNotifier = ref.read(limitOpenOrderProvider.notifier);

    positionNotifier.listenPositionClosed(widget.accountId);
    positionNotifier.listenLimitOrderFilled(widget.accountId);
    positionNotifier.listenMainTpSlCompleted(widget.accountId);
    positionNotifier.listenAdditionalProtectionCompleted(widget.accountId);
    orderNotifier.listenLimitOrderFilled(widget.accountId);

    final state = ref.watch(positionProvider);
    final pnlState = ref.watch(positionPnlProvider(widget.accountId));
    final orderState = ref.watch(limitOpenOrderProvider);

    final tpSlPositions = state.positions.where((position) {
      return position.status.toUpperCase() == 'OPEN' &&
          (position.takeProfit != null || position.stopLoss != null);
    }).toList();

    final additionalProtections = state.positions.expand((position) {
      return position.protections
          .where((protection) =>
      protection.status.toUpperCase() == 'ACTIVE' &&
          (protection.takeProfit != null || protection.stopLoss != null))
          .map((protection) => (
      position: position,
      protection: protection,
      ));
    }).toList();

    final openOrdersCount = orderState.orders.length +
        tpSlPositions.length +
        additionalProtections.length;


    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildTab(
                title: 'Positions',
                count: state.positions.length,
                isSelected: selectedTab == 0,
                onTap: () {
                  setState(() => selectedTab = 0);
                },
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: _buildTab(
                title: 'Open Orders',
                count: openOrdersCount,
                isSelected: selectedTab == 1,
                onTap: () {
                  setState(() => selectedTab = 1);
                },
              ),
            ),
            IconButton(
              tooltip: 'Trading History',
              onPressed: () {
                context.pushNamed(RouteNames.orderCenterName);
              },
              icon: const Icon(Icons.history, size: 24),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (selectedTab == 0) ...[
          if (state.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            )
          else if (state.error != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                state.error!,
                style: const TextStyle(color: Colors.red),
              ),
            )
          else if (state.positions.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: Text('No open positions')),
            )
          else
            Column(
              children: state.positions.map((position) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: PositionCard(
                    position: position,
                    livePnl: pnlState.value?[position.id],
                  ),
                );
              }).toList(),
            ),
        ] else ...[
          if (orderState.isLoading || state.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            )
          else if (orderState.error != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                orderState.error!,
                style: const TextStyle(color: Colors.red),
              ),
            )
          else if (state.error != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                state.error!,
                style: const TextStyle(color: Colors.red),
              ),
            )
          else if (openOrdersCount == 0)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: Text('No open orders')),
            )
          else
            Column(
              children: [
                ...orderState.orders.map((order) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: LimitOpenOrderCard(order: order),
                  );
                }),

                ...tpSlPositions.map((position) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: PositionTpSlOrderCard(
                      key: ValueKey(position.tradeId),
                      position: position,
                    ),
                  );
                }
                ),

                ...additionalProtections.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child:  PositionTpSlOrderCard(
                      key: ValueKey('protection_${item.protection.id}'),
                      position: item.position,
                      protection: item.protection,
                    ),
                  );
                }),
              ],
            ),
        ],
      ],
    );
  }

  Widget _buildTab({
    required String title,
    required int count,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              '$title ($count)',
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected
                    ? (isDark ? AppColors.white : Colors.blue)
                    : Colors.grey,
              ),
            ),
          ),
          Container(
            height: 2,
            decoration: BoxDecoration(
              color: isSelected ? Colors.blue : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

class PositionCard extends ConsumerWidget {
  const PositionCard({super.key, required this.position, this.livePnl});

  final PositionModel position;
  final PositionPnlModel? livePnl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLong = position.side.toUpperCase() == 'LONG';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.r),
        color: isDark ? AppColors.blue.withOpacity(0.08) : AppColors.white,

        border: Border.all(
          color: isDark
              ? AppColors.blue.withOpacity(0.4)
              : Colors.grey.withOpacity(0.4),
        ),

        boxShadow: isDark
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                position.symbol,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: isLong
                      ? AppColors.green.withValues(alpha: 0.12)
                      : AppColors.red.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  isLong ? 'LONG' : 'SHORT',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: isLong ? AppColors.green : AppColors.red,
                  ),
                ),
              ),
              const Spacer(),
              Text(position.marginMode, style: const TextStyle(fontSize: 12)),
              const SizedBox(width: 8),
              Text(
                '${position.leverage}x',
                style: const TextStyle(fontSize: 10),
              ),
            ],
          ),

          Divider(),

          const SizedBox(height: 8),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _InfoItem(
                  label: 'Unrealized PnL',
                  value: (livePnl?.unrealizedPnl ?? position.unrealizedPnl)
                      .toStringAsFixed(4),
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.center,
                  child: _InfoItem(
                    label: 'Size',
                    value: (position.quantity).toStringAsFixed(6),
                  ),
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _InfoItem(
                    label: 'Margin',
                    value: position.margin.toStringAsFixed(4),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _InfoItem(
                  label: 'Entry Price',
                  value: position.entryPrice.toStringAsFixed(2),
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.center,
                  child: _InfoItem(
                    label: 'Mark Price',
                    value: (livePnl?.markPrice ?? position.markPrice)
                        .toStringAsFixed(2),
                  ),
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _InfoItem(
                    label: 'Liq. Price',
                    value: position.liquidationPrice == null
                        ? '--'
                        : position.liquidationPrice!.toStringAsFixed(2),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _InfoItem(
                    label: 'Take Profit',
                    labelFontSize: 10,
                    valueFontSize: 12,
                    value: position.takeProfit == null
                        ? '--'
                        : position.takeProfit!.toStringAsFixed(2),
                  ),
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _InfoItem(
                    label: 'Stop Loss',
                    labelFontSize: 10,
                    valueFontSize: 12,
                    value: position.stopLoss == null
                        ? '--'
                        : position.stopLoss!.toStringAsFixed(2),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark
                      ? AppColors.blue.withOpacity(0.08)
                      : AppColors.white,
                  side: BorderSide(
                    color: isDark
                        ? Colors.blue.withOpacity(0.4)
                        : Colors.grey.withOpacity(0.4),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: isDark ? AppColors.white : AppColors.black,
                  textStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                onPressed: () async {
                  final update = await showModalBottomSheet<bool>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(18),
                      ),
                    ),
                    builder: (_) {
                      return TpSlBottomSheet(position: position);
                    },
                  );
                  if (update == true) {
                    await ref
                        .read(positionProvider.notifier)
                        .getOpenPositions(position.accountId);
                  }
                },
                child: Text('TP/SL'),
              ),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark
                      ? AppColors.blue.withOpacity(0.08)
                      : AppColors.white,
                  side: BorderSide(
                    color: isDark
                        ? Colors.blue.withOpacity(0.4)
                        : Colors.grey.withOpacity(0.4),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: isDark ? AppColors.white : AppColors.black,
                  textStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                onPressed: () async {
                  final quantity = await showModalBottomSheet<double>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(18),
                      ),
                    ),
                    builder: (_) {
                      return PartialCloseBottomSheet(position: position);
                    },
                  );

                  if (quantity == null) {
                    return;
                  }

                  final closeSide = position.side.toUpperCase() == 'LONG'
                      ? 'SELL'
                      : 'BUY';

                  await ref
                      .read(positionCloseProvider.notifier)
                      .closePosition(
                        accountId: position.accountId,
                        tradeId: position.tradeId,
                        symbol: position.symbol,
                        side: closeSide,
                        quantity: quantity,
                      );
                  if (!context.mounted) return;
                  final closeState = ref.read(positionCloseProvider);

                  if (!context.mounted) {
                    return;
                  }

                  if (closeState.error != null) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(closeState.error!)));
                    return;
                  }

                  await ref
                      .read(tradingAccountProvider.notifier)
                      .getTradingAccount(position.accountId);

                  if (!context.mounted) return;

                  await ref
                      .read(positionProvider.notifier)
                      .getOpenPositions(position.accountId);
                },
                child: Text('Partial Close'),
              ),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark
                      ? AppColors.blue.withOpacity(0.08)
                      : AppColors.white,
                  side: BorderSide(
                    color: isDark
                        ? Colors.blue.withOpacity(0.4)
                        : Colors.grey.withOpacity(0.4),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: isDark ? AppColors.white : AppColors.black,
                  textStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                onPressed: () async {
                  final localStorage = ref.read(localStorageProvider);

                  if (!localStorage.isClosePositionConfirmationSkipped()) {
                    final confirmed = await _showTradeConfirmation(
                      context: context,
                      title: 'Close Position',
                      message:
                          'Are you sure you want to close the entire '
                          '${position.symbol} ${position.side} position?',
                      confirmText: 'Close All',

                      onNeverShowAgain:
                          localStorage.setClosePositionConfirmationSkipped,
                    );
                    if (!confirmed) {
                      return;
                    }
                  }
                  final closeSide = position.side.toUpperCase() == 'LONG'
                      ? 'SELL'
                      : 'BUY';

                  await ref
                      .read(positionCloseProvider.notifier)
                      .closePosition(
                        accountId: position.accountId,
                        tradeId: position.tradeId,
                        symbol: position.symbol,
                        side: closeSide,
                        quantity: position.quantity,
                      );

                  final closeState = ref.read(positionCloseProvider);

                  if (!context.mounted) {
                    return;
                  }

                  if (closeState.error != null) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(closeState.error!)));
                    return;
                  }

                  await ref
                      .read(tradingAccountProvider.notifier)
                      .getTradingAccount(position.accountId);
                  if (!context.mounted) return;
                  await ref
                      .read(positionProvider.notifier)
                      .getOpenPositions(position.accountId);
                },
                child: Text('Close All'),
              ),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark
                      ? AppColors.blue.withOpacity(0.08)
                      : AppColors.white,
                  side: BorderSide(
                    color: isDark
                        ? Colors.blue.withOpacity(0.4)
                        : Colors.grey.withOpacity(0.4),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: isDark ? AppColors.white : AppColors.black,
                ),
                onPressed: () async {
                  final localStorage = ref.read(localStorageProvider);

                  if (!localStorage.isReversePositionConfirmationSkipped()) {
                    final confirmed = await _showTradeConfirmation(
                      context: context,
                      title: 'Reverse Position',
                      message:
                      'Are you sure you want to reverse the entire '
                          '${position.symbol} ${position.side} position?',
                      confirmText: 'Reverse',
                      onNeverShowAgain: localStorage.setReversePositionConfirmationSkipped,
                    );

                    if (!confirmed || !context.mounted) return;
                  }

                  await ref
                      .read(marketOrderProvider.notifier)
                      .reversePosition(position);

                  if (!context.mounted) return;

                  final reverseState = ref.read(marketOrderProvider);

                  if (reverseState.error != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(reverseState.error!)),
                    );
                  }
                },
                child: const Icon(
                  Icons.swap_vert,
                  size: 14,
                ),
              ),
            ],
          ),

         ],
      ),
    );
  }
}

class LimitOpenOrderCard extends ConsumerWidget {
  const LimitOpenOrderCard({super.key, required this.order});

  final LimitOpenOrder order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isBuy = order.side.toUpperCase() == 'BUY';

    final createdAt = order.createdAt?.toLocal();
    final createdAtText = createdAt == null
        ? '--'
        : '${createdAt.year}-'
              '${createdAt.month.toString().padLeft(2, '0')}-'
              '${createdAt.day.toString().padLeft(2, '0')} '
              '${createdAt.hour.toString().padLeft(2, '0')}:'
              '${createdAt.minute.toString().padLeft(2, '0')}';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.r),
        color: isDark ? AppColors.blue.withOpacity(0.08) : AppColors.white,
        border: Border.all(
          color: isDark
              ? AppColors.blue.withOpacity(0.4)
              : Colors.grey.withOpacity(0.4),
        ),
        boxShadow: isDark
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  order.symbol,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                order.side.toUpperCase() == 'BUY'
                    ? "LONG"
                : "SHORT",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isBuy ? AppColors.green : AppColors.red,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                order.status,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: _InfoItem(
                  label: 'Limit Price',
                  value: order.price.toStringAsFixed(2),
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.center,
                  child: _InfoItem(
                    label: 'Quantity',
                    value: order.quantity.toStringAsFixed(5),
                  ),
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _InfoItem(
                    label: 'Leverage',
                    value: '${order.leverage}x',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _InfoItem(label: 'Created At', value: createdAtText),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.center,
                  child: _InfoItem(
                    label: 'Take Profit',
                    value: order.takeProfit?.toString() ?? '--',
                  ),
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _InfoItem(
                    label: 'Stop Loss',
                    value: order.stopLoss?.toString() ?? '--',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark
                        ? AppColors.blue.withOpacity(0.08)
                        : AppColors.white,
                    side: BorderSide(
                      color: isDark
                          ? Colors.blue.withOpacity(0.4)
                          : Colors.grey.withOpacity(0.4),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    foregroundColor: isDark ? AppColors.white : AppColors.black,
                    textStyle: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  onPressed: () async {
                    final updated = await showModalBottomSheet<bool>(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Theme.of(
                        context,
                      ).scaffoldBackgroundColor,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(18),
                        ),
                      ),
                      builder: (_) => ModifyLimitOrderBottomSheet(
                        order: order,
                        accountId: order.accountId,
                      ),
                    );

                    if (updated == true && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Limit order modified successfully'),
                        ),
                      );
                    }
                  },
                  child: const Text('Modify Order'),
                ),
              ),
              SizedBox(width: 20),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark
                        ? AppColors.blue.withOpacity(0.08)
                        : AppColors.white,
                    side: BorderSide(
                      color: isDark
                          ? Colors.blue.withOpacity(0.4)
                          : Colors.grey.withOpacity(0.4),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    foregroundColor: isDark ? AppColors.white : AppColors.black,
                    textStyle: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),

                  onPressed: () async {
                    final localStorage = ref.read(localStorageProvider);

                    if (!localStorage.isCancelOrderConfirmationSkipped()) {
                      final confirmed = await _showTradeConfirmation(
                        context: context,
                        title: 'Cancel Order',
                        message:
                            'Are you sure you want to cancel the '
                            '${order.symbol} ${order.side} limit order?',
                        confirmText: 'Cancel Order',

                        onNeverShowAgain:
                            localStorage.setCancelOrderConfirmationSkipped,
                      );

                      if (!confirmed) return;
                    }

                    try {
                      await ref
                          .read(limitOpenOrderProvider.notifier)
                          .cancelLimitOrder(
                            tradeId: order.tradeId,
                            accountId: order.accountId,
                          );

                      if (!context.mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Limit order cancelled successfully'),
                        ),
                      );
                    } catch (e) {
                      if (!context.mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to cancel order: $e')),
                      );
                    }
                  },

                  child: const Text('Cancel Order'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({
    required this.label,
    required this.value,
    this.labelFontSize,
    this.valueFontSize,
  });

  final String label;
  final String value;
  final double? labelFontSize;
  final double? valueFontSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: labelFontSize ?? 8,
            color: Colors.grey.shade500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: valueFontSize ?? 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

Future<bool> _showTradeConfirmation({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmText,
  required Future<void> Function() onNeverShowAgain,
}) async {
  bool neverShowAgain = false;
  final dark = Theme.of(context).brightness == Brightness.dark;

  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(title),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(message),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Checkbox(
                      value: neverShowAgain,
                      onChanged: (value) {
                        setDialogState(() {
                          neverShowAgain = value ?? false;
                        });
                      },
                    ),
                    const Expanded(child: Text('Never show this again')),
                  ],
                ),
              ],
            ),
            actions: [
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 40,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: dark
                              ? const Color(0xFF383838)
                              : const Color(0xFFE5E5E5),
                          foregroundColor: dark
                              ? AppColors.white
                              : AppColors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(dialogContext, false);
                        },
                        child: const Text('Cancel'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: SizedBox(
                      height: 40,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: dark
                              ? AppColors.white
                              : AppColors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        onPressed: () async {
                          if (neverShowAgain) {
                            await onNeverShowAgain();
                          }

                          if (dialogContext.mounted) {
                            Navigator.pop(dialogContext, true);
                          }
                        },
                        child: Text(confirmText),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      );
    },
  );

  return result ?? false;
}

class PositionTpSlOrderCard extends ConsumerWidget {
  const PositionTpSlOrderCard({super.key, required this.position,   this.protection,});

  final PositionModel position;
  final PositionProtectionModel? protection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLong = position.side.toUpperCase() == 'LONG';

    final createdAt = position.createdAt.toLocal();

    final createdAtText =
        '${createdAt.month.toString().padLeft(2, '0')}-'
        '${createdAt.day.toString().padLeft(2, '0')} '
        '${createdAt.hour.toString().padLeft(2, '0')}:'
        '${createdAt.minute.toString().padLeft(2, '0')}';

    final takeProfit = protection != null
        ? protection!.takeProfit
        : position.takeProfit;

    final stopLoss = protection != null
        ? protection!.stopLoss
        : position.stopLoss;

    final hasTp = takeProfit != null;
    final hasSl = stopLoss != null;

    final orderQuantity = protection?.quantity ??
        position.mainProtection?.quantity ??
        position.quantity;

    final cardColor = isDark
        ? AppColors.blue.withOpacity(0.08)
        : AppColors.white;

    final borderColor = isDark
        ? AppColors.blue.withOpacity(0.4)
        : Colors.grey.withOpacity(0.4);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.r),
        color: cardColor,
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            position.symbol,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 8),

          Wrap(
            spacing: 6,
            runSpacing: 5,
            children: [
              _orderTag('TP/SL', AppColors.red),
              _orderTag(isLong ? 'Close Long' : 'Close Short', AppColors.red),
              _orderTag(position.marginMode, Colors.grey),
              _orderTag('${position.leverage}X', Colors.grey),
              _orderTag(createdAtText, Colors.grey),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _InfoItem(
                  label: 'TP Trigger',
                  value: takeProfit?.toStringAsFixed(2) ?? '--',
                  labelFontSize: 8,
                  valueFontSize: 10,
                ),
              ),
              Expanded(
                child: _InfoItem(
                  label: 'TP Order',
                  value: hasTp ? 'Market' : '--',
                  labelFontSize: 8,
                  valueFontSize: 10,
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _InfoItem(
                    label: 'Amount (${position.symbol.replaceAll('USDT', '')})',
                    value: orderQuantity.toStringAsFixed(6),
                    labelFontSize: 8,
                    valueFontSize: 10,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          Row(
            children: [
              Expanded(
                child: _InfoItem(
                  label: 'SL Trigger',
                  value: stopLoss?.toStringAsFixed(2) ?? '--',
                  labelFontSize: 8,
                  valueFontSize: 10,
                ),
              ),
              Expanded(
                child: _InfoItem(
                  label: 'SL Order',
                  value: hasSl ? 'Market' : '--',
                  labelFontSize: 8,
                  valueFontSize: 10,
                ),
              ),
              const Expanded(child: SizedBox()),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(0, 36.h),
                    maximumSize: Size(double.infinity, 36.h),
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    backgroundColor: Colors.blue,
                    foregroundColor: isDark ? AppColors.white : AppColors.black,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () async {
                    final updated = await showModalBottomSheet<bool>(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(18),
                        ),
                      ),
                      builder: (_) {
                        if (protection != null) {
                          return AdditionalTPSLBottomSheet(
                            position: position,
                            protection: protection,
                          );
                        }
                        return TpSlBottomSheet(position: position, showTabs: false,);
                      },
                    );

                    if (updated == true && context.mounted) {
                      await ref
                          .read(positionProvider.notifier)
                          .getOpenPositions(position.accountId);
                    }
                  },
                  child: Text('Modify', style: TextStyle(fontSize: 12.sp)),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(0, 36.h),
                    maximumSize: Size(double.infinity, 36.h),
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    backgroundColor: isDark
                        ? const Color(0xFF383838)
                        : const Color(0xFFE5E5E5),
                    foregroundColor: isDark ? AppColors.white : AppColors.black,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () async {
                    if (protection != null) {
                      final localStorage = ref.read(localStorageProvider);

                      if (!localStorage.isCancelAdditionalTpSlConfirmationSkipped()) {
                        final confirmed = await _showTradeConfirmation(
                          context: context,
                          title: 'Cancel Additional TP/SL',
                          message:
                          'Cancel this additional TP/SL? Its quantity will '
                              'be returned to Main protection. '
                              'Your position will remain open.',
                          confirmText: 'Close Tp/Sl',
                          onNeverShowAgain:
                          localStorage.setCancelAdditionalTpSlConfirmationSkipped,
                        );

                        if (!confirmed || !context.mounted) return;
                      }

                      await ref
                          .read(positionProtectionProvider.notifier)
                          .cancelProtection(
                        accountId: position.accountId,
                        positionId: position.id,
                        protectionId: protection!.id,
                      );

                      if (!context.mounted) return;

                      final result = ref.read(positionProtectionProvider);

                      if (result.error != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(result.error!)),
                        );
                        return;
                      }

                      await ref
                          .read(positionProvider.notifier)
                          .getOpenPositions(position.accountId);

                      if (!context.mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Protection cancelled successfully'),
                        ),
                      );
                    } else {
                      try {
                        await ref.read(tpSlProvider.notifier).updateTpSl(
                          accountId: position.accountId,
                          tradeId: position.tradeId,
                          takeProfit: null,
                          stopLoss: null,
                        );

                        if (!context.mounted) return;

                        final tpSlState = ref.read(tpSlProvider);

                        if (tpSlState.error != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(tpSlState.error!)),
                          );
                          return;
                        }

                        await ref
                            .read(positionProvider.notifier)
                            .getOpenPositions(position.accountId);

                        if (!context.mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('TP/SL cancelled successfully'),
                          ),
                        );
                      } catch (e) {
                        if (!context.mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Failed to cancel TP/SL: $e')),
                        );
                      }
                    }
                  },
                  child: Text('Cancel', style: TextStyle(fontSize: 12.sp)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _orderTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}




