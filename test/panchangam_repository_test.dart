import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tamilcalendar/core/database/panchangam_database.dart';
import 'package:tamilcalendar/data/repositories/panchangam_repository.dart';

void main() {
  sqfliteFfiInit();

  late Database db;
  late PanchangamRepository repo;

  setUpAll(() async {
    final dbPath = p.join(
      Directory.current.path,
      'assets',
      'db',
      'panchangam_2026.db',
    );
    db = await databaseFactoryFfi.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(readOnly: true),
    );
    repo = PanchangamRepository(PanchangamDatabase(overrideDatabase: db));
  });

  tearDownAll(() async {
    await db.close();
  });

  test('loads Chennai and Avadi locations', () async {
    final locations = await repo.getLocations();
    expect(locations.length, 2);
    expect(locations.map((l) => l.city), containsAll(['Chennai', 'Avadi']));
  });

  test('loads exact Panchangam values for 2026-12-18 (Chennai)', () async {
    final day = await repo.getDailyPanchangam(
      locationId: 1,
      date: DateTime(2026, 12, 18),
    );
    expect(day, isNotNull);
    expect(day!.tamilYearName, 'பராபவ');
    expect(day.tamilMonthName, 'மார்கழி');
    expect(day.tamilDay, 3);
    expect(day.weekdayTamil, 'வெள்ளிக்கிழமை');
    expect(day.tithiName, 'நவமி');
    expect(day.nakshatraName, 'உத்திரட்டாதி');
    expect(day.yogaName, 'வியதீபாதம்');
    expect(day.karanaName, 'பாலவம்');
    expect(day.timelineEvents, isNotEmpty);
  });

  test('verifies all 365 dates in 2026 load for Chennai and Avadi', () async {
    final locations = await repo.getLocations();
    for (final loc in locations) {
      var date = DateTime(2026, 1, 1);
      var count = 0;
      while (date.year == 2026) {
        final day = await repo.getDailyPanchangam(
          locationId: loc.id,
          date: date,
        );
        expect(day, isNotNull, reason: 'Missing ${loc.city} on $date');
        count++;
        date = date.add(const Duration(days: 1));
      }
      expect(count, 365);
    }
  });

  test('loads upcoming observances from SQLite', () async {
    final upcoming = await repo.getUpcomingObservances(
      locationId: 1,
      fromDate: DateTime(2026, 1, 1),
      limit: 5,
    );
    expect(upcoming.length, 5);
    expect(upcoming.first.name, isNotEmpty);
  });

  test('loads monthly Panchangam and all observances for 2026', () async {
    final decDays = await repo.getMonthPanchangam(
      locationId: 1,
      year: 2026,
      month: 12,
    );
    expect(decDays.length, 31);

    final allObs = await repo.getAllObservances(locationId: 1);
    expect(allObs.length, 249);
  });
}
