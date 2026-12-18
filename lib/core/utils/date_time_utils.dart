import 'package:intl/intl.dart';

/// Utilities for formatting ISO-8601 timestamps and dates from SQLite.
class DateTimeUtils {
  DateTimeUtils._();

  static final DateFormat _isoDateFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _displayDateFormat = DateFormat('EEE, dd MMM yyyy');
  static final DateFormat _shortDateFormat = DateFormat('dd MMM');

  /// Converts a [DateTime] to `YYYY-MM-DD` for SQLite queries.
  static String toIsoDate(DateTime date) {
    return _isoDateFormat.format(DateTime(date.year, date.month, date.day));
  }

  /// Parses a `YYYY-MM-DD` string into a local [DateTime] at midnight.
  static DateTime parseIsoDate(String isoDate) {
    final parts = isoDate.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// Formats a [DateTime] as `Fri, 18 Dec 2026`.
  static String formatDisplayDate(DateTime date) {
    return _displayDateFormat.format(date);
  }

  /// Formats a `YYYY-MM-DD` string as `18 Dec`.
  static String formatShortDate(String isoDate) {
    return _shortDateFormat.format(parseIsoDate(isoDate));
  }

  /// Formats an ISO-8601 timestamp (e.g. `2026-12-18T06:24:23+05:30`)
  /// into 12-hour `06:24 AM` format, preserving the wall-clock time stored
  /// in the database for the location's timezone.
  static String formatTime(String? isoTimestamp, {String fallback = '—'}) {
    if (isoTimestamp == null || isoTimestamp.trim().isEmpty) {
      return fallback;
    }
    final match = RegExp(r'T(\d{2}):(\d{2})').firstMatch(isoTimestamp);
    if (match == null) {
      return isoTimestamp;
    }
    final hour24 = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final hh = hour12.toString().padLeft(2, '0');
    final mm = minute.toString().padLeft(2, '0');
    return '$hh:$mm $period';
  }

  /// Formats a start-end ISO timestamp pair as `10:40 AM – 12:05 PM`.
  static String formatTimeRange(String? startIso, String? endIso) {
    final start = formatTime(startIso);
    final end = formatTime(endIso);
    if (start == '—' && end == '—') return '—';
    return '$start – $end';
  }

  /// Normalizes a [DateTime] to date-only (midnight).
  static DateTime dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// Returns `true` if [now] falls within the ISO-8601 [startIso]..[endIso]
  /// interval (comparing wall-clock date & time).
  static bool isWithinWindow(DateTime now, String? startIso, String? endIso) {
    if (startIso == null || endIso == null) return false;
    final start = DateTime.tryParse(startIso);
    final end = DateTime.tryParse(endIso);
    if (start == null || end == null) return false;
    final utcNow = now.toUtc();
    return !utcNow.isBefore(start.toUtc()) && utcNow.isBefore(end.toUtc());
  }

  /// Clamps [date] (normalized to midnight) to `[min, max]`.
  static DateTime clampDate(DateTime date, DateTime min, DateTime max) {
    final d = dateOnly(date);
    if (d.isBefore(min)) return min;
    if (d.isAfter(max)) return max;
    return d;
  }

  /// Calculates exact `(years, months, days)` between [birthDate] and [today].
  static (int, int, int) calculateAge(DateTime birthDate, DateTime today) {
    var years = today.year - birthDate.year;
    var months = today.month - birthDate.month;
    var days = today.day - birthDate.day;
    if (days < 0) {
      final prevMonth = DateTime(today.year, today.month, 0);
      days += prevMonth.day;
      months--;
    }
    if (months < 0) {
      months += 12;
      years--;
    }
    if (years < 0) return (0, 0, 0);
    return (years, months, days);
  }
}
