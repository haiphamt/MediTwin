import '../entities/dashboard_data.dart';

abstract class HomeRepository {
  Future<DashboardData> getDashboardData({bool isEmpty = false});
}
