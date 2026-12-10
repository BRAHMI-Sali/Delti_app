import 'package:bloc_test/bloc_test.dart';
import 'package:delti_app/features/client/data/models/service_model.dart';
import 'package:delti_app/features/client/data/repositories/service_repository.dart';
import 'package:delti_app/features/client/logic/service_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

const _postOffice = ServiceModel(
  id: 'srv_01',
  name: 'Main Post Office',
  organization: 'Algérie Poste',
  category: ServiceCategory.algeriePoste,
);
const _hospital = ServiceModel(
  id: 'srv_02',
  name: 'City Hospital',
  organization: 'Health',
  category: ServiceCategory.health,
);
const _bank = ServiceModel(
  id: 'srv_04',
  name: 'National Bank',
  organization: 'Bank',
  category: ServiceCategory.bank,
);
const _all = [_postOffice, _hospital, _bank];

ServiceRepository _repo() => ServiceRepository(fetcher: () async => _all);

void main() {
  group('ServiceCubit (Task 2.2)', () {
    blocTest<ServiceCubit, ServiceState>(
      'loadServices emits loading then loaded with every service',
      build: () => ServiceCubit(_repo()),
      act: (cubit) => cubit.loadServices(),
      expect: () => [
        const ServiceState(status: ServiceStatus.loading),
        const ServiceState(
          status: ServiceStatus.loaded,
          allServices: _all,
          filteredServices: _all,
        ),
      ],
    );

    blocTest<ServiceCubit, ServiceState>(
      'live search filters by name / organization',
      build: () => ServiceCubit(_repo()),
      act: (cubit) async {
        await cubit.loadServices();
        cubit.onSearchChanged('hospital');
      },
      expect: () => [
        const ServiceState(status: ServiceStatus.loading),
        const ServiceState(
          status: ServiceStatus.loaded,
          allServices: _all,
          filteredServices: _all,
        ),
        const ServiceState(
          status: ServiceStatus.loaded,
          allServices: _all,
          filteredServices: [_hospital],
          searchQuery: 'hospital',
        ),
      ],
    );

    blocTest<ServiceCubit, ServiceState>(
      'search is case- and accent-insensitive ("algerie" finds "Algérie")',
      build: () => ServiceCubit(_repo()),
      act: (cubit) async {
        await cubit.loadServices();
        cubit.onSearchChanged('ALGERIE');
      },
      wait: const Duration(milliseconds: 50),
      verify: (cubit) {
        expect(cubit.state.filteredServices, [_postOffice]);
      },
    );

    blocTest<ServiceCubit, ServiceState>(
      'category filter keeps only that category; tapping it again clears',
      build: () => ServiceCubit(_repo()),
      act: (cubit) async {
        await cubit.loadServices();
        cubit.selectCategory(ServiceCategory.bank);
        cubit.selectCategory(ServiceCategory.bank);
      },
      wait: const Duration(milliseconds: 50),
      verify: (cubit) {
        expect(cubit.state.selectedCategory, isNull);
        expect(cubit.state.filteredServices, _all);
      },
    );

    blocTest<ServiceCubit, ServiceState>(
      'search + category combine (both must match)',
      build: () => ServiceCubit(_repo()),
      act: (cubit) async {
        await cubit.loadServices();
        cubit.onSearchChanged('main');
        cubit.selectCategory(ServiceCategory.health);
      },
      wait: const Duration(milliseconds: 50),
      verify: (cubit) {
        expect(cubit.state.filteredServices, isEmpty);
      },
    );

    blocTest<ServiceCubit, ServiceState>(
      'repository failure emits an error state',
      build: () => ServiceCubit(
        ServiceRepository(fetcher: () async => throw Exception('offline')),
      ),
      act: (cubit) => cubit.loadServices(),
      expect: () => [
        const ServiceState(status: ServiceStatus.loading),
        const ServiceState(
          status: ServiceStatus.error,
          errorMessage: 'Could not load services. Please try again.',
        ),
      ],
    );
  });
}
