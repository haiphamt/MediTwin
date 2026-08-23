import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/admin_dashboard_repository.dart';

class DashboardState {
  final bool isLoading;
  final String? error;
  final KpiData? kpiData;
  final List<NewDoctorRegistration> recentDoctors;
  final List<DailyRegistrationCount> dailyRegistrations;

  DashboardState({
    this.isLoading = false,
    this.error,
    this.kpiData,
    this.recentDoctors = const [],
    this.dailyRegistrations = const [],
  });

  DashboardState copyWith({
    bool? isLoading,
    String? error,
    KpiData? kpiData,
    List<NewDoctorRegistration>? recentDoctors,
    List<DailyRegistrationCount>? dailyRegistrations,
  }) {
    return DashboardState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      kpiData: kpiData ?? this.kpiData,
      recentDoctors: recentDoctors ?? this.recentDoctors,
      dailyRegistrations: dailyRegistrations ?? this.dailyRegistrations,
    );
  }
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  final AdminDashboardRepository _repository;

  DashboardNotifier(this._repository) : super(DashboardState()) {
    loadData();
  }

  Future<void> loadData() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final results = await Future.wait([
        _repository.getKpiData(),
        _repository.getRecentDoctorRegistrations(),
        _repository.getDailyRegistrations(7),
      ]);

      state = state.copyWith(
        isLoading: false,
        kpiData: results[0] as KpiData,
        recentDoctors: results[1] as List<NewDoctorRegistration>,
        dailyRegistrations: results[2] as List<DailyRegistrationCount>,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }
}

final dashboardProvider = StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  final repository = ref.watch(adminDashboardRepositoryProvider);
  return DashboardNotifier(repository);
});
