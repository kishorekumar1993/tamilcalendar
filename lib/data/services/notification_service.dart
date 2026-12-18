import 'package:shared_preferences/shared_preferences.dart';

/// Notification preference keys for Section 10.
class NotificationPreferences {
  const NotificationPreferences({
    this.dailyReminder = false,
    this.upcomingFestivals = true,
    this.ekadashi = true,
    this.pradosham = true,
    this.pournami = true,
    this.amavasai = true,
  });

  final bool dailyReminder;
  final bool upcomingFestivals;
  final bool ekadashi;
  final bool pradosham;
  final bool pournami;
  final bool amavasai;

  static const _kDaily = 'notif_daily_reminder';
  static const _kFestivals = 'notif_upcoming_festivals';
  static const _kEkadashi = 'notif_ekadashi';
  static const _kPradosham = 'notif_pradosham';
  static const _kPournami = 'notif_pournami';
  static const _kAmavasai = 'notif_amavasai';

  factory NotificationPreferences.fromPrefs(SharedPreferences prefs) {
    return NotificationPreferences(
      dailyReminder: prefs.getBool(_kDaily) ?? false,
      upcomingFestivals: prefs.getBool(_kFestivals) ?? true,
      ekadashi: prefs.getBool(_kEkadashi) ?? true,
      pradosham: prefs.getBool(_kPradosham) ?? true,
      pournami: prefs.getBool(_kPournami) ?? true,
      amavasai: prefs.getBool(_kAmavasai) ?? true,
    );
  }

  Future<void> save(SharedPreferences prefs) async {
    await prefs.setBool(_kDaily, dailyReminder);
    await prefs.setBool(_kFestivals, upcomingFestivals);
    await prefs.setBool(_kEkadashi, ekadashi);
    await prefs.setBool(_kPradosham, pradosham);
    await prefs.setBool(_kPournami, pournami);
    await prefs.setBool(_kAmavasai, amavasai);
  }

  NotificationPreferences copyWith({
    bool? dailyReminder,
    bool? upcomingFestivals,
    bool? ekadashi,
    bool? pradosham,
    bool? pournami,
    bool? amavasai,
  }) {
    return NotificationPreferences(
      dailyReminder: dailyReminder ?? this.dailyReminder,
      upcomingFestivals: upcomingFestivals ?? this.upcomingFestivals,
      ekadashi: ekadashi ?? this.ekadashi,
      pradosham: pradosham ?? this.pradosham,
      pournami: pournami ?? this.pournami,
      amavasai: amavasai ?? this.amavasai,
    );
  }
}

/// Service abstraction for scheduling local Panchangam & observance reminders.
abstract class NotificationService {
  Future<void> initialize();
  Future<void> syncSchedules(NotificationPreferences prefs);
}

class LocalNotificationService implements NotificationService {
  @override
  Future<void> initialize() async {
    // Hook for flutter_local_notifications initialization.
  }

  @override
  Future<void> syncSchedules(NotificationPreferences prefs) async {
    // Hook to schedule/cancel daily & observance notifications based on prefs.
  }
}
