import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/dashboard_data.dart';
import '../../domain/repositories/home_repository.dart';
import '../../data/repositories/home_repository_impl.dart';
import '../../data/repositories/home_repository_mock_impl.dart';
import '../../data/datasources/home_remote_datasource.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

final homeRepoProvider = Provider<HomeRepository>((ref) {
  if (AppConstants.useMockData) {
    return HomeRepositoryMockImpl();
  }
  return HomeRepositoryImpl(HomeRemoteDatasource());
});

class HomeState {
  final bool isLoading;
  final DashboardData? data;
  final String? error;

  const HomeState({this.isLoading = false, this.data, this.error});

  HomeState copyWith({bool? isLoading, DashboardData? data, String? error}) =>
      HomeState(
        isLoading: isLoading ?? this.isLoading,
        data: data ?? this.data,
        error: error, // overwrite error completely or pass null to clear
      );
}

class HomeNotifier extends Notifier<HomeState> {
  @override
  HomeState build() {
    Future.microtask(() => loadData());
    return const HomeState(isLoading: true);
  }

  Future<void> loadData({bool emptyMock = false}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = ref.read(authProvider).user;
      final isNewDoctor = user?.userID.startsWith('new_doctor') ?? false;

      final data = await ref
          .read(homeRepoProvider)
          .getDashboardData(isEmpty: emptyMock || isNewDoctor);
      state = HomeState(data: data);
    } catch (e) {
      state = HomeState(error: e.toString().replaceAll('Exception: ', ''));
    }
  }
}

final homeProvider = NotifierProvider<HomeNotifier, HomeState>(
  HomeNotifier.new,
);
