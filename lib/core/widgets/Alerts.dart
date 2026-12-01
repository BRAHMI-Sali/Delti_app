import 'package:flutter/material.dart';

import '../theme/app_text_style.dart';
import '../theme/app_colors.dart';
import '../data/dummy_data.dart';
import 'app_botnav.dart';
import 'app_scaffold.dart';
import 'app_header.dart';

class AlertScreen extends StatefulWidget {
  const AlertScreen({super.key});

  @override
  State<AlertScreen> createState() => AlertScreenState();
}

class AlertScreenState extends State<AlertScreen> {
  int _currentIndex = 2;
  late int _waitMeTime;
  bool _isClicked = false;

  @override
  void initState() {
    super.initState();
    _waitMeTime = (AppDummyData.currentClient['reminderMinutes'] as int?) ?? 5;
    _syncAlertsWithTickets();
  }

  void _syncAlertsWithTickets() {
    for (final ticket in AppDummyData.myTicketsToday) {
      final String ticketId = ticket['id']?.toString() ?? '';
      final bool notifyEnabled = ticket['notifyMe'] == true;

      if (notifyEnabled) {
        final existingIndex = AppDummyData.alerts.indexWhere(
          (a) => a['ticketId'] == ticketId,
        );
        final String serviceName =
            ticket['serviceName']?.toString() ?? 'Service';
        final int ticketNum = ticket['ticketNumber'] ?? 0;

        if (existingIndex == -1) {
          AppDummyData.alerts.insert(0, {
            'id': 'alt_$ticketId',
            'ticketId': ticketId,
            'title': 'Queue Reminder • Ticket #$ticketNum',
            'message':
                '$serviceName: You will be notified $_waitMeTime min before your turn.',
            'time': 'Active',
            'isRead': false,
            'icon': Icons.notifications_active_outlined,
          });
        } else {
          AppDummyData.alerts[existingIndex]['message'] =
              '$serviceName: You will be notified $_waitMeTime min before your turn.';
        }
      } else {
        AppDummyData.alerts.removeWhere((a) => a['ticketId'] == ticketId);
      }
    }
  }

  void _updateReminderTime(int newMinutes) {
    setState(() {
      _isClicked = true;
      _waitMeTime = newMinutes;
      AppDummyData.currentClient['reminderMinutes'] = newMinutes;
      _syncAlertsWithTickets();
    });
  }

  void _markAllAsRead() {
    setState(() {
      for (final alert in AppDummyData.alerts) {
        alert['isRead'] = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeTicketIds = AppDummyData.myTicketsToday
        .where((t) => t['notifyMe'] == true)
        .map((t) => t['id']?.toString())
        .toSet();

    final alerts = AppDummyData.alerts.where((alert) {
      final ticketId = alert['ticketId']?.toString();
      return ticketId == null || activeTicketIds.contains(ticketId);
    }).toList();

    final bool hasUnreadAlert = alerts.any((a) => a['isRead'] == false);

    return AppScaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppHeader(
            showBell: true,
            hasUnreadAlert: hasUnreadAlert,
            onBellTap: _markAllAsRead,
          ),

          Padding(
            padding: const EdgeInsets.only(left: 20, right: 20, top: 6),
            child: Row(
              children: [
                Container(
                  height: 40,
                  width: 40,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surfaceColor,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x0D000000),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      } else {
                        setState(() => _currentIndex = 0);
                      }
                    },
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: AppColors.secondaryColor,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text('Alerts', style: AppTextStyle.brandTitle),
                const Spacer(),
                if (hasUnreadAlert)
                  TextButton(
                    onPressed: _markAllAsRead,
                    child: Text(
                      'Mark all read',
                      style: AppTextStyle.button.copyWith(
                        fontSize: 13,
                        color: AppColors.secondaryColor,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0D000000),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    height: 50,
                    width: 50,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.secondaryColor,
                    ),
                    child: const Icon(
                      Icons.notifications_active_outlined,
                      color: AppColors.primaryColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Queue reminder',
                          style: AppTextStyle.sectionTitle.copyWith(
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Notify me when $_waitMeTime min remain!',
                          style: AppTextStyle.body,
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (_waitMeTime > 0) {
                            _updateReminderTime(_waitMeTime - 1);
                          }
                        },
                        child: Container(
                          height: 28,
                          width: 28,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primaryColor,
                          ),
                          child: Icon(
                            Icons.remove,
                            size: 17,
                            color: _isClicked
                                ? AppColors.secondaryColor
                                : AppColors.scaffoldBackground,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 10, right: 10),
                        child: Text(
                          '$_waitMeTime',
                          style: AppTextStyle.sectionTitle,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _updateReminderTime(_waitMeTime + 1),
                        child: Container(
                          height: 28,
                          width: 28,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primaryColor,
                          ),
                          child: Icon(
                            Icons.add,
                            size: 17,
                            color: _isClicked
                                ? AppColors.secondaryColor
                                : AppColors.scaffoldBackground,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.only(left: 20, right: 20),
            child: Text(
              'Active Ticket Alerts',
              style: AppTextStyle.sectionTitle.copyWith(fontSize: 15.5),
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: alerts.isEmpty
                ? Center(
                    child: Text(
                      'Turn on "Notify me" on a ticket to set an alert.',
                      style: AppTextStyle.body,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(
                      left: 16,
                      right: 16,
                      bottom: 20,
                    ),
                    itemCount: alerts.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final alert = alerts[index];
                      final bool isUnread = alert['isRead'] == false;
                      final String title =
                          alert['title']?.toString() ?? 'Queue Update';
                      final String message = alert['message']?.toString() ?? '';
                      final String time = alert['time']?.toString() ?? 'Now';

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            alert['isRead'] = true;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isUnread
                                ? AppColors.decorativeColor2
                                : AppColors.surfaceColor,
                            borderRadius: BorderRadius.circular(18),
                            border: isUnread
                                ? Border.all(
                                    color: AppColors.primaryColor,
                                    width: 1.3,
                                  )
                                : Border.all(
                                    color: Colors.grey.withOpacity(0.12),
                                  ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 40,
                                width: 40,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.secondaryColor,
                                ),
                                child: Icon(
                                  (alert['icon'] as IconData?) ??
                                      Icons.notifications_none_rounded,
                                  color: AppColors.primaryColor,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            title,
                                            style: AppTextStyle.button.copyWith(
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          time,
                                          style: AppTextStyle.body.copyWith(
                                            fontSize: 11.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(message, style: AppTextStyle.body),
                                  ],
                                ),
                              ),
                              if (isUnread) ...[
                                const SizedBox(width: 8),
                                Container(
                                  margin: const EdgeInsets.only(top: 4),
                                  height: 8,
                                  width: 8,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.primaryColor,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}
