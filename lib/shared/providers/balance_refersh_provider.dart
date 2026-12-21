
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/trade/data/providers/trading_account_provider.dart';
import '../../features/wallet/data/provider/wallet_overview_provider.dart';

final balanceRefreshProvider =
NotifierProvider<BalanceRefreshNotifier, void>(
  BalanceRefreshNotifier.new,
);

class BalanceRefreshNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<void> refresh(String accountId) async {
    await Future.wait([
      ref
          .read(tradingAccountProvider.notifier)
          .getTradingAccount(accountId),

      ref
          .read(walletOverviewProvider.notifier)
          .refresh(accountId),
    ]);
  }
}
