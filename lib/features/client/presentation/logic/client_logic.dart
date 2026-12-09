import 'package:flutter/material.dart';

class ClientLogic {
  static Map<String, dynamic> _currentClient = {};
  static final List _myTicketsToday = [];
  static final List _alerts = [];
  static final List _history = [];

  static Map<String, dynamic> get currentClient => _currentClient;

  static List get todayTickets => _myTicketsToday;

  static Map<String, dynamic>? get activeTicket =>
      _myTicketsToday.isNotEmpty ? _myTicketsToday.first : null;

  static int get weeklyTicketsCount =>
      _history.where((item) => item['isThisWeek'] == true).length;

  static int get reminderMinutes =>
      (_currentClient['reminderMinutes'] as int?) ?? 5;

  static bool get hasUnreadAlerts =>
      activeAlerts.any((a) => a['isRead'] == false);

  static List get activeAlerts {
    final activeTicketIds = _myTicketsToday
        .where((t) => t['notifyMe'] == true)
        .map((t) => t['id']?.toString())
        .toSet();

    return _alerts.where((alert) {
      final ticketId = alert['ticketId']?.toString();
      return ticketId == null || activeTicketIds.contains(ticketId);
    }).toList();
  }

  static Map<String, dynamic> addScannedTicket(String rawQrCode) {
    final String cleaned = rawQrCode.trim();
    final int nextNumber = 140 + _myTicketsToday.length + 1;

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

    _myTicketsToday.insert(0, newTicket);
    syncAlertsWithTickets();
    return newTicket;
  }

  static void updateProfile({
    required String fullName,
    required String email,
    required String phone,
  }) {
    _currentClient['fullName'] = fullName.trim();
    _currentClient['email'] = email.trim();
    _currentClient['phone'] = phone.trim();
  }

  static String? deleteAccount(String password) {
    if (password.trim().isEmpty) {
      return 'Please enter your password';
    }
    _myTicketsToday.clear();
    _history.clear();
    _currentClient = {};
    return null;
  }

  static void updateReminderMinutes(int minutes) {
    _currentClient['reminderMinutes'] = minutes;
    syncAlertsWithTickets();
  }

  static void syncAlertsWithTickets() {
    final int mins = reminderMinutes;
    for (final ticket in _myTicketsToday) {
      final String ticketId = ticket['id']?.toString() ?? '';
      final bool notifyEnabled = ticket['notifyMe'] == true;

      if (notifyEnabled) {
        final existingIndex = _alerts.indexWhere(
          (a) => a['ticketId'] == ticketId,
        );
        final String serviceName =
            ticket['serviceName']?.toString() ?? 'Service';
        final int ticketNum = ticket['ticketNumber'] ?? 0;

        if (existingIndex == -1) {
          _alerts.insert(0, {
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
          _alerts[existingIndex]['message'] =
              '$serviceName: You will be notified$mins min before your turn.';
        }
      } else {
        _alerts.removeWhere((a) => a['ticketId'] == ticketId);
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
    _myTicketsToday.removeWhere((t) => t['id'] == ticketId);
    _alerts.removeWhere((a) => a['ticketId'] == ticketId);
  }

  static void markAlertRead(Map<String, dynamic> alert) {
    alert['isRead'] = true;
  }

  static void markAllAlertsRead() {
    for (final alert in _alerts) {
      alert['isRead'] = true;
    }
  }
}
