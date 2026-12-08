import 'package:equatable/equatable.dart';

import '../data/models/service_model.dart';

enum ServiceStatus { initial, loading, loaded, error }

/// Services plus the current search and category filter.
class ServiceState extends Equatable {
  const ServiceState({
    this.status = ServiceStatus.initial,
    this.allServices = const [],
    this.filteredServices = const [],
    this.searchQuery = '',
    this.selectedCategory,
    this.errorMessage,
    this.isFromCache = false,
  });

  final ServiceStatus status;
  final List<ServiceModel> allServices;
  final List<ServiceModel> filteredServices;
  final String searchQuery;

  /// Null means all categories.
  final ServiceCategory? selectedCategory;
  final String? errorMessage;

  /// True when the data came from the local cache.
  final bool isFromCache;

  bool get isLoading => status == ServiceStatus.loading;
  bool get hasError => status == ServiceStatus.error && errorMessage != null;
  bool get hasNoResults =>
      status == ServiceStatus.loaded && filteredServices.isEmpty;

  // Lets copyWith tell "unchanged" from "set to null".
  static const Object _unset = Object();

  ServiceState copyWith({
    ServiceStatus? status,
    List<ServiceModel>? allServices,
    List<ServiceModel>? filteredServices,
    String? searchQuery,
    Object? selectedCategory = _unset,
    Object? errorMessage = _unset,
    bool? isFromCache,
  }) {
    return ServiceState(
      status: status ?? this.status,
      allServices: allServices ?? this.allServices,
      filteredServices: filteredServices ?? this.filteredServices,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: identical(selectedCategory, _unset)
          ? this.selectedCategory
          : selectedCategory as ServiceCategory?,
      errorMessage: identical(errorMessage, _unset)
          ? this.errorMessage
          : errorMessage as String?,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }

  @override
  List<Object?> get props => [
    status,
    allServices,
    filteredServices,
    searchQuery,
    selectedCategory,
    errorMessage,
    isFromCache,
  ];
}
