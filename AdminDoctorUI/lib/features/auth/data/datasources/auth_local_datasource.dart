/// Auth local datasource
class AuthLocalDatasource {
  String? _token;
  Map<String, dynamic>? _cachedUser;

  Future<void> saveToken(String token) async {
    _token = token;
  }

  Future<String?> getToken() async => _token;
  Future<void> saveUser(Map<String, dynamic> user) async {
    _cachedUser = user;
  }

  Future<Map<String, dynamic>?> getCachedUser() async => _cachedUser;
  Future<void> clearAll() async {
    _token = null;
    _cachedUser = null;
  }
}
