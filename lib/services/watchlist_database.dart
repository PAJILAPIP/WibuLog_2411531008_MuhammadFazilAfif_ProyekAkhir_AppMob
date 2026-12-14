import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/anime.dart';

class WatchlistDatabase {
  static const _table = 'watchlist';
  Future<Database>? _database;

  bool get isSupported =>
      !kIsWeb &&
      const [
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      ].contains(defaultTargetPlatform);

  Future<Database> _getDatabase() async {
    final opening = _database ??= _openDatabase();
    try {
      return await opening;
    } catch (_) {
      if (identical(_database, opening)) _database = null;
      rethrow;
    }
  }

  Future<Database> _openDatabase() async {
    final databasePath = path.join(await getDatabasesPath(), 'wibulog.db');
    return openDatabase(
      databasePath,
      version: 1,
      onCreate: (db, version) {
        return db.execute('''
          CREATE TABLE $_table (
            id INTEGER PRIMARY KEY,
            title TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<void> addAnime(Anime anime) async {
    final db = await _getDatabase();
    await db.insert(_table, {
      'id': anime.id,
      'title': anime.title,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Anime>> getAnime() async {
    final db = await _getDatabase();
    final rows = await db.query(_table, orderBy: 'title COLLATE NOCASE');
    return [
      for (final row in rows)
        Anime(id: row['id'] as int, title: row['title'] as String),
    ];
  }

  Future<void> removeAnime(int id) async {
    final db = await _getDatabase();
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }
}
