import 'package:flutter_test/flutter_test.dart';
import 'package:tamilcalendar/core/utils/date_time_utils.dart';

void main() {
  group('DateTimeUtils.isWithinWindow', () {
    test('returns true when now is inside window and false at end', () {
      const start = '2026-12-18T10:40:00+05:30';
      const end = '2026-12-18T12:05:00+05:30';

      final atStart = DateTime.parse('2026-12-18T10:40:00+05:30');
      final inside = DateTime.parse('2026-12-18T11:15:00+05:30');
      final atEnd = DateTime.parse('2026-12-18T12:05:00+05:30');
      final before = DateTime.parse('2026-12-18T10:39:59+05:30');

      expect(DateTimeUtils.isWithinWindow(atStart, start, end), isTrue);
      expect(DateTimeUtils.isWithinWindow(inside, start, end), isTrue);
      expect(DateTimeUtils.isWithinWindow(atEnd, start, end), isFalse);
      expect(DateTimeUtils.isWithinWindow(before, start, end), isFalse);
    });

    test('handles midnight-crossing windows and null/invalid inputs', () {
      const start = '2026-12-18T23:30:00+05:30';
      const end = '2026-12-19T01:15:00+05:30';

      final afterMidnight = DateTime.parse('2026-12-19T00:30:00+05:30');
      expect(DateTimeUtils.isWithinWindow(afterMidnight, start, end), isTrue);
      expect(DateTimeUtils.isWithinWindow(afterMidnight, null, end), isFalse);
      expect(DateTimeUtils.isWithinWindow(afterMidnight, start, 'bad'), isFalse);
    });
  });

  group('DateTimeUtils formatting and clamping', () {
    test('formats ISO dates and wall-clock 12h times', () {
      expect(DateTimeUtils.toIsoDate(DateTime(2026, 1, 5)), '2026-01-05');
      expect(
        DateTimeUtils.parseIsoDate('2027-04-14'),
        DateTime(2027, 4, 14),
      );
      expect(
        DateTimeUtils.formatTime('2026-12-18T06:24:23+05:30'),
        '06:24 AM',
      );
      expect(
        DateTimeUtils.formatTime('2026-12-18T00:05:00+05:30'),
        '12:05 AM',
      );
      expect(
        DateTimeUtils.formatTime('2026-12-18T12:00:00+05:30'),
        '12:00 PM',
      );
      expect(DateTimeUtils.formatTime(null), '—');
    });

    test('clamps dates to supported range', () {
      final min = DateTime(2026, 1, 1);
      final max = DateTime(2028, 12, 31);
      expect(DateTimeUtils.clampDate(DateTime(2025, 6, 1), min, max), min);
      expect(DateTimeUtils.clampDate(DateTime(2029, 6, 1), min, max), max);
      expect(
        DateTimeUtils.clampDate(DateTime(2027, 5, 10, 14, 30), min, max),
        DateTime(2027, 5, 10),
      );
    });
  });

  group('DateTimeUtils.calculateAge', () {
    test('computes exact years, months, and days across month boundaries', () {
      expect(
        DateTimeUtils.calculateAge(
          DateTime(1993, 5, 14),
          DateTime(2026, 12, 18),
        ),
        (33, 7, 4),
      );
      expect(
        DateTimeUtils.calculateAge(
          DateTime(2000, 12, 25),
          DateTime(2026, 12, 18),
        ),
        (25, 11, 23),
      );
      expect(
        DateTimeUtils.calculateAge(
          DateTime(2030, 1, 1),
          DateTime(2026, 12, 18),
        ),
        (0, 0, 0),
      );
    });
  });
}
