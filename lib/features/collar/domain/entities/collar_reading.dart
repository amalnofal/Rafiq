/// One reading sent by the collar. Plain data, no JSON and no UI.
class CollarReading {
  const CollarReading({
    required this.timestamp,
    required this.heartRateBpm,
    required this.temperatureCelsius,
    required this.latitude,
    required this.longitude,
  });

  /// ISO time sent by the server. Used as the `after` value of the next call.
  final String timestamp;
  final double heartRateBpm;
  final double temperatureCelsius;
  final double latitude;
  final double longitude;
}
