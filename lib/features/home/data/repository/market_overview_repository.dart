
import '../../../../core/network/methods/get_method.dart';
import '../../../../core/utils/constants/api_urls.dart';
import '../model/feer_greed_model.dart';
import '../model/global_market_model.dart';
import '../model/market_cap_history_model.dart';


class MarketOverviewRepository {
  final GetMethod _get = GetMethod();

  Future<GlobalMarketModel> getGlobalMarketOverview() async {
    final response = await _get.getRequest(
      endpoint: ApiUrls.globalMarketOverview,
      requireAuth: false,
    );

    final data = response.data['data'] as Map<String, dynamic>;

    return GlobalMarketModel.fromJson(data);
  }

  Future<FearGreedModel> getFearGreedIndex() async {
    final response = await _get.getRequest(
      endpoint: ApiUrls.fearGreedIndex,
      requireAuth: false,
    );

    final data = response.data['data'] as Map<String, dynamic>;

    return FearGreedModel.fromJson(data);
  }

  Future<List<MarketCapHistoryModel>> getMarketCapHistory() async {
    final response = await _get.getRequest(
      endpoint: ApiUrls.marketCapHistory,
      requireAuth: false,
    );

    final List<dynamic> data = response.data['data'];

    return data
        .map(
          (item) => MarketCapHistoryModel.fromJson(
        item as Map<String, dynamic>,
      ),
    )
        .toList();
  }
}
