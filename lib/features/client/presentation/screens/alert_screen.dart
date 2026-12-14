import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/widgets/app_botnav.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../logic/notification_cubit.dart';
import '../logic/client_logic.dart';

class AlertScreen extends StatefulWidget {
  const AlertScreen({super.key});

  @override
  State<AlertScreen> createState() => AlertScreenState();
}

class AlertScreenState extends State<AlertScreen> {
  static const int _minMinutes = 10;
  static const int _maxMinutes = 60;
  static const int _stepMinutes = 5;

  late int _waitMeTime;

  @override
  void initState() {
    super.initState();
    // Clamp initial reminder time into [10, 60]
    final saved = ClientLogic.reminderMinutes;
    _waitMeTime = saved.clamp(_minMinutes, _maxMinutes);
    if (_waitMeTime != saved) {
      ClientLogic.updateReminderMinutes(_waitMeTime);
    }

    ClientLogic.syncAlertsWithTickets();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<NotificationCubit>().load();
    });
  }

  void _decrementMinutes() {
    if (_waitMeTime <= _minMinutes) return;
    final next = (_waitMeTime - _stepMinutes).clamp(_minMinutes, _maxMinutes);
    setState(() => _waitMeTime = next);
    ClientLogic.updateReminderMinutes(next);
  }

  void _incrementMinutes() {
    if (_waitMeTime >= _maxMinutes) return;
    final next = (_waitMeTime + _stepMinutes).clamp(_minMinutes, _maxMinutes);
    setState(() => _waitMeTime = next);
    ClientLogic.updateReminderMinutes(next);
  }

  void _markAllAsRead() {
    setState(() => ClientLogic.markAllAlertsRead());
    context.read<NotificationCubit>().markAllRead();
  }

  @override
  Widget build(BuildContext context) {
    final ticketAlerts = ClientLogic.activeAlerts;

    return AppScaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Top Header ("< Alerts") ──
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (Navigator.of(context).canPop()) {
                            Navigator.of(context).pop();
                          }
                        },
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.chevron_left_rounded,
                            color: AppColors.secondaryColor,
                            size: 24,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Text(
                          'Alerts',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.secondaryColor,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _markAllAsRead,
                        tooltip: 'Mark all as read',
                        icon: const Icon(
                          Icons.done_all_rounded,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ── Queue Reminder Stepper Card (10 min to 60 min) ──
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: const BoxDecoration(
                            color: AppColors.secondaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.notifications_active_outlined,
                            color: AppColors.primaryColor,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Queue reminder',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  color: AppColors.secondaryColor,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Notify me when $_waitMeTime min remain!',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        _buildStepperButton(
                          icon: Icons.remove,
                          enabled: _waitMeTime > _minMinutes,
                          onTap: _decrementMinutes,
                        ),
                        SizedBox(
                          width: 32,
                          child: Center(
                            child: Text(
                              '$_waitMeTime',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: AppColors.secondaryColor,
                              ),
                            ),
                          ),
                        ),
                        _buildStepperButton(
                          icon: Icons.add,
                          enabled: _waitMeTime < _maxMinutes,
                          onTap: _incrementMinutes,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // ── Section Title ──
                  const Text(
                    'Active Ticket Alerts',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.secondaryColor,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ── Unified List: Active Queue Reminders + Incoming FCM Push Alerts ──
                  BlocBuilder<NotificationCubit, NotificationState>(
                    builder: (context, notifState) {
                      final pushNotifications = notifState.notifications;
                      final hasAnyAlerts =
                          ticketAlerts.isNotEmpty ||
                          pushNotifications.isNotEmpty;

                      if (!hasAnyAlerts) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40),
                          child: Center(
                            child: Column(
                              children: const [
                                Icon(
                                  Icons.notifications_off_outlined,
                                  size: 44,
                                  color: AppColors.muted,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'No active ticket alerts right now.',
                                  style: TextStyle(color: AppColors.muted),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return Column(
                        children: [
                          // 1. Active Ticket Reminders
                          ...ticketAlerts.map((alert) {
                            final bool isRead = alert['isRead'] == true;
                            return _buildAlertCard(
                              title: (alert['title'] ?? '').toString(),
                              body: (alert['message'] ?? '').toString(),
                              trailingText: (alert['time'] ?? 'Active')
                                  .toString(),
                              isRead: isRead,
                              isActiveBadge: true,
                              onTap: () => setState(
                                () => ClientLogic.markAlertRead(alert),
                              ),
                            );
                          }),

                          // 2. Real FCM Push Notifications received from Firebase
                          ...pushNotifications.map((n) {
                            return _buildAlertCard(
                              title: n.title,
                              body: n.body,
                              trailingText: _formatTime(n.createdAt),
                              isRead: n.isRead,
                              isActiveBadge: false,
                              onTap: () => context
                                  .read<NotificationCubit>()
                                  .markRead(n.id),
                            );
                          }),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const ClientBottomNav(currentIndex: 2),
    );
  }

  Widget _buildStepperButton({
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: enabled
              ? AppColors.primaryColor
              : AppColors.primaryColor.withValues(alpha: 0.35),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 16),
      ),
    );
  }

  Widget _buildAlertCard({
    required String title,
    required String body,
    required String trailingText,
    required bool isRead,
    required bool isActiveBadge,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isRead
                ? Colors.transparent
                : AppColors.primaryColor.withValues(alpha: 0.25),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: AppColors.secondaryColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isActiveBadge
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_none_rounded,
                color: AppColors.primaryColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontWeight: isRead
                                ? FontWeight.w700
                                : FontWeight.w800,
                            fontSize: 14,
                            color: AppColors.secondaryColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        trailingText,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    body,
                    style: AppTextStyle.subtitle.copyWith(
                      color: AppColors.textPrimaryColor,
                      fontSize: 12.5,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final h = local.hour.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
