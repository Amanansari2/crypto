
class FearGreedModel {
  final FearGreedValue? current;
  final FearGreedValue? yesterday;
  final FearGreedValue? lastWeek;
  final int? updatedAt;

  const FearGreedModel({
    this.current,
    this.yesterday,
    this.lastWeek,
    this.updatedAt,
  });

  factory FearGreedModel.fromJson(Map<String, dynamic> json) {
    return FearGreedModel(
      current: json['current'] != null
          ? FearGreedValue.fromJson(json['current'])
          : null,
      yesterday: json['yesterday'] != null
          ? FearGreedValue.fromJson(json['yesterday'])
          : null,
      lastWeek: json['lastWeek'] != null
          ? FearGreedValue.fromJson(json['lastWeek'])
          : null,
      updatedAt: int.tryParse(json['updatedAt']?.toString() ?? ''),
    );
  }
}

class FearGreedValue {
  final int? value;
  final String? classification;
  final int? timestamp;

  const FearGreedValue({
    this.value,
    this.classification,
    this.timestamp,
  });

  factory FearGreedValue.fromJson(Map<String, dynamic> json) {
    return FearGreedValue(
      value: int.tryParse(json['value']?.toString() ?? ''),
      classification: json['classification']?.toString(),
      timestamp: int.tryParse(json['timestamp']?.toString() ?? ''),
    );
  }
}
