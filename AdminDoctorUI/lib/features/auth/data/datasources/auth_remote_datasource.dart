/// Auth remote datasource - mock data
class AuthRemoteDatasource {
  Future<Map<String, dynamic>> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    return {
      'id': 'doctor_1',
      'email': email,
      'name': 'Bác sĩ Demo',
      'role': 'doctor',
      'verification_status': 'approved',
      'is_active': true,
    };
  }

  Future<Map<String, dynamic>> register(
    String email,
    String password,
    String role,
  ) async {
    await Future.delayed(const Duration(seconds: 1));
    return {
      'id': 'new_1',
      'email': email,
      'name': 'User Mới',
      'role': role,
      'verification_status': 'none',
      'is_active': true,
    };
  }
}
