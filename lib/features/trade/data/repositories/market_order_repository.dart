
import '../../../../core/network/methods/get_method.dart';
import '../../../../core/network/methods/post_method.dart';
import '../../../../core/utils/constants/api_urls.dart';
import '../models/market_execuation/market_order_request.dart';
import '../models/market_execuation/market_order_response.dart';

class MarketOrderRepository {
  final PostMethod _postMethod = PostMethod();
  final GetMethod _getMethod = GetMethod();


  Future<MarketOrderResponse> placeMarketOrder({
    required MarketOrderRequest request,
    required String idempotencyKey,
  }) async {
    final response = await _postMethod.postRequest(
      endpoint: ApiUrls.marketOrder,
      data: request.toJson(),
      requireAuth: true,
      customHeaders: {
        'Idempotency-Key': idempotencyKey,
      },
    );

    return MarketOrderResponse.fromJson(response.data);
  }


  Future<dynamic> getIdempotencyStatus({
    required String idempotencyKey,
  }) async {
    final response = await _getMethod.getRequest(
      endpoint: '${ApiUrls.idempotencyStatus}/$idempotencyKey',
      requireAuth: true,
    );

    return response.data;
  }
}
