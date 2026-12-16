import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/leverage_limit_model.dart';
import '../repositories/leverage_repository.dart';

final leverageRepositoryProvider = Provider<LeverageRepository>((ref) {
  return LeverageRepository();
});

final leverageLimitProvider =
FutureProvider.family<LeverageLimitModel, String>((ref, symbol) async {
  final repository = ref.watch(leverageRepositoryProvider);

  return repository.getLeverageLimit(symbol);
});