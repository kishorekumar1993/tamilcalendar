/// Represents a festival or Hindu observance from the `observances` table.
class ObservanceModel {
  const ObservanceModel({
    required this.locationId,
    required this.date,
    required this.name,
    this.tithiName,
    this.tithiPaksha,
    this.tamilMonthName,
    this.tamilDay,
  });

  final int locationId;
  final String date;
  final String name;
  final String? tithiName;
  final String? tithiPaksha;
  final String? tamilMonthName;
  final int? tamilDay;

  factory ObservanceModel.fromMap(Map<String, Object?> map) {
    return ObservanceModel(
      locationId: (map['location_id'] as num).toInt(),
      date: map['date'] as String,
      name: map['name'] as String,
      tithiName: map['tithi_name'] as String?,
      tithiPaksha: map['tithi_paksha'] as String?,
      tamilMonthName: map['tamil_month_name'] as String?,
      tamilDay: (map['tamil_day'] as num?)?.toInt(),
    );
  }
}
