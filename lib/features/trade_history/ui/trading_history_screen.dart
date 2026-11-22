
import 'dart:ui';

import 'package:crypto_app/features/trade_history/ui/widget/order_history_tab.dart';
import 'package:crypto_app/features/trade_history/ui/widget/positio_history_tab.dart';
import 'package:crypto_app/features/trade_history/ui/widget/trading_history_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/route_names.dart';
import '../../../shared/providers/app_provider.dart';

class OrderCenterScreen extends ConsumerStatefulWidget {
  final String? accountId;

  const OrderCenterScreen({
    super.key,
    this.accountId,
  });

  @override
  ConsumerState<OrderCenterScreen> createState() =>
      _OrderCenterScreenState();
}

class _OrderCenterScreenState extends ConsumerState<OrderCenterScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  String? _accountId;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 3, vsync: this);

    final storage = ref.read(localStorageProvider);

    final token = storage.getToken();
    final tradingUid = storage.getTradingUid();

    if (token != null &&
        token.isNotEmpty &&
        tradingUid != null &&
        tradingUid.isNotEmpty) {
      _accountId = widget.accountId ?? tradingUid;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn =
        _accountId != null && _accountId!.isNotEmpty;
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text('Order Center'),
            bottom: TabBar(
              controller: _tabController,
              dividerColor: Colors.transparent,
              isScrollable: false,
              labelColor: Colors.blue,
              indicatorColor: Colors.blue,
              splashFactory: NoSplash.splashFactory,
              overlayColor:
              WidgetStateProperty.all(Colors.transparent),
              unselectedLabelColor: Colors.grey,
              labelStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
              indicatorWeight: 2,
              tabs: const [
                Tab(text: 'Order History'),
                Tab(text: 'Position History'),
                Tab(text: 'Trading History'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              if(isLoggedIn)...[
              OrderHistoryTab(
                key: const PageStorageKey('order_history_tab'),
                accountId: _accountId!,
              ),

              PositionHistoryTab(
                key: const PageStorageKey('position_history_tab'),
                accountId: _accountId!,
              ),
              TradingHistoryTab(
                key: const PageStorageKey('trading_history_tab'),
                accountId: _accountId!,
              ),
              ]else...[
                const SizedBox.shrink(),
                const SizedBox.shrink(),
                const SizedBox.shrink(),
              ]
            ],
          ),
        ),

        if (!isLoggedIn) ...[
          Positioned.fill(
            child: IgnorePointer(
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: 5,
                  sigmaY: 5,
                ),
                child: Container(
                  color: Colors.black.withValues(alpha: 0.12),
                ),
              ),
            ),
          ),

          Center(
            child: ElevatedButton(
              onPressed: () => context.goNamed(RouteNames.signInName),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 45,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Login',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}



