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
    if (isMajorFestival(name)) return Icons.temple_hindu_rounded;
    if (name.contains('பௌர்ணமி')) return Icons.brightness_7_rounded;
    if (name.contains('அமாவாசை')) return Icons.brightness_2_rounded;
    if (name.contains('ஏகாதசி')) return Icons.spa_rounded;
    if (name.contains('பிரதோஷம்')) return Icons.temple_hindu_rounded;
    return Icons.auto_awesome_rounded;
  }

  static const List<String> _defaultScenes = [
    'assets/images/header_gopuram_sunrise.jpg',
    'assets/images/header_river_temple.jpg',
    'assets/images/header_margazhi_dawn.jpg',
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

  /// Dedicated artwork for every observance item in the 2026 database.
  static const Map<String, String> _observanceAssets = {
    'அமாவாசை': 'assets/images/obs_amavasai.jpg',
    'அஷ்டமி': 'assets/images/obs_ashtami.jpg',
    'ஆடிப் பெருக்கு': 'assets/images/obs_aadi_perukku.jpg',
    'ஏகாதசி': 'assets/images/obs_ekadashi.jpg',
    'கார்த்திகை தீபம்': 'assets/images/obs_karthigai_deepam.jpg',
    'கிருத்திகை': 'assets/images/obs_krithigai.jpg',
    'சங்கடஹர சதுர்த்தி': 'assets/images/obs_sankatahara_chaturthi.jpg',
    'சதுர்த்தி': 'assets/images/obs_chaturthi.jpg',
    'சனி பிரதோஷம்': 'assets/images/obs_sani_pradosham.jpg',
    'சஷ்டி': 'assets/images/obs_shashti.jpg',
    'சித்ரா பௌர்ணமி': 'assets/images/obs_chitra_pournami.jpg',
    'தமிழ்ப் புத்தாண்டு': 'assets/images/obs_tamil_new_year.jpg',
    'திருவோணம்': 'assets/images/obs_thiruvonam.jpg',
    'தீபாவளி': 'assets/images/obs_diwali.jpg',
    'தைப் பொங்கல்': 'assets/images/obs_thai_pongal.jpg',
    'தைப்பூசம்': 'assets/images/obs_thai_poosam.jpg',
    'நவமி': 'assets/images/obs_navami.jpg',
    'பங்குனி உத்திரம்': 'assets/images/obs_panguni_uthiram.jpg',
    'பிரதோஷம்': 'assets/images/obs_pradosham.jpg',
    'பௌர்ணமி': 'assets/images/obs_pournami.jpg',
    'மகா சிவராத்திரி': 'assets/images/obs_maha_shivarathiri.jpg',
    'மகா துவாதசி': 'assets/images/obs_maha_dwadashi.jpg',
    'மாட்டுப் பொங்கல்': 'assets/images/obs_mattu_pongal.jpg',
    'மாத சிவராத்திரி': 'assets/images/obs_masa_shivarathiri.jpg',
    'விநாயகர் சதுர்த்தி': 'assets/images/obs_vinayaka_chaturthi.jpg',
    'வைகாசி விசாகம்': 'assets/images/obs_vaikasi_visakam.jpg',
  };

  static String? _keywordAsset(List<String> observances) {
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
    return null;
  }

  /// Returns a dedicated image path ONLY when genuinely matching artwork exists;
  /// returns `null` otherwise so the UI can display a relevant emoji instead.
  static String? dedicatedAssetFor(String name) {
    final trimmed = name.trim();
    final exact = _observanceAssets[trimmed];
    if (exact != null) return exact;
    final lower = trimmed.toLowerCase();

    if (lower.contains('diwali') || lower.contains('deepavali')) {
      return 'assets/images/obs_diwali.jpg';
    }
    if (lower.contains('pongal')) {
      return 'assets/images/obs_thai_pongal.jpg';
    }
    if (lower.contains('thai poosam') || lower.contains('thaipusam')) {
      return 'assets/images/obs_thai_poosam.jpg';
    }
    if (lower.contains('tamil new year') || lower.contains('puthandu')) {
      return 'assets/images/obs_tamil_new_year.jpg';
    }
    if (lower.contains('vinayagar') || lower.contains('chathurthi')) {
      return 'assets/images/obs_vinayaka_chaturthi.jpg';
    }
    if (lower.contains('shivaratri') || lower.contains('shivarathiri')) {
      return 'assets/images/obs_maha_shivarathiri.jpg';
    }
    if (lower.contains('amavasai')) {
      return 'assets/images/obs_amavasai.jpg';
    }
    if (lower.contains('pournami')) {
      return 'assets/images/obs_pournami.jpg';
    }
    if (lower.contains('christmas')) {
      return 'assets/images/obs_christmas.jpg';
    }
    if (lower.contains('good friday')) {
      return 'assets/images/obs_good_friday.jpg';
    }
    if (lower.contains('ramzan') ||
        lower.contains('eid') ||
        lower.contains('bakrid') ||
        lower.contains('muharram') ||
        lower.contains('milad')) {
      return 'assets/images/obs_eid.jpg';
    }
    if (lower.contains('krishna')) {
      return 'assets/images/obs_krishna_jayanthi.jpg';
    }
    if (lower.contains('ayudha') ||
        lower.contains('saraswathi') ||
        lower.contains('vijaya dasami')) {
      return 'assets/images/obs_ayudha_pooja.jpg';
    }
    if (lower.contains('republic') || lower.contains('independence')) {
      return 'assets/images/obs_india_national.jpg';
    }
    return null;
  }

  /// Returns a respectful, relevant emoji for holidays/festivals without a
  /// dedicated bundled photo.
  static String emojiFor(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('christmas')) return '🎄';
    if (lower.contains('good friday')) return '✝️';
    if (lower.contains('ramzan') ||
        lower.contains('eid') ||
        lower.contains('bakrid') ||
        lower.contains('muharram') ||
        lower.contains('milad')) {
      return '🕌';
    }
    if (lower.contains('mahavir')) return '🙏';
    if (lower.contains('republic') || lower.contains('independence')) {
      return '🇮🇳';
    }
    if (lower.contains('gandhi')) return '🕊️';
    if (lower.contains('may day')) return '👷';
    if (lower.contains('bank')) return '🏛️';
    if (lower.contains("new year's day")) return '🎊';
    if (lower.contains('thiruvalluvar')) return '📖';
    if (lower.contains('uzhavar')) return '🌾';
    if (lower.contains('krishna')) return '🦚';
    if (lower.contains('ayudha') || lower.contains('saraswathi')) return '📚';
    if (lower.contains('vijaya dasami')) return '🏹';
    if (lower.contains('ugadi') || lower.contains('telugu new year')) {
      return '🌺';
    }
    if (lower.contains('ambedkar')) return '⚖️';
    return '🪔';
  }

  /// Artwork for a single observance or holiday name (uses dedicated artwork
  /// when available, otherwise falls back to a stable heritage scene).
  static String assetForObservance(String name) {
    final dedicated = dedicatedAssetFor(name);
    if (dedicated != null) return dedicated;
    final trimmed = name.trim();
    final keyword = _keywordAsset([trimmed]);
    if (keyword != null) return keyword;
    var seed = 0;
    for (final unit in trimmed.codeUnits) {
      seed = (seed * 31 + unit) & 0x7fffffff;
    }
    return _defaultScenes[seed % _defaultScenes.length];
  }

  /// Selects the artwork for [date] from the day's [observances]:
  /// festival days get a matching scene, plain days rotate through the
  /// heritage scenes by date so every date shows a different picture.
  static String headerAssetForDay(DateTime date, List<String> observances) {
    final ordered = [
      ...observances.where(isMajorFestival),
      ...observances.where((o) => !isMajorFestival(o)),
    ];
    for (final o in ordered) {
      final exact = _observanceAssets[o.trim()];
      if (exact != null) return exact;
    }
    return _keywordAsset(ordered) ?? _sceneForDate(date);
  }
}
