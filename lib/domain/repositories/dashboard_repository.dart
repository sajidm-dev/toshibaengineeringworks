import 'package:tew/domain/entities/dashboard_stats.dart';

abstract class DashboardRepository {
  Future<DashboardStats> getStats();
  Stream<DashboardStats> watchStats();
}
