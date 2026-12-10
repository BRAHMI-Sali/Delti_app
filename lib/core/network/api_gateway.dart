/// Backend API contract. Repositories use this instead of Dio directly.
import 'dart:async';

abstract class ApiGateway {
  /// GET /services. Returns raw maps and throws if the request fails.
  Future<List> fetchServices();

  /// POST /auth/login. Returns user + token map.
  Future login({
    required String email,
    required String password,
  });

  /// POST /auth/register. Returns created user + token map.
  Future register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String role,
  });
  /// POST /auth/resend-otp. Sends a fresh OTP email.
Future resendOtp({
  required String email,
});
  /// POST /auth/verify. Verifies OTP code.
  Future verifyOtp({
    required String email,
    required String code,
  });

  /// PATCH /services/:id/queue. Used by Sondous's provider queue controls.
  Future updateQueue({
    required String serviceId,
    required int nowServing,
    required int waitingCount,
    required bool isQueueActive,
  });

  /// POST /tickets/book. Books a ticket for a logged-in user or guest device.
  Future bookTicket({
    required String serviceId,
    String? guestName,
  });

  /// GET /tickets/my. Fetches active and historical tickets from Flask.
  Future<List> fetchMyTickets();

  /// POST /tickets/:id/cancel. Cancels a ticket on the server.
  Future cancelTicket(String ticketId);
}