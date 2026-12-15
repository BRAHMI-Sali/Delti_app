import 'package:equatable/equatable.dart';

import '../../../../core/constants/schema_keys.dart';

/// App service categories.
enum ServiceCategory {
  algeriePoste('poste', 'Algérie Poste'),
  bureau('bureau', 'Bureau'),
  health('health', 'Health'),
  bank('bank', 'Bank'),
  other('other', 'Other');

  const ServiceCategory(this.id, this.label);

  final String id;
  final String label;

  /// Accepts ids, labels and French variants. Defaults to Algérie Poste.
  static ServiceCategory fromString(String? value) {
    final v = (value ?? '').toLowerCase();
    if (v.contains('post')) return ServiceCategory.algeriePoste;
    if (v.contains('bureau') || v.contains('biblio')) {
      return ServiceCategory.bureau;
    }
    if (v.contains('health') || v.contains('sant') || v.contains('hôpital')) {
      return ServiceCategory.health;
    }
    if (v.contains('bank') || v.contains('banque')) {
      return ServiceCategory.bank;
    }
    if (v.contains('other') || v.contains('autre')) {
      return ServiceCategory.other;
    }
    return ServiceCategory.algeriePoste;
  }
}

/// A service branch. Map keys match the existing UI.
class ServiceModel extends Equatable {
  const ServiceModel({
    required this.id,
    required this.name,
    required this.organization,
    required this.category,
    this.providerId = '',
    this.address = '',
    this.wilaya = '',
    this.opensAt = '08:00',
    this.closesAt = '17:00',
    this.nowServing = 0,
    this.completedToday = 0,
    this.waitingCount = 0,
    this.estWaitMinutes = 10,
    this.avgServiceMinutes = 5,
    this.imageUrl = '',
    this.phone = '',
    this.isOpen = true,
    this.isQueueActive = true,
    this.openCounters = 1,
    this.allowWalkIns = true,
    this.hourlyTraffic = const [],
    this.quietestHour = '14:00',
  });

  final String id;
  final String providerId;
  final String name;
  final String organization;
  final ServiceCategory category;
  final String address;
  final String wilaya;

  /// Opening and closing times, HH:mm.
  final String opensAt;
  final String closesAt;

  final int nowServing;
  final int completedToday;
  final int waitingCount;
  final int estWaitMinutes;
  final int avgServiceMinutes;
  final String imageUrl;
  final String phone;
  final bool isOpen;
  final bool isQueueActive;
  final int openCounters;
  final bool allowWalkIns;

  /// Crowd per hour (0..1); empty if unknown.
  final List<double> hourlyTraffic;

  final String quietestHour;

  /// Number a new ticket would get.
  int get nextTicketNumber => nowServing + waitingCount + 1;

  int get aheadOfYouForNewTicket => waitingCount;

  /// Open, and the queue is running.
  bool get canTakeTicket => isOpen && isQueueActive;

  factory ServiceModel.fromMap(Map<String, dynamic> map) {
    int asInt(Object? v, int fallback) =>
        v is num ? v.toInt() : int.tryParse('$v') ?? fallback;
    bool asBool(Object? v, bool fallback) {
      if (v is bool) return v;
      if (v is num) return v != 0;
      if (v is String) return v == '1' || v.toLowerCase() == 'true';
      return fallback;
    }

    // Older maps used categoryId or organization instead.
    final categoryRaw =
        map[SchemaKeys.category] ?? map['categoryId'] ?? map['organization'];

    return ServiceModel(
      id: (map[SchemaKeys.id] ?? '').toString(),
      providerId:
          (map['providerId'] ?? map['provider_id'] ?? map['user_id'] ?? '')
              .toString(),
      name: (map[SchemaKeys.name] ?? 'Service').toString(),
      organization: (map[SchemaKeys.organization] ?? '').toString(),
      category: categoryRaw is ServiceCategory
          ? categoryRaw
          : ServiceCategory.fromString(categoryRaw?.toString()),
      address: (map[SchemaKeys.address] ?? '').toString(),
      wilaya: (map['wilaya'] ?? '').toString(),
      opensAt: (map['opensAt'] ?? map['opens_at'] ?? '08:00').toString(),
      closesAt: (map[SchemaKeys.closesAt] ?? map['closes_at'] ?? '17:00')
          .toString(),
      nowServing: asInt(map[SchemaKeys.nowServing] ?? map['now_serving'], 0),
      completedToday: asInt(map['completedToday'] ?? map['completed_today'], 0),
      waitingCount: asInt(
        map[SchemaKeys.waitingCount] ?? map['waiting_count'],
        0,
      ),
      estWaitMinutes: asInt(
        map[SchemaKeys.estWaitMinutes] ?? map['est_wait_minutes'],
        10,
      ),
      avgServiceMinutes: asInt(
        map['avgServiceMinutes'] ?? map['avg_service_minutes'],
        5,
      ),
      imageUrl: (map[SchemaKeys.imageUrl] ?? '').toString(),
      phone: (map[SchemaKeys.phone] ?? '').toString(),
      isOpen: asBool(map['isOpen'] ?? map['is_open'], true),
      isQueueActive: asBool(
        map[SchemaKeys.isQueueActive] ?? map['is_queue_active'],
        true,
      ),
      openCounters: asInt(map['openCounters'] ?? map['open_counters'], 1),
      allowWalkIns: asBool(map['allowWalkIns'] ?? map['allow_walk_ins'], true),
      hourlyTraffic: _asDoubleList(map['hourlyTraffic']),
      quietestHour: (map['quietestHour'] ?? '14:00').toString(),
    );
  }

  /// Keys used by the screens, backend onboarding, and navigation args.
  Map<String, dynamic> toMap() => {
    SchemaKeys.id: id,
    'providerId': providerId,
    SchemaKeys.name: name,
    SchemaKeys.organization: organization,
    // 'category' is the label; 'categoryId' is the stable id.
    SchemaKeys.category: category.label,
    'categoryId': category.id,
    SchemaKeys.address: address,
    'wilaya': wilaya,
    'opensAt': opensAt,
    SchemaKeys.closesAt: closesAt,
    SchemaKeys.nowServing: nowServing,
    'completedToday': completedToday,
    SchemaKeys.waitingCount: waitingCount,
    SchemaKeys.estWaitMinutes: estWaitMinutes,
    'avgServiceMinutes': avgServiceMinutes,
    SchemaKeys.imageUrl: imageUrl,
    SchemaKeys.phone: phone,
    SchemaKeys.isQueueActive: isQueueActive,
    'isOpen': isOpen,
    'openCounters': openCounters,
    'allowWalkIns': allowWalkIns,
    'hourlyTraffic': hourlyTraffic,
    'quietestHour': quietestHour,
  };

  static List<double> _asDoubleList(Object? value) {
    if (value is! List) return const [];
    return value
        .map((e) => e is num ? e.toDouble() : double.tryParse('$e') ?? 0)
        .toList();
  }

  ServiceModel copyWith({
    String? providerId,
    String? name,
    ServiceCategory? category,
    String? wilaya,
    String? opensAt,
    String? closesAt,
    int? nowServing,
    int? completedToday,
    int? waitingCount,
    int? estWaitMinutes,
    int? avgServiceMinutes,
    bool? isOpen,
    bool? isQueueActive,
    int? openCounters,
    bool? allowWalkIns,
  }) {
    return ServiceModel(
      id: id,
      providerId: providerId ?? this.providerId,
      name: name ?? this.name,
      organization: organization,
      category: category ?? this.category,
      address: address,
      wilaya: wilaya ?? this.wilaya,
      opensAt: opensAt ?? this.opensAt,
      closesAt: closesAt ?? this.closesAt,
      nowServing: nowServing ?? this.nowServing,
      completedToday: completedToday ?? this.completedToday,
      waitingCount: waitingCount ?? this.waitingCount,
      estWaitMinutes: estWaitMinutes ?? this.estWaitMinutes,
      avgServiceMinutes: avgServiceMinutes ?? this.avgServiceMinutes,
      imageUrl: imageUrl,
      phone: phone,
      isOpen: isOpen ?? this.isOpen,
      isQueueActive: isQueueActive ?? this.isQueueActive,
      openCounters: openCounters ?? this.openCounters,
      allowWalkIns: allowWalkIns ?? this.allowWalkIns,
      hourlyTraffic: hourlyTraffic,
      quietestHour: quietestHour,
    );
  }

  @override
  List<Object?> get props => [
    id,
    providerId,
    name,
    organization,
    category,
    address,
    wilaya,
    opensAt,
    closesAt,
    nowServing,
    completedToday,
    waitingCount,
    estWaitMinutes,
    avgServiceMinutes,
    imageUrl,
    phone,
    isOpen,
    isQueueActive,
    openCounters,
    allowWalkIns,
    hourlyTraffic,
    quietestHour,
  ];
}
