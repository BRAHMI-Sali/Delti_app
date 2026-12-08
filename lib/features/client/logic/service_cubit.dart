import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/service_model.dart';
import '../data/repositories/service_repository.dart';
import 'service_state.dart';

export 'service_state.dart';

/// Loads services and handles search + category filtering.
class ServiceCubit extends Cubit<ServiceState> {
  ServiceCubit(this._repository) : super(const ServiceState());

  final ServiceRepository _repository;

  /// Loads the list and reapplies the current filters.
  Future<void> loadServices() async {
    emit(state.copyWith(status: ServiceStatus.loading, errorMessage: null));
    try {
      final result = await _repository.getServicesWithSource();
      emit(
        state.copyWith(
          status: ServiceStatus.loaded,
          allServices: result.services,
          filteredServices: _applyFilters(
            result.services,
            state.searchQuery,
            state.selectedCategory,
          ),
          errorMessage: null,
          isFromCache: result.fromCache,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ServiceStatus.error,
          errorMessage: 'Could not load services. Please try again.',
        ),
      );
    }
  }

  /// Updates the results on every keystroke.
  void onSearchChanged(String query) {
    emit(
      state.copyWith(
        searchQuery: query,
        filteredServices: _applyFilters(
          state.allServices,
          query,
          state.selectedCategory,
        ),
      ),
    );
  }

  /// Picking the same category again clears the filter.
  void selectCategory(ServiceCategory? category) {
    final next = (category == null || category == state.selectedCategory)
        ? null
        : category;
    emit(
      state.copyWith(
        selectedCategory: next,
        filteredServices: _applyFilters(
          state.allServices,
          state.searchQuery,
          next,
        ),
      ),
    );
  }

  void clearFilters() {
    emit(
      state.copyWith(
        searchQuery: '',
        selectedCategory: null,
        filteredServices: state.allServices,
      ),
    );
  }

  static List<ServiceModel> _applyFilters(
    List<ServiceModel> services,
    String query,
    ServiceCategory? category,
  ) {
    final q = _normalize(query);
    return services.where((service) {
      final matchesCategory = category == null || service.category == category;

      final matchesQuery =
          q.isEmpty ||
          _normalize(service.name).contains(q) ||
          _normalize(service.organization).contains(q) ||
          _normalize(service.category.label).contains(q) ||
          _normalize(service.category.id).contains(q);

      return matchesCategory && matchesQuery;
    }).toList();
  }

  /// Lowercases and folds accents so "algerie" matches "Algérie".
  static String _normalize(String value) {
    return value
        .toLowerCase()
        .trim()
        .replaceAll('é', 'e')
        .replaceAll('è', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('à', 'a')
        .replaceAll('ç', 'c')
        .replaceAll('î', 'i')
        .replaceAll('ô', 'o')
        .replaceAll('û', 'u')
        .replaceAll('’', "'");
  }
}
