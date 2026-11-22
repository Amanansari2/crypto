
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/app_provider.dart';
import '../model/contact_us_model.dart';
import '../repository/contact_us_repository.dart';


final contactUsRepositoryProvider = Provider<ContactUsRepository>((ref) {
  return ContactUsRepository(
    ref.watch(localStorageProvider),
  );
});

final contactUsProvider =
AsyncNotifierProvider<ContactUsNotifier, ContactUsResponseModel?>(
  ContactUsNotifier.new,
);

class ContactUsNotifier extends AsyncNotifier<ContactUsResponseModel?> {
  @override
  Future<ContactUsResponseModel?> build() async {
    return null;
  }

  Future<ContactUsResponseModel> submitMessage(
      ContactUsRequestModel request,
      ) async {
    state = const AsyncLoading();

    try {
      final response = await ref
          .read(contactUsRepositoryProvider)
          .submitMessage(request);

      state = AsyncData(response);
      return response;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  void reset() {
    state = const AsyncData(null);
  }
}
