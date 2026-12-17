import 'package:rafiq/features/collar/domain/entities/collar_reading.dart';

class CollarReadingModel extends CollarReading {
  const CollarReadingModel({
    required super.timestamp,
    super.heartRateBpm,
    super.temperatureCelsius,
    super.latitude,
    super.longitude,
  });

  factory CollarReadingModel.fromJson(Map<String, dynamic> json) {
    return CollarReadingModel(
      timestamp: json['timestamp']?.toString() ?? '',
      heartRateBpm: (json['heartRateBpm'] as num?)?.toDouble(),
      temperatureCelsius: (json['temperatureCelsius'] as num?)?.toDouble(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }
}
