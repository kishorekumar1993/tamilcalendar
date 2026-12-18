import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../constants/app_constants.dart';

/// Manages opening and provisioning the bundled pre-calculated SQLite database.
class PanchangamDatabase {
  PanchangamDatabase({Database? overrideDatabase})
      : _db = overrideDatabase;

  Database? _db;

  Future<Database> get database async {
    if (_db != null && _db!.isOpen) {
      return _db!;
    }
    _db = await _openBundledDatabase();
    return _db!;
  }

  Future<Database> _openBundledDatabase() async {
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, AppConstants.dbFileName);

    final prefs = await SharedPreferences.getInstance();
    final installedVersion = prefs.getInt(AppConstants.prefDbVersionKey) ?? 0;
    final fileExists = await File(dbPath).exists();

    if (!fileExists || installedVersion < AppConstants.dbAssetVersion) {
      await Directory(p.dirname(dbPath)).create(recursive: true);
      final data = await rootBundle.load(AppConstants.dbAssetPath);
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      await File(dbPath).writeAsBytes(bytes, flush: true);
      await prefs.setInt(
        AppConstants.prefDbVersionKey,
        AppConstants.dbAssetVersion,
      );
    }

    return openDatabase(dbPath, readOnly: true);
  }

  Future<void> close() async {
    if (_db != null && _db!.isOpen) {
      await _db!.close();
      _db = null;
    }
  }
}
