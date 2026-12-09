import 'package:delti_app/core/services/external_services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExternalServices.buildTelUri (Task 2.4)', () {
    test('normalizes spaces and dashes', () {
      expect(
        ExternalServices.buildTelUri('+213 23 63-12 45')?.path,
        '+21323631245',
      );
      expect(ExternalServices.buildTelUri('023 63 12 45')?.scheme, 'tel');
    });

    test('returns null for empty/invalid numbers', () {
      expect(ExternalServices.buildTelUri(''), isNull);
      expect(ExternalServices.buildTelUri(null), isNull);
      expect(ExternalServices.buildTelUri('call the office'), isNull);
    });
  });

  test('callBranch uses the tel uri and reports failure honestly', () async {
    Uri? launched;
    final ok = await ExternalServices.callBranch(
      '+213 23 63 12 45',
      launcher: (uri) async {
        launched = uri;
        return true;
      },
    );
    expect(ok, isTrue);
    expect(launched?.scheme, 'tel');

    expect(await ExternalServices.callBranch(''), isFalse);
  });

  group('ExternalServices ticket share message (Task 2.4)', () {
    test('contains ticket number, service and wait time', () {
      final message = ExternalServices.buildTicketShareMessage(
        ticketNumber: 148,
        serviceName: 'Main Post Office',
        estWaitMinutes: 12,
        aheadOfYou: 6,
      );
      expect(message, contains('#148'));
      expect(message, contains('Main Post Office'));
      expect(message, contains('12 min'));
      expect(message, contains('6 ahead'));
    });

    test('shareTicket hands the built message to the share sheet', () async {
      String? shared;
      await ExternalServices.shareTicket(
        ticketNumber: 7,
        serviceName: 'City Hospital',
        estWaitMinutes: 5,
        share: (text) async => shared = text,
      );
      expect(shared, contains('#7'));
      expect(shared, contains('City Hospital'));
    });
  });
}
