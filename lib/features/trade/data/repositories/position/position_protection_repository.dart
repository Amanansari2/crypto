
import '../../../../../core/network/methods/post_method.dart';
import '../../../../../core/network/methods/put_method.dart';
import '../../../../../core/network/methods/delete_method.dart';
import '../../../../../core/utils/constants/api_urls.dart';

class PositionProtectionRepository {
  final PostMethod _postMethod = PostMethod();
  final PutMethod _putMethod = PutMethod();
  final DeleteMethod _deleteMethod = DeleteMethod();

  Map<String, dynamic> _parseResponse(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data;
    }

    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception('Invalid server response');
  }

  Map<String, dynamic> _buildPayload({
    required double quantity,
    double? takeProfit,
    double? stopLoss,
    String? takeProfitOrderType,
    double? takeProfitLimitPrice,
    String? stopLossOrderType,
    double? stopLossLimitPrice,
    String? takeProfitTriggerSource,
    String? stopLossTriggerSource,
  }) {
    return {
      'quantity': quantity,
      'takeProfit': takeProfit,
      'stopLoss': stopLoss,
      'takeProfitOrderType': takeProfitOrderType,
      'takeProfitLimitPrice': takeProfitLimitPrice,
      'stopLossOrderType': stopLossOrderType,
      'stopLossLimitPrice': stopLossLimitPrice,
      'takeProfitTriggerSource': takeProfitTriggerSource,
      'stopLossTriggerSource': stopLossTriggerSource,
    };
  }

  Future<Map<String, dynamic>> createProtection({
    required int positionId,
    required double quantity,
    double? takeProfit,
    double? stopLoss,
    String? takeProfitOrderType,
    double? takeProfitLimitPrice,
    String? stopLossOrderType,
    double? stopLossLimitPrice,
    String? takeProfitTriggerSource,
    String? stopLossTriggerSource,
  }) async {
    final response = await _postMethod.postRequest(
      endpoint: '${ApiUrls.tradingPositions}/$positionId/protections',
      data: _buildPayload(
        quantity: quantity,
        takeProfit: takeProfit,
        stopLoss: stopLoss,
        takeProfitOrderType: takeProfitOrderType,
        takeProfitLimitPrice: takeProfitLimitPrice,
        stopLossOrderType: stopLossOrderType,
        stopLossLimitPrice: stopLossLimitPrice,
        takeProfitTriggerSource: takeProfitTriggerSource,
        stopLossTriggerSource: stopLossTriggerSource,
      ),
      requireAuth: true,
    );

    return _parseResponse(response.data);
  }

  Future<Map<String, dynamic>> modifyProtection({
    required int positionId,
    required int protectionId,
    required double quantity,
    double? takeProfit,
    double? stopLoss,
    String? takeProfitOrderType,
    double? takeProfitLimitPrice,
    String? stopLossOrderType,
    double? stopLossLimitPrice,
    String? takeProfitTriggerSource,
    String? stopLossTriggerSource,
  }) async {
    final response = await _putMethod.putRequest(
      endpoint:
      '${ApiUrls.tradingPositions}/$positionId/protections/$protectionId',
      data: _buildPayload(
        quantity: quantity,
        takeProfit: takeProfit,
        stopLoss: stopLoss,
        takeProfitOrderType: takeProfitOrderType,
        takeProfitLimitPrice: takeProfitLimitPrice,
        stopLossOrderType: stopLossOrderType,
        stopLossLimitPrice: stopLossLimitPrice,
        takeProfitTriggerSource: takeProfitTriggerSource,
        stopLossTriggerSource: stopLossTriggerSource,
      ),
      requireAuth: true,
    );

    return _parseResponse(response.data);
  }

  Future<Map<String, dynamic>> cancelProtection({
    required int positionId,
    required int protectionId,
  }) async {
    final response = await _deleteMethod.deleteRequest(
      endpoint:
      '${ApiUrls.tradingPositions}/$positionId/protections/$protectionId',
      requireAuth: true,
    );

    return _parseResponse(response.data);
  }
}
