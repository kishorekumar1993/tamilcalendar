/// Supported UI languages.
enum AppLanguage { tamil, english }

/// Application-wide constants for the Tamil Panchangam app.
class AppConstants {
  AppConstants._();

  static const String appNameEnglish = 'Tamil Panchangam';
  static const String appNameTamil = 'தமிழ் பஞ்சாங்கம்';

  static const String dbAssetPath = 'assets/db/panchangam_2026.db';
  static const String dbFileName = 'panchangam_2026_2029_v2.db';
  static const int dbAssetVersion = 2;

  static const String defaultCity = 'Chennai';
  static const int minSupportedYear = 2026;
  static const int maxSupportedYear = 2029;

  static final DateTime minSupportedDate = DateTime(2026, 1, 1);
  static final DateTime maxSupportedDate = DateTime(2029, 12, 31);

  static const String prefLanguageKey = 'app_language';
  static const String prefLocationIdKey = 'default_location_id';
  static const String prefThemeModeKey = 'app_theme_mode';
  static const String prefDbVersionKey = 'bundled_db_version';
}
