import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../shared/providers/app_provider.dart';
import '../../../../wallet/data/provider/wallet_overview_provider.dart';

class HomeTotalValueCard extends ConsumerStatefulWidget {
  final String? accountId;

  const HomeTotalValueCard({super.key, this.accountId});

  @override
  ConsumerState<HomeTotalValueCard> createState() =>
      _HomeTotalValueCardState();
}

class _HomeTotalValueCardState extends ConsumerState<HomeTotalValueCard> {
  bool _isVisible = true;
  String? _accountId;

  @override
  void initState() {
    super.initState();

    final storage = ref.read(localStorageProvider);
    final token = storage.getToken();

    _accountId = widget.accountId ?? storage.getTradingUid();

    if (token == null ||
        token.isEmpty ||
        _accountId == null ||
        _accountId!.isEmpty) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      ref
          .read(walletOverviewProvider.notifier)
          .getWalletOverview(_accountId!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final textColor =
    isDark ? Colors.white : const Color(0xFF172B4D);

    final secondaryText =
    isDark ? Colors.white60 : const Color(0xFF718096);

    final token = ref.read(localStorageProvider).getToken();

    final isLoggedIn = token != null && token.isNotEmpty && _accountId != null && _accountId!.isNotEmpty;
    final walletState = ref.watch(walletOverviewProvider);
    final wallet = walletState.wallet;

    final balanceText = !isLoggedIn
        ? '--'
        : wallet != null
        ? wallet.availableBalance.toStringAsFixed(2)
        : walletState.isLoading
        ? 'Loading...'
        : '--';

    final currency = wallet?.currency ?? 'USDT';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10,),
          Row(
            children: [
              Text(
                'Total Value',
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(width: 5),

              GestureDetector(
                onTap: () {
                  setState(() {
                    _isVisible = !_isVisible;
                  });
                },
                child: Icon(
                  _isVisible
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 15,
                  color: secondaryText,
                ),
              ),
            ],
          ),

          const SizedBox(height: 5),

          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                _isVisible ? balanceText : '******',
                style: TextStyle(
                  color: textColor,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),

              const SizedBox(width: 7),

              Text(
                currency,
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),

            ],
          ),

          const SizedBox(height: 2),


        ],
      ),
    );
  }
}