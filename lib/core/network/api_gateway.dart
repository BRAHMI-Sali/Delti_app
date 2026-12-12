/// Backend API contract. Repositories use this instead of Dio directly.
import 'dart:async';

abstract class ApiGateway {
  /// GET /services. Returns raw maps and throws if the request fails.
  Future<List> fetchServices();

  /// POST /auth/login. Returns user + token map.
  Future login({required String email, required String password});

  /// POST /auth/register. Returns created user + token map.
  Future register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String role,
    Map<String, dynamic>? providerService,
  });

  /// GET /providers/me. Returns the authenticated manager and linked service.
  Future<Map<String, dynamic>> fetchProviderAccount() async {
    throw UnimplementedError('Provider account loading is not supported');
  }

  /// PATCH /providers/me. Updates the authenticated manager and linked service.
  Future<Map<String, dynamic>> updateProviderAccount({
    required Map<String, dynamic> provider,
    required Map<String, dynamic> service,
  }) async {
    throw UnimplementedError('Provider account updates are not supported');
  }

  /// POST /auth/resend-otp. Sends a fresh OTP email.
  Future resendOtp({required String email});

  /// POST /auth/verify. Verifies OTP code.
  Future verifyOtp({required String email, required String code});

  /// DELETE /auth/account. Permanently deletes the authenticated account.
  Future<Map<String, dynamic>> deleteAccount({required String password}) async {
    throw UnimplementedError('Account deletion is not supported');
  }

  /// PATCH /services/:id/queue. Used by Sondous's provider queue controls.
  Future updateQueue({
    required String serviceId,
    required int nowServing,
    required int waitingCount,
    required bool isQueueActive,
  });

  /// GET /services/:id/queue. Returns queue/service snapshot for provider sync.
  Future<Map<String, dynamic>> fetchProviderQueue({
    required String serviceId,
  }) async {
    throw UnimplementedError('Provider queue fetch is not supported');
  }

  /// PATCH /services/:id/queue/settings. Provider queue settings update.
  Future<Map<String, dynamic>> updateProviderQueueSettings({
    required String serviceId,
    required Map<String, dynamic> settings,
    required String idempotencyKey,
  }) async {
    throw UnimplementedError('Provider queue settings sync is not supported');
  }

  /// POST /services/:id/tickets/walk-in. Adds a walk-in/QR visitor.
  Future<Map<String, dynamic>> addProviderVisitor({
    required String serviceId,
    required String name,
    required String type,
    required String idempotencyKey,
  }) async {
    throw UnimplementedError('Provider visitor sync is not supported');
  }

  /// POST /services/:id/queue/call-next.
  Future<Map<String, dynamic>> callProviderNext({
    required String serviceId,
    required String idempotencyKey,
  }) async {
    throw UnimplementedError('Provider call-next sync is not supported');
  }

  /// POST /services/:id/queue/skip-next.
  Future<Map<String, dynamic>> skipProviderNext({
    required String serviceId,
    required String idempotencyKey,
  }) async {
    throw UnimplementedError('Provider skip-next sync is not supported');
  }

  /// POST /services/:id/tickets/:ticketId/skip.
  Future<Map<String, dynamic>> skipProviderVisitor({
    required String serviceId,
    required String visitorId,
    required String idempotencyKey,
  }) async {
    throw UnimplementedError('Provider visitor skip sync is not supported');
  }

  /// POST /tickets/book. Books a ticket for a logged-in user or guest device.
  Future bookTicket({required String serviceId, String? guestName});

  /// GET /tickets/my. Fetches active and historical tickets from Flask.
  Future<List> fetchMyTickets();

  /// POST /tickets/:id/cancel. Cancels a ticket on the server.
  Future cancelTicket(String ticketId);
}
