import 'package:equatable/equatable.dart';

import 'provider_account.dart';

enum ProviderSyncStatusValue {
  onlineSynced,
  offlineCached,
  pendingSync,
  syncFailed,
}

class ProviderSyncReport extends Equatable {
  const ProviderSyncReport({
    required this.account,
    required this.status,
    required this.pendingCount,
    this.lastSyncedAt,
  });

  final ProviderAccount account;
  final ProviderSyncStatusValue status;
  final int pendingCount;
  final DateTime? lastSyncedAt;

  @override
  List<Object?> get props => [account, status, pendingCount, lastSyncedAt];
}
