
class GlobalMarketModel {
  final double? totalMarketCap;
  final double? totalVolume;
  final double? marketCapChangePercentage24h;
  final double? btcDominance;
  final double? ethDominance;
  final int? activeCryptocurrencies;
  final int? updatedAt;

  const GlobalMarketModel({
    this.totalMarketCap,
    this.totalVolume,
    this.marketCapChangePercentage24h,
    this.btcDominance,
    this.ethDominance,
    this.activeCryptocurrencies,
    this.updatedAt,
  });

  factory GlobalMarketModel.fromJson(Map<String, dynamic> json) {
    return GlobalMarketModel(
      totalMarketCap: _toDouble(json['totalMarketCap']),
      totalVolume: _toDouble(json['totalVolume']),
      marketCapChangePercentage24h:
      _toDouble(json['marketCapChangePercentage24h']),
      btcDominance: _toDouble(json['btcDominance']),
      ethDominance: _toDouble(json['ethDominance']),
      activeCryptocurrencies:
      _toInt(json['activeCryptocurrencies']),
      updatedAt: _toInt(json['updatedAt']),
    );
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    return double.tryParse(value.toString());
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    return int.tryParse(value.toString());
  }
}
