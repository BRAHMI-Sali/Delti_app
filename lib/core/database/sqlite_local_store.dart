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
  static const String providerVisitorsTable = 'provider_visitors';
  static const String pendingOperationsTable = 'pending_operations';
  static const String notificationsTable = 'notifications';
  static const String _fileName = 'delti_app.db';

  Future<Database> get _database async => _db ??= await _openDatabase();

  Future<Database> _openDatabase() async {
    final path = databasePath ?? p.join(await getDatabasesPath(), _fileName);
    return openDatabase(
      path,
      version: 6,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE $servicesTable (
            ${SchemaKeys.id} TEXT PRIMARY KEY,
            ${SchemaKeys.name} TEXT NOT NULL DEFAULT '',
            ${SchemaKeys.organization} TEXT NOT NULL DEFAULT '',
            ${SchemaKeys.category} TEXT NOT NULL DEFAULT '',
            categoryId TEXT NOT NULL DEFAULT '',
            ${SchemaKeys.address} TEXT NOT NULL DEFAULT '',
            ${SchemaKeys.providerId} TEXT NOT NULL DEFAULT '',
            ${SchemaKeys.wilaya} TEXT NOT NULL DEFAULT '',
            ${SchemaKeys.city} TEXT NOT NULL DEFAULT '',
            ${SchemaKeys.opensAt} TEXT NOT NULL DEFAULT '08:00',
            ${SchemaKeys.closesAt} TEXT NOT NULL DEFAULT '17:00',
            ${SchemaKeys.nowServing} INTEGER NOT NULL DEFAULT 0,
            ${SchemaKeys.completedToday} INTEGER NOT NULL DEFAULT 0,
            ${SchemaKeys.waitingCount} INTEGER NOT NULL DEFAULT 0,
            ${SchemaKeys.estWaitMinutes} INTEGER NOT NULL DEFAULT 10,
            ${SchemaKeys.imageUrl} TEXT NOT NULL DEFAULT '',
            ${SchemaKeys.phone} TEXT NOT NULL DEFAULT '',
            ${SchemaKeys.isQueueActive} INTEGER NOT NULL DEFAULT 1,
            ${SchemaKeys.isOpen} INTEGER NOT NULL DEFAULT 1,
            ${SchemaKeys.openCounters} INTEGER NOT NULL DEFAULT 1,
            ${SchemaKeys.allowWalkIns} INTEGER NOT NULL DEFAULT 1
          )
        ''');

        await db.execute('''
          CREATE TABLE $ticketsTable (
            ${SchemaKeys.id} TEXT PRIMARY KEY,
            ${SchemaKeys.ticketNumber} INTEGER NOT NULL,
            ${SchemaKeys.serviceId} TEXT NOT NULL,
            ${SchemaKeys.serviceName} TEXT NOT NULL,
            ${SchemaKeys.qrToken} TEXT NOT NULL DEFAULT '',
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

        await db.execute('''
          CREATE TABLE $providerVisitorsTable (
            ${SchemaKeys.id} TEXT PRIMARY KEY,
            ${SchemaKeys.serviceId} TEXT NOT NULL,
            ${SchemaKeys.ticketNumber} INTEGER NOT NULL,
            ${SchemaKeys.name} TEXT NOT NULL DEFAULT '',
            ${SchemaKeys.visitorType} TEXT NOT NULL DEFAULT 'Walk-in',
            ${SchemaKeys.queueStatus} TEXT NOT NULL DEFAULT 'Waiting',
            ${SchemaKeys.counter} INTEGER,
            ${SchemaKeys.actionAt} TEXT,
            ${SchemaKeys.createdAt} TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE $pendingOperationsTable (
            ${SchemaKeys.id} TEXT PRIMARY KEY,
            ${SchemaKeys.serviceId} TEXT NOT NULL DEFAULT '',
            ${SchemaKeys.operationType} TEXT NOT NULL,
            ${SchemaKeys.payload} TEXT NOT NULL DEFAULT '{}',
            ${SchemaKeys.idempotencyKey} TEXT NOT NULL UNIQUE,
            ${SchemaKeys.status} TEXT NOT NULL DEFAULT 'pending',
            ${SchemaKeys.errorMessage} TEXT,
            ${SchemaKeys.createdAt} TEXT NOT NULL,
            ${SchemaKeys.lastAttemptAt} TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE $notificationsTable (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL DEFAULT '',
            body TEXT NOT NULL DEFAULT '',
            data TEXT NOT NULL DEFAULT '',
            isRead INTEGER NOT NULL DEFAULT 0,
            createdAt TEXT NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE $servicesTable ADD COLUMN ${SchemaKeys.providerId} TEXT NOT NULL DEFAULT ''",
          );
          await db.execute(
            "ALTER TABLE $servicesTable ADD COLUMN ${SchemaKeys.wilaya} TEXT NOT NULL DEFAULT ''",
          );
          await db.execute(
            "ALTER TABLE $servicesTable ADD COLUMN ${SchemaKeys.city} TEXT NOT NULL DEFAULT ''",
          );
          await db.execute(
            "ALTER TABLE $servicesTable ADD COLUMN ${SchemaKeys.opensAt} TEXT NOT NULL DEFAULT '08:00'",
          );
          await db.execute(
            'ALTER TABLE $servicesTable ADD COLUMN ${SchemaKeys.completedToday} INTEGER NOT NULL DEFAULT 0',
          );
          await db.execute(
            'ALTER TABLE $servicesTable ADD COLUMN ${SchemaKeys.allowWalkIns} INTEGER NOT NULL DEFAULT 1',
          );
        }
        if (oldVersion < 3) {
          await db.execute('''
            CREATE TABLE $providerVisitorsTable (
              ${SchemaKeys.id} TEXT PRIMARY KEY,
              ${SchemaKeys.serviceId} TEXT NOT NULL,
              ${SchemaKeys.ticketNumber} INTEGER NOT NULL,
              ${SchemaKeys.name} TEXT NOT NULL DEFAULT '',
              ${SchemaKeys.visitorType} TEXT NOT NULL DEFAULT 'Walk-in',
              ${SchemaKeys.queueStatus} TEXT NOT NULL DEFAULT 'Waiting',
              ${SchemaKeys.counter} INTEGER,
              ${SchemaKeys.actionAt} TEXT,
              ${SchemaKeys.createdAt} TEXT NOT NULL
            )
          ''');
        }
        if (oldVersion < 4) {
          await db.execute('''
            CREATE TABLE $pendingOperationsTable (
              ${SchemaKeys.id} TEXT PRIMARY KEY,
              ${SchemaKeys.serviceId} TEXT NOT NULL DEFAULT '',
              ${SchemaKeys.operationType} TEXT NOT NULL,
              ${SchemaKeys.payload} TEXT NOT NULL DEFAULT '{}',
              ${SchemaKeys.idempotencyKey} TEXT NOT NULL UNIQUE,
              ${SchemaKeys.status} TEXT NOT NULL DEFAULT 'pending',
              ${SchemaKeys.errorMessage} TEXT,
              ${SchemaKeys.createdAt} TEXT NOT NULL,
              ${SchemaKeys.lastAttemptAt} TEXT
            )
          ''');
        }
        if (oldVersion < 5) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS $notificationsTable (
              id TEXT PRIMARY KEY,
              title TEXT NOT NULL DEFAULT '',
              body TEXT NOT NULL DEFAULT '',
              data TEXT NOT NULL DEFAULT '',
              isRead INTEGER NOT NULL DEFAULT 0,
              createdAt TEXT NOT NULL
            )
          ''');
        }
        if (oldVersion < 6) {
          await db.execute(
            "ALTER TABLE $ticketsTable ADD COLUMN ${SchemaKeys.qrToken} TEXT NOT NULL DEFAULT ''",
          );
        }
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
  Future<void> upsertService(Map<String, dynamic> service) async {
    final db = await _database;
    await db.insert(
      servicesTable,
      _toServiceRow(service),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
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
  // Provider Visitors
  // ---------------------------------------------------------------------------

  @override
  Future<void> upsertProviderVisitor(Map<String, dynamic> visitor) async {
    final db = await _database;
    await db.insert(
      providerVisitorsTable,
      _toProviderVisitorRow(visitor),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List> getProviderVisitors(String serviceId) async {
    final db = await _database;
    final rows = await db.query(
      providerVisitorsTable,
      where: '${SchemaKeys.serviceId} = ?',
      whereArgs: [serviceId],
      orderBy: '${SchemaKeys.createdAt} ASC',
    );
    return rows.map(Map<String, dynamic>.from).toList();
  }

  @override
  Future<int> getHighestProviderTicketNumber(String serviceId) async {
    final db = await _database;
    final rows = await db.query(
      providerVisitorsTable,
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
  Future<void> deleteProviderVisitor(String id) async {
    final db = await _database;
    await db.delete(
      providerVisitorsTable,
      where: '${SchemaKeys.id} = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> clearProviderVisitors(String serviceId) async {
    final db = await _database;
    await db.delete(
      providerVisitorsTable,
      where: '${SchemaKeys.serviceId} = ?',
      whereArgs: [serviceId],
    );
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
  Future<void> upsertPendingOperation(Map<String, dynamic> operation) async {
    final db = await _database;
    final id = operation[SchemaKeys.id]?.toString();
    if (id == null || id.isEmpty) return;
    await db.insert(pendingOperationsTable, {
      SchemaKeys.id: id,
      SchemaKeys.serviceId: (operation[SchemaKeys.serviceId] ?? '').toString(),
      SchemaKeys.operationType: (operation[SchemaKeys.operationType] ?? '')
          .toString(),
      SchemaKeys.payload: (operation[SchemaKeys.payload] ?? '{}').toString(),
      SchemaKeys.idempotencyKey: (operation[SchemaKeys.idempotencyKey] ?? id)
          .toString(),
      SchemaKeys.status: (operation[SchemaKeys.status] ?? 'pending').toString(),
      SchemaKeys.errorMessage: operation[SchemaKeys.errorMessage]?.toString(),
      SchemaKeys.createdAt:
          (operation[SchemaKeys.createdAt] ?? DateTime.now().toIso8601String())
              .toString(),
      SchemaKeys.lastAttemptAt: operation[SchemaKeys.lastAttemptAt]?.toString(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<List<Map<String, dynamic>>> getPendingOperations({
    String? serviceId,
  }) async {
    final db = await _database;
    final rows = await db.query(
      pendingOperationsTable,
      where: (serviceId == null || serviceId.isEmpty)
          ? null
          : '${SchemaKeys.serviceId} = ?',
      whereArgs: (serviceId == null || serviceId.isEmpty) ? null : [serviceId],
      orderBy: '${SchemaKeys.createdAt} ASC',
    );
    return rows.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  @override
  Future<void> deletePendingOperation(String id) async {
    final db = await _database;
    await db.delete(
      pendingOperationsTable,
      where: '${SchemaKeys.id} = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> clearPendingOperations({String? serviceId}) async {
    final db = await _database;
    if (serviceId == null || serviceId.isEmpty) {
      await db.delete(pendingOperationsTable);
      return;
    }
    await db.delete(
      pendingOperationsTable,
      where: '${SchemaKeys.serviceId} = ?',
      whereArgs: [serviceId],
    );
  }

  @override
  Future<void> upsertNotification(Map<String, dynamic> notification) async {
    final db = await _database;
    final id = (notification['id'] ?? '').toString();
    if (id.isEmpty) return;
    await db.insert(notificationsTable, {
      'id': id,
      'title': (notification['title'] ?? '').toString(),
      'body': (notification['body'] ?? '').toString(),
      'data': (notification['data'] ?? '').toString(),
      'isRead': (notification['isRead'] is num)
          ? (notification['isRead'] as num).toInt()
          : 0,
      'createdAt': (notification['createdAt'] ?? DateTime.now().toIso8601String())
          .toString(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<List<Map<String, dynamic>>> getNotifications() async {
    final db = await _database;
    final rows = await db.query(notificationsTable, orderBy: 'createdAt DESC');
    return rows.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  @override
  Future<void> markNotificationRead(String id) async {
    final db = await _database;
    await db.update(
      notificationsTable,
      {'isRead': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> markAllNotificationsRead() async {
    final db = await _database;
    await db.update(notificationsTable, {'isRead': 1});
  }

  @override
  Future<void> clearAll() async {
    final db = await _database;
    await db.transaction((txn) async {
      await txn.delete(servicesTable);
      await txn.delete(ticketsTable);
      await txn.delete(providerVisitorsTable);
      await txn.delete(pendingOperationsTable);
      await txn.delete(notificationsTable);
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
      SchemaKeys.organization: (service[SchemaKeys.organization] ?? '')
          .toString(),
      SchemaKeys.category: (service[SchemaKeys.category] ?? '').toString(),
      'categoryId': (service['categoryId'] ?? '').toString(),
      SchemaKeys.address: (service[SchemaKeys.address] ?? '').toString(),
      SchemaKeys.providerId:
          (service[SchemaKeys.providerId] ?? service['provider_id'] ?? '')
              .toString(),
      SchemaKeys.wilaya: (service[SchemaKeys.wilaya] ?? '').toString(),
      SchemaKeys.city: (service[SchemaKeys.city] ?? '').toString(),
      SchemaKeys.opensAt: (service[SchemaKeys.opensAt] ?? '08:00').toString(),
      SchemaKeys.closesAt: (service[SchemaKeys.closesAt] ?? '17:00').toString(),
      SchemaKeys.nowServing: _asInt(service[SchemaKeys.nowServing], 0),
      SchemaKeys.completedToday: _asInt(service[SchemaKeys.completedToday], 0),
      SchemaKeys.waitingCount: _asInt(service[SchemaKeys.waitingCount], 0),
      SchemaKeys.estWaitMinutes: _asInt(service[SchemaKeys.estWaitMinutes], 10),
      SchemaKeys.imageUrl: (service[SchemaKeys.imageUrl] ?? '').toString(),
      SchemaKeys.phone: (service[SchemaKeys.phone] ?? '').toString(),
      SchemaKeys.isQueueActive: _asFlag(service[SchemaKeys.isQueueActive], 1),
      SchemaKeys.isOpen: _asFlag(service[SchemaKeys.isOpen], 1),
      SchemaKeys.openCounters: _asInt(service[SchemaKeys.openCounters], 1),
      SchemaKeys.allowWalkIns: _asFlag(service[SchemaKeys.allowWalkIns], 1),
    };
  }

  static Map<String, Object?> _toProviderVisitorRow(
    Map<String, dynamic> visitor,
  ) {
    final actionAt = visitor[SchemaKeys.actionAt];
    final counter = visitor[SchemaKeys.counter];
    return {
      SchemaKeys.id: (visitor[SchemaKeys.id] ?? '').toString(),
      SchemaKeys.serviceId: (visitor[SchemaKeys.serviceId] ?? '').toString(),
      SchemaKeys.ticketNumber: _asInt(visitor[SchemaKeys.ticketNumber], 0),
      SchemaKeys.name: (visitor[SchemaKeys.name] ?? '').toString(),
      SchemaKeys.visitorType: (visitor[SchemaKeys.visitorType] ?? 'Walk-in')
          .toString(),
      SchemaKeys.queueStatus: (visitor[SchemaKeys.queueStatus] ?? 'Waiting')
          .toString(),
      SchemaKeys.counter: counter is num
          ? counter.toInt()
          : int.tryParse('$counter'),
      SchemaKeys.actionAt: actionAt?.toString(),
      SchemaKeys.createdAt:
          (visitor[SchemaKeys.createdAt] ?? DateTime.now().toIso8601String())
              .toString(),
    };
  }

  static Map<String, Object?> _toTicketRow(Map<String, dynamic> ticket) {
    final id = (ticket[SchemaKeys.id] ?? '').toString();
    return {
      SchemaKeys.id: id,
      SchemaKeys.ticketNumber: _asInt(ticket[SchemaKeys.ticketNumber], 0),
      SchemaKeys.serviceId: (ticket[SchemaKeys.serviceId] ?? '').toString(),
      SchemaKeys.serviceName: (ticket[SchemaKeys.serviceName] ?? '').toString(),
      SchemaKeys.qrToken:
          (ticket[SchemaKeys.qrToken] ?? ticket['qr_token'] ?? id).toString(),
      SchemaKeys.category: (ticket[SchemaKeys.category] ?? '').toString(),
      SchemaKeys.queueStatus: (ticket[SchemaKeys.queueStatus] ?? 'Active')
          .toString(),
      SchemaKeys.aheadOfYou: _asInt(ticket[SchemaKeys.aheadOfYou], 0),
      SchemaKeys.stillInQueue: _asInt(ticket[SchemaKeys.stillInQueue], 0),
      SchemaKeys.remainingPlaces: _asInt(ticket[SchemaKeys.remainingPlaces], 0),
      SchemaKeys.estWaitMinutes: _asInt(ticket[SchemaKeys.estWaitMinutes], 0),
      SchemaKeys.expectedTime: (ticket[SchemaKeys.expectedTime] ?? '')
          .toString(),
      SchemaKeys.closesAt: (ticket[SchemaKeys.closesAt] ?? '17:00').toString(),
      SchemaKeys.notifyMe: _asFlag(ticket[SchemaKeys.notifyMe], 1),
      SchemaKeys.createdAt:
          (ticket[SchemaKeys.createdAt] ?? DateTime.now().toIso8601String())
              .toString(),
    };
  }
}