
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/app_provider.dart';
import 'idempotency_service.dart';

final idempotencyServiceProvider = Provider<IdempotencyService>((ref) {
  final localStorage = ref.watch(localStorageProvider);

  return IdempotencyService(localStorage);
});
