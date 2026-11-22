
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/feer_greed_model.dart';
import '../model/global_market_model.dart';
import '../model/market_cap_history_model.dart';
import '../repository/market_overview_repository.dart';

// Repository
final marketOverviewRepositoryProvider =
Provider<MarketOverviewRepository>((ref) {
  return MarketOverviewRepository();
});

// Global market data
final globalMarketOverviewProvider =
FutureProvider.autoDispose<GlobalMarketModel>((ref) async {
  final repository = ref.read(marketOverviewRepositoryProvider);

  return repository.getGlobalMarketOverview();
});

// Fear & Greed data
final fearGreedProvider =
FutureProvider.autoDispose<FearGreedModel>((ref) async {
  final repository = ref.read(marketOverviewRepositoryProvider);

  return repository.getFearGreedIndex();
});

// Market cap chart history
final marketCapHistoryProvider =
FutureProvider.autoDispose<List<MarketCapHistoryModel>>((ref) async {
  final repository = ref.read(marketOverviewRepositoryProvider);

  return repository.getMarketCapHistory();
});

// Automatic refresh controller
final marketOverviewRefreshProvider =
Provider.autoDispose<bool>((ref) {
  // Global market + history: every 3 minutes
  final marketTimer = Timer.periodic(
    const Duration(minutes: 3),
        (_) {
      ref.invalidate(globalMarketOverviewProvider);
      ref.invalidate(marketCapHistoryProvider);
    },
  );

  // Fear & Greed: every 1 hour
  final fearGreedTimer = Timer.periodic(
    const Duration(hours: 1),
        (_) {
      ref.invalidate(fearGreedProvider);
    },
  );

  // Cancel timers when provider is disposed
  ref.onDispose(() {
    marketTimer.cancel();
    fearGreedTimer.cancel();
  });

  return true;
});
