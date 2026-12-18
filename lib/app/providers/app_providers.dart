import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/database/panchangam_database.dart';
import '../../core/utils/date_time_utils.dart';
import '../../data/models/daily_panchangam_model.dart';
import '../../data/models/holiday_model.dart';
import '../../data/models/location_model.dart';
import '../../data/models/observance_model.dart';
import '../../data/models/subha_muhurtham_model.dart';
import '../../data/repositories/panchangam_repository.dart';
import '../../data/services/ad_service.dart';
import '../../data/services/notification_service.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden in main.dart');
});

final panchangamDatabaseProvider = Provider<PanchangamDatabase>((ref) {
  final db = PanchangamDatabase();
  ref.onDispose(db.close);
  return db;
});

final panchangamRepositoryProvider = Provider<PanchangamRepository>((ref) {
  return PanchangamRepository(ref.watch(panchangamDatabaseProvider));
});

final adServiceProvider = Provider<AdService>((ref) => PlaceholderAdService());

final notificationServiceProvider =
    Provider<NotificationService>((ref) => LocalNotificationService());

/// Available locations from SQLite (`Chennai`, `Avadi`).
final locationsProvider = FutureProvider<List<LocationModel>>((ref) async {
  return ref.watch(panchangamRepositoryProvider).getLocations();
});

/// Database metadata (`schema_version`, `calculation`, `ayanamsa`, `updated_at`).
final dbMetadataProvider = FutureProvider<Map<String, String>>((ref) async {
  return ref.watch(panchangamRepositoryProvider).getMetadata();
});

/// Selected location ID persisted in SharedPreferences (defaults to Chennai = 1).
class SelectedLocationIdNotifier extends Notifier<int> {
  @override
  int build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getInt(AppConstants.prefLocationIdKey) ?? 1;
  }

  Future<void> setLocationId(int id) async {
    state = id;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(AppConstants.prefLocationIdKey, id);
  }
}

final selectedLocationIdProvider =
    NotifierProvider<SelectedLocationIdNotifier, int>(
  SelectedLocationIdNotifier.new,
);

final selectedLocationProvider = Provider<LocationModel?>((ref) {
  final locationsAsync = ref.watch(locationsProvider);
  final selectedId = ref.watch(selectedLocationIdProvider);
  return locationsAsync.whenOrNull(
    data: (locations) {
      if (locations.isEmpty) return null;
      return locations.firstWhere(
        (loc) => loc.id == selectedId,
        orElse: () => locations.first,
      );
    },
  );
});

/// Selected date across Home / Detailed Panchangam / Muhurtham, clamped to 2026.
class SelectedDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTimeUtils.dateOnly(DateTime.now());
    if (now.isBefore(AppConstants.minSupportedDate)) {
      return AppConstants.minSupportedDate;
    }
    if (now.isAfter(AppConstants.maxSupportedDate)) {
      return AppConstants.maxSupportedDate;
    }
    return now;
  }

  void setDate(DateTime date) {
    final normalized = DateTimeUtils.dateOnly(date);
    if (normalized.isBefore(AppConstants.minSupportedDate) ||
        normalized.isAfter(AppConstants.maxSupportedDate)) {
      return;
    }
    state = normalized;
  }

  void previousDay() => setDate(state.subtract(const Duration(days: 1)));

  void nextDay() => setDate(state.add(const Duration(days: 1)));

  void goToToday() => state = build();
}

final selectedDateProvider = NotifierProvider<SelectedDateNotifier, DateTime>(
  SelectedDateNotifier.new,
);

/// Selected month (`DateTime(year, month, 1)`) in 2026..2028 for Tamil Calendar.
class CalendarMonthNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final d = ref.read(selectedDateProvider);
    return DateTime(d.year, d.month, 1);
  }

  void setYearMonth(int year, int month) {
    if (year < AppConstants.minSupportedYear ||
        year > AppConstants.maxSupportedYear ||
        month < 1 ||
        month > 12) {
      return;
    }
    state = DateTime(year, month, 1);
  }

  void setYear(int year) => setYearMonth(year, state.month);

  void setMonth(int month) => setYearMonth(state.year, month);

  void previousMonth() {
    if (state.year == AppConstants.minSupportedYear && state.month == 1) {
      return;
    }
    state = state.month == 1
        ? DateTime(state.year - 1, 12, 1)
        : DateTime(state.year, state.month - 1, 1);
  }

  void nextMonth() {
    if (state.year == AppConstants.maxSupportedYear && state.month == 12) {
      return;
    }
    state = state.month == 12
        ? DateTime(state.year + 1, 1, 1)
        : DateTime(state.year, state.month + 1, 1);
  }

  void goToCurrentMonth() {
    final now = DateTimeUtils.dateOnly(DateTime.now());
    final clamped = now.isBefore(AppConstants.minSupportedDate)
        ? AppConstants.minSupportedDate
        : (now.isAfter(AppConstants.maxSupportedDate)
            ? AppConstants.maxSupportedDate
            : now);
    state = DateTime(clamped.year, clamped.month, 1);
  }
}

final calendarMonthProvider = NotifierProvider<CalendarMonthNotifier, DateTime>(
  CalendarMonthNotifier.new,
);

/// App language preference (Tamil / English).
class LanguageNotifier extends Notifier<AppLanguage> {
  @override
  AppLanguage build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(AppConstants.prefLanguageKey);
    return raw == 'english' ? AppLanguage.english : AppLanguage.tamil;
  }

  Future<void> setLanguage(AppLanguage lang) async {
    state = lang;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(
      AppConstants.prefLanguageKey,
      lang == AppLanguage.english ? 'english' : 'tamil',
    );
  }
}

final languageProvider = NotifierProvider<LanguageNotifier, AppLanguage>(
  LanguageNotifier.new,
);

/// Theme mode preference (System / Light / Dark).
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(AppConstants.prefThemeModeKey);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(AppConstants.prefThemeModeKey, mode.name);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

/// Notification preferences persisted in SharedPreferences.
class NotificationPrefsNotifier extends Notifier<NotificationPreferences> {
  @override
  NotificationPreferences build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return NotificationPreferences.fromPrefs(prefs);
  }

  Future<void> update(NotificationPreferences next) async {
    state = next;
    final prefs = ref.read(sharedPreferencesProvider);
    await next.save(prefs);
    await ref.read(notificationServiceProvider).syncSchedules(next);
  }
}

final notificationPrefsProvider =
    NotifierProvider<NotificationPrefsNotifier, NotificationPreferences>(
  NotificationPrefsNotifier.new,
);

/// Daily Panchangam for the currently selected location & date.
final dailyPanchangamProvider =
    FutureProvider<DailyPanchangamModel?>((ref) async {
  final repo = ref.watch(panchangamRepositoryProvider);
  final locationId = ref.watch(selectedLocationIdProvider);
  final date = ref.watch(selectedDateProvider);
  return repo.getDailyPanchangam(locationId: locationId, date: date);
});

/// Monthly Panchangam records for the currently selected location & calendar month.
final monthPanchangamProvider =
    FutureProvider<List<DailyPanchangamModel>>((ref) async {
  final repo = ref.watch(panchangamRepositoryProvider);
  final locationId = ref.watch(selectedLocationIdProvider);
  final ym = ref.watch(calendarMonthProvider);
  return repo.getMonthPanchangam(
    locationId: locationId,
    year: ym.year,
    month: ym.month,
  );
});

/// Upcoming observances strictly after the selected date.
final upcomingObservancesProvider =
    FutureProvider<List<ObservanceModel>>((ref) async {
  final repo = ref.watch(panchangamRepositoryProvider);
  final locationId = ref.watch(selectedLocationIdProvider);
  final date = ref.watch(selectedDateProvider);
  return repo.getUpcomingObservances(
    locationId: locationId,
    fromDate: date,
    limit: 5,
  );
});

/// All 2026-2028 observances for the currently selected location.
final allObservancesProvider =
    FutureProvider<List<ObservanceModel>>((ref) async {
  final repo = ref.watch(panchangamRepositoryProvider);
  final locationId = ref.watch(selectedLocationIdProvider);
  return repo.getAllObservances(locationId: locationId);
});

/// Official National, TN Government, and Religious holidays from `holidays`.
final allHolidaysProvider = FutureProvider<List<HolidayModel>>((ref) async {
  return ref.watch(panchangamRepositoryProvider).getHolidays();
});

/// Subha Muhurtham occasion categories from `muhurtham_categories`.
final muhurthamCategoriesProvider =
    FutureProvider<List<MuhurthamCategoryModel>>((ref) async {
  return ref.watch(panchangamRepositoryProvider).getMuhurthamCategories();
});

/// Date counts per Subha Muhurtham category slug from `muhurtham_dates`.
final muhurthamCategoryCountsProvider =
    FutureProvider<Map<String, int>>((ref) async {
  return ref.watch(panchangamRepositoryProvider).getMuhurthamCategoryCounts();
});

/// Available Muhurtham dates for a given category slug.
final muhurthamDatesProvider =
    FutureProvider.family<List<MuhurthamDateModel>, String>((ref, slug) async {
  final repo = ref.watch(panchangamRepositoryProvider);
  final locationId = ref.watch(selectedLocationIdProvider);
  return repo.getMuhurthamDates(categorySlug: slug, locationId: locationId);
});
