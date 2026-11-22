
import 'package:dio/dio.dart';

import '../../../../core/network/methods/post_method.dart';
import '../../../../core/utils/constants/api_urls.dart';
import '../../../../shared/services/local_storage_service.dart';
import '../model/contact_us_model.dart';


class ContactUsRepository {
  final PostMethod _postMethod = PostMethod();
  final LocalStorageService _localStorageService;

  ContactUsRepository(this._localStorageService);

  Future<ContactUsResponseModel> submitMessage(
      ContactUsRequestModel request,
      ) async {
    final token = _localStorageService.getToken();

    final response = await _postMethod.postRequest(
      endpoint: ApiUrls.contactUs,
      data: request.toJson(),
      requireAuth: false,
      customHeaders: token != null && token.trim().isNotEmpty
          ? {'Authorization': 'Bearer ${token.trim()}'}
          : null,
    );

    return ContactUsResponseModel.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }
}
