import '../../domain/entities/dashboard_data.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/home_remote_datasource.dart';
import '../models/dashboard_data_model.dart';

// TODO: chưa test với backend thật
class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDatasource _remote;
  HomeRepositoryImpl(this._remote);

  @override
  Future<DashboardData> getDashboardData({bool isEmpty = false}) async {
    // Code API mẫu:
    // final response = await dio.get(ApiEndpoints.dashboardData);
    // return DashboardDataModel.fromJson(response.data['data']).toEntity();
    final json = await _remote.getDashboardData();
    return DashboardDataModel.fromJson(json).toEntity();
  }
}
