import 'package:equatable/equatable.dart';

import '../../../auth/data/models/user_model.dart';
import '../../../client/data/models/service_model.dart';
import 'provider_visitor.dart';

/// Provider profile + linked service branch + visitors for that branch.
class ProviderAccount extends Equatable {
  const ProviderAccount({
    required this.user,
    required this.service,
    required this.visitors,
  });

  final UserModel user;
  final ServiceModel service;
  final List<ProviderVisitor> visitors;

  List<ProviderVisitor> get waitingVisitors {
    final waiting = visitors.where((v) => v.isWaiting).toList()
      ..sort((a, b) => a.ticketNumber.compareTo(b.ticketNumber));
    return waiting;
  }

  List<ProviderVisitor> get handledVisitors {
    final handled = visitors.where((v) => !v.isWaiting).toList()
      ..sort((a, b) {
        final aDate = a.actionAt ?? a.createdAt;
        final bDate = b.actionAt ?? b.createdAt;
        return bDate.compareTo(aDate);
      });
    return handled;
  }

  ProviderVisitor? get nextWaiting =>
      waitingVisitors.isEmpty ? null : waitingVisitors.first;

  int get waitingCount => waitingVisitors.length;

  int get servedToday =>
      visitors.where((v) => v.isServed && v.wasHandledToday).length;

  int get skippedToday =>
      visitors.where((v) => v.isSkipped && v.wasHandledToday).length;

  /// Uses the backend average service time, defaulting to 5 minutes.
  int get estimatedWaitMinutes {
    final counters = service.openCounters < 1 ? 1 : service.openCounters;
    if (waitingCount == 0) return 0;
    return ((waitingCount * service.avgServiceMinutes) / counters).ceil();
  }

  /// Existing screens expect map keys, so this keeps them working unchanged.
  Map<String, dynamic> get serviceMap => {
    ...service.toMap(),
    'waitingCount': waitingCount,
    'estWaitMinutes': estimatedWaitMinutes,
    'completedToday': servedToday,
    'skippedToday': skippedToday,
  };

  Map<String, dynamic> get providerMap => {
    'id': user.id,
    'fullName': user.fullName,
    'email': user.email,
    'phone': user.phone,
    'role': user.role.value,
    'serviceId': user.serviceId,
    if (user.service != null) 'service': user.service!.toMap(),
  };

  /// Waiting visitors first (oldest ticket first), then history newest first.
  List<Map<String, dynamic>> get visitorMaps => [
    ...waitingVisitors.map((v) => v.toUiMap()),
    ...handledVisitors.map((v) => v.toUiMap()),
  ];

  ProviderAccount copyWith({
    UserModel? user,
    ServiceModel? service,
    List<ProviderVisitor>? visitors,
  }) {
    return ProviderAccount(
      user: user ?? this.user,
      service: service ?? this.service,
      visitors: visitors ?? this.visitors,
    );
  }

  @override
  List<Object?> get props => [user, service, visitors];
}
