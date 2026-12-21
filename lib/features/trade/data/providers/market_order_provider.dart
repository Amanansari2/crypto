
import 'package:crypto_app/core/utils/helpers/logger_helper.dart';
import 'package:crypto_app/features/trade/data/providers/position/position_provider.dart';
import 'package:crypto_app/features/trade/data/providers/trading_account_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/idempotency/idempotency_provider.dart';
import '../../../../core/utils/idempotency/idempotency_service.dart';
import '../../../../shared/providers/app_provider.dart';
import '../../../../shared/providers/balance_refersh_provider.dart';
import '../models/market_execuation/market_order_request.dart';
import '../models/market_execuation/market_order_response.dart';
import '../models/position/position_model.dart';
import '../repositories/market_order_repository.dart';
import 'home_ticker_provider.dart';
import 'order_calculation_provider.dart';
import 'trade_provider.dart';

final marketOrderProvider =
NotifierProvider<MarketOrderNotifier, MarketOrderState>(
  MarketOrderNotifier.new,
);

class MarketOrderState {
  final bool isLoading;
  final MarketOrderResponse? response;
  final String? error;

  const MarketOrderState({
    this.isLoading = false,
    this.response,
    this.error,
  });

  MarketOrderState copyWith({
    bool? isLoading,
    MarketOrderResponse? response,
    String? error,
    bool clearResponse = false,
    bool clearError = false,
  }) {
    return MarketOrderState(
      isLoading: isLoading ?? this.isLoading,
      response: clearResponse ? null : response ?? this.response,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class MarketOrderNotifier extends Notifier<MarketOrderState> {
  late final MarketOrderRepository _repository;

  @override
  MarketOrderState build() {
    _repository = MarketOrderRepository();
    return const MarketOrderState();
  }

  Future<void> placeBuyOrder(
      String symbol, {
        double? takeProfit,
        double? stopLoss,
      }) async {
    await _placeOrder(
      'BUY',
      symbol,
      takeProfit: takeProfit,
      stopLoss: stopLoss,
    );
  }

  Future<void> placeSellOrder(
      String symbol, {
        double? takeProfit,
        double? stopLoss,
      }) async {
    await _placeOrder(
      'SELL',
      symbol,
      takeProfit: takeProfit,
      stopLoss: stopLoss,
    );
  }

  double? _parseOptionalDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  Future<Map<String, dynamic>> _checkIdempotencyStatus(
      String idempotencyKey,
      ) async {
    final result = await _repository.getIdempotencyStatus(
      idempotencyKey: idempotencyKey,
    );

    if (result is! Map) {
      throw Exception('Invalid idempotency status response');
    }

    final data = Map<String, dynamic>.from(result);

    if (data['success'] != true || data['status'] == null) {
      throw Exception(
        data['message']?.toString() ?? 'Unable to verify order status',
      );
    }

    return data;
  }

  Future<void> _placeOrder(
      String side,
      String symbol, {
        double? takeProfit,
        double? stopLoss,
      }) async {
    if (state.isLoading) return;

    final localStorage = ref.read(localStorageProvider);
    final token = localStorage.getToken();
    final tradingUid = localStorage.getTradingUid();

    if (token == null ||
        token.isEmpty ||
        tradingUid == null ||
        tradingUid.isEmpty) {
      state = state.copyWith(
        error: 'Please login to place an order',
        clearResponse: true,
      );
      return;
    }

    final tradeState = ref.read(tradeHomeProvider);

    if (!tradeState.isPositionModeLoaded) {
      state = state.copyWith(
        error: 'Position mode is not loaded. Please wait and try again.',
        clearResponse: true,
      );
      return;
    }

    final idempotencyService = ref.read(idempotencyServiceProvider);

    MarketOrderRequest request;
    PendingOrderRecord? pending;

    try {
      // Recover an existing pending order before reading current form values.
      pending = idempotencyService.getPendingOrder(
        accountId: tradingUid,
        orderType: 'MARKET',
      );

      if (pending != null) {
        // Never replace or modify an unresolved order.
        if (pending.payload['symbol'] != symbol ||
            pending.payload['side'] != side) {
          state = state.copyWith(
            error: 'A previous market order is still pending. '
                'Resolve that order before submitting another order.',
            clearResponse: true,
          );
          return;
        }



        // Rebuild the exact original request.
        request = _requestFromPayload(
          accountId: tradingUid,
          payload: pending.payload,
        );
      } else {
        final calculation = ref.read(orderCalculationProvider);
        final tradeState = ref.read(tradeHomeProvider);

        final tickerAsync = ref.read(homeTickerProvider(symbol));

        if (!tickerAsync.hasValue) {
          state = state.copyWith(
            error: 'Market data is not available',
            clearResponse: true,
          );
          return;
        }

        final ticker = tickerAsync.requireValue;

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

        final executionPrice =
        side == 'BUY' ? ticker.ask : ticker.bid;

        if (executionPrice <= 0) {
          state = state.copyWith(
            error: 'Invalid market price',
            clearResponse: true,
          );
          return;
        }

        // TP validation
        if (takeProfit != null) {
          if (takeProfit <= 0) {
            state = state.copyWith(
              error: 'Take Profit must be greater than zero',
              clearResponse: true,
            );
            return;
          }

          if (side == 'BUY' && takeProfit <= executionPrice) {
            state = state.copyWith(
              error: 'Take Profit must be above market price',
              clearResponse: true,
            );
            return;
          }

          if (side == 'SELL' && takeProfit >= executionPrice) {
            state = state.copyWith(
              error: 'Take Profit must be below market price',
              clearResponse: true,
            );
            return;
          }
        }

// SL validation
        if (stopLoss != null) {
          if (stopLoss <= 0) {
            state = state.copyWith(
              error: 'Stop Loss must be greater than zero',
              clearResponse: true,
            );
            return;
          }

          if (side == 'BUY' && stopLoss >= executionPrice) {
            state = state.copyWith(
              error: 'Stop Loss must be below market price',
              clearResponse: true,
            );
            return;
          }

          if (side == 'SELL' && stopLoss <= executionPrice) {
            state = state.copyWith(
              error: 'Stop Loss must be above market price',
              clearResponse: true,
            );
            return;
          }
        }

        final quantity = calculation.priceType == 'BTC'
            ? calculation.amount
            : calculation.amount / executionPrice;
        final positionSide = tradeState.positionMode == 'HEDGE'
            ? (side == 'BUY' ? 'LONG' : 'SHORT')
            : null;
        request = MarketOrderRequest(
          accountId: tradingUid,
          symbol: symbol,
          side: side,
          quantity: quantity,
          leverage: calculation.leverage,
          marginMode: tradeState.isIsolated ? 'ISOLATED' : 'CROSS',
          reduceOnly: false,
          positionSide: positionSide,
          reversePosition: false,
          takeProfit: takeProfit,
          stopLoss: stopLoss,
        );
      }


      state = state.copyWith(
        isLoading: true,
        clearError: true,
        clearResponse: true,
      );

      // Existing pending order keeps its original key.
      // A new order gets a newly generated and persisted key.
      final record = pending ??
          await idempotencyService.getOrCreatePendingOrder(
            accountId: tradingUid,
            orderType: 'MARKET',
            payload: request.toJson(),
          );

      var response = await _repository.placeMarketOrder(
        request: request,
        idempotencyKey: record.idempotencyKey,
      );

      if (!response.success) {
        final statusData = await _checkIdempotencyStatus(
          record.idempotencyKey,
        );

        final backendStatus = statusData['status']
            .toString()
            .toUpperCase();

        switch (backendStatus) {
          case 'COMPLETED':
            final savedResponse = statusData['response'];

            if (savedResponse is! Map) {
              throw Exception(
                'Order completed, but saved response is unavailable.',
              );
            }

            response = MarketOrderResponse.fromJson(
              Map<String, dynamic>.from(savedResponse),
            );

            if (!response.success) {
              throw Exception('Invalid completed order response.');
            }
            break;

          case 'FAILED':
            await idempotencyService.completePendingOrder(
              accountId: tradingUid,
              orderType: 'MARKET',
            );

            state = state.copyWith(
              isLoading: false,
              error: statusData['message']?.toString() ??
                  'Order execution failed.',
              clearResponse: true,
            );
            return;

          case 'PENDING':
            state = state.copyWith(
              isLoading: false,
              error: 'Order is still processing. Please wait.',
              clearResponse: true,
            );
            return;

          case 'NOT_FOUND':
            state = state.copyWith(
              isLoading: false,
              error: 'Order status not found. Retry using the same pending order.',
              clearResponse: true,
            );
            return;

          default:
            throw Exception('Unknown order status: $backendStatus');
        }
      }

      // Backend confirmed execution. Clear only this completed pending order.
      await idempotencyService.completePendingOrder(
        accountId: tradingUid,
        orderType: 'MARKET',
      );

      await ref
          .read(balanceRefreshProvider.notifier)
          .refresh(tradingUid);

      state = state.copyWith(
        isLoading: false,
        response: response,
      );

      ref.read(orderCalculationProvider.notifier).clearAmount();

      // Position refresh failure must not mark an executed order as failed.
      try {
        await ref
            .read(positionProvider.notifier)
            .getOpenPositions(tradingUid);
      } catch (_) {
        state = state.copyWith(
          error: 'Order placed successfully, but positions could not be refreshed.',
        );
      }
    } catch (e) {
      if(e is MarketOrderApiException &&
          e.statusCode == 400){
        final failedPending = idempotencyService.getPendingOrder(
            accountId: tradingUid,
            orderType: 'MARKET'
        );
        if(failedPending != null){
          try{
            final statusData = await _checkIdempotencyStatus(
                failedPending.idempotencyKey
            );

            final backendStatus = statusData['status']
                .toString().toUpperCase();

            if(backendStatus == 'FAILED' ||
              backendStatus == 'NOT_FOUND'){
              await idempotencyService.completePendingOrder(
                  accountId: tradingUid,
                  orderType: 'MARKET'
              );
            }
          }catch(statusError){
            // Status could not be verified.
            // Preserve pending order for safe retry.
          }
        }
      }
      // Keep the persisted pending order and UUID for a safe retry.
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }


  Future<void> reversePosition(PositionModel position) async {
    if (state.isLoading) return;

    final localStorage = ref.read(localStorageProvider);
    final token = localStorage.getToken();

    if (token == null || token.isEmpty) {
      state = state.copyWith(
        error: 'Please login to reverse position',
        clearResponse: true,
      );
      return;
    }

    final tradeState = ref.read(tradeHomeProvider);

    if (!tradeState.isPositionModeLoaded) {
      state = state.copyWith(
        error: 'Position mode is not synchronized. Please wait and try again.',
        clearResponse: true,
      );
      return;
    }

    final accountId = position.accountId;
    final positionSide = position.side.toUpperCase();

    if (positionSide != 'LONG' && positionSide != 'SHORT') {
      state = state.copyWith(
        error: 'Invalid position side',
        clearResponse: true,
      );
      return;
    }

    // Explicit reverse is supported only in HEDGE mode.

    if (!['HEDGE', 'ONE_WAY'].contains(tradeState.positionMode)) {
      state = state.copyWith(
        error: 'Invalid position mode',
        clearResponse: true,
      );
      return;
    }

    final requestPositionSide =
    tradeState.positionMode == 'HEDGE' ? positionSide : null;

    if (position.quantity <= 0 || position.leverage <= 0) {
      state = state.copyWith(
        error: 'Invalid position quantity or leverage',
        clearResponse: true,
      );
      return;
    }

    final idempotencyService = ref.read(idempotencyServiceProvider);

    final side = positionSide == 'LONG' ? 'SELL' : 'BUY';

    MarketOrderRequest request;
    PendingOrderRecord? pending;

    try {
      // Recover an unresolved reverse request first.
      pending = idempotencyService.getPendingOrder(
        accountId: accountId,
        orderType: 'MARKET_REVERSE',
      );

      if (pending != null) {
        final payload = pending.payload;

        final isSameRequest =
            payload['symbol'] == position.symbol &&
                payload['side'] == side &&
                payload['positionSide'] == requestPositionSide &&
                payload['tradeId'] == position.tradeId &&
                (payload['quantity'] as num?)?.toDouble() == position.quantity &&
                (payload['leverage'] as num?)?.toInt() == position.leverage.toInt() &&
                payload['marginMode'] == position.marginMode;

        if (!isSameRequest) {
          state = state.copyWith(
            error: 'A previous reverse order is still pending. '
                'Resolve that order before reversing another position.',
            clearResponse: true,
          );
          return;
        }

        // Retry the exact original request with its original UUID.
        request = _requestFromPayload(
          accountId: accountId,
          payload: payload,
        );
      } else {
        request = MarketOrderRequest(
          accountId: accountId,
          symbol: position.symbol,
          side: side,
          quantity: position.quantity,
          leverage: position.leverage.toInt(),
          marginMode: position.marginMode,
          reduceOnly: false,
          positionSide: requestPositionSide,
          reversePosition: true,
          tradeId: position.tradeId,
          // TP/SL intentionally omitted.
          // Backend preserves existing opposite position TP/SL.
        );
      }

      state = state.copyWith(
        isLoading: true,
        clearError: true,
        clearResponse: true,
      );

      // Reuse the saved key or create a new persistent UUID.
      final record = pending ??
          await idempotencyService.getOrCreatePendingOrder(
            accountId: accountId,
            orderType: 'MARKET_REVERSE',
            payload: request.toJson(),
          );

      var response = await _repository.placeMarketOrder(
        request: request,
        idempotencyKey: record.idempotencyKey,
      );

      if (!response.success) {
        final statusData = await _checkIdempotencyStatus(
          record.idempotencyKey,
        );

        final backendStatus = statusData['status']
            .toString()
            .toUpperCase();

        switch (backendStatus) {
          case 'COMPLETED':
            final savedResponse = statusData['response'];

            if (savedResponse is! Map) {
              throw Exception(
                'Reverse completed, but saved response is unavailable.',
              );
            }

            response = MarketOrderResponse.fromJson(
              Map<String, dynamic>.from(savedResponse),
            );

            if (!response.success) {
              throw Exception('Invalid completed reverse response.');
            }
            break;

          case 'FAILED':
            await idempotencyService.completePendingOrder(
              accountId: accountId,
              orderType: 'MARKET_REVERSE',
            );

            state = state.copyWith(
              isLoading: false,
              error: statusData['message']?.toString() ??
                  'Reverse order execution failed.',
              clearResponse: true,
            );
            return;

          case 'PENDING':
            state = state.copyWith(
              isLoading: false,
              error: 'Reverse order is still processing. Please wait.',
              clearResponse: true,
            );
            return;

          case 'NOT_FOUND':
            state = state.copyWith(
              isLoading: false,
              error: 'Reverse order status not found. Retry using the same pending order.',
              clearResponse: true,
            );
            return;

          default:
            throw Exception('Unknown reverse order status: $backendStatus');
        }
      }

      // Backend confirmed execution. Clear only this reverse request.
      await idempotencyService.completePendingOrder(
        accountId: accountId,
        orderType: 'MARKET_REVERSE',
      );

      state = state.copyWith(
        isLoading: false,
        response: response,
      );

      try {
        await ref
            .read(balanceRefreshProvider.notifier)
            .refresh(accountId);

        await ref
            .read(positionProvider.notifier)
            .getOpenPositions(accountId);
      } catch (_) {
        state = state.copyWith(
          error: 'Reverse completed successfully, '
              'but account or positions could not be refreshed.',
        );
      }
    } catch (e) {
      // Keep the pending record and UUID for safe retry after timeout.
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }


  MarketOrderRequest _requestFromPayload({
    required String accountId,
    required Map<String, dynamic> payload,
  }) {
    return MarketOrderRequest(
      accountId: accountId,
      symbol: payload['symbol'] as String,
      side: payload['side'] as String,
      quantity: (payload['quantity'] as num).toDouble(),
      leverage: (payload['leverage'] as num).toInt(),
      marginMode: payload['marginMode'] as String,
      reduceOnly: payload['reduceOnly'] as bool,
      positionSide: payload['positionSide'] as String?,
      reversePosition: payload['reversePosition'] as bool? ?? false,
      tradeId: payload['tradeId'] as String?,
      takeProfit: _parseOptionalDouble(payload['takeProfit']),
      stopLoss: _parseOptionalDouble(payload['stopLoss']),
    );
  }
}
