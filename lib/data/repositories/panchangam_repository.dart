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
  final Map<String, List<DailyPanchangamModel>> _monthCache = {};
  final Map<int, List<ObservanceModel>> _allObservancesCache = {};
  final Map<String, List<HolidayModel>> _holidaysCache = {};
  List<MuhurthamCategoryModel>? _cachedMuhurthamCategories;
  Map<String, int>? _cachedMuhurthamCounts;
  final Map<String, List<MuhurthamDateModel>> _muhurthamDatesCache = {};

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

    final results = await Future.wait([
      db.query(
        'observances',
        columns: ['name'],
        where: 'location_id = ? AND date = ?',
        whereArgs: [locationId, dateStr],
      ),
      db.query(
        'timeline_events',
        where: 'location_id = ? AND date = ?',
        whereArgs: [locationId, dateStr],
        orderBy: 'id ASC',
      ),
    ]);
    final observances =
        results[0].map((r) => r['name'] as String).toList(growable: false);
    final timelineEvents =
        results[1].map(TimelineEventModel.fromMap).toList(growable: false);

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
    final monthKey = '$locationId:$year:${month.toString().padLeft(2, '0')}';
    final cached = _monthCache[monthKey];
    if (cached != null) {
      return cached;
    }

    final prefix = '$year-${month.toString().padLeft(2, '0')}-%';
    final db = await _databaseHelper.database;

    final results = await Future.wait([
      db.query(
        'daily_panchangam',
        where: 'location_id = ? AND date LIKE ?',
        whereArgs: [locationId, prefix],
        orderBy: 'date ASC',
      ),
      db.query(
        'observances',
        columns: ['date', 'name'],
        where: 'location_id = ? AND date LIKE ?',
        whereArgs: [locationId, prefix],
        orderBy: 'date ASC, name ASC',
      ),
    ]);

    final dailyRows = results[0];
    final obsRows = results[1];

    final obsByDate = <String, List<String>>{};
    for (final row in obsRows) {
      final d = row['date'] as String;
      final n = row['name'] as String;
      obsByDate.putIfAbsent(d, () => []).add(n);
    }

    final list = dailyRows.map((row) {
      final dateStr = row['date'] as String;
      return DailyPanchangamModel.fromMap(
        row,
        observances: obsByDate[dateStr] ?? const [],
      );
    }).toList(growable: false);
    _monthCache[monthKey] = list;
    return list;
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
    final cached = _allObservancesCache[locationId];
    if (cached != null) {
      return cached;
    }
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
    final list = rows.map(ObservanceModel.fromMap).toList(growable: false);
    _allObservancesCache[locationId] = list;
    return list;
  }

  /// Returns National, Government, and Religious holidays from `holidays`.
  Future<List<HolidayModel>> getHolidays({String? category}) async {
    final key = category ?? '__all__';
    final cached = _holidaysCache[key];
    if (cached != null) {
      return cached;
    }
    final db = await _databaseHelper.database;
    final rows = await db.query(
      'holidays',
      where: category != null ? 'category = ?' : null,
      whereArgs: category != null ? [category] : null,
      orderBy: 'date ASC, id ASC',
    );
    final list = rows.map(HolidayModel.fromMap).toList(growable: false);
    _holidaysCache[key] = list;
    return list;
  }

  /// Returns all Subha Muhurtham occasion categories.
  Future<List<MuhurthamCategoryModel>> getMuhurthamCategories() async {
    if (_cachedMuhurthamCategories != null) {
      return _cachedMuhurthamCategories!;
    }
    final db = await _databaseHelper.database;
    final rows = await db.query('muhurtham_categories', orderBy: 'rowid ASC');
    _cachedMuhurthamCategories =
        rows.map(MuhurthamCategoryModel.fromMap).toList(growable: false);
    return _cachedMuhurthamCategories!;
  }

  /// Returns SQLite date counts grouped by `category_slug`.
  Future<Map<String, int>> getMuhurthamCategoryCounts() async {
    if (_cachedMuhurthamCounts != null) {
      return _cachedMuhurthamCounts!;
    }
    final db = await _databaseHelper.database;
    final rows = await db.rawQuery(
      'SELECT category_slug, COUNT(*) AS cnt FROM muhurtham_dates GROUP BY category_slug',
    );
    _cachedMuhurthamCounts = {
      for (final row in rows)
        row['category_slug'] as String: (row['cnt'] as num).toInt(),
    };
    return _cachedMuhurthamCounts!;
  }

  /// Returns available Muhurtham dates for [categorySlug] joined with
  /// `daily_panchangam` for [locationId].
  Future<List<MuhurthamDateModel>> getMuhurthamDates({
    required String categorySlug,
    required int locationId,
  }) async {
    final key = '$locationId:$categorySlug';
    final cached = _muhurthamDatesCache[key];
    if (cached != null) {
      return cached;
    }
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
    final list = rows.map(MuhurthamDateModel.fromMap).toList(growable: false);
    _muhurthamDatesCache[key] = list;
    return list;
  }
}
