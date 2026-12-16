
class MarketOrderRequest {
  // Used locally; backend derives accountId from authenticated JWT.
  final String accountId;

  final String symbol;
  final String side;
  final double quantity;
  final int leverage;
  final String marginMode;

  final bool reduceOnly;
  final String? positionSide;
  final bool reversePosition;

  final String? tradeId;
  final double? takeProfit;
  final double? stopLoss;

  const MarketOrderRequest({
    required this.accountId,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.leverage,
    required this.marginMode,
    required this.reduceOnly,
    this.positionSide,
    this.reversePosition = false,
    this.tradeId,
    this.takeProfit,
    this.stopLoss,
  });

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'side': side,
      'quantity': quantity,
      'leverage': leverage,
      'marginMode': marginMode,
      'reduceOnly': reduceOnly,
      'positionSide': positionSide,
      'reversePosition': reversePosition,
      'tradeId': tradeId,
      if (takeProfit != null) 'takeProfit': takeProfit,
      if (stopLoss != null) 'stopLoss': stopLoss,
    };
  }
}
