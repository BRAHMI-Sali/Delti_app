import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../constants/schema_keys.dart';
import 'local_store.dart';

/// Unified SQLite database (`delti_app.db`) for service branches and tickets.
/// Booleans are stored as 1/0.
class SqliteLocalStore implements LocalStore {
  SqliteLocalStore({this.databasePath});

  /// Custom path used in unit tests; null uses the device databases directory.
  final String? databasePath;

  Database? _db;

  static const String servicesTable = 'services_cache';
  static const String ticketsTable = 'tickets';
  static const String _fileName = 'delti_app.db';

  Future<Database> get _database async => _db ??= await _openDatabase();

  Future<Database> _openDatabase() async {
    final path = databasePath ?? p.join(await getDatabasesPath(), _fileName);
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE $servicesTable (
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
            ${SchemaKeys.isOpen} INTEGER NOT NULL DEFAULT 1,
            openCounters INTEGER NOT NULL DEFAULT 1
          )
        ''');

        await db.execute('''
          CREATE TABLE $ticketsTable (
            ${SchemaKeys.id} TEXT PRIMARY KEY,
            ${SchemaKeys.ticketNumber} INTEGER NOT NULL,
            ${SchemaKeys.serviceId} TEXT NOT NULL,
            ${SchemaKeys.serviceName} TEXT NOT NULL,
            ${SchemaKeys.category} TEXT NOT NULL DEFAULT '',
            ${SchemaKeys.queueStatus} TEXT NOT NULL,
            ${SchemaKeys.aheadOfYou} INTEGER NOT NULL DEFAULT 0,
            ${SchemaKeys.stillInQueue} INTEGER NOT NULL DEFAULT 0,
            ${SchemaKeys.remainingPlaces} INTEGER NOT NULL DEFAULT 0,
            ${SchemaKeys.estWaitMinutes} INTEGER NOT NULL DEFAULT 0,
            ${SchemaKeys.expectedTime} TEXT NOT NULL DEFAULT '',
            ${SchemaKeys.closesAt} TEXT NOT NULL DEFAULT '17:00',
            ${SchemaKeys.notifyMe} INTEGER NOT NULL DEFAULT 1,
            ${SchemaKeys.createdAt} TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Services Cache
  // ---------------------------------------------------------------------------

  @override
  Future<void> saveServices(List services) async {
    final db = await _database;
    await db.transaction((txn) async {
      await txn.delete(servicesTable);
      final batch = txn.batch();
      for (final service in services) {
        batch.insert(
          servicesTable,
          _toServiceRow(Map<String, dynamic>.from(service as Map)),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  @override
  Future<List> getServices() async {
    final db = await _database;
    final rows = await db.query(
      servicesTable,
      orderBy: '${SchemaKeys.name} ASC',
    );
    return rows.map(Map<String, dynamic>.from).toList();
  }

  @override
  Future<void> clearServices() async {
    final db = await _database;
    await db.delete(servicesTable);
  }

  // ---------------------------------------------------------------------------
  // Tickets Storage
  // ---------------------------------------------------------------------------

  @override
  Future<void> upsertTicket(Map<String, dynamic> ticket) async {
    final db = await _database;
    await db.insert(
      ticketsTable,
      _toTicketRow(ticket),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List> getTickets() async {
    final db = await _database;
    final rows = await db.query(
      ticketsTable,
      orderBy: '${SchemaKeys.createdAt} DESC',
    );
    return rows.map(Map<String, dynamic>.from).toList();
  }

  @override
  Future? getTicketById(String id) async {
    final db = await _database;
    final rows = await db.query(
      ticketsTable,
      where: '${SchemaKeys.id} = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Map<String, dynamic>.from(rows.first);
  }

  @override
  Future<int> getHighestTicketNumber(String serviceId) async {
    final db = await _database;
    final rows = await db.query(
      ticketsTable,
      columns: [SchemaKeys.ticketNumber],
      where: '${SchemaKeys.serviceId} = ?',
      whereArgs: [serviceId],
      orderBy: '${SchemaKeys.ticketNumber} DESC',
      limit: 1,
    );
    if (rows.isEmpty) return 0;
    return (rows.first[SchemaKeys.ticketNumber] as num?)?.toInt() ?? 0;
  }

  @override
  Future<void> deleteTicket(String id) async {
    final db = await _database;
    await db.delete(
      ticketsTable,
      where: '${SchemaKeys.id} = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> clearTickets() async {
    final db = await _database;
    await db.delete(ticketsTable);
  }

  @override
  Future<void> clearAll() async {
    final db = await _database;
    await db.transaction((txn) async {
      await txn.delete(servicesTable);
      await txn.delete(ticketsTable);
    });
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  // ---------------------------------------------------------------------------
  // Row Normalizers
  // ---------------------------------------------------------------------------

  static int _asFlag(Object? v, int fallback) {
    if (v is bool) return v ? 1 : 0;
    if (v is num) return v != 0 ? 1 : 0;
    if (v is String) return (v == '1' || v.toLowerCase() == 'true') ? 1 : 0;
    return fallback;
  }

  static int _asInt(Object? v, int fallback) =>
      v is num ? v.toInt() : int.tryParse('$v') ?? fallback;

  static Map<String, Object?> _toServiceRow(Map<String, dynamic> service) {
    return {
      SchemaKeys.id: (service[SchemaKeys.id] ?? '').toString(),
      SchemaKeys.name: (service[SchemaKeys.name] ?? '').toString(),
      SchemaKeys.organization:
          (service[SchemaKeys.organization] ?? '').toString(),
      SchemaKeys.category: (service[SchemaKeys.category] ?? '').toString(),
      'categoryId': (service['categoryId'] ?? '').toString(),
      SchemaKeys.address: (service[SchemaKeys.address] ?? '').toString(),
      SchemaKeys.closesAt: (service[SchemaKeys.closesAt] ?? '17:00').toString(),
      SchemaKeys.nowServing: _asInt(service[SchemaKeys.nowServing], 0),
      SchemaKeys.waitingCount: _asInt(service[SchemaKeys.waitingCount], 0),
      SchemaKeys.estWaitMinutes: _asInt(service[SchemaKeys.estWaitMinutes], 10),
      SchemaKeys.imageUrl: (service[SchemaKeys.imageUrl] ?? '').toString(),
      SchemaKeys.phone: (service[SchemaKeys.phone] ?? '').toString(),
      SchemaKeys.isQueueActive: _asFlag(service[SchemaKeys.isQueueActive], 1),
      SchemaKeys.isOpen: _asFlag(service[SchemaKeys.isOpen], 1),
      'openCounters': _asInt(service['openCounters'], 1),
    };
  }

  static Map<String, Object?> _toTicketRow(Map<String, dynamic> ticket) {
    return {
      SchemaKeys.id: (ticket[SchemaKeys.id] ?? '').toString(),
      SchemaKeys.ticketNumber: _asInt(ticket[SchemaKeys.ticketNumber], 0),
      SchemaKeys.serviceId: (ticket[SchemaKeys.serviceId] ?? '').toString(),
      SchemaKeys.serviceName: (ticket[SchemaKeys.serviceName] ?? '').toString(),
      SchemaKeys.category: (ticket[SchemaKeys.category] ?? '').toString(),
      SchemaKeys.queueStatus:
          (ticket[SchemaKeys.queueStatus] ?? 'Active').toString(),
      SchemaKeys.aheadOfYou: _asInt(ticket[SchemaKeys.aheadOfYou], 0),
      SchemaKeys.stillInQueue: _asInt(ticket[SchemaKeys.stillInQueue], 0),
      SchemaKeys.remainingPlaces: _asInt(ticket[SchemaKeys.remainingPlaces], 0),
      SchemaKeys.estWaitMinutes: _asInt(ticket[SchemaKeys.estWaitMinutes], 0),
      SchemaKeys.expectedTime:
          (ticket[SchemaKeys.expectedTime] ?? '').toString(),
      SchemaKeys.closesAt: (ticket[SchemaKeys.closesAt] ?? '17:00').toString(),
      SchemaKeys.notifyMe: _asFlag(ticket[SchemaKeys.notifyMe], 1),
      SchemaKeys.createdAt:
          (ticket[SchemaKeys.createdAt] ?? DateTime.now().toIso8601String())
              .toString(),
    };
  }
}