
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/position/position_protection_repository.dart';
import 'position_provider.dart';

final positionProtectionProvider =
NotifierProvider<PositionProtectionNotifier, PositionProtectionState>(
  PositionProtectionNotifier.new,
);

class PositionProtectionState {
  final bool isLoading;
  final Map<String, dynamic>? response;
  final String? error;

  const PositionProtectionState({
    this.isLoading = false,
    this.response,
    this.error,
  });

  PositionProtectionState copyWith({
    bool? isLoading,
    Map<String, dynamic>? response,
    String? error,
    bool clearResponse = false,
    bool clearError = false,
  }) {
    return PositionProtectionState(
      isLoading: isLoading ?? this.isLoading,
      response: clearResponse ? null : response ?? this.response,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class PositionProtectionNotifier
    extends Notifier<PositionProtectionState> {
  late final PositionProtectionRepository _repository;

  @override
  PositionProtectionState build() {
    _repository = PositionProtectionRepository();
    return const PositionProtectionState();
  }

  Future<void> _execute({
    required String accountId,
    required Future<Map<String, dynamic>> Function() action,
  }) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearResponse: true,
    );

    try {
      final response = await action();

      state = state.copyWith(
        isLoading: false,
        response: response,
      );

      // Refresh positions after successful API operation.
      await ref
          .read(positionProvider.notifier)
          .getOpenPositions(accountId);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> createProtection({
    required String accountId,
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
    await _execute(
      accountId: accountId,
      action: () => _repository.createProtection(
        positionId: positionId,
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
    );
  }

  Future<void> modifyProtection({
    required String accountId,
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
    await _execute(
      accountId: accountId,
      action: () => _repository.modifyProtection(
        positionId: positionId,
        protectionId: protectionId,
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
    );
  }

  Future<void> cancelProtection({
    required String accountId,
    required int positionId,
    required int protectionId,
  }) async {
    await _execute(
      accountId: accountId,
      action: () => _repository.cancelProtection(
        positionId: positionId,
        protectionId: protectionId,
      ),
    );
  }

  void clear() {
    state = const PositionProtectionState();
  }
}
