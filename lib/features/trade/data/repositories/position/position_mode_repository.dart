
import '../../../../../core/network/methods/get_method.dart';
import '../../../../../core/network/methods/put_method.dart';
import '../../../../../core/utils/constants/api_urls.dart';

class PositionModeRepository {
  final GetMethod _getMethod = GetMethod();
  final PutMethod _putMethod = PutMethod();

  Future<Map<String, dynamic>> checkEligibility({
    required String accountId,
  }) async {
    final response = await _getMethod.getRequest(
      endpoint:
      '${ApiUrls.tradingAccount}/$accountId/position-mode-eligibility',
      requireAuth: true,
    );

    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> updatePositionMode({
    required String accountId,
    required String positionMode,
  }) async {
    final response = await _putMethod.putRequest(
      endpoint:
      '${ApiUrls.tradingAccount}/$accountId/position-mode',
      data: {
        'positionMode': positionMode,
      },
      requireAuth: true,
    );

    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> getPositionMode({
    required String accountId,
  }) async {
    final response = await _getMethod.getRequest(
      endpoint: '${ApiUrls.tradingAccount}/$accountId/position-mode',
      requireAuth: true,
    );

    return Map<String, dynamic>.from(response.data as Map);
  }
}
