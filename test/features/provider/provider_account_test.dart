import 'package:delti_app/features/auth/data/models/user_model.dart';
import 'package:delti_app/features/client/data/models/service_model.dart';
import 'package:delti_app/features/provider/data/models/provider_account.dart';
import 'package:delti_app/features/provider/data/models/provider_visitor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = ServiceModel(
    id: 'svc_1',
    name: 'Branch',
    organization: 'Org',
    category: ServiceCategory.algeriePoste,
    openCounters: 2,
  );

  const user = UserModel(
    id: 'usr_1',
    fullName: 'Manager',
    email: 'manager@delti.dz',
    role: UserRole.provider,
    serviceId: 'svc_1',
    service: service,
  );

  ProviderVisitor visitor({
    required String id,
    required int ticket,
    required ProviderVisitorStatus status,
    DateTime? actionAt,
  }) {
    return ProviderVisitor(
      id: id,
      serviceId: 'svc_1',
      ticketNumber: ticket,
      name: id,
      type: 'Walk-in',
      status: status,
      createdAt: DateTime(2026, 1, 1),
      actionAt: actionAt,
    );
  }

  test('waiting visitors are ordered by ticket and next is the oldest', () {
    final account = ProviderAccount(
      user: user,
      service: service,
      visitors: [
        visitor(id: 'c', ticket: 30, status: ProviderVisitorStatus.waiting),
        visitor(id: 'a', ticket: 10, status: ProviderVisitorStatus.waiting),
        visitor(id: 'b', ticket: 20, status: ProviderVisitorStatus.waiting),
      ],
    );

    expect(account.waitingVisitors.map((v) => v.ticketNumber).toList(), [
      10,
      20,
      30,
    ]);
    expect(account.nextWaiting?.id, 'a');
    expect(account.waitingCount, 3);
  });

  test('served/skipped counters only include visitors handled today', () {
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));

    final account = ProviderAccount(
      user: user,
      service: service,
      visitors: [
        visitor(
          id: 'served-today',
          ticket: 1,
          status: ProviderVisitorStatus.served,
          actionAt: today,
        ),
        visitor(
          id: 'skipped-today',
          ticket: 2,
          status: ProviderVisitorStatus.skipped,
          actionAt: today,
        ),
        visitor(
          id: 'served-yesterday',
          ticket: 3,
          status: ProviderVisitorStatus.served,
          actionAt: yesterday,
        ),
      ],
    );

    expect(account.servedToday, 1);
    expect(account.skippedToday, 1);
  });

  test('estimated wait is six minutes per waiting visitor over counters', () {
    final empty = ProviderAccount(
      user: user,
      service: service,
      visitors: const [],
    );
    expect(empty.estimatedWaitMinutes, 0);

    final twoWaiting = ProviderAccount(
      user: user,
      service: service,
      visitors: [
        visitor(id: 'a', ticket: 1, status: ProviderVisitorStatus.waiting),
        visitor(id: 'b', ticket: 2, status: ProviderVisitorStatus.waiting),
      ],
    );
    // (2 waiting * 6) / 2 counters = 6 minutes.
    expect(twoWaiting.estimatedWaitMinutes, 6);

    final singleCounter = ProviderAccount(
      user: user,
      service: service.copyWith(openCounters: 1),
      visitors: [
        visitor(id: 'a', ticket: 1, status: ProviderVisitorStatus.waiting),
        visitor(id: 'b', ticket: 2, status: ProviderVisitorStatus.waiting),
      ],
    );
    expect(singleCounter.estimatedWaitMinutes, 12);
  });

  test('service map exposes the derived queue statistics', () {
    final today = DateTime.now();
    final account = ProviderAccount(
      user: user,
      service: service,
      visitors: [
        visitor(
          id: 'served',
          ticket: 1,
          status: ProviderVisitorStatus.served,
          actionAt: today,
        ),
        visitor(
          id: 'waiting',
          ticket: 2,
          status: ProviderVisitorStatus.waiting,
        ),
      ],
    );

    expect(account.serviceMap['completedToday'], 1);
    expect(account.serviceMap['skippedToday'], 0);
    expect(account.serviceMap['waitingCount'], 1);
    expect(account.serviceMap['estWaitMinutes'], 3);
    expect(account.providerMap['fullName'], 'Manager');
  });
}
