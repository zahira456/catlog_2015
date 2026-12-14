import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/breed.dart';

/// Kontrak penyimpanan favorit. FavoriteProvider hanya tahu kontrak ini,
/// jadi saat test bisa diganti penyimpanan palsu di memori (W8).
abstract class FavoriteStore {
  Future<List<Breed>> getAll();
  Future<void> insert(Breed breed);
  Future<void> delete(String breedId);
}

/// Implementasi nyata dengan sqflite (W5).
///
/// Skema (versi 1):
///   favorites(breed_id TEXT PRIMARY KEY,
///             breed_json TEXT NOT NULL,
///             created_at INTEGER NOT NULL)
class FavoriteDatabase implements FavoriteStore {
  static const _table = 'favorites';
  Database? _db;

  Future<Database> _open() async {
    final existing = _db;
    if (existing != null) return existing;

    final path = p.join(await getDatabasesPath(), 'catlog.db');
    final db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE $_table ('
          'breed_id TEXT PRIMARY KEY, '
          'breed_json TEXT NOT NULL, '
          'created_at INTEGER NOT NULL)',
        );
      },
    );
    _db = db;
    return db;
  }

  @override
  Future<List<Breed>> getAll() async {
    final db = await _open();
    final rows = await db.query(_table, orderBy: 'created_at ASC');
    return rows
        .map((row) => Breed.fromJson(
            jsonDecode(row['breed_json'] as String) as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> insert(Breed breed) async {
    final db = await _open();
    await db.insert(
      _table,
      {
        'breed_id': breed.id,
        'breed_json': jsonEncode(breed.toJson()),
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> delete(String breedId) async {
    final db = await _open();
    await db.delete(_table, where: 'breed_id = ?', whereArgs: [breedId]);
  }
}