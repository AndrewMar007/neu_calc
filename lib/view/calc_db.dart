import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class CalcDb {
  CalcDb._();
  static final CalcDb instance = CalcDb._();

  static const _dbName = 'calculator.db';
  static const _dbVersion = 1;

  Database? _db;

  Future<Database> get database async {
    final existing = _db;
    if (existing != null) return existing;

    final path = join(await getDatabasesPath(), _dbName);

    _db = await openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE history(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            expression TEXT NOT NULL,
            result TEXT NOT NULL,
            created_at INTEGER NOT NULL
          );
        ''');
        await db.execute(
          'CREATE INDEX idx_history_created_at ON history(created_at);',
        );
      },
    );

    return _db!;
  }

  /// ✅ Повертає List<Map<String, Object?>> — це підходить під HistoryItem.fromMap(...)
  Future<List<Map<String, Object?>>> getHistory({int limit = 50}) async {
    final db = await database;
    return db.query(
      'history',
      orderBy: 'created_at DESC',
      limit: limit,
    );
  }

  /// ✅ Іменовані параметри: expression/result/createdAt
  Future<int> insertHistory({
    required String expression,
    required String result,
    required int createdAt,
  }) async {
    final db = await database;
    return db.insert('history', {
      'expression': expression,
      'result': result,
      'created_at': createdAt,
    });
  }

  Future<void> deleteById(int id) async {
    final db = await database;
    await db.delete('history', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearHistory() async {
    final db = await database;
    await db.delete('history');
  }
}
