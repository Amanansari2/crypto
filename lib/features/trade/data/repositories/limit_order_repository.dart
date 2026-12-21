import 'package:crypto_app/core/network/methods/get_method.dart';
import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/constants/api_urls.dart';
import '../models/limit_order/limit_order_request.dart';
import '../models/limit_order/limit_order_response.dart';

class LimitOrderRepository {
  final GetMethod _getMethod = GetMethod();

  Future<LimitOrderResponse> placeLimitOrder({
    required LimitOrderRequest request,
    required String idempotencyKey,
  }) async {
    try {
      final response = await DioClient().dio.post(
        ApiUrls.limitOrder,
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

      return LimitOrderResponse.fromJson(response.data);
    } on DioException catch (e) {
      final responseData = e.response?.data;

      String message = e.message ?? 'Limit order failed';

      if (responseData is Map && responseData['message'] != null) {
        message = responseData['message'].toString();
      }

      throw LimitOrderApiException(
        statusCode: e.response?.statusCode,
        message: message,
      );
    }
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

class LimitOrderApiException implements Exception {
  final int? statusCode;
  final String message;

  const LimitOrderApiException({
    required this.statusCode,
    required this.message,
  });

  @override
  String toString() => message;
}