import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/user_management_repository.dart';
import '../data/models/admin_user_model.dart';

final userManagementRepoProvider = Provider(
  (ref) => UserManagementRepository(),
);

class UserManagementState {
  final bool isLoading;
  final List<AdminUserModel> allUsers;
  final List<AdminUserModel> filteredUsers;
  final String? error;
  final String roleFilter;
  final String searchQuery;

  UserManagementState({
    this.isLoading = true,
    this.allUsers = const [],
    this.filteredUsers = const [],
    this.error,
    this.roleFilter = 'all',
    this.searchQuery = '',
  });

  UserManagementState copyWith({
    bool? isLoading,
    List<AdminUserModel>? allUsers,
    List<AdminUserModel>? filteredUsers,
    String? error,
    String? roleFilter,
    String? searchQuery,
  }) {
    return UserManagementState(
      isLoading: isLoading ?? this.isLoading,
      allUsers: allUsers ?? this.allUsers,
      filteredUsers: filteredUsers ?? this.filteredUsers,
      error: error ?? this.error,
      roleFilter: roleFilter ?? this.roleFilter,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

final userManagementControllerProvider =
    NotifierProvider<UserManagementController, UserManagementState>(
      UserManagementController.new,
    );

class UserManagementController extends Notifier<UserManagementState> {
  late final UserManagementRepository _repo;

  @override
  UserManagementState build() {
    _repo = ref.read(userManagementRepoProvider);
    _loadUsers();
    return UserManagementState();
  }

  Future<void> _loadUsers() async {
    try {
      final users = await _repo.getUsers();
      state = state.copyWith(
        isLoading: false,
        allUsers: users,
        filteredUsers: users,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setFilter(String role, String query) {
    final filtered = state.allUsers.where((u) {
      final matchRole = role == 'all' || u.role == role;
      final matchQuery =
          query.isEmpty ||
          u.name.toLowerCase().contains(query.toLowerCase()) ||
          u.email.toLowerCase().contains(query.toLowerCase());
      return matchRole && matchQuery;
    }).toList();
    state = state.copyWith(
      roleFilter: role,
      searchQuery: query,
      filteredUsers: filtered,
    );
  }

  Future<void> toggleUserStatus(String id, bool currentStatus) async {
    try {
      await _repo.updateUserStatus(id, !currentStatus);
      final updatedAll = state.allUsers
          .map(
            (u) => u.id == id
                ? AdminUserModel(
                    id: u.id,
                    name: u.name,
                    email: u.email,
                    role: u.role,
                    isActive: !currentStatus,
                  )
                : u,
          )
          .toList();
      state = state.copyWith(allUsers: updatedAll);
      setFilter(state.roleFilter, state.searchQuery);
    } catch (e) {
      // Ignore or log error
    }
  }
}
