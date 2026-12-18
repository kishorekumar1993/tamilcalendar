import 'package:material_ui/material_ui.dart';

enum ObservanceCategory { majorFestival, vratham }

/// Classifies database observance names into Major Festivals vs.
/// recurring Vratham/Tithi observances and assigns semantic colors.
class ObservanceClassifier {
  ObservanceClassifier._();

  static const Set<String> _recurringVrathams = {
    'பௌர்ணமி',
    'அமாவாசை',
    'ஏகாதசி',
    'பிரதோஷம்',
    'சனி பிரதோஷம்',
    'சங்கடஹர சதுர்த்தி',
    'சதுர்த்தி',
    'சஷ்டி',
    'கிருத்திகை',
    'திருவோணம்',
    'மாத சிவராத்திரி',
    'அஷ்டமி',
    'நவமி',
    'மகா துவாதசி',
  };

  static bool isMajorFestival(String name) {
    return !_recurringVrathams.contains(name.trim());
  }

  static ObservanceCategory categoryOf(String name) {
    return isMajorFestival(name)
        ? ObservanceCategory.majorFestival
        : ObservanceCategory.vratham;
  }

  static Color colorFor(String name) {
    if (isMajorFestival(name)) return const Color(0xFFC88A1E); // Burnished Gold
    if (name.contains('பௌர்ணமி')) return const Color(0xFFE09F1F);
    if (name.contains('அமாவாசை')) return const Color(0xFF3F51B5);
    if (name.contains('ஏகாதசி')) return const Color(0xFF137342);
    if (name.contains('பிரதோஷம்')) return const Color(0xFF8B1E24);
    return const Color(0xFF6B5B4E);
  }

  static IconData iconFor(String name) {
    if (isMajorFestival(name)) return Icons.celebration_rounded;
    if (name.contains('பௌர்ணமி')) return Icons.brightness_7_rounded;
    if (name.contains('அமாவாசை')) return Icons.brightness_2_rounded;
    if (name.contains('ஏகாதசி')) return Icons.spa_rounded;
    if (name.contains('பிரதோஷம்')) return Icons.temple_hindu_rounded;
    return Icons.auto_awesome_rounded;
  }

  static const List<String> _defaultScenes = [
    'assets/images/header_gopuram_sunrise.jpg',
    'assets/images/header_river_temple.jpg',
    'assets/images/header_dusk_aarti.jpg',
    'assets/images/header_festival_lamps.jpg',
    'assets/images/header_pournami_moon.jpg',
  ];

  /// Returns a stable scene index for a plain day. Each date maps to a
  /// different heritage scene, so the artwork changes as the date changes.
  static String _sceneForDate(DateTime date) {
    final dayOfYear =
        DateTime.utc(date.year, date.month, date.day)
                .difference(DateTime.utc(date.year, 1, 1))
                .inDays +
            1;
    return _defaultScenes[dayOfYear % _defaultScenes.length];
  }

  /// Selects the artwork for [date] from the day's [observances]:
  /// festival days get a matching scene, plain days rotate through the
  /// heritage scenes by date so every date shows a different picture.
  static String headerAssetForDay(DateTime date, List<String> observances) {
    bool hasAny(List<String> keywords) =>
        observances.any((o) => keywords.any(o.contains));

    if (hasAny(const ['தீபாவளி', 'தீபம்', 'ஆடிப் பெருக்கு'])) {
      return 'assets/images/header_diwali.jpg';
    }
    if (hasAny(const ['புத்தாண்டு', 'பொங்கல்'])) {
      return 'assets/images/header_tamil_newyear.jpg';
    }
    if (hasAny(const ['பிரதோஷம்', 'சிவராத்திரி'])) {
      return 'assets/images/header_dusk_aarti.jpg';
    }
    if (hasAny(const ['பௌர்ணமி', 'அமாவாசை'])) {
      return 'assets/images/header_pournami_moon.jpg';
    }
    if (hasAny(const [
      'ஏகாதசி',
      'திருவோணம்',
      'தைப்பூசம்',
      'விசாகம்',
      'உத்திரம்',
    ])) {
      return 'assets/images/header_river_temple.jpg';
    }
    if (observances.any(isMajorFestival)) {
      return 'assets/images/header_festival_lamps.jpg';
    }
    return _sceneForDate(date);
  }
}
