/// Local cache for service branches (SQLite).
abstract class LocalStore {
  /// Replaces the cached branches.
  Future<void> saveServices(List<Map<String, dynamic>> services);

  /// Cached branches, or an empty list if nothing was saved yet.
  Future<List<Map<String, dynamic>>> getServices();

  /// Clears the cache.
  Future<void> clearServices();

  /// Closes the database.
  Future<void> close();
}
