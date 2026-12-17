/// One reading sent by the collar. Plain data, no JSON and no UI.
/// A value is null when the collar did not send it.
class CollarReading {
  const CollarReading({
    required this.timestamp,
    this.heartRateBpm,
    this.temperatureCelsius,
    this.latitude,
    this.longitude,
  });

  /// ISO time sent by the server. Used as the `after` value of the next call.
  final String timestamp;
  final double? heartRateBpm;
  final double? temperatureCelsius;
  final double? latitude;
  final double? longitude;

  /// The heart rate, or null when there is no signal (null or 0 bpm).
  double? get validHeartRate =>
      (heartRateBpm ?? 0) > 0 ? heartRateBpm : null;

  /// The temperature, or null when the sensor sent nothing (null or 0 C).
  double? get validTemperature =>
      (temperatureCelsius ?? 0) > 0 ? temperatureCelsius : null;
}
