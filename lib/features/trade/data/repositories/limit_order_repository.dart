import 'package:crypto_app/core/network/methods/get_method.dart';

import '../../../../core/network/methods/post_method.dart';
import '../../../../core/utils/constants/api_urls.dart';
import '../models/limit_order/limit_order_request.dart';
import '../models/limit_order/limit_order_response.dart';

class LimitOrderRepository {
  final PostMethod _postMethod = PostMethod();
  final GetMethod _getMethod = GetMethod();

  Future<LimitOrderResponse> placeLimitOrder({
    required LimitOrderRequest request,
    required String idempotencyKey,
  }) async {
    final response = await _postMethod.postRequest(
      endpoint: ApiUrls.limitOrder,
      data: request.toJson(),
      requireAuth: true,
      customHeaders: {
        'Idempotency-Key': idempotencyKey,
      },
    );

    return LimitOrderResponse.fromJson(response.data);
  }

  Future<Map<String, dynamic>> getIdempotencyStatus({
    required String idempotencyKey,
  }) async {
    final response = await _getMethod.getRequest(
      endpoint: '${ApiUrls.idempotencyStatus}/$idempotencyKey',
      requireAuth: true,
    );

    return Map<String, dynamic>.from(response.data);
  }
}