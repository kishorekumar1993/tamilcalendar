import '../../core/database/panchangam_database.dart';
import '../../core/utils/date_time_utils.dart';
import '../models/daily_panchangam_model.dart';
import '../models/holiday_model.dart';
import '../models/location_model.dart';
import '../models/observance_model.dart';
import '../models/subha_muhurtham_model.dart';
import '../models/timeline_event_model.dart';

/// Repository for reading Panchangam data, locations, timeline events,
/// and observances from the local SQLite database.
class PanchangamRepository {
  PanchangamRepository(this._databaseHelper);

  final PanchangamDatabase _databaseHelper;

  List<LocationModel>? _cachedLocations;
  Map<String, String>? _cachedMetadata;
  final Map<String, DailyPanchangamModel> _dailyCache = {};

  /// Returns all configured locations from the `locations` table.
  Future<List<LocationModel>> getLocations() async {
    if (_cachedLocations != null) {
      return _cachedLocations!;
    }
    final db = await _databaseHelper.database;
    final rows = await db.query('locations', orderBy: 'id ASC');
    _cachedLocations = rows.map(LocationModel.fromMap).toList(growable: false);
    return _cachedLocations!;
  }

  /// Returns key-value metadata from the `metadata` table.
  Future<Map<String, String>> getMetadata() async {
    if (_cachedMetadata != null) {
      return _cachedMetadata!;
    }
    final db = await _databaseHelper.database;
    final rows = await db.query('metadata');
    _cachedMetadata = {
      for (final row in rows) row['key'] as String: row['value'] as String,
    };
    return _cachedMetadata!;
  }

  /// Fetches a complete daily Panchangam record (with observances and timeline
  /// events) for [locationId] and [date]. Returns `null` if not in database.
  Future<DailyPanchangamModel?> getDailyPanchangam({
    required int locationId,
    required DateTime date,
  }) async {
    final dateStr = DateTimeUtils.toIsoDate(date);
    final cacheKey = '$locationId:$dateStr';
    final cached = _dailyCache[cacheKey];
    if (cached != null) {
      return cached;
    }

    final db = await _databaseHelper.database;
    final dailyRows = await db.query(
      'daily_panchangam',
      where: 'location_id = ? AND date = ?',
      whereArgs: [locationId, dateStr],
      limit: 1,
    );

    if (dailyRows.isEmpty) {
      return null;
    }

    final obsRows = await db.query(
      'observances',
      columns: ['name'],
      where: 'location_id = ? AND date = ?',
      whereArgs: [locationId, dateStr],
    );
    final observances =
        obsRows.map((r) => r['name'] as String).toList(growable: false);

    final timelineRows = await db.query(
      'timeline_events',
      where: 'location_id = ? AND date = ?',
      whereArgs: [locationId, dateStr],
      orderBy: 'id ASC',
    );
    final timelineEvents =
        timelineRows.map(TimelineEventModel.fromMap).toList(growable: false);

    final model = DailyPanchangamModel.fromMap(
      dailyRows.first,
      observances: observances,
      timelineEvents: timelineEvents,
    );
    _dailyCache[cacheKey] = model;
    return model;
  }

  /// Fetches all daily records for a Gregorian month (`YYYY-MM`) with their
  /// observances attached, for fast monthly calendar rendering.
  Future<List<DailyPanchangamModel>> getMonthPanchangam({
    required int locationId,
    required int year,
    required int month,
  }) async {
    final prefix = '$year-${month.toString().padLeft(2, '0')}-%';
    final db = await _databaseHelper.database;

    final dailyRows = await db.query(
      'daily_panchangam',
      where: 'location_id = ? AND date LIKE ?',
      whereArgs: [locationId, prefix],
      orderBy: 'date ASC',
    );

    final obsRows = await db.query(
      'observances',
      columns: ['date', 'name'],
      where: 'location_id = ? AND date LIKE ?',
      whereArgs: [locationId, prefix],
      orderBy: 'date ASC, name ASC',
    );

    final obsByDate = <String, List<String>>{};
    for (final row in obsRows) {
      final d = row['date'] as String;
      final n = row['name'] as String;
      obsByDate.putIfAbsent(d, () => []).add(n);
    }

    return dailyRows.map((row) {
      final dateStr = row['date'] as String;
      return DailyPanchangamModel.fromMap(
        row,
        observances: obsByDate[dateStr] ?? const [],
      );
    }).toList(growable: false);
  }

  /// Returns upcoming observances strictly after [fromDate] (or on/after if
  /// [includeFromDate] is true) for [locationId].
  Future<List<ObservanceModel>> getUpcomingObservances({
    required int locationId,
    required DateTime fromDate,
    bool includeFromDate = false,
    int limit = 10,
  }) async {
    final dateStr = DateTimeUtils.toIsoDate(fromDate);
    final op = includeFromDate ? '>=' : '>';
    final db = await _databaseHelper.database;
    final rows = await db.rawQuery(
      '''
      SELECT o.location_id, o.date, o.name,
             d.tithi_name, d.tithi_paksha, d.tamil_month_name, d.tamil_day
      FROM observances o
      INNER JOIN daily_panchangam d
        ON d.location_id = o.location_id AND d.date = o.date
      WHERE o.location_id = ? AND o.date $op ?
      ORDER BY o.date ASC, o.name ASC
      LIMIT ?
      ''',
      [locationId, dateStr, limit],
    );
    return rows.map(ObservanceModel.fromMap).toList(growable: false);
  }

  /// Returns all observances in the database for [locationId], joined with
  /// daily Panchangam Tithi and Tamil date metadata.
  Future<List<ObservanceModel>> getAllObservances({
    required int locationId,
  }) async {
    final db = await _databaseHelper.database;
    final rows = await db.rawQuery(
      '''
      SELECT o.location_id, o.date, o.name,
             d.tithi_name, d.tithi_paksha, d.tamil_month_name, d.tamil_day
      FROM observances o
      INNER JOIN daily_panchangam d
        ON d.location_id = o.location_id AND d.date = o.date
      WHERE o.location_id = ?
      ORDER BY o.date ASC, o.name ASC
      ''',
      [locationId],
    );
    return rows.map(ObservanceModel.fromMap).toList(growable: false);
  }

  /// Returns National, Government, and Religious holidays from `holidays`.
  Future<List<HolidayModel>> getHolidays({String? category}) async {
    final db = await _databaseHelper.database;
    final rows = await db.query(
      'holidays',
      where: category != null ? 'category = ?' : null,
      whereArgs: category != null ? [category] : null,
      orderBy: 'date ASC, id ASC',
    );
    return rows.map(HolidayModel.fromMap).toList(growable: false);
  }

  /// Returns all Subha Muhurtham occasion categories.
  Future<List<MuhurthamCategoryModel>> getMuhurthamCategories() async {
    final db = await _databaseHelper.database;
    final rows = await db.query('muhurtham_categories', orderBy: 'rowid ASC');
    return rows.map(MuhurthamCategoryModel.fromMap).toList(growable: false);
  }

  /// Returns available Muhurtham dates for [categorySlug] joined with
  /// `daily_panchangam` for [locationId].
  Future<List<MuhurthamDateModel>> getMuhurthamDates({
    required String categorySlug,
    required int locationId,
  }) async {
    final db = await _databaseHelper.database;
    final rows = await db.rawQuery(
      '''
      SELECT m.id, m.category_slug, m.date, m.tradition, m.reason_en, m.reason_ta, m.source,
             d.weekday_tamil, d.tamil_month_name, d.tamil_day,
             d.nakshatra_name, d.tithi_name, d.tithi_paksha,
             d.rahu_kalam_start, d.rahu_kalam_end, d.abhijit_start, d.abhijit_end
      FROM muhurtham_dates m
      LEFT JOIN daily_panchangam d
        ON d.location_id = ? AND d.date = m.date
      WHERE m.category_slug = ?
      ORDER BY m.date ASC
      ''',
      [locationId, categorySlug],
    );
    return rows.map(MuhurthamDateModel.fromMap).toList(growable: false);
  }
}
