import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../constants/schema_keys.dart';
import 'local_store.dart';

/// SQLite cache for service branches (`delti_cache.db`).
/// Bools are stored as 1/0.
class SqliteLocalStore implements LocalStore {
  SqliteLocalStore({this.databasePath});

  /// Custom path, used by tests. Null means the app database folder.
  final String? databasePath;

  Database? _db;

  static const String tableName = 'services_cache';
  static const String _fileName = 'delti_cache.db';

  Future<Database> get _database async => _db ??= await _openDatabase();

  Future<Database> _openDatabase() async {
    final path = databasePath ?? p.join(await getDatabasesPath(), _fileName);
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) => db.execute('''
        CREATE TABLE $tableName (
          ${SchemaKeys.id} TEXT PRIMARY KEY,
          ${SchemaKeys.name} TEXT NOT NULL DEFAULT '',
          ${SchemaKeys.organization} TEXT NOT NULL DEFAULT '',
          ${SchemaKeys.category} TEXT NOT NULL DEFAULT '',
          categoryId TEXT NOT NULL DEFAULT '',
          ${SchemaKeys.address} TEXT NOT NULL DEFAULT '',
          ${SchemaKeys.closesAt} TEXT NOT NULL DEFAULT '17:00',
          ${SchemaKeys.nowServing} INTEGER NOT NULL DEFAULT 0,
          ${SchemaKeys.waitingCount} INTEGER NOT NULL DEFAULT 0,
          ${SchemaKeys.estWaitMinutes} INTEGER NOT NULL DEFAULT 10,
          ${SchemaKeys.imageUrl} TEXT NOT NULL DEFAULT '',
          ${SchemaKeys.phone} TEXT NOT NULL DEFAULT '',
          ${SchemaKeys.isQueueActive} INTEGER NOT NULL DEFAULT 1,
          isOpen INTEGER NOT NULL DEFAULT 1,
          openCounters INTEGER NOT NULL DEFAULT 1
        )
      '''),
    );
  }

  @override
  Future<void> saveServices(List<Map<String, dynamic>> services) async {
    final db = await _database;
    await db.transaction((txn) async {
      // Replace the old snapshot.
      await txn.delete(tableName);
      final batch = txn.batch();
      for (final service in services) {
        batch.insert(tableName, _toRow(service));
      }
      await batch.commit(noResult: true);
    });
  }

  @override
  Future<List<Map<String, dynamic>>> getServices() async {
    final db = await _database;
    final rows = await db.query(tableName, orderBy: '${SchemaKeys.name} ASC');
    return rows.map(Map<String, dynamic>.from).toList();
  }

  @override
  Future<void> clearServices() async {
    final db = await _database;
    await db.delete(tableName);
  }

  @override
  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  /// Turns a service map into a SQLite-friendly row.
  static Map<String, Object?> _toRow(Map<String, dynamic> service) {
    int flag(Object? v, int fallback) {
      if (v is bool) return v ? 1 : 0;
      if (v is num) return v.toInt();
      return fallback;
    }

    int num_(Object? v, int fallback) =>
        v is num ? v.toInt() : int.tryParse('$v') ?? fallback;

    return {
      SchemaKeys.id: (service[SchemaKeys.id] ?? '').toString(),
      SchemaKeys.name: (service[SchemaKeys.name] ?? '').toString(),
      SchemaKeys.organization: (service[SchemaKeys.organization] ?? '')
          .toString(),
      SchemaKeys.category: (service[SchemaKeys.category] ?? '').toString(),
      'categoryId': (service['categoryId'] ?? '').toString(),
      SchemaKeys.address: (service[SchemaKeys.address] ?? '').toString(),
      SchemaKeys.closesAt: (service[SchemaKeys.closesAt] ?? '17:00').toString(),
      SchemaKeys.nowServing: num_(service[SchemaKeys.nowServing], 0),
      SchemaKeys.waitingCount: num_(service[SchemaKeys.waitingCount], 0),
      SchemaKeys.estWaitMinutes: num_(service[SchemaKeys.estWaitMinutes], 10),
      SchemaKeys.imageUrl: (service[SchemaKeys.imageUrl] ?? '').toString(),
      SchemaKeys.phone: (service[SchemaKeys.phone] ?? '').toString(),
      SchemaKeys.isQueueActive: flag(service[SchemaKeys.isQueueActive], 1),
      'isOpen': flag(service['isOpen'], 1),
      'openCounters': num_(service['openCounters'], 1),
    };
  }
}
