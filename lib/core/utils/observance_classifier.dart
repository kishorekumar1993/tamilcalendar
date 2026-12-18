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

  static const List<String> _allHeaders = [
    'assets/images/header_gopuram_sunrise.jpg',
    'assets/images/header_river_temple.jpg',
    'assets/images/header_dusk_aarti.jpg',
    'assets/images/header_festival_lamps.jpg',
    'assets/images/header_pournami_moon.jpg',
  ];

  static const List<String> _cardAssets = [
    'assets/images/diya_lamp.jpg',
    'assets/images/diya_lotus_kalash.jpg',
    'assets/images/header_gopuram_sunrise.jpg',
    'assets/images/header_river_temple.jpg',
    'assets/images/header_dusk_aarti.jpg',
    'assets/images/header_festival_lamps.jpg',
    'assets/images/header_pournami_moon.jpg',
  ];

  /// Selects dedicated artwork for major festivals/observances (Diwali,
  /// Tamil New Year, Pournami, Pradosham, Ekadashi) and rotates varied
  /// heritage scenes on regular days.
  static String headerAssetForDay(DateTime date, List<String> observances) {
    if (observances.any((o) => o.contains('தீபாவளி') || o.contains('தீபம்'))) {
      return 'assets/images/header_diwali.jpg';
    }
    if (observances.any((o) =>
        o.contains('தமிழ்ப் புத்தாண்டு') || o.contains('பொங்கல்'))) {
      return 'assets/images/header_tamil_newyear.jpg';
    }
    if (observances.any((o) => o.contains('பிரதோஷம்') || o.contains('சிவராத்திரி'))) {
      return 'assets/images/header_dusk_aarti.jpg';
    }
    if (observances.any((o) => o.contains('பௌர்ணமி') || o.contains('அமாவாசை'))) {
      return 'assets/images/header_pournami_moon.jpg';
    }
    if (observances.any((o) => o.contains('ஏகாதசி') || o.contains('திருவோணம்'))) {
      return 'assets/images/header_river_temple.jpg';
    }
    if (observances.any(isMajorFestival)) {
      return 'assets/images/header_festival_lamps.jpg';
    }
    final seed = date.day * 31 + date.month * 13;
    return _allHeaders[seed % _allHeaders.length];
  }

  /// Selects festival-specific or date-varied illustration for the daily card.
  static String cardAssetForDay(DateTime date, List<String> observances) {
    if (observances.any((o) => o.contains('தீபாவளி') || o.contains('தீபம்'))) {
      return 'assets/images/header_diwali.jpg';
    }
    if (observances.any((o) =>
        o.contains('தமிழ்ப் புத்தாண்டு') || o.contains('பொங்கல்'))) {
      return 'assets/images/header_tamil_newyear.jpg';
    }
    if (observances.any((o) => o.contains('பிரதோஷம்') || o.contains('சிவராத்திரி'))) {
      return 'assets/images/header_dusk_aarti.jpg';
    }
    if (observances.any((o) => o.contains('பௌர்ணமி') || o.contains('அமாவாசை'))) {
      return 'assets/images/header_pournami_moon.jpg';
    }
    if (observances.any((o) => o.contains('ஏகாதசி') || o.contains('திருவோணம்'))) {
      return 'assets/images/header_river_temple.jpg';
    }
    if (observances.any(isMajorFestival)) {
      return 'assets/images/header_festival_lamps.jpg';
    }
    final seed = date.day * 17 + date.month * 29;
    return _cardAssets[seed % _cardAssets.length];
  }
}
