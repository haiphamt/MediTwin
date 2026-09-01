import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';

class AuthRepositoryMockImpl implements AuthRepository {
  @override
  Future<AuthUser> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 2)); // Mock delay

    if (email == 'error@meditwin.com') {
      throw Exception('Lỗi mạng giả lập, vui lòng thử lại.');
    }

    if (password != '12345') {
      throw Exception('Sai email hoặc mật khẩu.');
    }

    // Mock user based on email to test different states
    String status = 'approved';
    if (email == 'pending@meditwin.com') {
      status = 'pending';
    } else if (email == 'rejected@meditwin.com') {
      status = 'rejected';
    } else if (email == 'admin@meditwin.com') {
      return UserModel.fromJson({
        'UserID': 'admin_1',
        'FullName': 'Nguyễn Quang Anh',
        'Email': email,
        'Role': 'admin',
        'Status': 'approved',
      }).toEntity();
    }

    return UserModel.fromJson({
      'UserID': 'doctor_1',
      'FullName': 'Phạm Hữu Bình',
      'Email': email,
      'Role': 'doctor',
      'Status': status,
    }).toEntity();
  }

  @override
  Future<AuthUser> register(
    String fullName,
    String email,
    String phoneNumber,
    String password,
    String role,
  ) async {
    await Future.delayed(const Duration(seconds: 2)); // Mock delay

    if (email == 'exist@meditwin.com') {
      throw Exception('Email này đã tồn tại trong hệ thống.');
    }

    if (email == 'error@meditwin.com') {
      throw Exception('Lỗi máy chủ, vui lòng thử lại sau.');
    }

    return UserModel.fromJson({
      'UserID': 'new_doctor_${DateTime.now().millisecondsSinceEpoch}',
      'FullName': fullName,
      'Email': email,
      'PhoneNumber': phoneNumber,
      'Role': role,
      'Status': 'pending', // Default for new doctors
    }).toEntity();
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 500));
  }
}
