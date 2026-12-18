enum HolidayCategory { national, government, religious }

/// Official National, Tamil Nadu Government, or Religious/Cultural holiday
/// from the `holidays` SQLite table.
class HolidayModel {
  const HolidayModel({
    required this.id,
    required this.date,
    required this.category,
    required this.nameEn,
    required this.nameTa,
    this.religion,
    required this.source,
    this.notes,
  });

  final int id;
  final String date;
  final HolidayCategory category;
  final String nameEn;
  final String nameTa;
  final String? religion;
  final String source;
  final String? notes;

  factory HolidayModel.fromMap(Map<String, Object?> map) {
    final catRaw = (map['category'] as String?) ?? 'religious';
    final category = switch (catRaw) {
      'national' => HolidayCategory.national,
      'government' => HolidayCategory.government,
      _ => HolidayCategory.religious,
    };
    return HolidayModel(
      id: (map['id'] as num).toInt(),
      date: map['date'] as String,
      category: category,
      nameEn: map['name_en'] as String,
      nameTa: map['name_ta'] as String,
      religion: map['religion'] as String?,
      source: map['source'] as String,
      notes: map['notes'] as String?,
    );
  }
}
