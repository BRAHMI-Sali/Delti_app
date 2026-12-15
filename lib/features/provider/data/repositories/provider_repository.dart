import 'dart:math' as math;

import '../../../../core/config/api_config.dart';
import '../../../../core/constants/schema_keys.dart';
import '../../../../core/database/local_store.dart';
import '../../../../core/database/session_storage.dart';
import '../../../../core/network/api_gateway.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../client/data/models/service_model.dart';
import '../datasources/provider_local_data_source.dart';
import '../models/pending_operation.dart';
import '../models/provider_account.dart';
import '../models/provider_exception.dart';
import '../models/provider_sync_report.dart';
import '../models/provider_visitor.dart';

/// Provider data access.
///
/// Local-first: every action is saved locally first (offline support), then a
/// pending operation is queued for backend sync. When a hosted API is
/// configured, pending operations are flushed in order with idempotency keys.
class ProviderRepository {
  ProviderRepository({
    required ApiGateway apiGateway,
    required SessionStorage sessionStorage,
    LocalStore? localStore,
    bool? enableRemoteSync,
  }) : _apiGateway = apiGateway,
       _localStore = localStore ?? InMemoryLocalStore(),
       _sessionStorage = sessionStorage,
       enableRemoteSync = enableRemoteSync ?? ApiConfig.hasHostedApi {
    _local = ProviderLocalDataSource(
      localStore: _localStore,
      sessionStorage: _sessionStorage,
    );
  }

  final ApiGateway _apiGateway;
  final LocalStore _localStore;
  final SessionStorage _sessionStorage;
  late final ProviderLocalDataSource _local;
  final bool enableRemoteSync;

  Future<ProviderSyncReport> loadAccount(UserModel signedInUser) async {
    if (!signedInUser.isProvider) {
      throw const ProviderException(ProviderErrorCode.notProvider);
    }

    final storedUser = await _local.loadSessionUser(signedInUser.id);
    var user = storedUser == null
        ? signedInUser
        : _mergeUsers(storedUser, signedInUser);

    var service = await _local.loadService(user);
    if (service == null) {
      throw const ProviderException(ProviderErrorCode.missingService);
    }

    service = _withIdentity(service, user);
    user = _userWithService(user, service);
    await _local.saveUser(user);
    await _local.saveService(service);

    var account = _syncStats(
      ProviderAccount(
        user: user,
        service: service,
        visitors: await _local.loadVisitors(service.id),
      ),
    );
    await _persist(account);

    if (enableRemoteSync) {
      account = await _tryRefreshFromRemote(account);
      account = await _flushPending(account);
      account = await _tryRefreshFromRemote(account);
    }

    return _report(
      account,
      lastSyncedAt: enableRemoteSync ? DateTime.now() : null,
    );
  }

  Future<ProviderSyncReport> syncPending(ProviderAccount account) async {
    if (!enableRemoteSync) {
      return _report(account);
    }
    var current = account;
    current = await _flushPending(current);
    current = await _tryRefreshFromRemote(current);
    return _report(current, lastSyncedAt: DateTime.now());
  }

  Future<ProviderSyncReport> updateAccount(
    ProviderAccount account, {
    required Map<String, dynamic> provider,
    required Map<String, dynamic> service,
  }) async {
    final serviceMap = <String, dynamic>{
      ...account.service.toMap(),
      ...service,
    };
    serviceMap[SchemaKeys.id] = account.service.id;
    serviceMap[SchemaKeys.providerId] = account.user.id;

    final updatedService = ServiceModel.fromMap(serviceMap);
    final updatedUser = UserModel(
      id: account.user.id,
      fullName: (provider[SchemaKeys.fullName] ?? account.user.fullName)
          .toString()
          .trim(),
      email: (provider[SchemaKeys.email] ?? account.user.email)
          .toString()
          .trim(),
      phone: (provider[SchemaKeys.phone] ?? account.user.phone)
          .toString()
          .trim(),
      role: UserRole.provider,
      token: account.user.token,
      serviceId: updatedService.id,
      service: updatedService,
    );

    final updated = await _persist(
      ProviderAccount(
        user: updatedUser,
        service: updatedService,
        visitors: account.visitors,
      ),
    );
    await _enqueue(
      serviceId: updated.service.id,
      type: PendingOperationType.updateAccount,
      payload: {'provider': provider, 'service': serviceMap},
    );
    return _syncAfterLocalChange(updated);
  }

  Future<ProviderSyncReport> updateQueueSettings(
    ProviderAccount account, {
    int? openCounters,
    bool? allowWalkIns,
    bool? isOpen,
    bool? isQueueActive,
    String? opensAt,
    String? closesAt,
  }) async {
    final requestedCounters = openCounters ?? account.service.openCounters;
    final counters = requestedCounters < 1 ? 1 : requestedCounters;
    final updatedService = account.service.copyWith(
      openCounters: counters,
      allowWalkIns: allowWalkIns,
      isOpen: isOpen,
      isQueueActive: isQueueActive,
      opensAt: opensAt,
      closesAt: closesAt,
    );

    final updated = await _persist(
      ProviderAccount(
        user: _userWithService(account.user, updatedService),
        service: updatedService,
        visitors: account.visitors,
      ),
    );

    final settings = <String, dynamic>{
      if (openCounters != null) 'openCounters': counters,
      if (allowWalkIns != null) 'allowWalkIns': allowWalkIns,
      if (isOpen != null) 'isOpen': isOpen,
      if (isQueueActive != null) 'isQueueActive': isQueueActive,
      if (opensAt != null) 'opensAt': opensAt,
      if (closesAt != null) 'closesAt': closesAt,
    };
    await _enqueue(
      serviceId: updated.service.id,
      type: PendingOperationType.updateQueueSettings,
      payload: settings,
    );
    return _syncAfterLocalChange(updated);
  }

  Future<ProviderSyncReport> toggleQueue(ProviderAccount account) async {
    if (!account.service.isOpen) {
      throw const ProviderException(ProviderErrorCode.branchClosed);
    }
    return updateQueueSettings(
      account,
      isQueueActive: !account.service.isQueueActive,
    );
  }

  Future<ProviderSyncReport> setQueueOpen(
    ProviderAccount account, {
    required bool isOpen,
  }) {
    return updateQueueSettings(account, isOpen: isOpen, isQueueActive: isOpen);
  }

  Future<ProviderSyncReport> addVisitor(
    ProviderAccount account, {
    required String name,
    required String type,
  }) async {
    if (!account.service.isOpen) {
      throw const ProviderException(ProviderErrorCode.branchClosed);
    }
    if (!account.service.isQueueActive) {
      throw const ProviderException(ProviderErrorCode.queuePaused);
    }

    final visitorHighest = account.visitors.fold<int>(
      0,
      (max, v) => math.max(max, v.ticketNumber),
    );
    final providerHighest = await _local.highestStoredTicketNumber(
      account.service.id,
    );
    final clientHighest = await _local.highestClientTicketNumber(
      account.service.id,
    );
    final ticketNumber =
        math.max(
          math.max(visitorHighest, providerHighest),
          math.max(clientHighest, account.service.nowServing),
        ) +
        1;

    final isQr = type == 'QR';
    final visitor = ProviderVisitor(
      id: 'vis_${DateTime.now().microsecondsSinceEpoch}',
      serviceId: account.service.id,
      ticketNumber: ticketNumber,
      name: name.trim().isEmpty
          ? (isQr ? 'QR Client' : 'Walk-in Guest')
          : name.trim(),
      type: isQr ? 'QR' : 'Walk-in',
      status: ProviderVisitorStatus.waiting,
      createdAt: DateTime.now(),
    );

    final updated = await _persist(
      account.copyWith(visitors: [...account.visitors, visitor]),
    );
    await _enqueue(
      serviceId: updated.service.id,
      type: PendingOperationType.addWalkIn,
      payload: {
        'name': visitor.name,
        'type': visitor.type,
        'localId': visitor.id,
      },
    );
    return _syncAfterLocalChange(updated);
  }

  Future<ProviderSyncReport> callNext(ProviderAccount account) async {
    _ensureQueueCanMove(account);
    final visitor = account.nextWaiting;
    if (visitor == null) return _report(account);

    final counters = account.service.openCounters < 1
        ? 1
        : account.service.openCounters;
    final served = visitor.copyWith(
      status: ProviderVisitorStatus.served,
      actionAt: DateTime.now(),
      counter: (account.servedToday % counters) + 1,
    );

    final updatedService = account.service.copyWith(
      nowServing: visitor.ticketNumber,
    );
    final updated = await _persist(
      ProviderAccount(
        user: _userWithService(account.user, updatedService),
        service: updatedService,
        visitors: _replaceVisitor(account.visitors, served),
      ),
    );
    await _enqueue(
      serviceId: updated.service.id,
      type: PendingOperationType.callNext,
      payload: {'visitorId': visitor.id},
    );
    return _syncAfterLocalChange(updated);
  }

  Future<ProviderSyncReport> skipNext(ProviderAccount account) async {
    _ensureQueueCanMove(account);
    final visitor = account.nextWaiting;
    if (visitor == null) return _report(account);

    final skipped = visitor.copyWith(
      status: ProviderVisitorStatus.skipped,
      actionAt: DateTime.now(),
    );
    final updated = await _persist(
      account.copyWith(visitors: _replaceVisitor(account.visitors, skipped)),
    );
    await _enqueue(
      serviceId: updated.service.id,
      type: PendingOperationType.skipNext,
      payload: {'visitorId': visitor.id},
    );
    return _syncAfterLocalChange(updated);
  }

  Future<ProviderSyncReport> skipVisitor(
    ProviderAccount account,
    String visitorId,
  ) async {
    _ensureQueueCanMove(account);
    final visitor = account.visitors
        .where((v) => v.id == visitorId && v.isWaiting)
        .cast<ProviderVisitor?>()
        .firstWhere((_) => true, orElse: () => null);
    if (visitor == null) return _report(account);

    final skipped = visitor.copyWith(
      status: ProviderVisitorStatus.skipped,
      actionAt: DateTime.now(),
    );
    final updated = await _persist(
      account.copyWith(visitors: _replaceVisitor(account.visitors, skipped)),
    );
    await _enqueue(
      serviceId: updated.service.id,
      type: PendingOperationType.skipVisitor,
      payload: {'visitorId': visitorId},
    );
    return _syncAfterLocalChange(updated);
  }

  Future<void> _enqueue({
    required String serviceId,
    required PendingOperationType type,
    required Map<String, dynamic> payload,
  }) async {
    final now = DateTime.now();
    final op = PendingOperation(
      id: 'op_${now.microsecondsSinceEpoch}',
      serviceId: serviceId,
      type: type,
      payload: payload,
      idempotencyKey:
          'idem_${now.microsecondsSinceEpoch}_${math.Random().nextInt(999999)}',
      status: PendingOperationStatus.pending,
      createdAt: now,
    );
    await _local.savePendingOperation(op);
  }

  Future<ProviderSyncReport> _syncAfterLocalChange(
    ProviderAccount account,
  ) async {
    if (!enableRemoteSync) {
      return _report(account);
    }
    try {
      final flushed = await _flushPending(account);
      final refreshed = await _tryRefreshFromRemote(flushed);
      return _report(refreshed, lastSyncedAt: DateTime.now());
    } catch (_) {
      return _report(account);
    }
  }

 Future<ProviderAccount> _flushPending(ProviderAccount account) async {
    // Discard any dead operations that were queued under an offline local_service_ ID
    if (account.service.id.startsWith('local_service_')) {
      return account;
    }

    final pending = await _local.loadPendingOperations(account.service.id);
    if (pending.isEmpty) return account;

    var current = account;
    for (final op in pending) {
      if (op.serviceId.startsWith('local_service_')) {
        await _local.deletePendingOperation(op.id);
        continue;
      }
      if (op.status == PendingOperationStatus.failed) {
        await _local.savePendingOperation(
          op.copyWith(
            status: PendingOperationStatus.pending,
            clearError: true,
            lastAttemptAt: DateTime.now(),
          ),
        );
      }
      try {
        current = await _applyRemoteOperation(current, op);
        await _local.deletePendingOperation(op.id);
      } catch (e) {
        final msg = e.toString().toLowerCase();
        // Drop permanent client/validation errors so one rejected op cannot block the queue.
        if (msg.contains('400') ||
            msg.contains('404') ||
            msg.contains('422') ||
            msg.contains('invalid') ||
            msg.contains('not found') ||
            msg.contains('no waiting')) {
          await _local.deletePendingOperation(op.id);
          continue;
        }
        await _local.savePendingOperation(
          op.copyWith(
            status: PendingOperationStatus.pending,
            clearError: true,
            lastAttemptAt: DateTime.now(),
          ),
        );
        rethrow;
      }
    }
    return current;
  }

  Future<ProviderAccount> _applyRemoteOperation(
    ProviderAccount account,
    PendingOperation op,
  ) async {
    switch (op.type) {
      case PendingOperationType.addWalkIn:
        final resp = await _apiGateway.addProviderVisitor(
          serviceId: account.service.id,
          name: (op.payload['name'] ?? '').toString(),
          type: (op.payload['type'] ?? 'Walk-in').toString(),
          idempotencyKey: op.idempotencyKey,
        );
        final remoteVisitor = resp['visitor'] is Map
            ? Map<String, dynamic>.from(resp['visitor'] as Map)
            : (resp['ticket'] is Map
                  ? Map<String, dynamic>.from(resp['ticket'] as Map)
                  : const <String, dynamic>{});
        final remoteId = (remoteVisitor['id'] ?? '').toString();
        final localId = (op.payload['localId'] ?? '').toString();
        if (remoteId.isNotEmpty && localId.isNotEmpty) {
          final updatedVisitors = account.visitors.map((v) {
            if (v.id != localId) return v;
            return ProviderVisitor(
              id: remoteId,
              serviceId: v.serviceId,
              ticketNumber: v.ticketNumber,
              name: v.name,
              type: v.type,
              status: v.status,
              createdAt: v.createdAt,
              actionAt: v.actionAt,
              counter: v.counter,
            );
          }).toList();
          final updatedAccount = account.copyWith(visitors: updatedVisitors);
          await _persist(updatedAccount);
          return updatedAccount;
        }
        return account;
      case PendingOperationType.callNext:
        await _apiGateway.callProviderNext(
          serviceId: account.service.id,
          idempotencyKey: op.idempotencyKey,
        );
        return account;
      case PendingOperationType.skipNext:
        await _apiGateway.skipProviderNext(
          serviceId: account.service.id,
          idempotencyKey: op.idempotencyKey,
        );
        return account;
      case PendingOperationType.skipVisitor:
        await _apiGateway.skipProviderVisitor(
          serviceId: account.service.id,
          visitorId: (op.payload['visitorId'] ?? '').toString(),
          idempotencyKey: op.idempotencyKey,
        );
        return account;
      case PendingOperationType.updateQueueSettings:
        await _apiGateway.updateProviderQueueSettings(
          serviceId: account.service.id,
          settings: Map<String, dynamic>.from(op.payload),
          idempotencyKey: op.idempotencyKey,
        );
        return account;
      case PendingOperationType.updateAccount:
        final provider = Map<String, dynamic>.from(
          op.payload['provider'] as Map? ?? const {},
        );
        final service = Map<String, dynamic>.from(
          op.payload['service'] as Map? ?? const {},
        );
        await _apiGateway.updateProviderAccount(
          provider: provider,
          service: service,
        );
        return account;
    }
  }

  Future<ProviderAccount> _tryRefreshFromRemote(ProviderAccount account) async {
    try {
      final response = await _apiGateway.fetchProviderAccount();
      final remote = UserModel.fromMap(Map<String, dynamic>.from(response));
      if (remote.id.isNotEmpty && remote.id != account.user.id) return account;
      final mergedUser = _mergeUsers(remote, account.user);
      var mergedService = remote.service != null
          ? _withIdentity(remote.service!, mergedUser)
          : account.service;

      var mergedVisitors = account.visitors;
      try {
        final queueResp = await _apiGateway.fetchProviderQueue(
          serviceId: mergedService.id,
        );
        if (queueResp['service'] is Map) {
          final freshService = ServiceModel.fromMap(
            Map<String, dynamic>.from(queueResp['service'] as Map),
          );
          mergedService = _withIdentity(freshService, mergedUser);
        }
        final rawVisitors =
            queueResp['visitors'] ??
            (queueResp['service'] is Map
                ? (queueResp['service'] as Map)['visitors']
                : null);
        if (rawVisitors is List) {
          mergedVisitors = rawVisitors.map((raw) {
            final m = Map<String, dynamic>.from(raw as Map);
            return ProviderVisitor(
              id: (m['id'] ?? '').toString(),
              serviceId: mergedService.id,
              ticketNumber: (m['ticket'] ?? m['ticketNumber'] ?? 0) is num
                  ? ((m['ticket'] ?? m['ticketNumber']) as num).toInt()
                  : int.tryParse('${m['ticket'] ?? m['ticketNumber']}') ?? 0,
              name: (m['name'] ?? 'Client').toString(),
              type: (m['type'] ?? 'App').toString(),
              status: ProviderVisitorStatus.fromString(
                (m['status'] ?? 'Waiting').toString(),
              ),
              createdAt:
                  DateTime.tryParse((m['createdAt'] ?? '').toString()) ??
                  DateTime.now(),
              actionAt: DateTime.tryParse((m['actionAt'] ?? '').toString()),
              counter: m['counter'] is num
                  ? (m['counter'] as num).toInt()
                  : int.tryParse('${m['counter']}'),
            );
          }).toList();
        }
      } catch (_) {
        // Keep existing visitors if queue fetch fails
      }

      final refreshed = _syncStats(
        ProviderAccount(
          user: _userWithService(mergedUser, mergedService),
          service: mergedService,
          visitors: mergedVisitors,
        ),
      );
      await _persist(refreshed);
      return refreshed;
    } catch (_) {
      return account;
    }
  }

  Future<ProviderSyncReport> _report(
    ProviderAccount account, {
    DateTime? lastSyncedAt,
  }) async {
    final pending = await _local.loadPendingOperations(account.service.id);
    final hasFailed = pending.any(
      (op) => op.status == PendingOperationStatus.failed,
    );
    final status = !enableRemoteSync
        ? ProviderSyncStatusValue.offlineCached
        : hasFailed
        ? ProviderSyncStatusValue.syncFailed
        : pending.isNotEmpty
        ? ProviderSyncStatusValue.pendingSync
        : ProviderSyncStatusValue.onlineSynced;
    return ProviderSyncReport(
      account: account,
      status: status,
      pendingCount: pending.length,
      lastSyncedAt: lastSyncedAt,
    );
  }

  void _ensureQueueCanMove(ProviderAccount account) {
    if (!account.service.isOpen) {
      throw const ProviderException(ProviderErrorCode.branchClosed);
    }
    if (!account.service.isQueueActive) {
      throw const ProviderException(ProviderErrorCode.queuePaused);
    }
  }

  ServiceModel _withIdentity(ServiceModel service, UserModel user) {
    if (service.id.isNotEmpty && service.providerId == user.id) {
      return service;
    }
    final map = <String, dynamic>{...service.toMap()};
    if (service.id.isEmpty) {
      map[SchemaKeys.id] = 'local_service_${user.id}';
    }
    map[SchemaKeys.providerId] = user.id;
    return ServiceModel.fromMap(map);
  }

  UserModel _userWithService(UserModel user, ServiceModel service) {
    return UserModel(
      id: user.id,
      fullName: user.fullName,
      email: user.email,
      phone: user.phone,
      role: UserRole.provider,
      token: user.token,
      serviceId: service.id,
      service: service,
    );
  }

  UserModel _mergeUsers(UserModel primary, UserModel fallback) {
    return UserModel(
      id: primary.id.isNotEmpty ? primary.id : fallback.id,
      fullName: primary.fullName.isNotEmpty
          ? primary.fullName
          : fallback.fullName,
      email: primary.email.isNotEmpty ? primary.email : fallback.email,
      phone: primary.phone.isNotEmpty ? primary.phone : fallback.phone,
      role: UserRole.provider,
      token: primary.token.isNotEmpty ? primary.token : fallback.token,
      serviceId: primary.serviceId ?? fallback.serviceId,
      service: primary.service ?? fallback.service,
    );
  }

  ProviderAccount _syncStats(ProviderAccount account) {
    final service = account.service.copyWith(
      waitingCount: account.waitingCount,
      estWaitMinutes: account.estimatedWaitMinutes,
      completedToday: account.servedToday,
    );
    return ProviderAccount(
      user: _userWithService(account.user, service),
      service: service,
      visitors: account.visitors,
    );
  }

  Future<ProviderAccount> _persist(ProviderAccount account) async {
    final synced = _syncStats(account);
    // Save visitors to shared local DB (provider_visitors + tickets mirror).
    await _local.saveVisitors(
      synced.service.id,
      synced.visitors,
      serviceName: synced.service.name,
      closesAt: synced.service.closesAt,
    );
    await _local.saveService(synced.service);
    await _local.saveUser(synced.user);
    return synced;
  }

  List<ProviderVisitor> _replaceVisitor(
    List<ProviderVisitor> visitors,
    ProviderVisitor updated,
  ) {
    return visitors
        .map((visitor) => visitor.id == updated.id ? updated : visitor)
        .toList();
  }
}
