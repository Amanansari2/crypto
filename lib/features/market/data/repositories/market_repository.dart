import '../../../../core/network/methods/get_method.dart';
import '../../../../core/network/methods/post_method.dart';
import '../../../../core/utils/constants/api_urls.dart';
import '../../../../shared/services/local_storage_service.dart';
import '../models/market_response_model.dart';

class MarketRepository {
  final GetMethod _get = GetMethod();
  final PostMethod _post = PostMethod();
  final LocalStorageService _localStorageService;

  MarketRepository(this._localStorageService);

  Future<MarketResponseModel> _fetch(
    String endpoint, {
    Map<String, dynamic>? query,
  }) async {
    final token = _localStorageService.getToken();
    final response = await _get.getRequest(
      endpoint: endpoint,
      queryParams: query,
      requireAuth: false,
      customHeaders: token != null && token.trim().isNotEmpty
          ? {'Authorization': 'Bearer ${token.trim()}'}
          : null,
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
  Future<MarketResponseModel> getFavoriteCoins() => _fetch(ApiUrls.favorites);


  Future<bool> toggleFavorite(String symbol) async {
    final token = _localStorageService.getToken();

    if (token == null || token.trim().isEmpty) {
      throw Exception('Please login to manage favourites');
    }

    final response = await _post.postRequest(
      endpoint: ApiUrls.toggleFavorite,
      data: {
        'symbol': symbol,
      },
      requireAuth: false,
      customHeaders: {
        'Authorization': 'Bearer ${token.trim()}',
      },
    );

    final responseData = response.data as Map<String, dynamic>;
    final data = responseData['data'] as Map<String, dynamic>;

    return data['is_favorite'] as bool;
  }
}
