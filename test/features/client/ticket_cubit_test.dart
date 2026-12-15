import 'package:bloc_test/bloc_test.dart';
import 'package:delti_app/features/client/data/models/service_model.dart';
import 'package:delti_app/features/client/data/models/ticket_model.dart';
import 'package:delti_app/features/client/data/repositories/ticket_repository.dart';
import 'package:delti_app/features/client/logic/ticket_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

/// In-memory repository for tests.
class FakeTicketRepository extends TicketRepository {
  FakeTicketRepository() : super(databasePath: 'unused.db');

  final List<TicketModel> store = [];
  bool failNext = false;
  int _seq = 0;

  void _maybeFail() {
    if (failNext) {
      failNext = false;
      throw Exception('db error');
    }
  }

  @override
  Future<TicketModel> bookTicket(
    ServiceModel service, {
    int remainingPlaces = 12,
    String? guestName,
  }) async {
    _maybeFail();
    final highest = store.fold<int>(
      0,
      (max, t) => t.serviceId == service.id && t.ticketNumber > max
          ? t.ticketNumber
          : max,
    );
    final number = highest + 1 > service.nextTicketNumber
        ? highest + 1
        : service.nextTicketNumber;
    final ticket = TicketModel(
      id: 'tkt_${_seq++}',
      ticketNumber: number,
      serviceId: service.id,
      serviceName: service.name,
      queueStatus: TicketStatus.active,
      aheadOfYou: number - service.nowServing - 1,
      estWaitMinutes: 10,
      createdAt: DateTime.now(),
    );
    store.insert(0, ticket);
    return ticket;
  }

  @override
  Future<List<TicketModel>> getTodayTickets() async => List.of(store);

  @override
  Future<List<TicketModel>> getHistoryTickets() async =>
      store.where((t) => !t.isInQueue).toList();

  @override
  Future<TicketModel> bookScannedTicket({
    required String serviceId,
    required String serviceName,
    required int ticketNumber,
    String category = '',
    int aheadOfYou = 0,
    int estWaitMinutes = 10,
    String closesAt = '17:00',
  }) async {
    _maybeFail();
    final ticket = TicketModel(
      id: 'tkt_${_seq++}',
      ticketNumber: ticketNumber,
      serviceId: serviceId,
      serviceName: serviceName,
      queueStatus: TicketStatus.active,
      aheadOfYou: aheadOfYou,
      estWaitMinutes: estWaitMinutes,
      createdAt: DateTime.now(),
    );
    store.insert(0, ticket);
    return ticket;
  }

  @override
  Future<TicketModel?> cancelTicket(String id) async {
    _maybeFail();
    final i = store.indexWhere((t) => t.id == id);
    if (i == -1) return null;
    store[i] = store[i].copyWith(queueStatus: TicketStatus.cancelled);
    return store[i];
  }

  @override
  Future<TicketModel?> updateQueuePosition(
    String id, {
    required int nowServing,
  }) async {
    _maybeFail();
    final i = store.indexWhere((t) => t.id == id);
    if (i == -1) return null;
    final ahead = store[i].ticketNumber - nowServing - 1;
    store[i] = store[i].copyWith(
      aheadOfYou: ahead < 0 ? 0 : ahead,
      queueStatus: nowServing >= store[i].ticketNumber
          ? TicketStatus.completed
          : store[i].queueStatus,
    );
    return store[i];
  }

  @override
  Future<void> setNotifyMe(String id, bool enabled) async {
    final i = store.indexWhere((t) => t.id == id);
    if (i != -1) store[i] = store[i].copyWith(notifyMe: enabled);
  }
}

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
  group('TicketCubit (Task 2.3)', () {
    late FakeTicketRepository repo;
    setUp(() => repo = FakeTicketRepository());

    blocTest<TicketCubit, TicketState>(
      'bookTicket stores the ticket and exposes it as lastBookedTicket',
      build: () => TicketCubit(repo),
      act: (cubit) => cubit.bookTicket(_service),
      verify: (cubit) {
        expect(cubit.state.status, TicketLoadStatus.loaded);
        expect(cubit.state.lastBookedTicket?.ticketNumber, 148);
        expect(cubit.state.tickets.single.serviceName, 'Main Post Office');
        expect(cubit.state.activeTicket?.ticketNumber, 148);
      },
    );

    blocTest<TicketCubit, TicketState>(
      'queue position tracking: aheadOfYou shrinks as nowServing advances',
      build: () => TicketCubit(repo),
      act: (cubit) async {
        await cubit.bookTicket(_service);
        await cubit.refreshQueuePosition(
          cubit.state.lastBookedTicket!.id,
          nowServing: 145,
        );
      },
      verify: (cubit) {
        // 2 people left ahead.
        expect(cubit.state.tickets.single.aheadOfYou, 2);
      },
    );

    blocTest<TicketCubit, TicketState>(
      'cancellation moves the ticket from active list to history',
      build: () => TicketCubit(repo),
      act: (cubit) async {
        await cubit.bookTicket(_service);
        await cubit.cancelTicket(cubit.state.lastBookedTicket!.id);
      },
      verify: (cubit) {
        expect(cubit.state.tickets, isEmpty);
        expect(cubit.state.history.single.queueStatus, TicketStatus.cancelled);
      },
    );

    blocTest<TicketCubit, TicketState>(
      'served ticket moves from active list into history',
      build: () => TicketCubit(repo),
      act: (cubit) async {
        await cubit.bookTicket(_service);
        final ticket = cubit.state.lastBookedTicket!;
        await cubit.refreshQueuePosition(
          ticket.id,
          nowServing: ticket.ticketNumber,
        );
      },
      verify: (cubit) {
        expect(cubit.state.tickets, isEmpty);
        expect(cubit.state.history.single.queueStatus, TicketStatus.completed);
      },
    );

    blocTest<TicketCubit, TicketState>(
      'second booking for the same service never reuses a number',
      build: () => TicketCubit(repo),
      act: (cubit) async {
        await cubit.bookTicket(_service);
        await cubit.bookTicket(_service);
      },
      verify: (cubit) {
        final numbers = cubit.state.tickets.map((t) => t.ticketNumber).toList()
          ..sort();
        expect(numbers, [148, 149]);
      },
    );

    blocTest<TicketCubit, TicketState>(
      'repository failure emits an error state',
      build: () => TicketCubit(repo..failNext = true),
      act: (cubit) => cubit.bookTicket(_service),
      verify: (cubit) {
        expect(cubit.state.status, TicketLoadStatus.error);
        expect(cubit.state.errorMessage, isNotNull);
      },
    );
  });
}
