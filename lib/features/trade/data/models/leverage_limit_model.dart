class LeverageLimitModel {
  final String symbol;
  final int maxLeverage;

  const LeverageLimitModel({
    required this.symbol,
    required this.maxLeverage,
  });

  factory LeverageLimitModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return LeverageLimitModel(
      symbol: json['symbol'] as String,
      maxLeverage: (json['maxLeverage'] as num).toInt(),
    );
  }
}