import 'package:rafiq/features/collar/domain/entities/collar_reading.dart';

class CollarReadingModel extends CollarReading {
  const CollarReadingModel({
    required super.timestamp,
    required super.heartRateBpm,
    required super.temperatureCelsius,
    required super.latitude,
    required super.longitude,
  });

  factory CollarReadingModel.fromJson(Map<String, dynamic> json) {
    return CollarReadingModel(
      timestamp: json['timestamp'] ?? '',
      heartRateBpm: (json['heartRateBpm'] as num?)?.toDouble() ?? 0.0,
      temperatureCelsius:
          (json['temperatureCelsius'] as num?)?.toDouble() ?? 0.0,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
