import '../../../../core/constants/schema_keys.dart';
import '../../../../core/database/local_store.dart';
import '../../../../core/database/session_storage.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../client/data/models/service_model.dart';
import '../models/pending_operation.dart';
import '../models/provider_visitor.dart';

/// Local persistence used by the Provider module.
///
/// - Provider profile is kept in the existing [SessionStorage].
/// - Service/queue configuration is kept in the existing SQLite `services_cache`.
/// - Visitors are kept in the additive SQLite `provider_visitors` table.
/// - For local unification (same device/shared DB), provider visitors are also
///   mirrored to the shared `tickets` table and client tickets are read back as
///   visitors. This keeps repositories separated but uses one local database.
class ProviderLocalDataSource {
  ProviderLocalDataSource({
    required LocalStore localStore,
    required SessionStorage sessionStorage,
  }) : _localStore = localStore,
       _sessionStorage = sessionStorage;

  final LocalStore _localStore;
  final SessionStorage _sessionStorage;

  Future<UserModel?> loadSessionUser(String userId) async {
    final raw = await _sessionStorage.getUser();
    if (raw is! Map) return null;
    final user = UserModel.fromMap(Map<String, dynamic>.from(raw));
    if (user.id.isEmpty || user.id != userId) return null;
    return user;
  }

  Future<void> saveUser(UserModel user) async {
    if (user.id.isEmpty) return;
    await _sessionStorage.saveSession(user.toMap());
  }

  Future<ServiceModel?> loadService(UserModel user) async {
    final sessionService = user.service;
    if (sessionService != null && sessionService.id.isNotEmpty) {
      return sessionService;
    }

    final rows = await _localStore.getServices();
    for (final row in rows) {
      final map = Map<String, dynamic>.from(row as Map);
      final id = (map[SchemaKeys.id] ?? '').toString();
      final providerId =
          (map[SchemaKeys.providerId] ?? map['provider_id'] ?? '').toString();
      final matchesId = user.serviceId != null && user.serviceId == id;
      final matchesProvider = providerId.isNotEmpty && providerId == user.id;
      if (matchesId || matchesProvider) {
        return ServiceModel.fromMap(map);
      }
    }

    return sessionService;
  }

  Future<void> saveService(ServiceModel service) async {
    if (service.id.isEmpty) return;
    await _localStore.upsertService(service.toMap());
  }

  Future<List<ProviderVisitor>> loadVisitors(String serviceId) async {
    if (serviceId.isEmpty) return const [];
    try {
      // 1) Provider-native visitors (existing table, kept for teammate work).
      final rows = await _localStore.getProviderVisitors(serviceId);
      final providerVisitors = rows
          .map(
            (row) => ProviderVisitor.fromStorageMap(
              Map<String, dynamic>.from(row as Map),
            ),
          )
          .toList();

      // 2) Client tickets from shared tickets table (same local DB).
      //    This lets a client ticket appear in provider queue locally.
      final ticketRows = await _localStore.getTickets();
      final ticketVisitors = ticketRows
          .map((row) => Map<String, dynamic>.from(row as Map))
          .where(
            (map) => (map[SchemaKeys.serviceId] ?? '').toString() == serviceId,
          )
          .map(ProviderVisitor.fromTicketMap)
          .toList();

      // Merge by ticketNumber; provider_visitor record wins (has counter/action metadata).
      final byTicket = <int, ProviderVisitor>{
        for (final v in ticketVisitors) v.ticketNumber: v,
        for (final v in providerVisitors) v.ticketNumber: v,
      };

      final merged = byTicket.values.toList()
        ..sort((a, b) {
          final byCreated = a.createdAt.compareTo(b.createdAt);
          if (byCreated != 0) return byCreated;
          return a.ticketNumber.compareTo(b.ticketNumber);
        });
      return merged;
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveVisitors(
    String serviceId,
    List<ProviderVisitor> visitors, {
    String serviceName = '',
    String closesAt = '17:00',
  }) async {
    if (serviceId.isEmpty) return;

    // Read existing shared tickets once so we can reuse IDs and avoid duplicates.
    final existingTickets = (await _localStore.getTickets())
        .map((row) => Map<String, dynamic>.from(row as Map))
        .where((m) => (m[SchemaKeys.serviceId] ?? '').toString() == serviceId)
        .toList();

    for (final visitor in visitors) {
      // Keep existing provider_visitors table (teammate DB structure preserved).
      await _localStore.upsertProviderVisitor(visitor.toStorageMap());

      // Find existing shared ticket row with same service+ticketNumber.
      Map<String, dynamic>? existing;
      for (final t in existingTickets) {
        final sameNumber =
            (t[SchemaKeys.ticketNumber]?.toString() ?? '') ==
            visitor.ticketNumber.toString();
        if (sameNumber) {
          existing = t;
          break;
        }
      }

      final ticketMap = visitor.toTicketMap(
        serviceName: serviceName,
        closesAt: closesAt,
      );

      // Reuse existing ticket ID to prevent duplicate ticket rows.
      if (existing != null && (existing[SchemaKeys.id] ?? '').toString().isNotEmpty) {
        ticketMap[SchemaKeys.id] = existing[SchemaKeys.id].toString();
        // Keep original createdAt when available.
        ticketMap[SchemaKeys.createdAt] =
            (existing[SchemaKeys.createdAt] ?? ticketMap[SchemaKeys.createdAt]).toString();
        // Keep notifyMe value if it already exists.
        if (existing.containsKey('notifyMe')) {
          ticketMap['notifyMe'] = existing['notifyMe'];
        }
      }

      // Mirror to shared tickets table so client/provider use same local record.
      await _localStore.upsertTicket(ticketMap);
    }
  }

  Future<int> highestStoredTicketNumber(String serviceId) async {
    if (serviceId.isEmpty) return 0;
    final providerHighest =
        await _localStore.getHighestProviderTicketNumber(serviceId);
    final ticketHighest = await _localStore.getHighestTicketNumber(serviceId);
    return providerHighest > ticketHighest ? providerHighest : ticketHighest;
  }

  Future<int> highestClientTicketNumber(String serviceId) async {
    if (serviceId.isEmpty) return 0;
    return _localStore.getHighestTicketNumber(serviceId);
  }

  Future<List<PendingOperation>> loadPendingOperations(String serviceId) async {
    final rows = await _localStore.getPendingOperations(serviceId: serviceId);
    return rows.map(PendingOperation.fromStorageMap).toList();
  }

  Future<void> savePendingOperation(PendingOperation operation) async {
    await _localStore.upsertPendingOperation(operation.toStorageMap());
  }

  Future<void> deletePendingOperation(String id) async {
    await _localStore.deletePendingOperation(id);
  }

  /// Used by tests or cleanup tools.
  Future<void> clearVisitors(String serviceId) async {
    await _localStore.clearProviderVisitors(serviceId);
  }
}
