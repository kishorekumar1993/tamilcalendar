import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../constants/app_constants.dart';

/// Manages opening and provisioning the bundled pre-calculated SQLite database.
class PanchangamDatabase {
  PanchangamDatabase({Database? overrideDatabase}) : _db = overrideDatabase;

  Database? _db;
  Future<Database>? _openFuture;

  Future<Database> get database {
    if (_db != null && _db!.isOpen) {
      return Future.value(_db!);
    }
    return _openFuture ??= _openBundledDatabase().then((db) {
      _db = db;
      _openFuture = null;
      return db;
    }).catchError((Object e) {
      _openFuture = null;
      throw e;
    });
  }

  Future<Database> _openBundledDatabase() async {
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, AppConstants.dbFileName);

    final prefs = await SharedPreferences.getInstance();
    final installedVersion = prefs.getInt(AppConstants.prefDbVersionKey) ?? 0;
    final fileExists = await File(dbPath).exists();

    if (!fileExists || installedVersion < AppConstants.dbAssetVersion) {
      await _provisionFromAsset(dbPath, prefs);
    }

    try {
      final db = await openDatabase(dbPath, readOnly: true);
      // Verify the opened database is readable and not corrupted.
      await db.rawQuery('SELECT 1 FROM daily_panchangam LIMIT 1');
      return db;
    } catch (e, st) {
      debugPrint('PanchangamDatabase recovery triggered: $e\n$st');
      // Self-heal if an interrupted copy or stale file caused corruption.
      await _provisionFromAsset(dbPath, prefs);
      return openDatabase(dbPath, readOnly: true);
    }
  }

  Future<void> _provisionFromAsset(
    String dbPath,
    SharedPreferences prefs,
  ) async {
    await Directory(p.dirname(dbPath)).create(recursive: true);
    await deleteDatabase(dbPath);

    final data = await rootBundle.load(AppConstants.dbAssetPath);
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );

    final tmpPath = '$dbPath.tmp';
    final tmpFile = File(tmpPath);
    await tmpFile.writeAsBytes(bytes, flush: true);
    await tmpFile.rename(dbPath);

    await prefs.setInt(
      AppConstants.prefDbVersionKey,
      AppConstants.dbAssetVersion,
    );
  }

  Future<void> close() async {
    _openFuture = null;
    if (_db != null && _db!.isOpen) {
      await _db!.close();
      _db = null;
    }
  }
}
