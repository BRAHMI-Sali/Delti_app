import 'dart:io';

import 'package:delti_app/features/client/data/models/service_model.dart';
import 'package:delti_app/features/client/data/models/ticket_model.dart';
import 'package:delti_app/features/client/data/repositories/ticket_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _service = ServiceModel(
  id: 'srv_01',
  name: 'Main Post Office',
  organization: 'Algérie Poste',
  category: ServiceCategory.algeriePoste,
  nowServing: 141,
  waitingCount: 6,
  estWaitMinutes: 12,
);

void main() {
  group('QR payload parsing', () {
    test('branch QR returns service id and metadata', () {
      final branch = ScannedBranch.parse(
        'delti://branch?serviceId=branch_123&name=Main%20Post&org=Algerie%20Poste',
      );

      expect(branch, isNotNull);
      expect(branch!.serviceId, 'branch_123');
      expect(branch.name, 'Main Post');
      expect(branch.organization, 'Algerie Poste');
    });

    test('branch QR rejects missing service id', () {
      expect(ScannedBranch.parse('delti://branch?name=Post'), isNull);
      expect(ScannedBranch.parse('https://example.com'), isNull);
    });

    test('paper ticket QR keeps existing format', () {
      final ticket = ScannedTicket.parse('srv_01|Algerie Poste|Main Post Office|145');

      expect(ticket, isNotNull);
      expect(ticket!.serviceId, 'srv_01');
      expect(ticket.ticketNumber, 145);
    });
  });

  // Real SQLite for tests; mobile uses sqflite.
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late Directory dir;
  late String dbPath;
  late TicketRepository repo;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('delti_test_');
    dbPath = '${dir.path}/tickets.db';
    repo = TicketRepository(databasePath: dbPath);
  });

  tearDown(() async {
    await repo.close();
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  test(
    'bookTicket: number = nowServing + waiting + 1, saved offline',
    () async {
      final ticket = await repo.bookTicket(_service);

      expect(ticket.ticketNumber, 148); // 141 + 6 + 1
      expect(ticket.aheadOfYou, 6);
      expect(ticket.estWaitMinutes, 12); // 6 ahead x 2 min each
      expect(ticket.queueStatus, TicketStatus.active);

      // Read it back from SQLite, not memory.
      final stored = await repo.getTicketById(ticket.id);
      expect(stored, ticket);
    },
  );

  test('a second booking never reuses the previous number', () async {
    final first = await repo.bookTicket(_service);
    final second = await repo.bookTicket(_service);

    expect(first.ticketNumber, 148);
    expect(second.ticketNumber, 149);
  });

  test(
    'tickets survive closing and reopening the database (offline)',
    () async {
      final ticket = await repo.bookTicket(_service);
      await repo.close();

      final reopened = TicketRepository(databasePath: dbPath);
      addTearDown(reopened.close);
      final today = await reopened.getTodayTickets();

      expect(today.single.id, ticket.id);
    },
  );

  test(
    'cancelTicket keeps the row as Cancelled (history, not deleted)',
    () async {
      final ticket = await repo.bookTicket(_service);
      final cancelled = await repo.cancelTicket(ticket.id);

      expect(cancelled?.queueStatus, TicketStatus.cancelled);
      expect(await repo.getActiveTickets(), isEmpty);
      expect((await repo.getTodayTickets()).single.isCancelled, isTrue);
    },
  );

  test(
    'updateQueuePosition recomputes ahead/wait and completes at your turn',
    () async {
      final ticket = await repo.bookTicket(_service); // #148, 6 ahead, 12 min

      final moved = await repo.updateQueuePosition(ticket.id, nowServing: 145);
      expect(moved?.aheadOfYou, 2); // 148 - 145 - 1
      expect(moved?.estWaitMinutes, 4); // 2 ahead x 2 min
      expect(moved?.queueStatus, TicketStatus.active);

      final done = await repo.updateQueuePosition(ticket.id, nowServing: 148);
      expect(done?.queueStatus, TicketStatus.completed);
      expect(done?.aheadOfYou, 0);
    },
  );
}
