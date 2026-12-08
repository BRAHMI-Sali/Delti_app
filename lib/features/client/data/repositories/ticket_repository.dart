import 'dart:math' as math;

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../../../core/constants/schema_keys.dart';
import '../models/service_model.dart';
import '../models/ticket_model.dart';

/// Stores tickets in SQLite so they survive app restarts and work offline.
class TicketRepository {
  TicketRepository({this.databasePath});

  /// Custom path, used by tests.
  final String? databasePath;

  Database? _db;

  static const String tableName = 'tickets';

  Future<Database> get _database async => _db ??= await _openDatabase();

  Future<Database> _openDatabase() async {
    final path =
        databasePath ?? p.join(await getDatabasesPath(), _databasePathForApp);
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) => db.execute('''
        CREATE TABLE $tableName (
          ${SchemaKeys.id} TEXT PRIMARY KEY,
          ${SchemaKeys.ticketNumber} INTEGER NOT NULL,
          ${SchemaKeys.serviceId} TEXT NOT NULL,
          ${SchemaKeys.serviceName} TEXT NOT NULL,
          category TEXT NOT NULL DEFAULT '',
          ${SchemaKeys.queueStatus} TEXT NOT NULL,
          aheadOfYou INTEGER NOT NULL DEFAULT 0,
          stillInQueue INTEGER NOT NULL DEFAULT 0,
          remainingPlaces INTEGER NOT NULL DEFAULT 0,
          ${SchemaKeys.estWaitMinutes} INTEGER NOT NULL DEFAULT 0,
          expectedTime TEXT NOT NULL DEFAULT '',
          ${SchemaKeys.closesAt} TEXT NOT NULL DEFAULT '17:00',
          notifyMe INTEGER NOT NULL DEFAULT 1,
          ${SchemaKeys.createdAt} TEXT NOT NULL
        )
      '''),
    );
  }

  static const String _databasePathForApp = 'delti_tickets.db';

  /// Books a ticket and saves it.
  /// The number comes from the service, but never reuses one already stored.
  Future<TicketModel> bookTicket(
    ServiceModel service, {
    int remainingPlaces = 12,
  }) async {
    final db = await _database;
    final now = DateTime.now();

    final rows = await db.query(
      tableName,
      columns: [SchemaKeys.ticketNumber],
      where: '${SchemaKeys.serviceId} = ?',
      whereArgs: [service.id],
      orderBy: '${SchemaKeys.ticketNumber} DESC',
      limit: 1,
    );
    final highestStored = rows.isEmpty
        ? 0
        : (rows.first[SchemaKeys.ticketNumber] as num).toInt();

    final ticketNumber = math.max(service.nextTicketNumber, highestStored + 1);
    final aheadOfYou = math.max(0, ticketNumber - service.nowServing - 1);
    final wait = _estimatedWait(
      aheadOfYou: aheadOfYou,
      waitingCount: service.waitingCount,
      estWaitMinutes: service.estWaitMinutes,
    );

    final ticket = TicketModel(
      // Simple unique id.
      id: 'tkt_${now.millisecondsSinceEpoch}',
      ticketNumber: ticketNumber,
      serviceId: service.id,
      serviceName: service.name,
      category: '${service.organization} • Counter 1',
      queueStatus: TicketStatus.active,
      aheadOfYou: aheadOfYou,
      stillInQueue: math.max(aheadOfYou, service.waitingCount),
      remainingPlaces: remainingPlaces,
      estWaitMinutes: wait,
      expectedTime: _formatTime(now.add(Duration(minutes: wait))),
      closesAt: service.closesAt,
      notifyMe: true,
      createdAt: now,
    );

    await db.insert(
      tableName,
      ticket.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return ticket;
  }

  /// All tickets created today, newest first.
  Future<List<TicketModel>> getTodayTickets() async {
    final db = await _database;
    final rows = await db.query(
      tableName,
      orderBy: '${SchemaKeys.createdAt} DESC',
    );
    return rows
        .map(TicketModel.fromMap)
        .where((ticket) => ticket.isToday)
        .toList();
  }

  /// Today's tickets still in the queue (active or suspended).
  Future<List<TicketModel>> getActiveTickets() async {
    final today = await getTodayTickets();
    return today.where((ticket) => ticket.isInQueue).toList();
  }

  /// Cancelled/completed tickets, newest first.
  Future<List<TicketModel>> getHistoryTickets() async {
    final db = await _database;
    final rows = await db.query(
      tableName,
      orderBy: '${SchemaKeys.createdAt} DESC',
    );
    return rows
        .map(TicketModel.fromMap)
        .where((ticket) => !ticket.isInQueue)
        .toList();
  }

  /// Saves a paper ticket. The QR already has the number, so nothing is
  /// recalculated here.
  Future<TicketModel> bookScannedTicket({
    required String serviceId,
    required String serviceName,
    required int ticketNumber,
    String category = '',
    int aheadOfYou = 0,
    int estWaitMinutes = 10,
    String closesAt = '17:00',
  }) async {
    final db = await _database;
    final now = DateTime.now();
    final ticket = TicketModel(
      id: 'tkt_${now.millisecondsSinceEpoch}',
      ticketNumber: ticketNumber,
      serviceId: serviceId,
      serviceName: serviceName.isEmpty ? 'Scanned Service' : serviceName,
      category: category,
      queueStatus: TicketStatus.active,
      aheadOfYou: aheadOfYou,
      stillInQueue: aheadOfYou,
      remainingPlaces: 12,
      estWaitMinutes: estWaitMinutes,
      expectedTime: _formatTime(now.add(Duration(minutes: estWaitMinutes))),
      closesAt: closesAt,
      notifyMe: true,
      createdAt: now,
    );
    await db.insert(
      tableName,
      ticket.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return ticket;
  }

  Future<TicketModel?> getTicketById(String id) async {
    final db = await _database;
    final rows = await db.query(
      tableName,
      where: '${SchemaKeys.id} = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : TicketModel.fromMap(rows.first);
  }

  /// Marks a ticket cancelled. The row stays as history.
  Future<TicketModel?> cancelTicket(String id) async {
    final db = await _database;
    await db.update(
      tableName,
      {SchemaKeys.queueStatus: TicketStatus.cancelled.label},
      where: '${SchemaKeys.id} = ?',
      whereArgs: [id],
    );
    return getTicketById(id);
  }

  /// Recalculates position and wait from the counter's nowServing.
  /// Marks the ticket completed once its number is reached.
  Future<TicketModel?> updateQueuePosition(
    String id, {
    required int nowServing,
  }) async {
    final ticket = await getTicketById(id);
    if (ticket == null || !ticket.isInQueue) return ticket;

    final ahead = math.max(0, ticket.ticketNumber - nowServing - 1);
    final reached = nowServing >= ticket.ticketNumber;

    // Minutes per person, from the last estimate.
    final perPerson = ticket.aheadOfYou > 0
        ? math.max(1, (ticket.estWaitMinutes / ticket.aheadOfYou).round())
        : 2;
    final wait = reached ? 0 : ahead * perPerson;

    final progress = ticket.aheadOfYou - ahead;
    final updated = ticket.copyWith(
      queueStatus: reached ? TicketStatus.completed : ticket.queueStatus,
      aheadOfYou: ahead,
      stillInQueue: math.max(ahead, ticket.stillInQueue - progress),
      estWaitMinutes: wait,
      expectedTime: _formatTime(ticket.createdAt.add(Duration(minutes: wait))),
      remainingPlaces: math.max(0, ticket.remainingPlaces - progress),
    );

    final db = await _database;
    await db.update(
      tableName,
      updated.toMap(),
      where: '${SchemaKeys.id} = ?',
      whereArgs: [id],
    );
    return updated;
  }

  Future<void> setNotifyMe(String id, bool enabled) async {
    final db = await _database;
    await db.update(
      tableName,
      {'notifyMe': enabled ? 1 : 0},
      where: '${SchemaKeys.id} = ?',
      whereArgs: [id],
    );
  }

  /// Permanent delete. Only used for account cleanup.
  Future<void> deleteTicket(String id) async {
    final db = await _database;
    await db.delete(tableName, where: '${SchemaKeys.id} = ?', whereArgs: [id]);
  }

  /// Closes the database.
  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  static int _estimatedWait({
    required int aheadOfYou,
    required int waitingCount,
    required int estWaitMinutes,
  }) {
    if (aheadOfYou == 0) return 0;
    final perPerson = waitingCount > 0
        ? math.max(1, (estWaitMinutes / waitingCount).round())
        : 2;
    return aheadOfYou * perPerson;
  }

  static String _formatTime(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';
}

/// A paper ticket decoded from a kiosk QR.
/// Format: `serviceId|organization|serviceName|ticketNumber`
class ScannedTicket {
  const ScannedTicket({
    required this.serviceId,
    required this.organization,
    required this.serviceName,
    required this.ticketNumber,
  });

  final String serviceId;
  final String organization;
  final String serviceName;
  final int ticketNumber;

  /// Returns null if the QR has no usable ticket number.
  static ScannedTicket? parse(String rawValue) {
    final parts = rawValue.trim().split('|');
    if (parts.length < 2) return null;
    final number = parts.length > 3 ? int.tryParse(parts[3].trim()) : null;
    if (number == null || number <= 0) return null;
    return ScannedTicket(
      serviceId: parts[0].trim(),
      organization: parts.length > 1 ? parts[1].trim() : '',
      serviceName: parts.length > 2 && parts[2].trim().isNotEmpty
          ? parts[2].trim()
          : 'Scanned Service',
      ticketNumber: number,
    );
  }
}
