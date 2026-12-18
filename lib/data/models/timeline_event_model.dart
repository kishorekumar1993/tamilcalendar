/// Represents a transition interval in the `timeline_events` SQLite table.
class TimelineEventModel {
  const TimelineEventModel({
    required this.id,
    required this.locationId,
    required this.date,
    required this.elementType,
    required this.name,
    required this.number,
    required this.elementIndex,
    this.paksha,
    this.pada,
    required this.startsAt,
    required this.endsAt,
    required this.actualStartsAt,
    this.actualEndsAt,
  });

  final int id;
  final int locationId;
  final String date;
  final String elementType;
  final String name;
  final int number;
  final int elementIndex;
  final String? paksha;
  final int? pada;
  final String startsAt;
  final String endsAt;
  final String actualStartsAt;
  final String? actualEndsAt;

  factory TimelineEventModel.fromMap(Map<String, Object?> map) {
    return TimelineEventModel(
      id: (map['id'] as num).toInt(),
      locationId: (map['location_id'] as num).toInt(),
      date: map['date'] as String,
      elementType: map['element_type'] as String,
      name: map['name'] as String,
      number: (map['number'] as num).toInt(),
      elementIndex: (map['element_index'] as num).toInt(),
      paksha: map['paksha'] as String?,
      pada: (map['pada'] as num?)?.toInt(),
      startsAt: map['starts_at'] as String,
      endsAt: map['ends_at'] as String,
      actualStartsAt: map['actual_starts_at'] as String,
      actualEndsAt: map['actual_ends_at'] as String?,
    );
  }
}
