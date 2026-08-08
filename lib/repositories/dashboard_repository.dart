import '../core/api/api_client.dart';
import '../models/dashboard_model.dart';

// ============================================================================
// DASHBOARD REPOSITORY
// ============================================================================
class DashboardRepository {
  final ApiClient _api;

  DashboardRepository(this._api);

  Future<DashboardData> getDashboard() async {
    final data = await _api.get('/customer/dashboard');
    return DashboardData.fromJson(data);
  }
}
