
class MarketCapHistoryModel {
  final double totalMarketCap;
  final DateTime recordedAt;

  const MarketCapHistoryModel({
    required this.totalMarketCap,
    required this.recordedAt,
  });

  factory MarketCapHistoryModel.fromJson(Map<String, dynamic> json) {
    return MarketCapHistoryModel(
      totalMarketCap:
      double.tryParse(json['totalMarketCap'].toString()) ?? 0,
      recordedAt:
      DateTime.tryParse(json['recordedAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
