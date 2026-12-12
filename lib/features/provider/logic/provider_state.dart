import 'package:equatable/equatable.dart';

import '../data/models/provider_account.dart';
import '../data/models/provider_exception.dart';

/// High-level lifecycle of the Provider module.
enum ProviderStatus { initial, loading, ready, failure }

/// Short success signals the UI can turn into localized snackbars.
enum ProviderNotice {
  accountUpdated,
  queueUpdated,
  visitorAdded,
  visitorServed,
  visitorSkipped,
  syncCompleted,
}

/// Data sync state shown in the UI.
enum ProviderSyncStatus { onlineSynced, offlineCached, pendingSync, syncFailed }

class ProviderState extends Equatable {
  const ProviderState({
    this.status = ProviderStatus.initial,
    this.account,
    this.isBusy = false,
    this.errorCode,
    this.errorNonce = 0,
    this.notice,
    this.noticeNonce = 0,
    this.syncStatus = ProviderSyncStatus.offlineCached,
    this.pendingOperationsCount = 0,
    this.lastSyncedAt,
  });

  final ProviderStatus status;
  final ProviderAccount? account;

  /// True while an action (call next, save settings, ...) is running.
  final bool isBusy;

  final ProviderErrorCode? errorCode;

  /// Increases on every error so the UI shows repeated errors again.
  final int errorNonce;

  final ProviderNotice? notice;
  final int noticeNonce;

  final ProviderSyncStatus syncStatus;
  final int pendingOperationsCount;
  final DateTime? lastSyncedAt;

  bool get hasAccount => account != null;
  bool get isEmpty => account == null;

  Map<String, dynamic> get serviceMap => account?.serviceMap ?? const {};
  Map<String, dynamic> get providerMap => account?.providerMap ?? const {};

  List get visitors => account?.visitorMaps ?? const [];
  List get waitingVisitors => account?.waitingVisitors ?? const [];
  List get handledVisitors => account?.handledVisitors ?? const [];

  int get waitingCount => account?.waitingCount ?? 0;
  int get servedToday => account?.servedToday ?? 0;
  int get skippedToday => account?.skippedToday ?? 0;
  int get estimatedWaitMinutes => account?.estimatedWaitMinutes ?? 0;

  ProviderState copyWith({
    ProviderStatus? status,
    ProviderAccount? account,
    bool? isBusy,
    ProviderErrorCode? errorCode,
    int? errorNonce,
    ProviderNotice? notice,
    int? noticeNonce,
    bool clearError = false,
    ProviderSyncStatus? syncStatus,
    int? pendingOperationsCount,
    DateTime? lastSyncedAt,
  }) {
    return ProviderState(
      status: status ?? this.status,
      account: account ?? this.account,
      isBusy: isBusy ?? this.isBusy,
      errorCode: clearError ? null : (errorCode ?? this.errorCode),
      errorNonce: errorNonce ?? this.errorNonce,
      notice: notice ?? this.notice,
      noticeNonce: noticeNonce ?? this.noticeNonce,
      syncStatus: syncStatus ?? this.syncStatus,
      pendingOperationsCount:
          pendingOperationsCount ?? this.pendingOperationsCount,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }

  @override
  List<Object?> get props => [
    status,
    account,
    isBusy,
    errorCode,
    errorNonce,
    notice,
    noticeNonce,
    syncStatus,
    pendingOperationsCount,
    lastSyncedAt,
  ];
}
