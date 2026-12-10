import 'package:equatable/equatable.dart';

import '../../../../core/constants/schema_keys.dart';

/// App service categories.
enum ServiceCategory {
  algeriePoste('poste', 'Algérie Poste'),
  bureau('bureau', 'Bureau'),
  health('health', 'Health'),
  bank('bank', 'Bank');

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
    this.address = '',
    this.closesAt = '17:00',
    this.nowServing = 0,
    this.waitingCount = 0,
    this.estWaitMinutes = 10,
    this.imageUrl = '',
    this.phone = '',
    this.isOpen = true,
    this.isQueueActive = true,
    this.openCounters = 1,
    this.hourlyTraffic = const [],
    this.quietestHour = '14:00',
  });

  final String id;
  final String name;
  final String organization;
  final ServiceCategory category;
  final String address;

  /// Closing time, HH:mm.
  final String closesAt;

  final int nowServing;
  final int waitingCount;
  final int estWaitMinutes;
  final String imageUrl;
  final String phone;
  final bool isOpen;
  final bool isQueueActive;
  final int openCounters;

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
      name: (map[SchemaKeys.name] ?? 'Service').toString(),
      organization: (map[SchemaKeys.organization] ?? '').toString(),
      category: categoryRaw is ServiceCategory
          ? categoryRaw
          : ServiceCategory.fromString(categoryRaw?.toString()),
      address: (map[SchemaKeys.address] ?? '').toString(),
      closesAt: (map[SchemaKeys.closesAt] ?? '17:00').toString(),
      nowServing: asInt(map[SchemaKeys.nowServing], 0),
      waitingCount: asInt(map[SchemaKeys.waitingCount], 0),
      estWaitMinutes: asInt(map[SchemaKeys.estWaitMinutes], 10),
      imageUrl: (map[SchemaKeys.imageUrl] ?? '').toString(),
      phone: (map[SchemaKeys.phone] ?? '').toString(),
      isOpen: asBool(map['isOpen'], true),
      isQueueActive: asBool(map[SchemaKeys.isQueueActive], true),
      openCounters: asInt(map['openCounters'], 1),
      hourlyTraffic: _asDoubleList(map['hourlyTraffic']),
      quietestHour: (map['quietestHour'] ?? '14:00').toString(),
    );
  }

  /// Keys used by the screens and navigation args.
  Map<String, dynamic> toMap() => {
    SchemaKeys.id: id,
    SchemaKeys.name: name,
    SchemaKeys.organization: organization,
    // 'category' is the label; 'categoryId' is the stable id.
    SchemaKeys.category: category.label,
    'categoryId': category.id,
    SchemaKeys.address: address,
    SchemaKeys.closesAt: closesAt,
    SchemaKeys.nowServing: nowServing,
    SchemaKeys.waitingCount: waitingCount,
    SchemaKeys.estWaitMinutes: estWaitMinutes,
    SchemaKeys.imageUrl: imageUrl,
    SchemaKeys.phone: phone,
    SchemaKeys.isQueueActive: isQueueActive,
    'isOpen': isOpen,
    'openCounters': openCounters,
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
    String? name,
    ServiceCategory? category,
    int? nowServing,
    int? waitingCount,
    int? estWaitMinutes,
    bool? isOpen,
    bool? isQueueActive,
  }) {
    return ServiceModel(
      id: id,
      name: name ?? this.name,
      organization: organization,
      category: category ?? this.category,
      address: address,
      closesAt: closesAt,
      nowServing: nowServing ?? this.nowServing,
      waitingCount: waitingCount ?? this.waitingCount,
      estWaitMinutes: estWaitMinutes ?? this.estWaitMinutes,
      imageUrl: imageUrl,
      phone: phone,
      isOpen: isOpen ?? this.isOpen,
      isQueueActive: isQueueActive ?? this.isQueueActive,
      openCounters: openCounters,
      hourlyTraffic: hourlyTraffic,
      quietestHour: quietestHour,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    organization,
    category,
    address,
    closesAt,
    nowServing,
    waitingCount,
    estWaitMinutes,
    imageUrl,
    phone,
    isOpen,
    isQueueActive,
    openCounters,
    hourlyTraffic,
    quietestHour,
  ];
}
