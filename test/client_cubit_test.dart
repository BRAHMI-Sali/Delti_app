import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:delti_app/core/database/local_store.dart';
import 'package:delti_app/core/database/sqlite_local_store.dart';
import 'package:delti_app/core/network/api_gateway.dart';
import 'package:delti_app/features/client/data/models/service_model.dart';
import 'package:delti_app/features/client/data/models/ticket_model.dart';
import 'package:delti_app/features/client/data/repositories/service_repository.dart';
import 'package:delti_app/features/client/data/repositories/ticket_repository.dart';
import 'package:delti_app/features/client/logic/service_cubit.dart';
import 'package:delti_app/features/client/logic/ticket_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Fake backend: returns [rows], or throws when [offline] is true.
class FakeApiGateway implements ApiGateway {
  FakeApiGateway(this.rows);

  List<Map<String, dynamic>> rows;
  bool offline = false;

  @override
  Future<List<Map<String, dynamic>>> fetchServices() async {
    if (offline) throw Exception('no network');
    return rows;
  }
}

/// In-memory [LocalStore] recording what was cached.
class FakeLocalStore implements LocalStore {
  List<Map<String, dynamic>> rows = [];

  @override
  Future<void> saveServices(List<Map<String, dynamic>> services) async {
    rows = List.of(services);
  }

  @override
  Future<List<Map<String, dynamic>>> getServices() async => List.of(rows);

  @override
  Future<void> clearServices() async => rows = [];

  @override
  Future<void> close() async {}
}

/// In-memory ticket repository (same contract as the SQLite one).
class FakeTicketRepository extends TicketRepository {
  FakeTicketRepository() : super(databasePath: 'unused.db');

  final List<TicketModel> store = [];
  int _seq = 0;

  @override
  Future<TicketModel> bookTicket(
    ServiceModel service, {
    int remainingPlaces = 12,
  }) async {
    final ticket = TicketModel(
      id: 'tkt_${_seq++}',
      ticketNumber: service.nextTicketNumber,
      serviceId: service.id,
      serviceName: service.name,
      queueStatus: TicketStatus.active,
      aheadOfYou: service.waitingCount,
      estWaitMinutes: service.estWaitMinutes,
      createdAt: DateTime.now(),
    );
    store.insert(0, ticket);
    return ticket;
  }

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
  Future<List<TicketModel>> getTodayTickets() async => List.of(store);

  @override
  Future<List<TicketModel>> getHistoryTickets() async =>
      store.where((t) => !t.isInQueue).toList();

  @override
  Future<TicketModel?> cancelTicket(String id) async {
    final i = store.indexWhere((t) => t.id == id);
    if (i == -1) return null;
    store[i] = store[i].copyWith(queueStatus: TicketStatus.cancelled);
    return store[i];
  }
}

Map<String, dynamic> _row(String id, String name, String org, String cat) => {
  'id': id,
  'name': name,
  'organization': org,
  'category': cat,
  'nowServing': 10,
  'waitingCount': 2,
  'estWaitMinutes': 4,
  'closesAt': '17:00',
};

const _postService = ServiceModel(
  id: 'srv_01',
  name: 'Main Post Office',
  organization: 'Algérie Poste',
  category: ServiceCategory.algeriePoste,
  nowServing: 141,
  waitingCount: 6,
  estWaitMinutes: 12,
);

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('ServiceCubit — search & category (Task 2.6)', () {
    late FakeApiGateway api;
    late ServiceCubit cubit;

    setUp(() {
      api = FakeApiGateway([
        _row('srv_01', 'Main Post Office', 'Algérie Poste', 'poste'),
        _row('srv_02', 'City Hospital', 'Health', 'health'),
        _row('srv_04', 'National Bank', 'Bank', 'bank'),
      ]);
      cubit = ServiceCubit(
        ServiceRepository(apiGateway: api, localStore: FakeLocalStore()),
      );
    });

    tearDown(() => cubit.close());

    test('loads services from the API', () async {
      await cubit.loadServices();
      expect(cubit.state.status, ServiceStatus.loaded);
      expect(cubit.state.allServices.map((s) => s.id), [
        'srv_01',
        'srv_02',
        'srv_04',
      ]);
      expect(cubit.state.isFromCache, isFalse);
    });

    test('live search filters by name/organization', () async {
      await cubit.loadServices();
      cubit.onSearchChanged('hospital');
      expect(cubit.state.filteredServices.map((s) => s.id), ['srv_02']);
      cubit.onSearchChanged('');
      expect(cubit.state.filteredServices, hasLength(3));
    });

    test('category filter keeps only that category', () async {
      await cubit.loadServices();
      cubit.selectCategory(ServiceCategory.bank);
      expect(cubit.state.filteredServices.map((s) => s.id), ['srv_04']);
      cubit.selectCategory(ServiceCategory.bank); // toggle off
      expect(cubit.state.filteredServices, hasLength(3));
    });
  });

  group('ServiceRepository — SQLite offline fallback (Task 2.6)', () {
    test('online fetch is cached; offline returns the cache', () async {
      final dir = await Directory.systemTemp.createTemp('delti_cache_');
      addTearDown(() => dir.delete(recursive: true));
      final store = SqliteLocalStore(databasePath: '${dir.path}/cache.db');
      addTearDown(store.close);
      final api = FakeApiGateway([
        _row('srv_09', 'Cached Post Office', 'Algérie Poste', 'poste'),
      ]);
      final repo = ServiceRepository(apiGateway: api, localStore: store);

      final online = await repo.getServicesWithSource();
      expect(online.services.single.id, 'srv_09');
      expect(online.fromCache, isFalse);

      api.offline = true; // simulate losing network
      final offline = await repo.getServicesWithSource();
      expect(offline.fromCache, isTrue);
      expect(offline.services.single.name, 'Cached Post Office');
    });

    test(
      'offline with empty cache falls back to the bundled seed list',
      () async {
        final repo = ServiceRepository(
          apiGateway: FakeApiGateway([])..offline = true,
          localStore: FakeLocalStore(),
        );
        final result = await repo.getServicesWithSource();
        expect(result.fromCache, isTrue);
        expect(result.services, isNotEmpty);
        expect(
          result.services.any((s) => s.category == ServiceCategory.bank),
          isTrue,
        );
      },
    );
  });

  group('TicketCubit — creation & cancellation (Task 2.6)', () {
    late FakeTicketRepository repo;
    setUp(() => repo = FakeTicketRepository());

    blocTest<TicketCubit, TicketState>(
      'bookTicket creates an active ticket',
      build: () => TicketCubit(repo),
      act: (cubit) => cubit.bookTicket(_postService),
      verify: (cubit) {
        expect(cubit.state.tickets.single.ticketNumber, 148);
        expect(cubit.state.lastBookedTicket?.serviceName, 'Main Post Office');
      },
    );

    blocTest<TicketCubit, TicketState>(
      'cancelTicket moves the ticket to history',
      build: () => TicketCubit(repo),
      act: (cubit) async {
        await cubit.bookTicket(_postService);
        await cubit.cancelTicket(cubit.state.lastBookedTicket!.id);
      },
      verify: (cubit) {
        expect(cubit.state.tickets, isEmpty);
        expect(cubit.state.history.single.isCancelled, isTrue);
      },
    );

    blocTest<TicketCubit, TicketState>(
      'QR scan booking keeps the paper ticket number',
      build: () => TicketCubit(repo),
      act: (cubit) async {
        final scanned = TicketCubit.parseScannedQr(
          'srv_01|Algérie Poste|Main Post Office|200',
        );
        await cubit.bookScannedTicket(scanned!, aheadOfYou: 3);
      },
      verify: (cubit) {
        expect(cubit.state.tickets.single.ticketNumber, 200);
        expect(cubit.state.tickets.single.aheadOfYou, 3);
      },
    );
  });

  group('ScannedTicket.parse (Task 2.4)', () {
    test('parses serviceId|organization|name|number', () {
      final parsed = ScannedTicket.parse('srv_02|Health|City Hospital|42');
      expect(parsed?.serviceId, 'srv_02');
      expect(parsed?.serviceName, 'City Hospital');
      expect(parsed?.ticketNumber, 42);
    });

    test('returns null for non-Delti QR codes', () {
      expect(ScannedTicket.parse('https://example.com'), isNull);
      expect(ScannedTicket.parse('srv_01|Poste|Office|abc'), isNull);
    });
  });
}
