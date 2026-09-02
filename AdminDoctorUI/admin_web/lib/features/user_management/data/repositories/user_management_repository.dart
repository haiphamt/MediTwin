import '../models/admin_user_model.dart';

class UserManagementRepository {
  Future<List<AdminUserModel>> getUsers() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      AdminUserModel(
        id: 'u1',
        name: 'Nguyễn Văn Bệnh Nhân',
        email: 'bn1@gmail.com',
        role: 'patient',
        isActive: true,
      ),
      AdminUserModel(
        id: 'u2',
        name: 'Trần Thị Bác Sĩ',
        email: 'bs1@gmail.com',
        role: 'doctor',
        isActive: true,
      ),
      AdminUserModel(
        id: 'u3',
        name: 'Lê Văn Khóa',
        email: 'khoa@gmail.com',
        role: 'patient',
        isActive: false,
      ),
    ];
  }

  Future<void> updateUserStatus(String id, bool isActive) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }
}
