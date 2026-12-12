import 'package:equatable/equatable.dart';

import '../../../../core/constants/schema_keys.dart';

/// Status of a visitor inside a Provider queue.
enum ProviderVisitorStatus {
  waiting('Waiting'),
  served('Served'),
  skipped('Skipped');

  const ProviderVisitorStatus(this.label);

  final String label;

  static ProviderVisitorStatus fromString(String? value) {
    final normalized = (value ?? '').trim().toLowerCase();
    for (final status in ProviderVisitorStatus.values) {
      if (normalized == status.label.toLowerCase() ||
          normalized == status.name) {
        return status;
      }
    }
    return ProviderVisitorStatus.waiting;
  }
}

/// One person waiting for (or already handled by) a Provider branch.
///
/// The UI still works with maps, so [toUiMap] keeps the same keys the existing
/// widgets already use (`ticket`, `name`, `type`, `status`, ...).
class ProviderVisitor extends Equatable {
  const ProviderVisitor({
    required this.id,
    required this.serviceId,
    required this.ticketNumber,
    required this.name,
    required this.type,
    required this.status,
    required this.createdAt,
    this.actionAt,
    this.counter,
  });

  final String id;
  final String serviceId;
  final int ticketNumber;
  final String name;

  /// Walk-in, QR or App (the existing UI uses these labels).
  final String type;
  final ProviderVisitorStatus status;
  final DateTime createdAt;

  /// When the visitor was served or skipped.
  final DateTime? actionAt;
  final int? counter;

  bool get isWaiting => status == ProviderVisitorStatus.waiting;
  bool get isServed => status == ProviderVisitorStatus.served;
  bool get isSkipped => status == ProviderVisitorStatus.skipped;

  String? get actionTime => actionAt == null ? null : _formatTime(actionAt!);

  /// Used for "served today" / "skipped today" statistics.
  bool get wasHandledToday {
    final date = actionAt ?? createdAt;
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  ProviderVisitor copyWith({
    int? ticketNumber,
    String? name,
    String? type,
    ProviderVisitorStatus? status,
    DateTime? actionAt,
    int? counter,
  }) {
    return ProviderVisitor(
      id: id,
      serviceId: serviceId,
      ticketNumber: ticketNumber ?? this.ticketNumber,
      name: name ?? this.name,
      type: type ?? this.type,
      status: status ?? this.status,
      createdAt: createdAt,
      actionAt: actionAt ?? this.actionAt,
      counter: counter ?? this.counter,
    );
  }

  /// Shape expected by [VisitorTile] and the visitors screen.
  Map<String, dynamic> toUiMap() => {
    SchemaKeys.id: id,
    'ticket': ticketNumber,
    'name': name,
    'type': type,
    'status': status.label,
    'actionTime': actionTime,
    'counter': counter,
  };

  /// Shape stored in SQLite.
  Map<String, dynamic> toStorageMap() => {
    SchemaKeys.id: id,
    SchemaKeys.serviceId: serviceId,
    SchemaKeys.ticketNumber: ticketNumber,
    SchemaKeys.name: name,
    SchemaKeys.visitorType: type,
    SchemaKeys.queueStatus: status.label,
    SchemaKeys.counter: counter,
    SchemaKeys.actionAt: actionAt?.toIso8601String(),
    SchemaKeys.createdAt: createdAt.toIso8601String(),
  };

  /// Converts a provider visitor into the shared ticket shape (tickets table).
  /// This is the local bridge so provider queue actions and client tickets
  /// can map to the same service/ticket number in one shared local DB.
  Map<String, dynamic> toTicketMap({
    required String serviceName,
    String closesAt = '17:00',
  }) {
    // Map provider statuses to client ticket statuses.
    final String ticketStatus;
    if (status == ProviderVisitorStatus.served) {
      ticketStatus = 'Completed';
    } else if (status == ProviderVisitorStatus.skipped) {
      ticketStatus = 'Cancelled';
    } else {
      ticketStatus = 'Active';
    }

    return <String, dynamic>{
      SchemaKeys.id: 'queue_${serviceId}_$ticketNumber',
      SchemaKeys.ticketNumber: ticketNumber,
      SchemaKeys.serviceId: serviceId,
      SchemaKeys.serviceName: serviceName,
      'category': type,
      SchemaKeys.queueStatus: ticketStatus,
      'aheadOfYou': 0,
      'stillInQueue': 0,
      'remainingPlaces': 0,
      SchemaKeys.estWaitMinutes: 0,
      'expectedTime': '',
      SchemaKeys.closesAt: closesAt,
      'notifyMe': 1,
      SchemaKeys.createdAt: createdAt.toIso8601String(),
      // Extra metadata (safe extra columns are ignored by old readers; kept in map).
      'sourceRole': 'provider',
      'visitorName': name,
      'visitorType': type,
      'actionAt': actionAt?.toIso8601String(),
    };
  }

  factory ProviderVisitor.fromStorageMap(Map<String, dynamic> map) {
    int asInt(Object? value, int fallback) =>
        value is num ? value.toInt() : int.tryParse('$value') ?? fallback;

    DateTime? parseDate(Object? value) {
      if (value == null || value.toString().isEmpty) return null;
      return DateTime.tryParse(value.toString());
    }

    final counterValue = map[SchemaKeys.counter];
    return ProviderVisitor(
      id: (map[SchemaKeys.id] ?? '').toString(),
      serviceId: (map[SchemaKeys.serviceId] ?? '').toString(),
      ticketNumber: asInt(map[SchemaKeys.ticketNumber], 0),
      name: (map[SchemaKeys.name] ?? '').toString(),
      type: (map[SchemaKeys.visitorType] ?? 'Walk-in').toString(),
      status: ProviderVisitorStatus.fromString(
        map[SchemaKeys.queueStatus]?.toString(),
      ),
      counter: counterValue is num
          ? counterValue.toInt()
          : int.tryParse('$counterValue'),
      actionAt: parseDate(map[SchemaKeys.actionAt]),
      createdAt: parseDate(map[SchemaKeys.createdAt]) ?? DateTime.now(),
    );
  }

  /// Creates a provider visitor from a shared client ticket map.
  /// Used for local unification: client-created tickets can appear in provider queue.
  factory ProviderVisitor.fromTicketMap(Map<String, dynamic> map) {
    int asInt(Object? value, int fallback) =>
        value is num ? value.toInt() : int.tryParse('$value') ?? fallback;

    DateTime? parseDate(Object? value) {
      if (value == null || value.toString().isEmpty) return null;
      return DateTime.tryParse(value.toString());
    }

    final rawStatus = (map[SchemaKeys.queueStatus] ?? '').toString().toLowerCase();
    final ProviderVisitorStatus status;
    if (rawStatus.contains('served') || rawStatus.contains('completed')) {
      status = ProviderVisitorStatus.served;
    } else if (rawStatus.contains('skip') || rawStatus.contains('cancel')) {
      status = ProviderVisitorStatus.skipped;
    } else {
      status = ProviderVisitorStatus.waiting;
    }

    final serviceId = (map[SchemaKeys.serviceId] ?? '').toString();
    final ticketNumber = asInt(map[SchemaKeys.ticketNumber], 0);
    final id = (map[SchemaKeys.id] ?? '').toString();

    return ProviderVisitor(
      id: id.isEmpty ? 'queue_${serviceId}_$ticketNumber' : id,
      serviceId: serviceId,
      ticketNumber: ticketNumber,
      name: (map['visitorName'] ?? map['name'] ?? 'Client').toString(),
      type: (map['visitorType'] ?? map['type'] ?? 'App').toString(),
      status: status,
      actionAt: parseDate(map['actionAt']),
      createdAt: parseDate(map[SchemaKeys.createdAt]) ?? DateTime.now(),
    );
  }

  static String _formatTime(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';

  @override
  List<Object?> get props => [
    id,
    serviceId,
    ticketNumber,
    name,
    type,
    status,
    actionAt,
    counter,
    createdAt,
  ];
}
