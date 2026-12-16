import '../../../../core/network/methods/get_method.dart';
import '../../../../core/utils/constants/api_urls.dart';
import '../models/leverage_limit_model.dart';

class LeverageRepository {
  final GetMethod _get = GetMethod();

  Future<LeverageLimitModel> getLeverageLimit(
      String symbol,
      ) async {
    final response = await _get.getRequest(
      endpoint: '${ApiUrls.leverage}/$symbol',
      requireAuth: false,
    );

    final data = response.data['data'] as Map<String, dynamic>;

    return LeverageLimitModel.fromJson(data);
  }
}