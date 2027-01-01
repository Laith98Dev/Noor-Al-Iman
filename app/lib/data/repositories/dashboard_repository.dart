import '../../core/network/api_client.dart';
import '../models/dashboard.dart';

class DashboardRepository {
  DashboardRepository(this._api);

  final ApiClient _api;

  Future<AdminDashboard> admin() async {
    final data = await _api.get('/dashboard') as Map<String, dynamic>;
    return AdminDashboard.fromJson(data);
  }

  Future<TeacherDashboard> teacher() async {
    final data = await _api.get('/dashboard') as Map<String, dynamic>;
    return TeacherDashboard.fromJson(data);
  }

  Future<SupervisorDashboard> supervisor() async {
    final data = await _api.get('/dashboard') as Map<String, dynamic>;
    return SupervisorDashboard.fromJson(data);
  }
}
