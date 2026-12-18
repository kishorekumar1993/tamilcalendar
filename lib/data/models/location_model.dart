/// Represents a configured city/location in the `locations` SQLite table.
class LocationModel {
  const LocationModel({
    required this.id,
    required this.city,
    required this.timezone,
    required this.latitude,
    required this.longitude,
    required this.altitude,
  });

  final int id;
  final String city;
  final String timezone;
  final double latitude;
  final double longitude;
  final double altitude;

  factory LocationModel.fromMap(Map<String, Object?> map) {
    return LocationModel(
      id: (map['id'] as num).toInt(),
      city: map['city'] as String,
      timezone: map['timezone'] as String,
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      altitude: (map['altitude'] as num).toDouble(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocationModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
