import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/reading_settings.dart';

class SettingsDatabase {
  SettingsDatabase._();
  static final SettingsDatabase instance = SettingsDatabase._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'reader_settings.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE settings(
            bookId TEXT PRIMARY KEY,
            lastPage INTEGER NOT NULL,
            fontSize REAL NOT NULL,
            isDarkMode INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  Future<ReadingSettings> getSettings(String bookId) async {
    final db = await database;
    final maps = await db.query(
      'settings',
      where: 'bookId = ?',
      whereArgs: [bookId],
      limit: 1,
    );

    if (maps.isNotEmpty) {
      return ReadingSettings.fromMap(maps.first);
    }

    return ReadingSettings.defaultFor(bookId);
  }

  Future<void> saveSettings(ReadingSettings settings) async {
    final db = await database;
    await db.insert(
      'settings',
      settings.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
