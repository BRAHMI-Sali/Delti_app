import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Phone dialer and share sheet helpers.
/// The builders are easy to test; call/share accept overrides for tests.
class ExternalServices {
  ExternalServices._();

  /// Cleans a phone number and turns it into a tel: Uri.
  static Uri? buildTelUri(String? phoneNumber) {
    final cleaned = (phoneNumber ?? '').replaceAll(RegExp(r'[\s\-()]'), '');
    if (cleaned.isEmpty || !RegExp(r'^\+?\d+$').hasMatch(cleaned)) {
      return null;
    }
    return Uri(scheme: 'tel', path: cleaned);
  }

  /// Opens the dialer. False if the number is invalid or no app handles it.
  static Future<bool> callBranch(
    String? phoneNumber, {
    Future<bool> Function(Uri uri)? launcher,
  }) async {
    final uri = buildTelUri(phoneNumber);
    if (uri == null) return false;
    try {
      if (launcher != null) return await launcher(uri);
      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri);
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Text used when sharing a ticket.
  static String buildTicketShareMessage({
    required int ticketNumber,
    required String serviceName,
    required int estWaitMinutes,
    int? aheadOfYou,
  }) {
    final buffer = StringBuffer()
      ..writeln('Delti queue ticket')
      ..writeln('Service: $serviceName')
      ..writeln('Ticket #$ticketNumber')
      ..write(
        estWaitMinutes > 0
            ? 'Estimated wait: ~$estWaitMinutes min'
            : 'Estimated wait: soon',
      );
    if (aheadOfYou != null && aheadOfYou > 0) {
      buffer.write(' • $aheadOfYou ahead of me');
    }
    return buffer.toString();
  }

  /// Opens the share sheet. [share] is for tests.
  static Future<void> shareText(
    String message, {
    Future<void> Function(String text)? share,
  }) async {
    if (share != null) {
      await share(message);
      return;
    }
    await Share.share(message);
  }

  /// Builds and shares a ticket message.
  static Future<void> shareTicket({
    required int ticketNumber,
    required String serviceName,
    required int estWaitMinutes,
    int? aheadOfYou,
    Future<void> Function(String text)? share,
  }) {
    return shareText(
      buildTicketShareMessage(
        ticketNumber: ticketNumber,
        serviceName: serviceName,
        estWaitMinutes: estWaitMinutes,
        aheadOfYou: aheadOfYou,
      ),
      share: share,
    );
  }
}
