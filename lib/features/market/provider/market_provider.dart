import 'package:crypto_app/core/utils/helpers/logger_helper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/providers/app_provider.dart';
import '../data/models/market_response_model.dart';
import '../data/repositories/market_repository.dart';
import '../enum/market_type.dart';

final marketRepositoryProvider = Provider<MarketRepository>((ref) {
        final localStorage = ref.read(localStorageProvider);
        return MarketRepository(localStorage);
      });

final marketProvider =
AsyncNotifierProvider<MarketNotifier, MarketResponseModel>(
  MarketNotifier.new,
);

final favoriteCoinsProvider =
FutureProvider.autoDispose<MarketResponseModel>((ref) async {
  final repository = ref.read(marketRepositoryProvider);

  final response = await repository.getFavoriteCoins();

  ref.read(favoriteSymbolsProvider.notifier)
      .setFavorites(response.coins);

  return response;
});

class MarketNotifier extends AsyncNotifier<MarketResponseModel> {
  late final MarketRepository _repository;

  MarketType _currentType = MarketType.all;
  bool _isLoadingMore = false;

  @override
  Future<MarketResponseModel> build() async {
    _repository = ref.read(marketRepositoryProvider);
    _currentType = MarketType.all;
    // return _repository.getAllCoins();
    return _fetchAndSync(() => _repository.getAllCoins());
  }

  Future<MarketResponseModel> _fetchAndSync(
      Future<MarketResponseModel> Function() request,
      ) async {
    final response = await request();

    ref.read(favoriteSymbolsProvider.notifier)
        .syncCoinStatuses(response.coins);

    return response;
  }

  Future<void> loadAll() async {
    _currentType = MarketType.all;
    state = const AsyncLoading();

    state = await AsyncValue.guard(
          () =>_fetchAndSync(()=>  _repository.getAllCoins(),
          ));
  }

  Future<void> loadGainers() async {
    LogHelper.log("Load gainers");
    _currentType = MarketType.gainers;

    state = const AsyncLoading();

    state = await AsyncValue.guard(
          () => _fetchAndSync(() => _repository.getGainersCoins(),
          ));
  }

  Future<void> loadLosers() async {
    _currentType = MarketType.losers;

    state = const AsyncLoading();

    state = await AsyncValue.guard(
          () =>_fetchAndSync(()=>  _repository.getLosersCoins(),
          ));
  }

  Future<void> loadNewCoins() async {
    _currentType = MarketType.newCoins;

    state = const AsyncLoading();

    state = await AsyncValue.guard(
          () => _fetchAndSync(() =>  _repository.getNewCoins(),
          ));
  }

  Future<void> refresh() async {
    switch (_currentType) {
      case MarketType.all:
        return loadAll();

      case MarketType.gainers:
        return loadGainers();

      case MarketType.losers:
        return loadLosers();

      case MarketType.newCoins:
        return loadNewCoins();
    // case MarketType.trending:
    //   return;
    }
  }

  Future<void> loadMore() async {
    if (_currentType != MarketType.all) return;
    if (_isLoadingMore) return;

    final current = state.value;

    if (current == null) return;
    if (!current.hasMore) return;

    _isLoadingMore = true;

    try {
      final response = await _fetchAndSync(() => _repository.getAllCoins(
        page: current.currentPage + 1,
      ));

      state = AsyncData(
        current.copyWith(
          coins: [
            ...current.coins,
            ...response.coins,
          ],
          currentPage: response.currentPage,
          hasMore: response.hasMore,
        ),
      );
    } finally {
      _isLoadingMore = false;
    }
  }
}

final favoriteSymbolsProvider =
NotifierProvider<FavoriteSymbolsNotifier, Set<String>>(
  FavoriteSymbolsNotifier.new,
);

class FavoriteSymbolsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  void updateFavorite(String symbol, bool isFavorite) {
    final updated = {...state};
    final key = symbol.toUpperCase();

    if (isFavorite) {
      updated.add(key);
    } else {
      updated.remove(key);
    }

    state = updated;
  }

  // Server se mili coin list ke favorite statuses synchronize karega.
  void syncCoinStatuses(Iterable<dynamic> coins) {
    final updated = {...state};

    for (final coin in coins) {
      final symbol = coin.symbol.toString().toUpperCase();

      if (coin.isFavorite == true) {
        updated.add(symbol);
      } else {
        updated.remove(symbol);
      }
    }

    state = updated;
  }

  // Favorites API se complete list milne par use karega.
  void setFavorites(Iterable<dynamic> coins) {
    state = coins
        .map((coin) => coin.symbol.toString().toUpperCase())
        .toSet();
  }
}