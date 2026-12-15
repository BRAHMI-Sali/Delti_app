import 'dart:math' as math;

import '../../../../core/constants/schema_keys.dart';
import '../../../../core/database/local_store.dart';
import '../../../../core/database/sqlite_local_store.dart';
import '../../../../core/network/api_gateway.dart';
import '../models/service_model.dart';
import '../models/ticket_model.dart';

/// Stores tickets in the shared local SQLite store and syncs with backend when online.
/// Uses the same LocalStore/DB as other features (shared local database per device).
class TicketRepository {
  TicketRepository({this.apiGateway, LocalStore? localStore, this.databasePath})
    : _localStore = localStore ?? SqliteLocalStore(databasePath: databasePath),
      _ownsStore = localStore == null;

  final ApiGateway? apiGateway;

  /// Custom path, used by tests (creates an isolated SqliteLocalStore).
  final String? databasePath;

  final LocalStore _localStore;
  final bool _ownsStore;

  /// Books a ticket on backend and caches it locally.
  /// Falls back to offline local ticket creation if the server is unreachable.
  Future<TicketModel> bookTicket(
    ServiceModel service, {
    int remainingPlaces = 12,
    String? guestName,
  }) async {
    // 1. Block duplicate active ticket locally first
    final existingRows = await _localStore.getTickets();
    for (final row in existingRows) {
      final existing = TicketModel.fromMap(
        Map<String, dynamic>.from(row as Map),
      );
      if (existing.isToday &&
          existing.isInQueue &&
          existing.serviceId.trim().toLowerCase() ==
              service.id.trim().toLowerCase()) {
        throw StateError(
          'You already have active ticket #${existing.ticketNumber} for ${service.name}.',
        );
      }
    }

    // 2. Block if service is closed or paused
    if (!service.isOpen) {
      throw StateError('This branch is currently closed.');
    }
    if (!service.isQueueActive) {
      throw StateError('This queue is currently paused.');
    }

    final now = DateTime.now();

    if (apiGateway != null) {
      try {
        final raw = await apiGateway!.bookTicket(
          serviceId: service.id,
          guestName: guestName,
        );
        final payload = _unwrapTicketMap(raw);
        final remoteTicket = TicketModel.fromMap({
          ...payload,
          if ((payload[SchemaKeys.serviceName] ?? '').toString().isEmpty)
            SchemaKeys.serviceName: service.name,
          if ((payload['category'] ?? '').toString().isEmpty)
            'category': '${service.organization} • Counter 1',
          if ((payload[SchemaKeys.closesAt] ?? '').toString().isEmpty)
            SchemaKeys.closesAt: service.closesAt,
        });

        await _localStore.upsertTicket(remoteTicket.toMap());
        return remoteTicket;
      } catch (e) {
        final msg = e.toString().toLowerCase();
        final isNetworkError =
            msg.contains('socketexception') ||
            msg.contains('connection') ||
            msg.contains('timeout') ||
            msg.contains('failed host lookup');
        if (!isNetworkError) {
          rethrow;
        }
      }
    }

    final highestStored = await _localStore.getHighestTicketNumber(service.id);

    final ticketNumber = math.max(service.nextTicketNumber, highestStored + 1);
    final aheadOfYou = math.max(0, ticketNumber - service.nowServing - 1);
    final counters = service.openCounters < 1 ? 1 : service.openCounters;
    final wait = aheadOfYou == 0
        ? 0
        : ((aheadOfYou * service.avgServiceMinutes) / counters).ceil();
    final localId = 'tkt_${now.millisecondsSinceEpoch}';

    final ticket = TicketModel(
      id: localId,
      ticketNumber: ticketNumber,
      serviceId: service.id,
      serviceName: service.name,
      qrToken: localId,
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

    await _localStore.upsertTicket(ticket.toMap());
    return ticket;
  }

  /// Syncs remote tickets from backend into local store, then returns today's tickets.
  Future<List<TicketModel>> getTodayTickets() async {
    await _syncFromBackend();
    final rows = await _localStore.getTickets();
    return rows
        .map((e) => TicketModel.fromMap(Map<String, dynamic>.from(e as Map)))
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
    await _syncFromBackend();
    final rows = await _localStore.getTickets();
    return rows
        .map((e) => TicketModel.fromMap(Map<String, dynamic>.from(e as Map)))
        .where((ticket) => !ticket.isInQueue)
        .toList();
  }

  /// Saves a paper ticket. Syncs to backend when online so the provider queue
  /// sees it immediately, with an offline SQLite fallback.
  Future<TicketModel> bookScannedTicket({
    required String serviceId,
    required String serviceName,
    required int ticketNumber,
    String category = '',
    int aheadOfYou = 0,
    int estWaitMinutes = 10,
    String closesAt = '17:00',
  }) async {
    final now = DateTime.now();

    if (apiGateway != null && serviceId.isNotEmpty) {
      try {
        final raw = await apiGateway!.bookTicket(
          serviceId: serviceId,
          guestName: 'QR Client (#$ticketNumber)',
        );
        final payload = _unwrapTicketMap(raw);
        final remoteTicket = TicketModel.fromMap({
          ...payload,
          if ((payload[SchemaKeys.serviceName] ?? '').toString().isEmpty)
            SchemaKeys.serviceName: serviceName.isEmpty
                ? 'Scanned Service'
                : serviceName,
          if ((payload['category'] ?? '').toString().isEmpty)
            'category': category,
          if ((payload[SchemaKeys.closesAt] ?? '').toString().isEmpty)
            SchemaKeys.closesAt: closesAt,
        });
        await _localStore.upsertTicket(remoteTicket.toMap());
        return remoteTicket;
      } catch (_) {
        // Offline fallback continues below
      }
    }

    final localId = 'tkt_${now.millisecondsSinceEpoch}';
    final ticket = TicketModel(
      id: localId,
      ticketNumber: ticketNumber,
      serviceId: serviceId,
      serviceName: serviceName.isEmpty ? 'Scanned Service' : serviceName,
      qrToken: localId,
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
    await _localStore.upsertTicket(ticket.toMap());
    return ticket;
  }

  Future<TicketModel?> getTicketById(String id) async {
    final row = await _localStore.getTicketById(id);
    if (row == null) return null;
    return TicketModel.fromMap(Map<String, dynamic>.from(row as Map));
  }

  /// Cancels the ticket on backend and marks the local row cancelled.
  Future<TicketModel?> cancelTicket(String id) async {
    final existing = await getTicketById(id);
    if (existing == null) return null;

    if (apiGateway != null) {
      String remoteId = id;
      if (remoteId.startsWith('tkt_')) {
        try {
          final remoteList = await apiGateway!.fetchMyTickets();
          for (final raw in remoteList) {
            final map = Map<String, dynamic>.from(raw as Map);
            if ((map[SchemaKeys.serviceId] ?? '').toString() ==
                    existing.serviceId &&
                (map[SchemaKeys.ticketNumber]?.toString() ?? '') ==
                    existing.ticketNumber.toString()) {
              remoteId = (map[SchemaKeys.id] ?? '').toString();
              break;
            }
          }
        } catch (_) {}
      }

      if (remoteId.isNotEmpty && !remoteId.startsWith('tkt_')) {
        try {
          await apiGateway!.cancelTicket(remoteId);
        } catch (_) {
          // Still update local cache if offline
        }
      }
    }

    final cancelled = existing.copyWith(queueStatus: TicketStatus.cancelled);
    await _localStore.upsertTicket(cancelled.toMap());
    return cancelled;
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

    final perPerson = ticket.aheadOfYou > 0
        ? math.max(1, (ticket.estWaitMinutes / ticket.aheadOfYou).round())
        : 5;
    final wait = reached ? 0 : ahead * perPerson;

    final progress = ticket.aheadOfYou - ahead;
    final updated = ticket.copyWith(
      queueStatus: reached ? TicketStatus.completed : ticket.queueStatus,
      aheadOfYou: ahead,
      stillInQueue: math.max(ahead, ticket.stillInQueue - progress),
      estWaitMinutes: wait,
      expectedTime: _formatTime(DateTime.now().add(Duration(minutes: wait))),
      remainingPlaces: math.max(0, ticket.remainingPlaces - progress),
    );

    await _localStore.upsertTicket(updated.toMap());
    return updated;
  }

  Future<void> setNotifyMe(String id, bool enabled) async {
    final ticket = await getTicketById(id);
    if (ticket == null) return;
    await _localStore.upsertTicket(ticket.copyWith(notifyMe: enabled).toMap());
  }

  /// Permanent delete. Only used for account cleanup.
  Future<void> deleteTicket(String id) async {
    await _localStore.deleteTicket(id);
  }

  /// Closes the underlying store only if this repository created it.
  Future<void> close() async {
    if (_ownsStore && _localStore is SqliteLocalStore) {
      await _localStore.close();
    }
  }

  Future<void> _syncFromBackend() async {
    if (apiGateway == null) return;
    try {
      final remoteList = await apiGateway!.fetchMyTickets();
      final existingRows = await _localStore.getTickets();

      for (final raw in remoteList) {
        final model = TicketModel.fromMap(
          Map<String, dynamic>.from(raw as Map),
        );
        // Clean up any stale offline placeholder ticket for the same service/number.
        for (final row in existingRows) {
          final existing = Map<String, dynamic>.from(row as Map);
          final existingId = (existing[SchemaKeys.id] ?? '').toString();
          final sameService =
              (existing[SchemaKeys.serviceId] ?? '').toString() ==
              model.serviceId;
          final sameNumber =
              (existing[SchemaKeys.ticketNumber]?.toString() ?? '') ==
              model.ticketNumber.toString();
          if (existingId.startsWith('tkt_') && sameService && sameNumber) {
            await _localStore.deleteTicket(existingId);
          }
        }
        await _localStore.upsertTicket(model.toMap());
      }
    } catch (_) {
      // Offline: fall back silently to cached local tickets
    }
  }

  Map<String, dynamic> _unwrapTicketMap(dynamic raw) {
    final map = Map<String, dynamic>.from(raw as Map);
    if (map['ticket'] is Map) {
      return Map<String, dynamic>.from(map['ticket'] as Map);
    }
    return map;
  }

  static int _estimatedWait({
    required int aheadOfYou,
    required int waitingCount,
    required int estWaitMinutes,
  }) {
    if (aheadOfYou == 0) return 0;
    final perPerson = waitingCount > 0
        ? math.max(1, (estWaitMinutes / waitingCount).round())
        : 5;
    return aheadOfYou * perPerson;
  }

  static String _formatTime(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';
}

/// A branch decoded from a provider-generated QR (`delti://branch?serviceId=...`).
class ScannedBranch {
  const ScannedBranch({
    required this.serviceId,
    this.name = '',
    this.organization = '',
  });

  final String serviceId;
  final String name;
  final String organization;

  static ScannedBranch? parse(String rawValue) {
    final trimmed = rawValue.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri == null) return null;
    if (uri.scheme.toLowerCase() != 'delti' ||
        uri.host.toLowerCase() != 'branch') {
      return null;
    }

    final serviceId =
        (uri.queryParameters['serviceId'] ??
                uri.queryParameters['service_id'] ??
                uri.queryParameters['id'] ??
                '')
            .trim();
    if (serviceId.isEmpty) return null;

    return ScannedBranch(
      serviceId: serviceId,
      name:
          (uri.queryParameters['name'] ??
                  uri.queryParameters['serviceName'] ??
                  '')
              .trim(),
      organization:
          (uri.queryParameters['org'] ??
                  uri.queryParameters['organization'] ??
                  '')
              .trim(),
    );
  }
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
