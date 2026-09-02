import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/admin_user_repository.dart';

class UserListState {
  final bool isLoading;
  final bool isProcessing;
  final String? error;
  final UserKpi? kpis;
  final List<AdminUser> users;
  final String currentTab;
  final String searchQuery;
  final int currentPage;
  final int totalCount;

  UserListState({
    this.isLoading = false,
    this.isProcessing = false,
    this.error,
    this.kpis,
    this.users = const [],
    this.currentTab = 'all',
    this.searchQuery = '',
    this.currentPage = 1,
    this.totalCount = 0,
  });

  UserListState copyWith({
    bool? isLoading,
    bool? isProcessing,
    String? error,
    UserKpi? kpis,
    List<AdminUser>? users,
    String? currentTab,
    String? searchQuery,
    int? currentPage,
    int? totalCount,
  }) {
    return UserListState(
      isLoading: isLoading ?? this.isLoading,
      isProcessing: isProcessing ?? this.isProcessing,
      error: error ?? this.error,
      kpis: kpis ?? this.kpis,
      users: users ?? this.users,
      currentTab: currentTab ?? this.currentTab,
      searchQuery: searchQuery ?? this.searchQuery,
      currentPage: currentPage ?? this.currentPage,
      totalCount: totalCount ?? this.totalCount,
    );
  }
}

class UserListNotifier extends StateNotifier<UserListState> {
  final AdminUserRepository _repository;

  UserListNotifier(this._repository) : super(UserListState()) {
    loadData();
  }

  Future<void> loadData() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final kpis = await _repository.getUserKpis();

      int estimatedTotal = kpis.totalUsers;
      if (state.currentTab == 'active') {
        estimatedTotal = kpis.activeUsers;
      }
      if (state.currentTab == 'disabled') {
        estimatedTotal = kpis.totalUsers - kpis.activeUsers;
      }
      if (state.currentTab == 'verified') {
        estimatedTotal = kpis.totalUsers ~/ 5; // mock estimate
      }

      final users = await _repository.getUsers(
        tab: state.currentTab,
        query: state.searchQuery,
        page: state.currentPage,
        limit: 10,
      );

      state = state.copyWith(
        isLoading: false,
        kpis: kpis,
        users: users,
        totalCount: estimatedTotal,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setFilter(String tab) {
    if (state.currentTab == tab) return;
    state = state.copyWith(currentTab: tab, currentPage: 1);
    loadData();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query, currentPage: 1);
    loadData();
  }

  void setPage(int page) {
    if (state.currentPage == page) return;
    state = state.copyWith(currentPage: page);
    loadData();
  }

  Future<bool> toggleUserStatus(String userId, String currentStatus) async {
    state = state.copyWith(isProcessing: true);
    try {
      await _repository.toggleUserStatus(userId, currentStatus);
      await loadData();
      state = state.copyWith(isProcessing: false);
      return true;
    } catch (e) {
      state = state.copyWith(isProcessing: false, error: e.toString());
      return false;
    }
  }

  Future<bool> editUser(
    String userId,
    String name,
    String email,
    String phone,
  ) async {
    state = state.copyWith(isProcessing: true);
    try {
      await _repository.editUser(userId, name, email, phone);
      await loadData();
      state = state.copyWith(isProcessing: false);
      return true;
    } catch (e) {
      state = state.copyWith(isProcessing: false, error: e.toString());
      return false;
    }
  }

  Future<bool> addUser({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String role,
    String? licenseNumber,
    String? specialty,
    String? workplace,
  }) async {
    state = state.copyWith(isProcessing: true);
    try {
      await _repository.addUser(
        fullName: fullName,
        email: email,
        phoneNumber: phoneNumber,
        role: role,
        licenseNumber: licenseNumber,
        specialty: specialty,
        workplace: workplace,
      );
      state = state.copyWith(currentTab: 'all', currentPage: 1);
      await loadData();
      state = state.copyWith(isProcessing: false);
      return true;
    } catch (e) {
      state = state.copyWith(isProcessing: false, error: e.toString());
      return false;
    }
  }
}

final userListProvider = StateNotifierProvider<UserListNotifier, UserListState>(
  (ref) {
    return UserListNotifier(ref.watch(adminUserRepositoryProvider));
  },
);
