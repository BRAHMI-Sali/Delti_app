import 'package:flutter/material.dart';
import '../../../core/data/dummy_data.dart';

class ClientLogic {
  static Map<String, dynamic> get currentClient => AppDummyData.currentClient;

  static List get todayTickets =>
      AppDummyData.myTicketsToday;

  static Map<String, dynamic>? get activeTicket =>
      AppDummyData.myTicketsToday.isNotEmpty
          ? AppDummyData.myTicketsToday.first
          : null;

  static int get weeklyTicketsCount => AppDummyData.history
      .where((item) => item['isThisWeek'] == true)
      .length;

  static int get reminderMinutes =>
      (AppDummyData.currentClient['reminderMinutes'] as int?) ?? 5;

  static bool get hasUnreadAlerts =>
      activeAlerts.any((a) => a['isRead'] == false);

  static List get activeAlerts {
    final activeTicketIds = AppDummyData.myTicketsToday
        .where((t) => t['notifyMe'] == true)
        .map((t) => t['id']?.toString())
        .toSet();

    return AppDummyData.alerts.where((alert) {
      final ticketId = alert['ticketId']?.toString();
      return ticketId == null || activeTicketIds.contains(ticketId);
    }).toList();
  }

  static Map<String, dynamic> addScannedTicket(String rawQrCode) {
    final String cleaned = rawQrCode.trim();
    final int nextNumber = 140 + AppDummyData.myTicketsToday.length + 1;

    final Map<String, dynamic> newTicket = {
      'id': 'tkt_${DateTime.now().millisecondsSinceEpoch}',
      'serviceName': cleaned.isEmpty ? 'Main Post Office' : cleaned,
      'ticketNumber': nextNumber,
      'queueStatus': 'Active',
      'estWaitMinutes': 12,
      'aheadOfYou': 4,
      'stillInQueue': 12,
      'remainingPlaces': 15,
      'closesAt': '17:00',
      'notifyMe': true,
      'categoryIcon': Icons.qr_code_2_rounded,
    };

    AppDummyData.myTicketsToday.insert(0, newTicket);
    syncAlertsWithTickets();
    return newTicket;
  }

  static void updateProfile({
    required String fullName,
    required String email,
    required String phone,
  }) {
    AppDummyData.currentClient['fullName'] = fullName.trim();
    AppDummyData.currentClient['email'] = email.trim();
    AppDummyData.currentClient['phone'] = phone.trim();
  }

  static String? deleteAccount(String password) {
    if (password.trim().isEmpty) {
      return 'Please enter your password';
    }
    AppDummyData.myTicketsToday.clear();
    AppDummyData.history.clear();
    AppDummyData.currentClient = {};
    return null;
  }

  static void updateReminderMinutes(int minutes) {
    AppDummyData.currentClient['reminderMinutes'] = minutes;
    syncAlertsWithTickets();
  }

  static void syncAlertsWithTickets() {
    final int mins = reminderMinutes;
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
                '$serviceName: You will be notified$mins min before your turn.',
            'time': 'Active',
            'isRead': false,
            'icon': Icons.notifications_active_outlined,
          });
        } else {
          AppDummyData.alerts[existingIndex]['message'] =
              '$serviceName: You will be notified$mins min before your turn.';
        }
      } else {
        AppDummyData.alerts.removeWhere((a) => a['ticketId'] == ticketId);
      }
    }
  }

  static void toggleTicketNotification({
    required Map<String, dynamic> ticket,
    required bool isEnabled,
  }) {
    ticket['notifyMe'] = isEnabled;
    syncAlertsWithTickets();
  }

  static void cancelTicket(String? ticketId) {
    AppDummyData.myTicketsToday.removeWhere((t) => t['id'] == ticketId);
    AppDummyData.alerts.removeWhere((a) => a['ticketId'] == ticketId);
  }

  static void markAlertRead(Map<String, dynamic> alert) {
    alert['isRead'] = true;
  }

  static void markAllAlertsRead() {
    for (final alert in AppDummyData.alerts) {
      alert['isRead'] = true;
    }
  }
}