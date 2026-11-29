class ThresholdDto {
  const ThresholdDto({
    required this.id,
    required this.waterPointId,
    required this.customLimitLitersPerHour,
    required this.effectiveLimitLitersPerHour,
    required this.source,
  });

  final String id;
  final String waterPointId;
  final double? customLimitLitersPerHour;
  final double effectiveLimitLitersPerHour;
  final String source;

  factory ThresholdDto.fromJson(Map<String, dynamic> json) => ThresholdDto(
    id: json['id'] as String,
    waterPointId: json['waterPointId'] as String,
    customLimitLitersPerHour:
    (json['customLimitLitersPerHour'] as num?)?.toDouble(),
    effectiveLimitLitersPerHour:
    (json['effectiveLimitLitersPerHour'] as num).toDouble(),
    source: json['source'] as String,
  );
}