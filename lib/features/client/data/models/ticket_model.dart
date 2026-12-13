import 'package:equatable/equatable.dart';

import '../../../../core/constants/schema_keys.dart';

/// Ticket status. Labels match what the UI checks.
enum TicketStatus {
  active('Active'),
  suspended('Suspended'),
  cancelled('Cancelled'),
  completed('Completed');

  const TicketStatus(this.label);

  final String label;

  /// Parses a label, enum name or DB value. Defaults to active.
  static TicketStatus fromString(String? value) {
    final v = (value ?? '').trim().toLowerCase();
    if (v == 'waiting' || v == 'active') return TicketStatus.active;
    if (v == 'served' || v == 'completed') return TicketStatus.completed;
    if (v == 'skipped' || v == 'cancelled') return TicketStatus.cancelled;
    if (v == 'suspended') return TicketStatus.suspended;
    for (final status in TicketStatus.values) {
      if (v == status.label.toLowerCase() || v == status.name) {
        return status;
      }
    }
    return TicketStatus.active;
  }
}

/// One client ticket.
class TicketModel extends Equatable {
  const TicketModel({
    required this.id,
    required this.ticketNumber,
    required this.serviceId,
    required this.serviceName,
    required this.queueStatus,
    required this.createdAt,
    this.qrToken = '',
    this.category = '',
    this.aheadOfYou = 0,
    this.stillInQueue = 0,
    this.remainingPlaces = 0,
    this.estWaitMinutes = 0,
    this.expectedTime = '',
    this.closesAt = '17:00',
    this.notifyMe = true,
  });

  final String id;
  final int ticketNumber;
  final String serviceId;
  final String serviceName;
  final String qrToken;

  /// Subtitle shown in the UI, e.g. 'Algérie Poste • Counter 1'.
  final String category;

  final TicketStatus queueStatus;

  /// People before this ticket.
  final int aheadOfYou;

  final int stillInQueue;
  final int remainingPlaces;

  /// Minutes until this ticket is called.
  final int estWaitMinutes;

  final String expectedTime;
  final String closesAt;
  final bool notifyMe;
  final DateTime createdAt;

  /// Active or suspended.
  bool get isInQueue =>
      queueStatus == TicketStatus.active ||
      queueStatus == TicketStatus.suspended;

  bool get isCancelled => queueStatus == TicketStatus.cancelled;

  bool get isToday {
    final now = DateTime.now();
    return createdAt.year == now.year &&
        createdAt.month == now.month &&
        createdAt.day == now.day;
  }

  factory TicketModel.fromMap(Map<String, dynamic> map) {
    int asInt(Object? v, int fallback) =>
        v is num ? v.toInt() : int.tryParse('$v') ?? fallback;
    bool asBool(Object? v, bool fallback) {
      if (v is bool) return v;
      if (v is num) return v != 0; // SQLite stores 0/1
      if (v is String) return v == '1' || v.toLowerCase() == 'true';
      return fallback;
    }

    final id = (map[SchemaKeys.id] ?? '').toString();
    final rawStatus = map[SchemaKeys.queueStatus] ?? map['queue_status'];
    final rawCreated = map[SchemaKeys.createdAt] ?? map['created_at'];

    return TicketModel(
      id: id,
      ticketNumber: asInt(
        map[SchemaKeys.ticketNumber] ?? map['ticket_number'],
        0,
      ),
      serviceId: (map[SchemaKeys.serviceId] ?? map['service_id'] ?? '')
          .toString(),
      serviceName:
          (map[SchemaKeys.serviceName] ?? map['service_name'] ?? 'Service')
              .toString(),
      qrToken: (map[SchemaKeys.qrToken] ?? map['qr_token'] ?? id).toString(),
      category: (map['category'] ?? '').toString(),
      queueStatus: rawStatus is TicketStatus
          ? rawStatus
          : TicketStatus.fromString(rawStatus?.toString()),
      aheadOfYou: asInt(map['aheadOfYou'] ?? map['ahead_of_you'], 0),
      stillInQueue: asInt(map['stillInQueue'] ?? map['still_in_queue'], 0),
      remainingPlaces: asInt(
        map['remainingPlaces'] ?? map['remaining_places'],
        0,
      ),
      estWaitMinutes: asInt(
        map[SchemaKeys.estWaitMinutes] ?? map['est_wait_minutes'],
        0,
      ),
      expectedTime: (map['expectedTime'] ?? map['expected_time'] ?? '')
          .toString(),
      closesAt: (map[SchemaKeys.closesAt] ?? map['closes_at'] ?? '17:00')
          .toString(),
      notifyMe: asBool(map['notifyMe'] ?? map['notify_me'], true),
      createdAt: rawCreated is DateTime
          ? rawCreated
          : DateTime.tryParse(rawCreated?.toString() ?? '') ?? DateTime.now(),
    );
  }

  /// Map keys used by the screens. notifyMe is stored as 1/0.
  Map<String, dynamic> toMap() => {
    SchemaKeys.id: id,
    SchemaKeys.ticketNumber: ticketNumber,
    SchemaKeys.serviceId: serviceId,
    SchemaKeys.serviceName: serviceName,
    SchemaKeys.qrToken: qrToken,
    'category': category,
    SchemaKeys.queueStatus: queueStatus.label,
    'aheadOfYou': aheadOfYou,
    'stillInQueue': stillInQueue,
    'remainingPlaces': remainingPlaces,
    SchemaKeys.estWaitMinutes: estWaitMinutes,
    'expectedTime': expectedTime,
    SchemaKeys.closesAt: closesAt,
    'notifyMe': notifyMe ? 1 : 0,
    SchemaKeys.createdAt: createdAt.toIso8601String(),
  };

  TicketModel copyWith({
    String? qrToken,
    TicketStatus? queueStatus,
    int? aheadOfYou,
    int? stillInQueue,
    int? remainingPlaces,
    int? estWaitMinutes,
    String? expectedTime,
    bool? notifyMe,
  }) {
    return TicketModel(
      id: id,
      ticketNumber: ticketNumber,
      serviceId: serviceId,
      serviceName: serviceName,
      qrToken: qrToken ?? this.qrToken,
      category: category,
      queueStatus: queueStatus ?? this.queueStatus,
      aheadOfYou: aheadOfYou ?? this.aheadOfYou,
      stillInQueue: stillInQueue ?? this.stillInQueue,
      remainingPlaces: remainingPlaces ?? this.remainingPlaces,
      estWaitMinutes: estWaitMinutes ?? this.estWaitMinutes,
      expectedTime: expectedTime ?? this.expectedTime,
      closesAt: closesAt,
      notifyMe: notifyMe ?? this.notifyMe,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    ticketNumber,
    serviceId,
    serviceName,
    qrToken,
    category,
    queueStatus,
    aheadOfYou,
    stillInQueue,
    remainingPlaces,
    estWaitMinutes,
    expectedTime,
    closesAt,
    notifyMe,
    createdAt,
  ];
}