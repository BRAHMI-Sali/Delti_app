import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routes.dart';
import '../../logic/provider_state.dart';
import 'provider_account_settings_screen.dart';

typedef ProviderQueueUpdate = Future<void> Function({
  int? openCounters,
  bool? allowWalkIns,
  bool? isOpen,
  bool? isQueueActive,
  String? opensAt,
  String? closesAt,
});

class ProviderServiceScreen extends StatefulWidget {
  final Map service;
  final Map provider;
  final List visitors;
  final VoidCallback onChanged;
  final ProviderQueueUpdate? onUpdateQueue;
  final Future<void> Function(Map<String, dynamic>, Map<String, dynamic>)?
  onSaveAccount;
  final Future<void> Function()? onLogout;
  final Widget? bottomNavigationBar;
  final ProviderSyncStatus syncStatus;
  final int pendingOperationsCount;
  final Future<void> Function()? onSyncNow;

  const ProviderServiceScreen({
    super.key,
    required this.service,
    required this.provider,
    required this.visitors,
    required this.onChanged,
    this.onUpdateQueue,
    this.onSaveAccount,
    this.onLogout,
    this.bottomNavigationBar,
    this.syncStatus = ProviderSyncStatus.offlineCached,
    this.pendingOperationsCount = 0,
    this.onSyncNow,
  });

  @override
  State<ProviderServiceScreen> createState() => _ProviderServiceScreenState();
}

class _ProviderServiceScreenState extends State<ProviderServiceScreen> {
  Future<void> _pickClosingTime() async {
    final l10n = context.l10n;
    final String current = widget.service['closesAt'] ?? '17:00';
    final parts = current.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 17,
      minute: parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0,
    );

    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      helpText: l10n.closingTime,
    );

    if (picked != null) {
      final h = picked.hour.toString().padLeft(2, '0');
      final m = picked.minute.toString().padLeft(2, '0');
      await widget.onUpdateQueue?.call(closesAt: '$h:$m');
      widget.onChanged();
    }
  }

  void _openQueueControls() {
    final l10n = context.l10n;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        var isOpen = widget.service['isOpen'] ?? true;
        var allowWalkIns = widget.service['allowWalkIns'] ?? true;
        var counters = widget.service['openCounters'] ?? 1;
        if (counters < 1) counters = 1;

        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.queueCountersTitle,
                    style: AppTextStyle.sectionTitle,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(l10n.activeCounters, style: AppTextStyle.button),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: counters > 1
                            ? () async {
                                final next = counters - 1;
                                setModalState(() => counters = next);
                                await widget.onUpdateQueue?.call(
                                  openCounters: next,
                                );
                                widget.onChanged();
                              }
                            : null,
                      ),
                      Text('$counters', style: AppTextStyle.sectionTitle),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () async {
                          final next = counters + 1;
                          setModalState(() => counters = next);
                          await widget.onUpdateQueue?.call(openCounters: next);
                          widget.onChanged();
                        },
                      ),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.walkInVisitors,
                      style: AppTextStyle.button,
                    ),
                    activeTrackColor: AppColors.primaryColor,
                    value: allowWalkIns && isOpen,
                    onChanged: isOpen
                        ? (val) async {
                            setModalState(() => allowWalkIns = val);
                            await widget.onUpdateQueue?.call(allowWalkIns: val);
                            widget.onChanged();
                          }
                        : null,
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () async {
                        final now = DateTime.now();
                        final timeStr =
                            '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
                        final nextOpen = !isOpen;
                        setModalState(() => isOpen = nextOpen);
                        await widget.onUpdateQueue?.call(
                          isOpen: nextOpen,
                          isQueueActive: nextOpen,
                          closesAt: nextOpen ? null : timeStr,
                        );
                        widget.onChanged();
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isOpen
                            ? Colors.red.shade50
                            : AppColors.primaryColor,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: Text(
                        isOpen ? l10n.closeQueueNow : l10n.reopenQueue,
                        style: AppTextStyle.button.copyWith(
                          color: isOpen
                              ? Colors.red.shade700
                              : AppColors.secondaryColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _goToAccountSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProviderAccountSettingsScreen(
          service: widget.service,
          provider: widget.provider,
          onSave: widget.onSaveAccount ?? (provider, service) async {},
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final service = widget.service;
    final provider = widget.provider;
    final bool isOpen = service['isOpen'] ?? true;
    final String imageUrl = service['imageUrl'] ?? '';

    int counters = service['openCounters'] ?? 1;
    if (counters < 1) counters = 1;
    final int avgPace = (6 / counters).ceil();

    return AppScaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Empty space reserved for your custom app header
            AppHeader(showBell: false, hasUnreadAlert: false, onBellTap: null),
            _SyncStatusBanner(
              status: widget.syncStatus,
              pendingCount: widget.pendingOperationsCount,
              onSyncNow: widget.onSyncNow,
            ),

            // 1. Branch Image Card with Email (Matches MyQueueScreen style)
            GestureDetector(
              onTap: _goToAccountSettings,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                height: 108,
                child: Card(
                  color: Colors.white,
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.network(
                            imageUrl,
                            width: 115,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 115,
                                height: double.infinity,
                                color: AppColors.decorativeColor1,
                                child: const Icon(
                                  Icons.storefront_rounded,
                                  color: AppColors.secondaryColor,
                                  size: 32,
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          height: 45,
                          width: 1,
                          color: Colors.grey.withOpacity(0.25),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                service['name'] ?? l10n.providerProfile,
                                style: AppTextStyle.sectionTitle.copyWith(
                                  fontSize: 15,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                provider['email'] ?? '',
                                style: AppTextStyle.body.copyWith(fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${service['city'] ?? ''}, ${service['wilaya'] ?? ''}',
                                style: AppTextStyle.body.copyWith(
                                  fontSize: 11.5,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),

            // 2. 2-Column Stats Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),
              child: Card(
                color: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 19,
                              backgroundColor: AppColors.decorativeColor1,
                              child: const Icon(
                                Icons.access_time_rounded,
                                size: 20,
                                color: AppColors.secondaryColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.minutesShort(avgPace),
                              style: AppTextStyle.pageTitle.copyWith(
                                fontSize: 20,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.avgService,
                              textAlign: TextAlign.center,
                              style: AppTextStyle.body.copyWith(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        height: 65,
                        width: 1,
                        color: AppColors.primaryColor.withOpacity(0.45),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 19,
                              backgroundColor: AppColors.decorativeColor1,
                              child: const Icon(
                                Icons.confirmation_number_outlined,
                                size: 20,
                                color: AppColors.secondaryColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${service['completedToday'] ?? 0}',
                              style: AppTextStyle.pageTitle.copyWith(
                                fontSize: 20,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.servedTodayLabel,
                              textAlign: TextAlign.center,
                              style: AppTextStyle.body.copyWith(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),

            // 3. Menu Options Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),
              child: Card(
                color: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  children: [
                    _menuTile(
                      Icons.settings_outlined,
                      l10n.accountSettings,
                      l10n.manageBranchSubtitle,
                      _goToAccountSettings,
                    ),
                    Divider(
                      height: 1,
                      indent: 64,
                      endIndent: 16,
                      color: AppColors.primaryColor.withOpacity(0.35),
                    ),
                    _menuTile(
                      Icons.work_outline_rounded,
                      l10n.queueCounters,
                      l10n.countersStatus(
                        counters,
                        isOpen ? l10n.open : l10n.closed,
                      ),
                      _openQueueControls,
                    ),
                    Divider(
                      height: 1,
                      indent: 64,
                      endIndent: 16,
                      color: AppColors.primaryColor.withOpacity(0.35),
                    ),
                    _menuTile(
                      Icons.schedule_rounded,
                      l10n.closingHours,
                      l10n.closingHoursSubtitle(service['closesAt'] ?? '17:00'),
                      _pickClosingTime,
                    ),
                    Divider(
                      height: 1,
                      indent: 64,
                      endIndent: 16,
                      color: AppColors.primaryColor.withOpacity(0.35),
                    ),
                    _menuTile(
                      Icons.verified_user_outlined,
                      l10n.privacyTerms,
                      l10n.privacySubtitle,
                      () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.privacyTerms,
                          arguments: false,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // 4. Log Out Button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () async {
                  await widget.onLogout?.call();
                  if (!context.mounted) return;
                  // Log out and clear the stack.
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.login,
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.3),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                  side: const BorderSide(
                    color: AppColors.secondaryColor,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.logout_rounded,
                      color: AppColors.secondaryColor,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(l10n.logOut, style: AppTextStyle.sectionTitle),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
        ),
      ),
      bottomNavigationBar: widget.bottomNavigationBar,
    );
  }

  Widget _menuTile(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: CircleAvatar(
        radius: 19,
        backgroundColor: AppColors.decorativeColor1,
        child: Icon(icon, size: 20, color: AppColors.secondaryColor),
      ),
      title: Text(
        title,
        style: AppTextStyle.sectionTitle.copyWith(fontSize: 15),
      ),
      subtitle: Text(subtitle, style: AppTextStyle.body.copyWith(fontSize: 12)),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.secondaryColor,
      ),
    );
  }
}

class _SyncStatusBanner extends StatelessWidget {
  const _SyncStatusBanner({
    required this.status,
    required this.pendingCount,
    this.onSyncNow,
  });

  final ProviderSyncStatus status;
  final int pendingCount;
  final Future<void> Function()? onSyncNow;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (color, icon, label) = switch (status) {
      ProviderSyncStatus.onlineSynced => (
          Colors.green.shade700,
          Icons.cloud_done_outlined,
          l10n.syncOnline,
        ),
      ProviderSyncStatus.offlineCached => (
          Colors.orange.shade700,
          Icons.cloud_off_outlined,
          l10n.syncOffline,
        ),
      ProviderSyncStatus.pendingSync => (
          Colors.amber.shade800,
          Icons.sync_outlined,
          l10n.syncPending,
        ),
      ProviderSyncStatus.syncFailed => (
          Colors.red.shade700,
          Icons.sync_problem_outlined,
          l10n.syncFailed,
        ),
    };

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyle.body.copyWith(fontSize: 12).copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  l10n.pendingChanges(pendingCount),
                  style: AppTextStyle.body.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          if (onSyncNow != null &&
              (status == ProviderSyncStatus.pendingSync ||
                  status == ProviderSyncStatus.syncFailed))
            TextButton(
              onPressed: () => onSyncNow?.call(),
              child: Text(l10n.syncNow),
            ),
        ],
      ),
    );
  }
}

