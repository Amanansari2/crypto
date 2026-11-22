
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/app_provider.dart';
import '../model/quick_access_model.dart';

final quickAccessProvider =
NotifierProvider<QuickAccessNotifier, List<String>>(
  QuickAccessNotifier.new,
);

class QuickAccessNotifier extends Notifier<List<String>> {
  @override
  List<String> build() {
    final storage = ref.read(localStorageProvider);
    final savedIds = storage.getQuickAccess();

    if (savedIds.isEmpty) {
      return QuickAccessData.defaultSelectedIds;
    }

    final validIds = savedIds
        .where(
          (id) => QuickAccessData.allServices.any(
            (service) => service.id == id,
      ),
    )
        .toList();

    if (validIds.length < 3 || validIds.length > 7) {
      return QuickAccessData.defaultSelectedIds;
    }

    return validIds;
  }

  Future<void> saveSelection(List<String> selectedIds) async {
    final uniqueIds = selectedIds.toSet().toList();

    if (uniqueIds.length < 3 || uniqueIds.length > 7) {
      throw Exception('Select between 3 and 7 services.');
    }

    final validIds = uniqueIds
        .where(
          (id) => QuickAccessData.allServices.any(
            (service) => service.id == id,
      ),
    )
        .toList();

    if (validIds.length != uniqueIds.length) {
      throw Exception('Invalid service selected.');
    }

    await ref.read(localStorageProvider).saveQuickAccess(validIds);

    state = validIds;
  }
}
