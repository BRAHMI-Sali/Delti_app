import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/data/models/user_model.dart';
import '../data/models/provider_account.dart';
import '../data/models/provider_exception.dart';
import '../data/models/provider_sync_report.dart';
import '../data/repositories/provider_repository.dart';
import 'provider_state.dart';

/// Owns every Provider action: loading the account, queue controls,
/// visitor handling and account/branch updates.
class ProviderCubit extends Cubit<ProviderState> {
  ProviderCubit({
    required ProviderRepository repository,
    required UserModel user,
  }) : _repository = repository,
       _user = user,
       super(const ProviderState());

  final ProviderRepository _repository;
  final UserModel _user;

  /// Loads (or reloads) the authenticated provider, linked branch and visitors.
  Future<void> load() async {
    emit(
      state.copyWith(
        status: ProviderStatus.loading,
        isBusy: false,
        clearError: true,
      ),
    );
    try {
      final report = await _repository.loadAccount(_user);
      emit(_readyState(report, clearError: true));
    } catch (error) {
      emit(
        state.copyWith(
          status: ProviderStatus.failure,
          isBusy: false,
          errorCode: _codeOf(error),
          errorNonce: state.errorNonce + 1,
        ),
      );
    }
  }

  Future<void> syncNow() async {
    final account = state.account;
    if (account == null) return;
    emit(state.copyWith(isBusy: true, clearError: true));
    try {
      final report = await _repository.syncPending(account);
      emit(
        _readyState(
          report,
          clearError: true,
          notice: ProviderNotice.syncCompleted,
          noticeNonce: state.noticeNonce + 1,
        ),
      );
    } catch (error) {
      // Keep local data; mark as failed.
      final pending = state.pendingOperationsCount;
      emit(
        state.copyWith(
          status: ProviderStatus.ready,
          isBusy: false,
          errorCode: _codeOf(error),
          errorNonce: state.errorNonce + 1,
          syncStatus: ProviderSyncStatus.pendingSync,
          pendingOperationsCount: pending,
        ),
      );
    }
  }

  Future<void> toggleQueue() =>
      _run(_repository.toggleQueue, notice: ProviderNotice.queueUpdated);

  Future<void> setQueueOpen({required bool isOpen}) => _run(
    (account) => _repository.setQueueOpen(account, isOpen: isOpen),
    notice: ProviderNotice.queueUpdated,
  );

  Future<void> updateQueue({
    int? openCounters,
    bool? allowWalkIns,
    bool? isOpen,
    bool? isQueueActive,
    String? opensAt,
    String? closesAt,
  }) {
    final account = state.account;
    if (account == null) return Future.value();

    final nextOpen = isOpen ?? account.service.isOpen;
    final nextActive = isOpen == null
        ? isQueueActive
        : (nextOpen ? (isQueueActive ?? true) : false);

    return _run(
      (current) => _repository.updateQueueSettings(
        current,
        openCounters: openCounters,
        allowWalkIns: allowWalkIns,
        isOpen: isOpen,
        isQueueActive: nextActive,
        opensAt: opensAt,
        closesAt: closesAt,
      ),
      notice: ProviderNotice.queueUpdated,
    );
  }

  Future<void> callNext() =>
      _run(_repository.callNext, notice: ProviderNotice.visitorServed);

  Future<void> skipNext() =>
      _run(_repository.skipNext, notice: ProviderNotice.visitorSkipped);

  Future<void> skipVisitor(String visitorId) => _run(
    (account) => _repository.skipVisitor(account, visitorId),
    notice: ProviderNotice.visitorSkipped,
  );

  Future<void> addWalkIn(String name) => _run(
    (account) => _repository.addVisitor(account, name: name, type: 'Walk-in'),
    notice: ProviderNotice.visitorAdded,
  );

  Future<void> addQrVisitor(String name) => _run(
    (account) => _repository.addVisitor(account, name: name, type: 'QR'),
    notice: ProviderNotice.visitorAdded,
  );

  Future<void> updateAccount({
    required Map<String, dynamic> provider,
    required Map<String, dynamic> service,
  }) => _run(
    (account) => _repository.updateAccount(
      account,
      provider: provider,
      service: service,
    ),
    notice: ProviderNotice.accountUpdated,
  );

  void clearError() {
    if (state.errorCode != null) {
      emit(state.copyWith(clearError: true));
    }
  }

  Future<void> _run(
    Future<ProviderSyncReport> Function(ProviderAccount account) action, {
    ProviderNotice? notice,
  }) async {
    final account = state.account;
    if (account == null) return;

    final before = state;
    if (!state.isBusy) {
      emit(state.copyWith(isBusy: true, clearError: true));
    }

    try {
      final report = await action(account);
      emit(
        _readyState(
          report,
          clearError: true,
          notice: notice,
          noticeNonce: notice == null ? null : state.noticeNonce + 1,
        ),
      );
    } catch (error) {
      // Keep local data visible; mark sync failed when it was a sync problem.
      emit(
        before.copyWith(
          isBusy: false,
          errorCode: _codeOf(error),
          errorNonce: before.errorNonce + 1,
          status: ProviderStatus.ready,
        ),
      );
    }
  }

  ProviderState _readyState(
    ProviderSyncReport report, {
    bool clearError = false,
    ProviderNotice? notice,
    int? noticeNonce,
  }) {
    return state.copyWith(
      status: ProviderStatus.ready,
      account: report.account,
      isBusy: false,
      clearError: clearError,
      notice: notice,
      noticeNonce: noticeNonce,
      syncStatus: _mapSyncStatus(report.status),
      pendingOperationsCount: report.pendingCount,
      lastSyncedAt: report.lastSyncedAt ?? state.lastSyncedAt,
    );
  }

  static ProviderSyncStatus _mapSyncStatus(ProviderSyncStatusValue value) {
    return switch (value) {
      ProviderSyncStatusValue.onlineSynced => ProviderSyncStatus.onlineSynced,
      ProviderSyncStatusValue.offlineCached => ProviderSyncStatus.offlineCached,
      ProviderSyncStatusValue.pendingSync => ProviderSyncStatus.pendingSync,
      ProviderSyncStatusValue.syncFailed => ProviderSyncStatus.syncFailed,
    };
  }

  static ProviderErrorCode _codeOf(Object error) {
    if (error is ProviderException) return error.code;
    return ProviderErrorCode.unknown;
  }
}
