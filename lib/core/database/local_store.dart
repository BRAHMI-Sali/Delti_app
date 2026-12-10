import 'dart:async';

import '../constants/schema_keys.dart';

/// Unified local storage contract (SQLite) for cached services and client tickets.
abstract class LocalStore {
  // Services Cache
  Future<void> saveServices(List services);
  Future<List> getServices();
  Future<void> clearServices();

  // Tickets Storage
  Future<void> upsertTicket(Map<String, dynamic> ticket);
  Future<List> getTickets();
  Future? getTicketById(String id);
  Future<int> getHighestTicketNumber(String serviceId);
  Future<void> deleteTicket(String id);
  Future<void> clearTickets();
  Future<void> clearAll();
}

/// Lightweight in-memory implementation for fast unit tests.
class InMemoryLocalStore implements LocalStore {
  final List _services = [];
  final List _tickets = [];

  @override
  Future<void> saveServices(List services) async {
    _services
      ..clear()
      ..addAll(services.map((e) => Map<String, dynamic>.from(e)));
  }

  @override
  Future<List> getServices() async {
    return _services.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  @override
  Future<void> clearServices() async => _services.clear();

  @override
  Future<void> upsertTicket(Map<String, dynamic> ticket) async {
    final id = ticket[SchemaKeys.id]?.toString();
    if (id == null || id.isEmpty) return;
    final index = _tickets.indexWhere((t) => t[SchemaKeys.id]?.toString() == id);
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
    final index = _tickets.indexWhere((t) => t[SchemaKeys.id]?.toString() == id);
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
  Future<void> clearAll() async {
    _services.clear();
    _tickets.clear();
  }
}