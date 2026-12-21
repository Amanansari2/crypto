import 'dart:async';

import 'package:crypto_app/core/network/websocket/trading_backend_socket_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../shared/providers/balance_refersh_provider.dart';
import '../../models/position/position_model.dart';
import '../../repositories/position/position_repository.dart';

final positionProvider =
NotifierProvider<PositionNotifier, PositionState>(
  PositionNotifier.new,
);

class PositionState {
  final bool isLoading;
  final List<PositionModel> positions;
  final String? error;

  const PositionState({
    this.isLoading = false,
    this.positions = const [],
    this.error,
  });

  PositionState copyWith({
    bool? isLoading,
    List<PositionModel>? positions,
    String? error,
    bool clearPositions = false,
    bool clearError = false,
  }) {
    return PositionState(
      isLoading: isLoading ?? this.isLoading,
      positions: clearPositions ? [] : positions ?? this.positions,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class PositionNotifier extends Notifier<PositionState> {
  late final PositionRepository _repository;
  String? _listeningAccountId;

  final TradingBackendSocketService _socket = TradingBackendSocketService();


  StreamSubscription<Map<String, dynamic>>? _positionClosedSubscription;
  StreamSubscription<Map<String, dynamic>>? _limitOrderFilledSubscription;
  StreamSubscription<Map<String, dynamic>>? _additionalProtectionCompletedSubscription;
  StreamSubscription<Map<String, dynamic>>? _mainTpSlCompletedSubscription;

  @override
  PositionState build() {
    _repository = PositionRepository();

    ref.onDispose(() {
      _positionClosedSubscription?.cancel();
      _positionClosedSubscription = null;
      _limitOrderFilledSubscription?.cancel();
      _limitOrderFilledSubscription = null;
      _listeningAccountId = null;
      _additionalProtectionCompletedSubscription?.cancel();
      _additionalProtectionCompletedSubscription = null;
      _mainTpSlCompletedSubscription?.cancel();
      _mainTpSlCompletedSubscription = null;
    });

    return const PositionState();
  }

  Future<void> getOpenPositions(
      String accountId,
      ) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearPositions: true,
    );

    try {
      final positions =
      await _repository.getOpenPositions(accountId);

      state = state.copyWith(
        isLoading: false,
        positions: positions,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void listenAdditionalProtectionCompleted(String accountId) {
    final normalizedAccountId = accountId.trim();

    if (normalizedAccountId.isEmpty) return;

    if (_additionalProtectionCompletedSubscription != null) {
      return;
    }

    _additionalProtectionCompletedSubscription = _socket.messages
        .where(
          (message) =>
      message['type'] == 'ADDITIONAL_PROTECTION_COMPLETED' &&
          message['accountId']?.toString() == normalizedAccountId,
    )
        .listen((message) async {
    await  getOpenPositions(normalizedAccountId);

      await ref
          .read(balanceRefreshProvider.notifier)
          .refresh(normalizedAccountId);
    });
  }

  void listenMainTpSlCompleted(String accountId) {
    final normalizedAccountId = accountId.trim();

    if (normalizedAccountId.isEmpty) return;

    if (_mainTpSlCompletedSubscription != null) return;

    _mainTpSlCompletedSubscription = _socket.messages
        .where(
          (message) =>
      message['type'] == 'MAIN_TPSL_COMPLETED' &&
          message['accountId']?.toString() == normalizedAccountId,
    )
        .listen((message)async  {
      await getOpenPositions(normalizedAccountId);

      await ref
          .read(balanceRefreshProvider.notifier)
          .refresh(normalizedAccountId);

    });
  }


  String? _limitOrderListeningAccountId;

  void listenLimitOrderFilled(String accountId) {
    final normalizedAccountId = accountId.trim();

    if (normalizedAccountId.isEmpty) return;

    if (_limitOrderListeningAccountId == normalizedAccountId &&
        _limitOrderFilledSubscription != null) {
      return;
    }

    _limitOrderFilledSubscription?.cancel();

    _limitOrderListeningAccountId = normalizedAccountId;

    _limitOrderFilledSubscription = _socket.messages
        .where(
          (message) =>
      message['type'] == 'LIMIT_ORDER_FILLED' &&
          message['accountId']?.toString() == normalizedAccountId,
    )
        .listen((message) {
      getOpenPositions(normalizedAccountId);
    });
  }


  void listenPositionClosed(String accountId) {
    final normalizedAccountId = accountId.trim();

    // Already listening for this account.
    if (_listeningAccountId == normalizedAccountId &&
        _positionClosedSubscription != null) {
      return;
    }

    _positionClosedSubscription?.cancel();

    _listeningAccountId = normalizedAccountId;

    _positionClosedSubscription = _socket.messages
        .where(
          (message) =>
      message['type'] == 'POSITION_CLOSED' &&
          message['accountId']?.toString() ==
              normalizedAccountId,
    )
        .listen((message) async {
      await getOpenPositions(normalizedAccountId);

      await ref
          .read(balanceRefreshProvider.notifier)
          .refresh(normalizedAccountId);
    });
  }


  void clear() {
    state = const PositionState();
  }
}