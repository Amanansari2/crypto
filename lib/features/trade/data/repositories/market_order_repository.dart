
import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/network/methods/get_method.dart';
import '../../../../core/utils/constants/api_urls.dart';
import '../models/market_execuation/market_order_request.dart';
import '../models/market_execuation/market_order_response.dart';

class MarketOrderRepository {
  final GetMethod _getMethod = GetMethod();


  Future<MarketOrderResponse> placeMarketOrder({
    required MarketOrderRequest request,
    required String idempotencyKey,
  }) async {
    try {
      final response = await DioClient().dio.post(
        ApiUrls.marketOrder,
        data: request.toJson(),
        options: Options(
          headers: {
            'Idempotency-Key': idempotencyKey,
          },
          extra: {
            'requireAuth': true,
          },
        ),
      );

      return MarketOrderResponse.fromJson(response.data);
    } on DioException catch (e) {
      final data = e.response?.data;

      final message = data is Map && data['message'] != null
          ? data['message'].toString()
          : e.message ?? 'Market order request failed';

      throw MarketOrderApiException(
        statusCode: e.response?.statusCode,
        message: message,
      );
    }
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

class MarketOrderApiException implements Exception {
  final int? statusCode;
  final String message;

  const MarketOrderApiException({
    required this.statusCode,
    required this.message,
  });

  @override
  String toString() => message;
}