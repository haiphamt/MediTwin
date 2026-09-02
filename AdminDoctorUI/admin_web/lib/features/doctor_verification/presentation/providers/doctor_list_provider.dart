import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/admin_doctor_repository.dart';

class DoctorListState {
  final bool isLoading;
  final bool isProcessing; // For approve/reject actions
  final String? error;
  final DoctorKpi? kpis;
  final List<AdminDoctor> doctors;
  final String currentStatusTab;
  final String searchQuery;
  final int currentPage;
  final int totalCount; // Estimated for pagination

  DoctorListState({
    this.isLoading = false,
    this.isProcessing = false,
    this.error,
    this.kpis,
    this.doctors = const [],
    this.currentStatusTab = 'all',
    this.searchQuery = '',
    this.currentPage = 1,
    this.totalCount = 0,
  });

  DoctorListState copyWith({
    bool? isLoading,
    bool? isProcessing,
    String? error,
    DoctorKpi? kpis,
    List<AdminDoctor>? doctors,
    String? currentStatusTab,
    String? searchQuery,
    int? currentPage,
    int? totalCount,
  }) {
    return DoctorListState(
      isLoading: isLoading ?? this.isLoading,
      isProcessing: isProcessing ?? this.isProcessing,
      error: error ?? this.error,
      kpis: kpis ?? this.kpis,
      doctors: doctors ?? this.doctors,
      currentStatusTab: currentStatusTab ?? this.currentStatusTab,
      searchQuery: searchQuery ?? this.searchQuery,
      currentPage: currentPage ?? this.currentPage,
      totalCount: totalCount ?? this.totalCount,
    );
  }
}

class DoctorListNotifier extends StateNotifier<DoctorListState> {
  final AdminDoctorRepository _repository;

  DoctorListNotifier(this._repository) : super(DoctorListState()) {
    loadData();
  }

  Future<void> loadData() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final kpis = await _repository.getDoctorKpis();

      // Calculate total count based on active tab for pagination
      int estimatedTotal = kpis.totalDoctors;
      if (state.currentStatusTab == 'pending') {
        estimatedTotal = kpis.pendingDoctors;
      }
      if (state.currentStatusTab == 'verified') {
        estimatedTotal = kpis.verifiedDoctors;
      }
      if (state.currentStatusTab == 'rejected') {
        estimatedTotal =
            kpis.totalDoctors - kpis.pendingDoctors - kpis.verifiedDoctors;
      }

      final doctors = await _repository.getDoctors(
        status: state.currentStatusTab,
        query: state.searchQuery,
        page: state.currentPage,
        limit: 10,
      );

      state = state.copyWith(
        isLoading: false,
        kpis: kpis,
        doctors: doctors,
        totalCount: estimatedTotal,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setFilter(String status) {
    if (state.currentStatusTab == status) return;
    state = state.copyWith(currentStatusTab: status, currentPage: 1);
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

  Future<bool> approveDoctor(String verificationId) async {
    state = state.copyWith(isProcessing: true);
    try {
      await _repository.approveDoctor(verificationId);
      await loadData();
      state = state.copyWith(isProcessing: false);
      return true;
    } catch (e) {
      state = state.copyWith(isProcessing: false, error: e.toString());
      return false;
    }
  }

  Future<bool> rejectDoctor(String verificationId, String reason) async {
    state = state.copyWith(isProcessing: true);
    try {
      await _repository.rejectDoctor(verificationId, reason);
      await loadData();
      state = state.copyWith(isProcessing: false);
      return true;
    } catch (e) {
      state = state.copyWith(isProcessing: false, error: e.toString());
      return false;
    }
  }

  Future<bool> addVerifiedDoctor(
    String name,
    String email,
    String phone,
    String cchn,
    String specialty,
    String workplace,
  ) async {
    state = state.copyWith(isProcessing: true);
    try {
      await _repository.addVerifiedDoctor(
        fullName: name,
        email: email,
        phoneNumber: phone,
        licenseNumber: cchn,
        specialty: specialty,
        workplace: workplace,
      );
      // Reset filter to 'all' or 'verified' and reload
      state = state.copyWith(currentStatusTab: 'verified', currentPage: 1);
      await loadData();
      state = state.copyWith(isProcessing: false);
      return true;
    } catch (e) {
      state = state.copyWith(isProcessing: false, error: e.toString());
      return false;
    }
  }
}

final doctorListProvider =
    StateNotifierProvider<DoctorListNotifier, DoctorListState>((ref) {
      return DoctorListNotifier(ref.watch(adminDoctorRepositoryProvider));
    });
