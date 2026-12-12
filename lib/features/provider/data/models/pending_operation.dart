import 'dart:convert';

import '../../../../core/constants/schema_keys.dart';

enum PendingOperationType {
  addWalkIn,
  callNext,
  skipNext,
  skipVisitor,
  updateQueueSettings,
  updateAccount,
}

enum PendingOperationStatus { pending, failed }

class PendingOperation {
  const PendingOperation({
    required this.id,
    required this.serviceId,
    required this.type,
    required this.payload,
    required this.idempotencyKey,
    required this.status,
    required this.createdAt,
    this.lastAttemptAt,
    this.errorMessage,
  });

  final String id;
  final String serviceId;
  final PendingOperationType type;
  final Map<String, dynamic> payload;
  final String idempotencyKey;
  final PendingOperationStatus status;
  final DateTime createdAt;
  final DateTime? lastAttemptAt;
  final String? errorMessage;

  PendingOperation copyWith({
    PendingOperationStatus? status,
    DateTime? lastAttemptAt,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PendingOperation(
      id: id,
      serviceId: serviceId,
      type: type,
      payload: payload,
      idempotencyKey: idempotencyKey,
      status: status ?? this.status,
      createdAt: createdAt,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  Map<String, dynamic> toStorageMap() => {
    SchemaKeys.id: id,
    SchemaKeys.serviceId: serviceId,
    SchemaKeys.operationType: type.name,
    SchemaKeys.payload: jsonEncode(payload),
    SchemaKeys.idempotencyKey: idempotencyKey,
    SchemaKeys.status: status.name,
    SchemaKeys.createdAt: createdAt.toIso8601String(),
    SchemaKeys.lastAttemptAt: lastAttemptAt?.toIso8601String(),
    SchemaKeys.errorMessage: errorMessage,
  };

  factory PendingOperation.fromStorageMap(Map<String, dynamic> map) {
    Map<String, dynamic> decodePayload(Object? raw) {
      if (raw is Map) return Map<String, dynamic>.from(raw);
      if (raw is String && raw.isNotEmpty) {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is Map) return Map<String, dynamic>.from(decoded);
        } catch (_) {}
      }
      return const <String, dynamic>{};
    }

    PendingOperationType parseType(String? raw) {
      for (final t in PendingOperationType.values) {
        if (t.name == raw) return t;
      }
      return PendingOperationType.updateQueueSettings;
    }

    PendingOperationStatus parseStatus(String? raw) {
      for (final s in PendingOperationStatus.values) {
        if (s.name == raw) return s;
      }
      return PendingOperationStatus.pending;
    }

    DateTime? parseDate(Object? raw) {
      if (raw == null) return null;
      return DateTime.tryParse(raw.toString());
    }

    return PendingOperation(
      id: (map[SchemaKeys.id] ?? '').toString(),
      serviceId: (map[SchemaKeys.serviceId] ?? '').toString(),
      type: parseType(map[SchemaKeys.operationType]?.toString()),
      payload: decodePayload(map[SchemaKeys.payload]),
      idempotencyKey: (map[SchemaKeys.idempotencyKey] ?? '').toString(),
      status: parseStatus(map[SchemaKeys.status]?.toString()),
      createdAt: parseDate(map[SchemaKeys.createdAt]) ?? DateTime.now(),
      lastAttemptAt: parseDate(map[SchemaKeys.lastAttemptAt]),
      errorMessage: map[SchemaKeys.errorMessage]?.toString(),
    );
  }
}
