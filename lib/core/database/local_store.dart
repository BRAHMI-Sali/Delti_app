import 'dart:async';

import '../constants/schema_keys.dart';

/// Unified local storage contract (SQLite) for cached services and client tickets.
abstract class LocalStore {
  // Services Cache
  Future<void> saveServices(List services);
  Future<void> upsertService(Map<String, dynamic> service);
  Future<List> getServices();
  Future<void> clearServices();

  // Provider Visitors
  Future<void> upsertProviderVisitor(Map<String, dynamic> visitor);
  Future<List> getProviderVisitors(String serviceId);
  Future<int> getHighestProviderTicketNumber(String serviceId);
  Future<void> deleteProviderVisitor(String id);
  Future<void> clearProviderVisitors(String serviceId);

  // Tickets Storage
  Future<void> upsertTicket(Map<String, dynamic> ticket);
  Future<List> getTickets();
  Future? getTicketById(String id);
  Future<int> getHighestTicketNumber(String serviceId);
  Future<void> deleteTicket(String id);
  Future<void> clearTickets();

  // Pending operations (offline -> sync later)
  Future<void> upsertPendingOperation(Map<String, dynamic> operation);
  Future<List<Map<String, dynamic>>> getPendingOperations({String? serviceId});
  Future<void> deletePendingOperation(String id);
  Future<void> clearPendingOperations({String? serviceId});

  // Notifications (FCM/push messages shown in Alerts)
  Future<void> upsertNotification(Map<String, dynamic> notification);
  Future<List<Map<String, dynamic>>> getNotifications();
  Future<void> markNotificationRead(String id);
  Future<void> markAllNotificationsRead();

  Future<void> clearAll();
}

/// Lightweight in-memory implementation for fast unit tests.
class InMemoryLocalStore implements LocalStore {
  final List _services = [];
  final List _tickets = [];
  final List _providerVisitors = [];
  final List<Map<String, dynamic>> _pendingOperations = [];
  final List<Map<String, dynamic>> _notifications = [];

  @override
  Future<void> saveServices(List services) async {
    _services
      ..clear()
      ..addAll(services.map((e) => Map<String, dynamic>.from(e)));
  }

  @override
  Future<void> upsertService(Map<String, dynamic> service) async {
    final id = service[SchemaKeys.id]?.toString();
    if (id == null || id.isEmpty) return;
    final index = _services.indexWhere(
      (s) => s[SchemaKeys.id]?.toString() == id,
    );
    final copy = Map<String, dynamic>.from(service);
    if (index >= 0) {
      _services[index] = copy;
    } else {
      _services.add(copy);
    }
  }

  @override
  Future<List> getServices() async {
    return _services.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  @override
  Future<void> clearServices() async => _services.clear();

  @override
  Future<void> upsertProviderVisitor(Map<String, dynamic> visitor) async {
    final id = visitor[SchemaKeys.id]?.toString();
    if (id == null || id.isEmpty) return;
    final index = _providerVisitors.indexWhere(
      (v) => v[SchemaKeys.id]?.toString() == id,
    );
    final copy = Map<String, dynamic>.from(visitor);
    if (index >= 0) {
      _providerVisitors[index] = copy;
    } else {
      _providerVisitors.add(copy);
    }
  }

  @override
  Future<List> getProviderVisitors(String serviceId) async {
    return _providerVisitors
        .where((v) => v[SchemaKeys.serviceId]?.toString() == serviceId)
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  @override
  Future<int> getHighestProviderTicketNumber(String serviceId) async {
    var highest = 0;
    for (final visitor in _providerVisitors) {
      if (visitor[SchemaKeys.serviceId]?.toString() != serviceId) continue;
      final value = visitor[SchemaKeys.ticketNumber];
      final number = value is num ? value.toInt() : int.tryParse('$value') ?? 0;
      if (number > highest) highest = number;
    }
    return highest;
  }

  @override
  Future<void> deleteProviderVisitor(String id) async {
    _providerVisitors.removeWhere((v) => v[SchemaKeys.id]?.toString() == id);
  }

  @override
  Future<void> clearProviderVisitors(String serviceId) async {
    _providerVisitors.removeWhere(
      (v) => v[SchemaKeys.serviceId]?.toString() == serviceId,
    );
  }

  @override
  Future<void> upsertTicket(Map<String, dynamic> ticket) async {
    final id = ticket[SchemaKeys.id]?.toString();
    if (id == null || id.isEmpty) return;
    final index = _tickets.indexWhere(
      (t) => t[SchemaKeys.id]?.toString() == id,
    );
    final copy = Map<String, dynamic>.from(ticket);
    if (index >= 0) {
      _tickets[index] = copy;
    } else {
      _tickets.add(copy);
    }
  }

  @override
  Future<List> getTickets() async {
    return _tickets.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  @override
  Future? getTicketById(String id) async {
    final index = _tickets.indexWhere(
      (t) => t[SchemaKeys.id]?.toString() == id,
    );
    if (index < 0) return null;
    return Map<String, dynamic>.from(_tickets[index]);
  }

  @override
  Future<int> getHighestTicketNumber(String serviceId) async {
    var highest = 0;
    for (final t in _tickets) {
      if (t[SchemaKeys.serviceId]?.toString() == serviceId) {
        final numVal =
            int.tryParse(t[SchemaKeys.ticketNumber]?.toString() ?? '0') ?? 0;
        if (numVal > highest) highest = numVal;
      }
    }
    return highest;
  }

  @override
  Future<void> deleteTicket(String id) async {
    _tickets.removeWhere((t) => t[SchemaKeys.id]?.toString() == id);
  }

  @override
  Future<void> clearTickets() async => _tickets.clear();

  @override
  Future<void> upsertPendingOperation(Map<String, dynamic> operation) async {
    final id = operation[SchemaKeys.id]?.toString();
    if (id == null || id.isEmpty) return;
    final copy = Map<String, dynamic>.from(operation);
    final index = _pendingOperations.indexWhere(
      (o) => o[SchemaKeys.id]?.toString() == id,
    );
    if (index >= 0) {
      _pendingOperations[index] = copy;
    } else {
      _pendingOperations.add(copy);
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getPendingOperations({
    String? serviceId,
  }) async {
    final rows = _pendingOperations
        .where((o) {
          if (serviceId == null || serviceId.isEmpty) return true;
          return o[SchemaKeys.serviceId]?.toString() == serviceId;
        })
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    rows.sort(
      (a, b) => (a[SchemaKeys.createdAt] ?? '').toString().compareTo(
        (b[SchemaKeys.createdAt] ?? '').toString(),
      ),
    );
    return rows;
  }

  @override
  Future<void> deletePendingOperation(String id) async {
    _pendingOperations.removeWhere((o) => o[SchemaKeys.id]?.toString() == id);
  }

  @override
  Future<void> clearPendingOperations({String? serviceId}) async {
    if (serviceId == null || serviceId.isEmpty) {
      _pendingOperations.clear();
      return;
    }
    _pendingOperations.removeWhere(
      (o) => o[SchemaKeys.serviceId]?.toString() == serviceId,
    );
  }

  @override
  Future<void> upsertNotification(Map<String, dynamic> notification) async {
    final id = notification['id']?.toString();
    if (id == null || id.isEmpty) return;
    final copy = Map<String, dynamic>.from(notification);
    final index = _notifications.indexWhere((n) => n['id']?.toString() == id);
    if (index >= 0) {
      _notifications[index] = copy;
    } else {
      _notifications.insert(0, copy);
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getNotifications() async {
    final rows = _notifications.map((e) => Map<String, dynamic>.from(e)).toList();
    rows.sort((a, b) => (b['createdAt'] ?? '').toString().compareTo((a['createdAt'] ?? '').toString()));
    return rows;
  }

  @override
  Future<void> markNotificationRead(String id) async {
    final index = _notifications.indexWhere((n) => n['id']?.toString() == id);
    if (index >= 0) _notifications[index]['isRead'] = 1;
  }

  @override
  Future<void> markAllNotificationsRead() async {
    for (final n in _notifications) {
      n['isRead'] = 1;
    }
  }

  @override
  Future<void> clearAll() async {
    _services.clear();
    _tickets.clear();
    _providerVisitors.clear();
    _pendingOperations.clear();
    _notifications.clear();
  }
}



