import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/admin_dashboard_repository.dart';
import '../data/models/admin_dashboard_model.dart';

final adminDashboardRepoProvider = Provider(
  (ref) => AdminDashboardRepository(),
);

class AdminDashboardState {
  final bool isLoading;
  final AdminDashboardSummaryModel? summary;
  final String? error;

  AdminDashboardState({this.isLoading = true, this.summary, this.error});
}

final adminDashboardControllerProvider =
    NotifierProvider<AdminDashboardController, AdminDashboardState>(
      AdminDashboardController.new,
    );

class AdminDashboardController extends Notifier<AdminDashboardState> {
  late final AdminDashboardRepository _repo;

  @override
  AdminDashboardState build() {
    _repo = ref.read(adminDashboardRepoProvider);
    _loadSummary();
    return AdminDashboardState();
  }

  Future<void> _loadSummary() async {
    try {
      final data = await _repo.getSummary();
      state = AdminDashboardState(isLoading: false, summary: data);
    } catch (e) {
      state = AdminDashboardState(isLoading: false, error: e.toString());
    }
  }
}
