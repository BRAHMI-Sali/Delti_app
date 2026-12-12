import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/provider_botnav.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/logic/auth_cubit.dart';
import '../../data/models/provider_exception.dart';
import '../../data/repositories/provider_repository.dart';
import '../../logic/provider_cubit.dart';
import '../../logic/provider_state.dart';
import 'my_queue_screen.dart';
import 'provider_service_screen.dart';
import 'provider_visitors_screen.dart';

class ProviderMainScreen extends StatelessWidget {
  const ProviderMainScreen({
    super.key,
    required this.providerRepository,
    required this.user,
  });

  final ProviderRepository providerRepository;
  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProviderCubit>(
      create: (_) =>
          ProviderCubit(repository: providerRepository, user: user)..load(),
      child: const _ProviderMainView(),
    );
  }
}

class _ProviderMainView extends StatefulWidget {
  const _ProviderMainView();

  @override
  State<_ProviderMainView> createState() => _ProviderMainViewState();
}

class _ProviderMainViewState extends State<_ProviderMainView> {
  int _currentTab = 0;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProviderCubit, ProviderState>(
      listenWhen: (previous, current) =>
          previous.errorNonce != current.errorNonce ||
          previous.noticeNonce != current.noticeNonce,
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context);
        if (state.errorCode != null) {
          messenger.showSnackBar(
            SnackBar(content: Text(_errorText(context, state.errorCode))),
          );
        } else if (state.notice != null) {
          messenger.showSnackBar(
            SnackBar(content: Text(_noticeText(context, state.notice!))),
          );
        }
      },
      builder: (context, state) {
        if (state.account == null) {
          if (state.status == ProviderStatus.failure) {
            return _ProviderLoadError(
              message: _errorText(context, state.errorCode),
              onRetry: () => context.read<ProviderCubit>().load(),
            );
          }
          return const _ProviderLoading();
        }

        final cubit = context.read<ProviderCubit>();
        final navBar = ProviderBottomNav(
          currentIndex: _currentTab,
          onTap: (index) => setState(() => _currentTab = index),
        );

        final Widget content;
        if (_currentTab == 1) {
          content = ProviderVisitorsScreen(
            visitors: state.visitors,
            service: state.serviceMap,
            onRemoveVisitor: (visitor) {
              final id = (visitor['id'] ?? '').toString();
              if (id.isNotEmpty) cubit.skipVisitor(id);
            },
            bottomNavigationBar: navBar,
          );
        } else if (_currentTab == 2) {
          content = ProviderServiceScreen(
            service: state.serviceMap,
            provider: state.providerMap,
            visitors: state.visitors,
            syncStatus: state.syncStatus,
            pendingOperationsCount: state.pendingOperationsCount,
            onSyncNow: cubit.syncNow,
            onChanged: () {},
            onUpdateQueue: cubit.updateQueue,
            onSaveAccount: (provider, service) =>
                cubit.updateAccount(provider: provider, service: service),
            onLogout: () => context.read<AuthCubit>().logout(),
            bottomNavigationBar: navBar,
          );
        } else {
          content = MyQueueScreen(
            service: state.serviceMap,
            waitingCount: state.waitingCount,
            onToggleQueue: cubit.toggleQueue,
            onNext: cubit.callNext,
            onSkip: cubit.skipNext,
            onAddWalkIn: cubit.addWalkIn,
            onAddQrVisitor: cubit.addQrVisitor,
            onOpenVisitors: () => setState(() => _currentTab = 1),
            onOpenSettings: () => setState(() => _currentTab = 2),
            bottomNavigationBar: navBar,
          );
        }

        return Stack(
          children: [
            content,
            if (state.isBusy)
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: LinearProgressIndicator(minHeight: 2),
              ),
          ],
        );
      },
    );
  }

  String _errorText(BuildContext context, ProviderErrorCode? code) {
    final l10n = context.l10n;
    return switch (code) {
      ProviderErrorCode.notProvider => l10n.errorNotProvider,
      ProviderErrorCode.missingService => l10n.errorMissingService,
      ProviderErrorCode.branchClosed => l10n.errorBranchClosed,
      ProviderErrorCode.queuePaused => l10n.errorQueuePaused,
      ProviderErrorCode.invalidInput => l10n.errorQueueClosed,
      ProviderErrorCode.updateFailed => l10n.errorUpdateFailed,
      ProviderErrorCode.unknown || null => l10n.errorUnknown,
    };
  }

  String _noticeText(BuildContext context, ProviderNotice notice) {
    final l10n = context.l10n;
    return switch (notice) {
      ProviderNotice.accountUpdated => l10n.noticeAccountUpdated,
      ProviderNotice.queueUpdated => l10n.noticeQueueUpdated,
      ProviderNotice.visitorAdded => l10n.noticeVisitorAdded,
      ProviderNotice.visitorServed => l10n.noticeVisitorServed,
      ProviderNotice.visitorSkipped => l10n.noticeVisitorSkipped,
      ProviderNotice.syncCompleted => l10n.noticeSyncCompleted,
    };
  }
}

class _ProviderLoading extends StatelessWidget {
  const _ProviderLoading();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class _ProviderLoadError extends StatelessWidget {
  const _ProviderLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.storefront_outlined, size: 48),
                const SizedBox(height: 12),
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: onRetry,
                  child: Text(context.l10n.retry),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
