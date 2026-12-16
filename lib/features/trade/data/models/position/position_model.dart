
double _parseDouble(dynamic value, {double fallback = 0}) {
  if (value == null) return fallback;
  return double.tryParse(value.toString()) ?? fallback;
}

int _parseInt(dynamic value, {int fallback = 0}) {
  if (value == null) return fallback;
  return int.tryParse(value.toString()) ?? fallback;
}

DateTime _parseDate(dynamic value) {
  return DateTime.tryParse(value?.toString() ?? '') ??
      DateTime.fromMillisecondsSinceEpoch(0);
}

String? _parseNullableString(dynamic value) {
  if (value == null) return null;
  final result = value.toString();
  return result.isEmpty ? null : result;
}

class MainProtectionModel {
  final double quantity;
  final double? takeProfit;
  final double? stopLoss;

  final String? takeProfitOrderType;
  final double? takeProfitLimitPrice;
  final String? stopLossOrderType;
  final double? stopLossLimitPrice;
  final String? takeProfitTriggerSource;
  final String? stopLossTriggerSource;

  const MainProtectionModel({
    required this.quantity,
    this.takeProfit,
    this.stopLoss,
    this.takeProfitOrderType,
    this.takeProfitLimitPrice,
    this.stopLossOrderType,
    this.stopLossLimitPrice,
    this.takeProfitTriggerSource,
    this.stopLossTriggerSource,
  });

  factory MainProtectionModel.fromJson(Map<String, dynamic> json) {
    return MainProtectionModel(
      quantity: _parseDouble(json['quantity']),
      takeProfit: json['takeProfit'] == null
          ? null
          : _parseDouble(json['takeProfit']),
      stopLoss: json['stopLoss'] == null
          ? null
          : _parseDouble(json['stopLoss']),
      takeProfitOrderType: _parseNullableString(
        json['takeProfitOrderType'],
      ),
      takeProfitLimitPrice: json['takeProfitLimitPrice'] == null
          ? null
          : _parseDouble(json['takeProfitLimitPrice']),
      stopLossOrderType: _parseNullableString(
        json['stopLossOrderType'],
      ),
      stopLossLimitPrice: json['stopLossLimitPrice'] == null
          ? null
          : _parseDouble(json['stopLossLimitPrice']),
      takeProfitTriggerSource: _parseNullableString(
        json['takeProfitTriggerSource'],
      ),
      stopLossTriggerSource: _parseNullableString(
        json['stopLossTriggerSource'],
      ),
    );
  }
}

class PositionProtectionModel {
  final int id;
  final int positionId;
  final String accountId;
  final double quantity;
  final double? takeProfit;
  final double? stopLoss;
  final String status;

  final String? takeProfitOrderType;
  final double? takeProfitLimitPrice;
  final String? stopLossOrderType;
  final double? stopLossLimitPrice;
  final String? takeProfitTriggerSource;
  final String? stopLossTriggerSource;

  const PositionProtectionModel({
    required this.id,
    required this.positionId,
    required this.accountId,
    required this.quantity,
    this.takeProfit,
    this.stopLoss,
    required this.status,
    this.takeProfitOrderType,
    this.takeProfitLimitPrice,
    this.stopLossOrderType,
    this.stopLossLimitPrice,
    this.takeProfitTriggerSource,
    this.stopLossTriggerSource,
  });

  factory PositionProtectionModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return PositionProtectionModel(
      id: _parseInt(json['id']),
      positionId: _parseInt(json['positionId']),
      accountId: json['accountId']?.toString() ?? '',
      quantity: _parseDouble(json['quantity']),
      takeProfit: json['takeProfit'] == null
          ? null
          : _parseDouble(json['takeProfit']),
      stopLoss: json['stopLoss'] == null
          ? null
          : _parseDouble(json['stopLoss']),
      status: json['status']?.toString() ?? 'ACTIVE',
      takeProfitOrderType: _parseNullableString(
        json['takeProfitOrderType'],
      ),
      takeProfitLimitPrice: json['takeProfitLimitPrice'] == null
          ? null
          : _parseDouble(json['takeProfitLimitPrice']),
      stopLossOrderType: _parseNullableString(
        json['stopLossOrderType'],
      ),
      stopLossLimitPrice: json['stopLossLimitPrice'] == null
          ? null
          : _parseDouble(json['stopLossLimitPrice']),
      takeProfitTriggerSource: _parseNullableString(
        json['takeProfitTriggerSource'],
      ),
      stopLossTriggerSource: _parseNullableString(
        json['stopLossTriggerSource'],
      ),
    );
  }
}

class PositionModel {
  final int id;
  final String tradeId;
  final String accountId;
  final String symbol;
  final String side;
  final double quantity;
  final double entryPrice;
  final double markPrice;
  final double leverage;
  final String marginMode;
  final double margin;
  final double unrealizedPnl;
  final double realizedPnl;
  final double? liquidationPrice;
  final double? takeProfit;
  final double? stopLoss;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  // New TP/SL protection data
  final MainProtectionModel? mainProtection;
  final List<PositionProtectionModel> protections;

  const PositionModel({
    required this.id,
    required this.tradeId,
    required this.accountId,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.entryPrice,
    required this.markPrice,
    required this.leverage,
    required this.marginMode,
    required this.margin,
    required this.unrealizedPnl,
    required this.realizedPnl,
    this.liquidationPrice,
    this.takeProfit,
    this.stopLoss,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.mainProtection,
    this.protections = const [],
  });

  factory PositionModel.fromJson(Map<String, dynamic> json) {
    final mainProtectionJson = json['mainProtection'];

    final protectionsJson = json['protections'];

    return PositionModel(
      id: _parseInt(json['id']),
      tradeId: json['tradeId']?.toString() ?? '',
      accountId: json['accountId']?.toString() ?? '',
      symbol: json['symbol']?.toString() ?? '',
      side: json['side']?.toString() ?? '',
      quantity: _parseDouble(json['quantity']),
      entryPrice: _parseDouble(json['entryPrice']),
      markPrice: _parseDouble(json['markPrice']),
      leverage: _parseDouble(json['leverage']),
      marginMode: json['marginMode']?.toString() ?? '',
      margin: _parseDouble(json['margin']),
      unrealizedPnl: _parseDouble(json['unrealizedPnl']),
      realizedPnl: _parseDouble(json['realizedPnl']),
      liquidationPrice: json['liquidationPrice'] == null
          ? null
          : _parseDouble(json['liquidationPrice']),
      takeProfit: json['takeProfit'] == null
          ? null
          : _parseDouble(json['takeProfit']),
      stopLoss: json['stopLoss'] == null
          ? null
          : _parseDouble(json['stopLoss']),
      status: json['status']?.toString() ?? '',
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),

      mainProtection: mainProtectionJson is Map
          ? MainProtectionModel.fromJson(
        Map<String, dynamic>.from(mainProtectionJson),
      )
          : null,

      protections: protectionsJson is List
          ? protectionsJson
          .whereType<Map>()
          .map(
            (item) => PositionProtectionModel.fromJson(
          Map<String, dynamic>.from(item),
        ),
      )
          .toList()
          : const [],
    );
  }
}
