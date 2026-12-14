import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../../core/config/api_config.dart';
import '../../../../core/database/session_storage.dart';
import '../../../../core/services/fcm_service.dart';

class ClientLogic {
  static final SessionStorage _storage = SessionStorage();
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      headers: {'Content-Type': 'application/json'},
    ),
  );

  static Map<String, dynamic> _currentClient = {};
  static String? _authToken;
  static final List _myTicketsToday = [];
  static final List _alerts = [];
  static final List _history = [];

  static Map<String, dynamic> get currentClient => _currentClient;

  static List get todayTickets => _myTicketsToday;

  static Map<String, dynamic>? get activeTicket =>
      _myTicketsToday.isNotEmpty ? _myTicketsToday.first : null;

  static List get _thisWeekTickets {
    final Map<String, Map<String, dynamic>> byId = {};

    for (final item in _history) {
      if (item is Map && item['isThisWeek'] == true) {
        final map = Map<String, dynamic>.from(item);
        final key = (map['id'] ?? 'hist_${byId.length}').toString();
        byId[key] = map;
      }
    }

    for (final item in _myTicketsToday) {
      if (item is Map) {
        final map = Map<String, dynamic>.from(item);
        final key = (map['id'] ?? 'today_${byId.length}').toString();
        byId[key] = map;
      }
    }

    return byId.values.toList();
  }

  static int get weeklyTicketsCount => _thisWeekTickets.length;

  static int get weeklyMinutesSaved {
    int totalMinutes = 0;
    for (final ticket in _thisWeekTickets) {
      final rawWait = ticket['estWaitMinutes'] ??
          ticket['waitMinutes'] ??
          ticket['savedMinutes'] ??
          0;
      if (rawWait is num) {
        totalMinutes += rawWait.toInt();
      } else {
        totalMinutes += int.tryParse(rawWait.toString()) ?? 0;
      }
    }
    return totalMinutes;
  }

  static String get weeklyTimeSavedFormatted {
    final int mins = weeklyMinutesSaved;
    if (mins <= 0) return '0.0 h';
    if (mins < 60) return '$mins min';
    final double hours = mins / 60.0;
    return '${hours.toStringAsFixed(1)} h';
  }

  static int get reminderMinutes =>
      (_currentClient['reminderMinutes'] as int?) ?? 15;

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

  static Map<String, dynamic> _normalizeUser(Map<String, dynamic> raw) {
    return {
      ...raw,
      'fullName': raw['fullName'] ?? raw['full_name'] ?? raw['name'] ?? '',
      'email': raw['email'] ?? '',
      'phone': raw['phone'] ?? raw['phone_number'] ?? '',
    };
  }

  /// Sends the device's FCM push token to the backend.
  static Future<void> syncFcmToken(String fcmToken) async {
    if (fcmToken.isEmpty) return;
    try {
      await _dio.post(
        '/users/fcm-token',
        data: {'fcmToken': fcmToken},
        options: _authToken != null && _authToken!.isNotEmpty
            ? Options(headers: {'Authorization': 'Bearer $_authToken'})
            : null,
      );
    } catch (_) {}
  }

  /// Sends the ticket's reminder toggle and chosen lead-time minutes to the backend.
  static Future<void> syncTicketReminder({
    required String ticketId,
    bool? notifyMe,
    int? notifyBeforeMinutes,
    String? fcmToken,
  }) async {
    if (ticketId.isEmpty) return;
    try {
      await _dio.patch(
        '/tickets/$ticketId/reminder',
        data: {
          if (notifyMe != null) 'notifyMe': notifyMe,
          if (notifyBeforeMinutes != null)
            'notifyBeforeMinutes': notifyBeforeMinutes,
          if (fcmToken != null && fcmToken.isNotEmpty) 'fcmToken': fcmToken,
        },
        options: _authToken != null && _authToken!.isNotEmpty
            ? Options(headers: {'Authorization': 'Bearer $_authToken'})
            : null,
      );
    } catch (_) {}
  }

  static Future<void> loadClient() async {
    final saved = await _storage.getUser();
    if (saved != null && saved.isNotEmpty) {
      _authToken = (saved['token'] ?? saved['access_token'])?.toString();
      _currentClient = _normalizeUser(Map<String, dynamic>.from(saved));
      if (FcmService.currentToken != null) {
        await syncFcmToken(FcmService.currentToken!);
      }
    }
  }

  static Future<void> setSession({
    required String token,
    required Map<String, dynamic> userData,
  }) async {
    _authToken = token;
    _currentClient = {
      ..._currentClient,
      ..._normalizeUser(userData),
      'token': token,
    };
    await _storage.saveSession(_currentClient);
    if (FcmService.currentToken != null) {
      await syncFcmToken(FcmService.currentToken!);
    }
  }

  static Future<void> refreshProfile() async {
    if (_authToken == null || _authToken!.isEmpty) {
      await loadClient();
    }
    if (_authToken == null || _authToken!.isEmpty) return;

    try {
      final response = await _dio.get(
        '/auth/me',
        options: Options(headers: {'Authorization': 'Bearer $_authToken'}),
      );
      if (response.statusCode == 200 && response.data is Map) {
        final body = Map<String, dynamic>.from(response.data as Map);
        final userMap = body['user'] is Map
            ? Map<String, dynamic>.from(body['user'] as Map)
            : body;
        _currentClient = {
          ..._currentClient,
          ..._normalizeUser(userMap),
        };
        await _storage.saveSession(_currentClient);
      }
    } catch (_) {}
  }

  static Future<void> logout() async {
    _authToken = null;
    _currentClient = {};
    _myTicketsToday.clear();
    _alerts.clear();
    await _storage.clearSession();
  }

  static Map<String, dynamic> addScannedTicket(
    String rawQrCode, {
    int estWaitMinutes = 12,
  }) {
    final String cleaned = rawQrCode.trim();
    final int nextNumber = 140 + _myTicketsToday.length + 1;
    final String ticketId = 'tkt_${DateTime.now().millisecondsSinceEpoch}';

    final Map<String, dynamic> newTicket = {
      'id': ticketId,
      'serviceName': cleaned.isEmpty ? 'Main Post Office' : cleaned,
      'ticketNumber': nextNumber,
      'queueStatus': 'Active',
      'estWaitMinutes': estWaitMinutes,
      'aheadOfYou': 4,
      'stillInQueue': 12,
      'remainingPlaces': 15,
      'closesAt': '17:00',
      'notifyMe': true,
      'isThisWeek': true,
      'categoryIcon': Icons.qr_code_2_rounded,
    };

    _myTicketsToday.insert(0, newTicket);
    _history.insert(0, Map<String, dynamic>.from(newTicket));
    syncAlertsWithTickets();
    return newTicket;
  }

  static Future<String?> updateProfile({
    required String fullName,
    required String email,
    required String phone,
  }) async {
    final cleanedName = fullName.trim();
    final cleanedEmail = email.trim();
    final cleanedPhone = phone.trim();

    if (cleanedName.isEmpty) {
      return 'Full name cannot be empty';
    }
    if (cleanedEmail.isEmpty || !cleanedEmail.contains('@')) {
      return 'Please enter a valid email address';
    }

    if (_authToken != null && _authToken!.isNotEmpty) {
      try {
        final response = await _dio.patch(
          '/auth/profile',
          data: {
            'fullName': cleanedName,
            'email': cleanedEmail,
            'phone': cleanedPhone,
          },
          options: Options(headers: {'Authorization': 'Bearer $_authToken'}),
        );

        if (response.statusCode == 200 && response.data is Map) {
          final body = Map<String, dynamic>.from(response.data as Map);
          if (body['user'] is Map) {
            _currentClient = {
              ..._currentClient,
              ..._normalizeUser(Map<String, dynamic>.from(body['user'] as Map)),
            };
            await _storage.saveSession(_currentClient);
            return null;
          }
        }
      } on DioException catch (e) {
        final data = e.response?.data;
        if (data is Map && data['message'] != null) {
          return data['message'].toString();
        }
      } catch (_) {}
    }

    _currentClient['fullName'] = cleanedName;
    _currentClient['email'] = cleanedEmail;
    _currentClient['phone'] = cleanedPhone;
    await _storage.saveSession(_currentClient);
    return null;
  }

  static Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (currentPassword.trim().isEmpty || newPassword.trim().isEmpty) {
      return 'All password fields are required';
    }
    if (newPassword.length < 6) {
      return 'New password must be at least 6 characters';
    }
    if (newPassword != confirmPassword) {
      return 'New passwords do not match';
    }

    if (_authToken != null && _authToken!.isNotEmpty) {
      try {
        await _dio.post(
          '/auth/change-password',
          data: {
            'currentPassword': currentPassword,
            'newPassword': newPassword,
          },
          options: Options(headers: {'Authorization': 'Bearer $_authToken'}),
        );
      } on DioException catch (e) {
        final data = e.response?.data;
        if (data is Map && data['message'] != null) {
          return data['message'].toString();
        }
        return 'Failed to change password';
      } catch (e) {
        return 'Network error: $e';
      }
    }
    return null;
  }

  static Future<String?> deleteAccount(String password) async {
    if (password.trim().isEmpty) {
      return 'Please enter your password';
    }
    await logout();
    _history.clear();
    return null;
  }

  static Future<void> updateReminderMinutes(int minutes) async {
    _currentClient['reminderMinutes'] = minutes;
    await _storage.saveSession(_currentClient);
    syncAlertsWithTickets();

    for (final ticket in _myTicketsToday) {
      final ticketId = ticket['id']?.toString() ?? '';
      if (ticketId.isNotEmpty) {
        await syncTicketReminder(
          ticketId: ticketId,
          notifyBeforeMinutes: minutes,
          fcmToken: FcmService.currentToken,
        );
      }
    }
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
                '$serviceName: You will be notified $mins min before your turn.',
            'time': 'Active',
            'isRead': false,
            'icon': Icons.notifications_active_outlined,
          });
        } else {
          _alerts[existingIndex]['message'] =
              '$serviceName: You will be notified $mins min before your turn.';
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

    final ticketId = ticket['id']?.toString() ?? '';
    if (ticketId.isNotEmpty) {
      syncTicketReminder(
        ticketId: ticketId,
        notifyMe: isEnabled,
        notifyBeforeMinutes: reminderMinutes,
        fcmToken: FcmService.currentToken,
      );
    }
  }

  static void cancelTicket(String? ticketId) {
    _myTicketsToday.removeWhere((t) => t['id'] == ticketId);
    _history.removeWhere((h) => h['id'] == ticketId);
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