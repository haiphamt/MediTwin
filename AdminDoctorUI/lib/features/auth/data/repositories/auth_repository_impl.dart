import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

// TODO: chưa test với backend thật
class AuthRepositoryImpl implements AuthRepository {
  // TODO: Inject Dio/Http client here when backend is ready
  AuthRepositoryImpl();

  @override
  Future<AuthUser> login(String email, String password) async {
    // throw UnimplementedError('API thật chưa sẵn sàng');
    // Code API mẫu:
    // final response = await dio.post(ApiEndpoints.login, data: {'email': email, 'password': password});
    // return UserModel.fromJson(response.data['data']).toEntity();
    throw UnimplementedError();
  }

  @override
  Future<AuthUser> register(
    String fullName,
    String email,
    String phoneNumber,
    String password,
    String role,
  ) async {
    // throw UnimplementedError('API thật chưa sẵn sàng');
    // Code API mẫu:
    // final response = await dio.post(ApiEndpoints.register, data: {
    //   'FullName': fullName,
    //   'Email': email,
    //   'PhoneNumber': phoneNumber,
    //   'Password': password,
    //   'Role': role,
    // });
    // return UserModel.fromJson(response.data['data']).toEntity();
    throw UnimplementedError();
  }

  @override
  Future<void> logout() async {
    // final response = await dio.post(ApiEndpoints.logout);
  }
}
