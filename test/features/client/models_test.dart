import 'package:delti_app/features/client/data/models/service_model.dart';
import 'package:delti_app/features/client/data/models/ticket_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ServiceCategory.fromString', () {
    test('accepts ids, labels and the old UI strings', () {
      expect(ServiceCategory.fromString('poste'), ServiceCategory.algeriePoste);
      expect(
        ServiceCategory.fromString('Algérie Poste'),
        ServiceCategory.algeriePoste,
      );
      expect(ServiceCategory.fromString('Bureau'), ServiceCategory.bureau);
      expect(ServiceCategory.fromString('Health'), ServiceCategory.health);
      expect(ServiceCategory.fromString('Santé'), ServiceCategory.health);
      expect(ServiceCategory.fromString('BANQUE'), ServiceCategory.bank);
    });
  });

  group('TicketModel map conversion (SQLite + existing UI maps)', () {
    test('round-trip keeps the UI keys and Active label', () {
      final ticket = TicketModel(
        id: 'tkt_1',
        ticketNumber: 148,
        serviceId: 'srv_01',
        serviceName: 'Main Post Office',
        queueStatus: TicketStatus.active,
        aheadOfYou: 6,
        notifyMe: true,
        createdAt: DateTime(2026, 12, 8, 10, 30),
      );

      final map = ticket.toMap();
      expect(map['queueStatus'], 'Active'); // screens compare this string
      expect(map['notifyMe'], 1); // SQLite int

      final restored = TicketModel.fromMap(map);
      expect(restored, ticket);
      expect(restored.notifyMe, isTrue);
    });

    test('fromMap tolerates 0/1 and enum-name statuses from the DB', () {
      final ticket = TicketModel.fromMap(const {
        'id': 'tkt_2',
        'ticketNumber': 42,
        'serviceId': 'srv_02',
        'serviceName': 'City Hospital',
        'queueStatus': 'suspended',
        'notifyMe': 0,
        'createdAt': '2026-12-08T09:00:00.000',
      });

      expect(ticket.queueStatus, TicketStatus.suspended);
      expect(ticket.notifyMe, isFalse);
      expect(ticket.isInQueue, isTrue);
    });
  });
}
