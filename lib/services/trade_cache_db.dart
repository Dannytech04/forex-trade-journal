import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/trade_record.dart';

class TradeCacheDb {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'dizzzy_trade_journal_cache.db');

    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE cached_trades (
            id INTEGER PRIMARY KEY,
            account_id INTEGER,
            position_id TEXT,
            symbol TEXT,
            direction TEXT,
            entry_volume REAL,
            exit_volume REAL,
            entry_price REAL,
            exit_price REAL,
            net_result REAL,
            duration_seconds INTEGER,
            status TEXT,
            reason TEXT,
            updated_at TEXT
          )
        ''');
      },
    );
    return _database!;
  }

  static Future<void> saveTrades(List<TradeRecord> trades) async {
    final db = await database;
    final batch = db.batch();
    for (final trade in trades) {
      batch.insert(
        'cached_trades',
        trade.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  static Future<List<TradeRecord>> getCachedTrades({int? accountId}) async {
    final db = await database;
    final maps = await db.query(
      'cached_trades',
      where: accountId != null ? 'account_id = ?' : null,
      whereArgs: accountId != null ? [accountId] : null,
      orderBy: 'updated_at DESC, id DESC',
    );
    return maps.map((map) => TradeRecord.fromJson(map)).toList();
  }
}