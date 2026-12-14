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
      version: 2,
      onCreate: (db, version) {
        return db.execute('''
          CREATE TABLE $_table (
            id INTEGER PRIMARY KEY,
            title TEXT NOT NULL,
            image_url TEXT
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE $_table ADD COLUMN image_url TEXT');
        }
      },
    );
  }

  Future<void> addAnime(Anime anime) async {
    final db = await _getDatabase();
    await db.insert(_table, {
      'id': anime.id,
      'title': anime.title,
      'image_url': anime.imageUrl,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Anime>> getAnime() async {
    final db = await _getDatabase();
    final rows = await db.query(_table, orderBy: 'title COLLATE NOCASE');
    return [
      for (final row in rows)
        Anime(
          id: row['id'] as int,
          title: row['title'] as String,
          imageUrl: row['image_url'] as String?,
        ),
    ];
  }

  Future<void> savePosterUrls(Map<int, String> posters) async {
    if (posters.isEmpty) return;

    final db = await _getDatabase();
    final batch = db.batch();
    for (final poster in posters.entries) {
      batch.update(
        _table,
        {'image_url': poster.value},
        where: 'id = ? AND (image_url IS NULL OR image_url = ?)',
        whereArgs: [poster.key, ''],
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> removeAnime(int id) async {
    final db = await _getDatabase();
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }
}
