import 'package:crypto_app/features/trade/data/providers/trade_provider.dart';
import 'package:crypto_app/features/trade/data/providers/trading_account_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/idempotency/idempotency_provider.dart';
import '../../../../core/utils/idempotency/idempotency_service.dart';
import '../../../../shared/providers/app_provider.dart';
import '../../../../shared/providers/balance_refersh_provider.dart';
import '../models/limit_order/limit_order_request.dart';
import '../models/limit_order/limit_order_response.dart';
import '../repositories/limit_order_repository.dart';
import 'limit_open_order_provider.dart';
import 'order_calculation_provider.dart';

final limitOrderProvider =
NotifierProvider<LimitOrderNotifier, LimitOrderState>(
  LimitOrderNotifier.new,
);

class LimitOrderState {
  final bool isLoading;
  final LimitOrderResponse? response;
  final String? error;

  const LimitOrderState({
    this.isLoading = false,
    this.response,
    this.error,
  });

  LimitOrderState copyWith({
    bool? isLoading,
    LimitOrderResponse? response,
    String? error,
    bool clearResponse = false,
    bool clearError = false,
  }) {
    return LimitOrderState(
      isLoading: isLoading ?? this.isLoading,
      response: clearResponse
          ? null
          : response ?? this.response,
      error: clearError
          ? null
          : error ?? this.error,
    );
  }
}

class LimitOrderNotifier extends Notifier<LimitOrderState> {
  late final LimitOrderRepository _repository;

  @override
  LimitOrderState build() {
    _repository = LimitOrderRepository();

    return const LimitOrderState();
  }

  Future<void> placeBuyOrder(
      String symbol,
      double price, {
        double? takeProfit,
        double? stopLoss,
      }) async {
    await _placeOrder(
      'BUY',
      symbol,
      price,
      takeProfit: takeProfit,
      stopLoss: stopLoss,
    );
  }

  Future<Map<String, dynamic>> _checkIdempotencyStatus(
      String idempotencyKey,
      ) async {
    final result = await _repository.getIdempotencyStatus(
      idempotencyKey: idempotencyKey,
    );

    if (result['success'] != true || result['status'] == null) {
      throw Exception(
        result['message']?.toString() ??
            'Unable to verify order status',
      );
    }

    return result;
  }

  Future<void> placeSellOrder(
      String symbol,
      double price, {
        double? takeProfit,
        double? stopLoss,
      }) async {
    await _placeOrder(
      'SELL',
      symbol,
      price,
      takeProfit: takeProfit,
      stopLoss: stopLoss,
    );
  }

  LimitOrderRequest _requestFromPayload(Map<String, dynamic> payload) {
    return LimitOrderRequest(
      accountId: payload['accountId'] as String,
      symbol: payload['symbol'] as String,
      side: payload['side'] as String,
      quantity: (payload['quantity'] as num).toDouble(),
      price: (payload['price'] as num).toDouble(),
      leverage: (payload['leverage'] as num).toInt(),
      marginMode: payload['marginMode'] as String,
      takeProfit: (payload['takeProfit'] as num?)?.toDouble(),
      stopLoss: (payload['stopLoss'] as num?)?.toDouble(),
      positionSide: payload['positionSide'] as String?,
      reduceOnly: payload['reduceOnly'] as bool? ?? false,
    );
  }

  Future<void> _placeOrder(
      String side,
      String symbol,
      double price, {
        double? takeProfit,
        double? stopLoss,
      }) async {
    if (state.isLoading) return;

    final tradingUid = ref.read(localStorageProvider).getTradingUid();

    if (tradingUid == null || tradingUid.isEmpty) {
      state = state.copyWith(
        error: 'Please login to place an order',
        clearResponse: true,
      );
      return;
    }

    final idempotencyService = ref.read(idempotencyServiceProvider);

    PendingOrderRecord? pending;
    late final LimitOrderRequest request;

    try {
      pending = idempotencyService.getPendingOrder(
        accountId: tradingUid,
        orderType: 'LIMIT',
      );

      if (pending != null) {
        if (pending.payload['symbol'] != symbol ||
            pending.payload['side'] != side) {
          state = state.copyWith(
            error: 'A previous limit order is still pending. '
                'Resolve that order before submitting another order.',
            clearResponse: true,
          );
          return;
        }

        request = _requestFromPayload(pending.payload);
      } else {
        final calculation = ref.read(orderCalculationProvider);

        if (price <= 0) {
          state = state.copyWith(
            error: 'Please enter limit price',
            clearResponse: true,
          );
          return;
        }

        if (calculation.amount <= 0) {
          state = state.copyWith(
            error: 'Please enter amount',
            clearResponse: true,
          );
          return;
        }

        if (calculation.leverage <= 0) {
          state = state.copyWith(
            error: 'Invalid leverage',
            clearResponse: true,
          );
          return;
        }

        final quantity = calculation.priceType == 'BTC'
            ? calculation.amount
            : calculation.amount / price;

        if (quantity <= 0) {
          state = state.copyWith(
            error: 'Invalid quantity',
            clearResponse: true,
          );
          return;
        }

        final tradeState = ref.read(tradeHomeProvider);

        final positionSide = tradeState.positionMode == 'HEDGE'
            ? (side == 'BUY' ? 'LONG' : 'SHORT')
            : null;

        request = LimitOrderRequest(
          accountId: tradingUid,
          positionSide: positionSide,
          symbol: symbol,
          side: side,
          quantity: quantity,
          price: price,
          leverage: calculation.leverage,
          marginMode: tradeState.isIsolated ? 'ISOLATED' : 'CROSS',
          takeProfit: takeProfit,
          stopLoss: stopLoss,
          reduceOnly: tradeState.reduceOnly,
        );
      }

      state = state.copyWith(
        isLoading: true,
        clearError: true,
        clearResponse: true,
      );

      final record = pending ??
          await idempotencyService.getOrCreatePendingOrder(
            accountId: tradingUid,
            orderType: 'LIMIT',
            payload: request.toJson(),
          );

      final response = await _repository.placeLimitOrder(
        request: request,
        idempotencyKey: record.idempotencyKey,
      );

      if (!response.success) {
        state = state.copyWith(
          isLoading: false,
          error: 'Limit order placement failed',
          clearResponse: true,
        );
        return;
      }

      await idempotencyService.completePendingOrder(
        accountId: tradingUid,
        orderType: 'LIMIT',
      );

      await ref
          .read(balanceRefreshProvider.notifier)
          .refresh(tradingUid);

      state = state.copyWith(
        isLoading: false,
        response: response,
      );

      ref.read(orderCalculationProvider.notifier).clearAmount();

      await ref
          .read(limitOpenOrderProvider.notifier)
          .getOpenLimitOrders(request.accountId);
    } catch (e) {
      if (e is LimitOrderApiException &&
          e.statusCode == 400) {
        final failedPending = idempotencyService.getPendingOrder(
          accountId: tradingUid,
          orderType: 'LIMIT',
        );

        if (failedPending != null) {
          try {
            final statusData = await _checkIdempotencyStatus(
              failedPending.idempotencyKey,
            );

            final backendStatus = statusData['status']
                .toString()
                .toUpperCase();

            if (backendStatus == 'FAILED' ||
                backendStatus == 'NOT_FOUND') {
              await idempotencyService.completePendingOrder(
                accountId: tradingUid,
                orderType: 'LIMIT',
              );
            }
          } catch (statusError) {
            // Status verify nahi hua, pending preserve rakho.
          }
        }
      }

      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }
}