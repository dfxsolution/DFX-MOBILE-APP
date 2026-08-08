import '../core/api/api_client.dart';
import '../models/branch_api_models.dart';

class BranchRepository {
  final ApiClient _api;
  BranchRepository(this._api);

  Future<List<BranchModel>> getBranches() async {
    final data = await _api.get('/customer/branches');
    final raw = (data['branches'] as List?) ?? const [];
    return raw.whereType<Map<String, dynamic>>().map(BranchModel.fromJson).toList();
  }
}
