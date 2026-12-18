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

  test('loads Tamil Nadu (Chennai) location', () async {
    final locations = await repo.getLocations();
    expect(locations, isNotEmpty);
    expect(locations.first.city, 'Chennai');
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
    expect(day.nallaNeram, isNotEmpty);
    expect(day.durMuhurtham, isNotEmpty);
    expect(day.varjyam, isNotEmpty);
    expect(day.shoolamDirection, 'மேற்கு');
  });

  test('verifies all 1096 dates from 2026-01-01 to 2028-12-31 load', () async {
    var date = DateTime(2026, 1, 1);
    final end = DateTime(2028, 12, 31);
    var count = 0;
    while (!date.isAfter(end)) {
      final day = await repo.getDailyPanchangam(
        locationId: 1,
        date: date,
      );
      expect(day, isNotNull, reason: 'Missing date $date');
      count++;
      date = date.add(const Duration(days: 1));
    }
    expect(count, 1096);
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

  test('loads monthly Panchangam across 2026-2028 and observances', () async {
    for (final year in [2026, 2027, 2028]) {
      final decDays = await repo.getMonthPanchangam(
        locationId: 1,
        year: year,
        month: 12,
      );
      expect(decDays.length, 31, reason: 'Dec $year should have 31 days');
    }

    final allObs = await repo.getAllObservances(locationId: 1);
    expect(allObs.length, greaterThan(600));

    final national = await repo.getHolidays(category: 'national');
    expect(national.length, 3);
    final govt = await repo.getHolidays(category: 'government');
    expect(govt.length, 23);
    final religious = await repo.getHolidays(category: 'religious');
    expect(religious.length, 18);

    final mCats = await repo.getMuhurthamCategories();
    expect(mCats.length, 11);

    final counts = await repo.getMuhurthamCategoryCounts();
    expect(counts['marriage'], 70);
    expect(counts['housewarming'], 12);

    final meta = await repo.getMetadata();
    expect(meta['schema_version'], isNotEmpty);

    final marriageDates =
        await repo.getMuhurthamDates(categorySlug: 'marriage', locationId: 1);
    expect(marriageDates.length, counts['marriage']);
    expect(marriageDates.first.nakshatraName, isNotNull);

    final housewarmingDates = await repo.getMuhurthamDates(
      categorySlug: 'housewarming',
      locationId: 1,
    );
    expect(housewarmingDates.length, counts['housewarming']);
  });
}
