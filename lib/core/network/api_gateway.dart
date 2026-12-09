/// Backend API contract. Repositories use this instead of Dio directly.
abstract class ApiGateway {
  /// GET /services. Returns raw maps and throws if the request fails.
  Future<List<Map<String, dynamic>>> fetchServices();
}
