import '../../../../core/database/local_store.dart';
import '../../../../core/network/api_gateway.dart';
import '../models/service_model.dart';

/// Services plus whether they came from cache.
class ServicesResult {
  const ServicesResult(this.services, {required this.fromCache});

  final List<ServiceModel> services;
  final bool fromCache;
}

/// Loads services from the API, then cache, then seed data.
class ServiceRepository {
  ServiceRepository({this.apiGateway, this.localStore, this.fetcher});

  final ApiGateway? apiGateway;
  final LocalStore? localStore;

  /// Test override for the whole loading chain.
  final Future<List<ServiceModel>> Function()? fetcher;

  Future<List<ServiceModel>> getServices() async {
    return (await getServicesWithSource()).services;
  }

  Future<ServicesResult> getServicesWithSource() async {
    if (fetcher != null) {
      return ServicesResult(await fetcher!(), fromCache: false);
    }

    try {
      final rows = await apiGateway!.fetchServices();
      final mappedRows = rows
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      final services = mappedRows.map(ServiceModel.fromMap).toList();

      // Cache failures shouldn't lose fresh data.
      try {
        await localStore?.saveServices(mappedRows);
      } catch (_) {
        // Ignored on purpose.
      }
      return ServicesResult(services, fromCache: false);
    } catch (_) {
      // Offline: use the cached list.
      final cachedRows = await localStore?.getServices() ?? const [];
      if (cachedRows.isNotEmpty) {
        final services = cachedRows
            .map((e) => ServiceModel.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList();
        return ServicesResult(services, fromCache: true);
      }
      // First run offline: keep the app usable.
      return const ServicesResult(_seedServices, fromCache: true);
    }
  }

  /// Fallback branches for a first offline run.
  static const List<ServiceModel> _seedServices = [
    ServiceModel(
      id: 'srv_01',
      name: 'Main Post Office',
      organization: 'Algérie Poste',
      category: ServiceCategory.algeriePoste,
      address: 'Didouche Mourad, Algiers',
      closesAt: '17:00',
      nowServing: 141,
      waitingCount: 6,
      estWaitMinutes: 12,
      phone: '+213 23 63 12 45',
      openCounters: 3,
      hourlyTraffic: [0.3, 0.55, 0.8, 0.95, 0.7, 0.45, 0.25],
      quietestHour: '14:00',
    ),
    ServiceModel(
      id: 'srv_02',
      name: 'City Hospital',
      organization: 'Health',
      category: ServiceCategory.health,
      address: 'Mustapha Pacha, Algiers',
      closesAt: '20:00',
      nowServing: 38,
      waitingCount: 9,
      estWaitMinutes: 18,
      phone: '+213 23 45 67 89',
      openCounters: 2,
    ),
    ServiceModel(
      id: 'srv_03',
      name: 'Central Library',
      organization: 'Bureau',
      category: ServiceCategory.bureau,
      address: 'Ben M’hidi, Algiers',
      closesAt: '18:00',
      nowServing: 12,
      waitingCount: 3,
      estWaitMinutes: 6,
      phone: '+213 23 71 20 30',
      openCounters: 1,
    ),
    ServiceModel(
      id: 'srv_04',
      name: 'National Bank',
      organization: 'Bank',
      category: ServiceCategory.bank,
      address: 'Khalifa Boukhalfa, Algiers',
      closesAt: '16:30',
      nowServing: 87,
      waitingCount: 11,
      estWaitMinutes: 22,
      phone: '+213 23 54 98 76',
      openCounters: 4,
    ),
    ServiceModel(
      id: 'srv_05',
      name: 'Bab Ezzouar Post Office',
      organization: 'Algérie Poste',
      category: ServiceCategory.algeriePoste,
      address: 'Bab Ezzouar, Algiers',
      closesAt: '17:00',
      nowServing: 64,
      waitingCount: 4,
      estWaitMinutes: 8,
      phone: '+213 23 24 11 22',
      openCounters: 2,
    ),
  ];
}