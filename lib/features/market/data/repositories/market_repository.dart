import '../../../../core/network/methods/get_method.dart';
import '../../../../core/network/methods/post_method.dart';
import '../../../../core/utils/constants/api_urls.dart';
import '../models/market_response_model.dart';

class MarketRepository {
  final GetMethod _get = GetMethod();
  final PostMethod _post = PostMethod();


  MarketRepository();

  Future<MarketResponseModel> _fetch(
    String endpoint, {
    Map<String, dynamic>? query,
  }) async {
    final response = await _get.getRequest(
      endpoint: endpoint,
      queryParams: query,
      requireAuth: false,
    );

    return MarketResponseModel.fromJson(response.data);
  }

  Future<MarketResponseModel> getAllCoins({int page = 1, String search = ""}) =>
      _fetch(ApiUrls.allCoins, query: {
        'page': page,
      if(search.isNotEmpty) 'search' : search
      });

  Future<MarketResponseModel> getTrendingCoins() => _fetch(ApiUrls.trending);

  Future<MarketResponseModel> getGainersCoins() => _fetch(ApiUrls.gainers);

  Future<MarketResponseModel> getLosersCoins() => _fetch(ApiUrls.losers);

  Future<MarketResponseModel> getNewCoins() => _fetch(ApiUrls.newCoins);
  Future<MarketResponseModel> getFavoriteCoins()  async {
    final response = await _get.getRequest(
      endpoint: ApiUrls.favorites,
      requireAuth: true,
    );
    return MarketResponseModel.fromJson(response.data);
  }


  Future<bool> toggleFavorite(String symbol) async {

    final response = await _post.postRequest(
      endpoint: ApiUrls.toggleFavorite,
      data: {
        'symbol': symbol,
      },
      requireAuth: true,
    );

    final responseData = response.data as Map<String, dynamic>;
    final data = responseData['data'] as Map<String, dynamic>;

    return data['is_favorite'] as bool;
  }
}
