import 'package:flutter/material.dart'; // ignore: deprecated_member_use
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_text_style.dart';
import '../../../../core/theme/app_colors.dart';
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
  late int _waitMeTime;
  // _isClicked removed; selection is driven by _waitMeTime.

  @override
  void initState() {
    super.initState();
    _waitMeTime = ClientLogic.reminderMinutes;
    ClientLogic.syncAlertsWithTickets();
    // Load persisted FCM/push notifications.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<NotificationCubit>().load();
    });
  }

  void _updateReminderTime(int newMinutes) {
    setState(() {
      _waitMeTime = newMinutes;
      ClientLogic.updateReminderMinutes(newMinutes);
    });
  }

  void _markAllAsRead() {
    setState(() => ClientLogic.markAllAlertsRead());
    context.read<NotificationCubit>().markAllRead();
  }

  @override
  Widget build(BuildContext context) {
    final alerts = ClientLogic.activeAlerts;

    return AppScaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Header ──
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Notifications',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppColors.secondaryColor,
                        ),
                      ),
                      IconButton(
                        onPressed: _markAllAsRead,
                        icon: const Icon(
                          Icons.done_all_rounded,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ── Reminder time box ──
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.alarm_rounded,
                              color: AppColors.primaryColor,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Remind me before:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: AppColors.secondaryColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildTimeChip(10),
                            _buildTimeChip(15),
                            _buildTimeChip(20),
                            _buildTimeChip(30),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── Push/FCM notifications (persisted locally) ──
                  BlocBuilder<NotificationCubit, NotificationState>(
                    builder: (context, notifState) {
                      final pushNotifications = notifState.notifications;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Push alerts',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.secondaryColor,
                                ),
                              ),
                              if (notifState.loading)
                                const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if (pushNotifications.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Text(
                                'No push notifications yet. Firebase test messages will appear here.',
                                style: TextStyle(color: AppColors.muted, fontSize: 13),
                              ),
                            )
                          else
                            ...pushNotifications.map(
                              (n) => GestureDetector(
                                onTap: () => context.read<NotificationCubit>().markRead(n.id),
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: n.isRead ? Colors.white : AppColors.primaryColor.withValues(alpha: 0.06),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: n.isRead ? Colors.transparent : AppColors.primaryColor.withValues(alpha: 0.2),
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        n.isRead ? Icons.notifications_none_rounded : Icons.notifications_active_rounded,
                                        color: n.isRead ? AppColors.muted : AppColors.primaryColor,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(n.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                            const SizedBox(height: 4),
                                            Text(n.body, style: const TextStyle(fontSize: 12, color: AppColors.textPrimaryColor)),
                                            const SizedBox(height: 4),
                                            Text(
                                              _formatTime(n.createdAt),
                                              style: const TextStyle(fontSize: 10, color: AppColors.muted),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (!n.isRead)
                                        Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.primaryColor, shape: BoxShape.circle)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 16),
                          const Text(
                            'Ticket reminders',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.secondaryColor,
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      );
                    },
                  ),

                  // ── Alert list ──
                  if (alerts.isEmpty)
                    Center(
                      child: Column(
                        children: const [
                          SizedBox(height: 20),
                          Icon(Icons.notifications_off_outlined,
                              size: 44, color: AppColors.muted),
                          SizedBox(height: 8),
                          Text('No ticket reminders right now.',
                              style: TextStyle(color: AppColors.muted)),
                        ],
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: alerts.length,
                      itemBuilder: (context, index) {
                        final alert = alerts[index];
                        final bool isRead = alert['isRead'] == true;

                        return GestureDetector(
                          onTap: () => setState(() => ClientLogic.markAlertRead(alert)),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 15),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isRead
                                  ? Colors.white
                                  : AppColors.primaryColor.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isRead
                                    ? Colors.transparent
                                    : AppColors.primaryColor.withValues(alpha: 0.1),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  backgroundColor: isRead
                                      ? AppColors.muted.withValues(alpha: 0.1)
                                      : AppColors.primaryColor.withValues(alpha: 0.1),
                                  child: Icon(
                                    Icons.notifications_none_rounded,
                                    color: isRead ? AppColors.muted : AppColors.primaryColor,
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              alert['title'] ?? '',
                                              style: TextStyle(
                                                fontWeight: isRead ? FontWeight.w600 : FontWeight.w800,
                                                fontSize: 14,
                                                color: AppColors.secondaryColor,
                                              ),
                                            ),
                                          ),
                                          if (!isRead)
                                            Container(
                                              width: 8,
                                              height: 8,
                                              decoration: const BoxDecoration(
                                                color: AppColors.primaryColor,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        alert['message'] ?? '',
                                        style: AppTextStyle.subtitle.copyWith(
                                          color: AppColors.textPrimaryColor,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        alert['time'] ?? '',
                                        style: const TextStyle(color: Colors.grey, fontSize: 10),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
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

  // ── Time chip helper ──
  Widget _buildTimeChip(int minutes) {
    final bool isSelected = (_waitMeTime == minutes);
    return GestureDetector(
      onTap: () => _updateReminderTime(minutes),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryColor : AppColors.softYellow,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          '$minutes min',
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.muted,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final h = local.hour.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} $h:$m';
  }
}








