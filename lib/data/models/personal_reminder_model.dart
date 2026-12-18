import 'dart:convert';

enum ReminderCategory {
  birthday,
  anniversary,
  thithi,
  familyFunction,
  custom,
}

/// Offline personal reminder persisted in SharedPreferences.
class PersonalReminderModel {
  const PersonalReminderModel({
    required this.id,
    required this.title,
    required this.dateIso,
    required this.category,
    this.tamilDateNote,
  });

  final String id;
  final String title;
  final String dateIso;
  final ReminderCategory category;
  final String? tamilDateNote;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'dateIso': dateIso,
        'category': category.name,
        'tamilDateNote': tamilDateNote,
      };

  factory PersonalReminderModel.fromJson(Map<String, dynamic> map) {
    final catName = map['category'] as String? ?? 'custom';
    final category = ReminderCategory.values.firstWhere(
      (c) => c.name == catName,
      orElse: () => ReminderCategory.custom,
    );
    return PersonalReminderModel(
      id: map['id'] as String,
      title: map['title'] as String,
      dateIso: map['dateIso'] as String,
      category: category,
      tamilDateNote: map['tamilDateNote'] as String?,
    );
  }

  static List<PersonalReminderModel> decodeList(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .whereType<Map<String, dynamic>>()
        .map(PersonalReminderModel.fromJson)
        .toList();
  }

  static String encodeList(List<PersonalReminderModel> items) {
    return jsonEncode(items.map((e) => e.toJson()).toList());
  }
}
