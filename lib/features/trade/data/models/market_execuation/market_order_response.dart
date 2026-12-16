
class MarketOrderResponse {
  final bool success;
  final MarketOrderData order;
  final List<MarketOrderFill> fills;
  final MarketOrderPosition? position;
  final MarketOrderAccount account;

  const MarketOrderResponse({
    required this.success,
    required this.order,
    required this.fills,
    required this.position,
    required this.account,
  });

  factory MarketOrderResponse.fromJson(Map<String, dynamic> json) {
    return MarketOrderResponse(
      success: json['success'] == true,
      order: MarketOrderData.fromJson(json['order']),
      fills: (json['fills'] as List<dynamic>? ?? [])
          .map((item) => MarketOrderFill.fromJson(item))
          .toList(),
      position: json['position'] == null
          ? null
          : MarketOrderPosition.fromJson(json['position']),
      account: MarketOrderAccount.fromJson(json['account']),
    );
  }
}

class MarketOrderData {
  final String id;
  final String? tradeId;
  final String accountId;
  final String symbol;
  final String side;
  final String? positionSide;
  final String orderType;
  final double quantity;
  final double executionPrice;
  final int leverage;
  final String marginMode;
  final double margin;
  final double notional;
  final double fee;
  final String status;

  const MarketOrderData({
    required this.id,
    this.tradeId,
    required this.accountId,
    required this.symbol,
    required this.side,
    this.positionSide,
    required this.orderType,
    required this.quantity,
    required this.executionPrice,
    required this.leverage,
    required this.marginMode,
    required this.margin,
    required this.notional,
    required this.fee,
    required this.status,
  });

  factory MarketOrderData.fromJson(Map<String, dynamic> json) {
    return MarketOrderData(
      id: json['id'].toString(),
      tradeId: json['tradeId']?.toString(),
      accountId: json['accountId'].toString(),
      symbol: json['symbol'].toString(),
      side: json['side'].toString(),
      positionSide: json['positionSide']?.toString(),
      orderType: json['orderType'].toString(),
      quantity: (json['quantity'] as num).toDouble(),
      executionPrice: (json['executionPrice'] as num).toDouble(),
      leverage: (json['leverage'] as num).toInt(),
      marginMode: json['marginMode'].toString(),
      margin: (json['margin'] as num).toDouble(),
      notional: (json['notional'] as num).toDouble(),
      fee: (json['fee'] as num).toDouble(),
      status: json['status'].toString(),
    );
  }
}

class MarketOrderFill {
  final String id;
  final double quantity;
  final double price;
  final double fee;
  final double realizedPnl;

  const MarketOrderFill({
    required this.id,
    required this.quantity,
    required this.price,
    required this.fee,
    required this.realizedPnl,
  });

  factory MarketOrderFill.fromJson(Map<String, dynamic> json) {
    return MarketOrderFill(
      id: json['id'].toString(),
      quantity: (json['quantity'] as num).toDouble(),
      price: (json['price'] as num).toDouble(),
      fee: (json['fee'] as num).toDouble(),
      realizedPnl: (json['realizedPnl'] as num?)?.toDouble() ?? 0,
    );
  }
}

class MarketOrderPosition {
  final String id;
  final String? tradeId;
  final String symbol;
  final String side;
  final double quantity;
  final double entryPrice;
  final double markPrice;
  final int leverage;
  final double margin;
  final double unrealizedPnl;
  final double realizedPnl;
  final double? takeProfit;
  final double? stopLoss;
  final String status;

  const MarketOrderPosition({
    required this.id,
    this.tradeId,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.entryPrice,
    required this.markPrice,
    required this.leverage,
    required this.margin,
    required this.unrealizedPnl,
    required this.realizedPnl,
    this.takeProfit,
    this.stopLoss,
    required this.status,
  });

  factory MarketOrderPosition.fromJson(Map<String, dynamic> json) {
    return MarketOrderPosition(
      id: json['id'].toString(),
      tradeId: json['tradeId']?.toString(),
      symbol: json['symbol'].toString(),
      side: json['side'].toString(),
      quantity: (json['quantity'] as num).toDouble(),
      entryPrice: (json['entryPrice'] as num).toDouble(),
      markPrice: (json['markPrice'] as num).toDouble(),
      leverage: (json['leverage'] as num).toInt(),
      margin: (json['margin'] as num).toDouble(),
      unrealizedPnl: (json['unrealizedPnl'] as num).toDouble(),
      realizedPnl: (json['realizedPnl'] as num).toDouble(),
      takeProfit: double.tryParse(json['takeProfit']?.toString() ?? ''),
      stopLoss: double.tryParse(json['stopLoss']?.toString() ?? ''),
      status: json['status'].toString(),
    );
  }
}

class MarketOrderAccount {
  final String accountId;
  final double balance;
  final double availableBalance;
  final double usedMargin;
  final double realizedPnl;
  final double totalFees;

  const MarketOrderAccount({
    required this.accountId,
    required this.balance,
    required this.availableBalance,
    required this.usedMargin,
    required this.realizedPnl,
    required this.totalFees,
  });

  factory MarketOrderAccount.fromJson(Map<String, dynamic> json) {
    return MarketOrderAccount(
      accountId: json['accountId'].toString(),
      balance: (json['balance'] as num).toDouble(),
      availableBalance: (json['availableBalance'] as num).toDouble(),
      usedMargin: (json['usedMargin'] as num).toDouble(),
      realizedPnl: (json['realizedPnl'] as num).toDouble(),
      totalFees: (json['totalFees'] as num).toDouble(),
    );
  }
}
