import '../core/api/api_client.dart';
import '../models/gold_rate_api_model.dart';

// Single source for the live 24K gold rate — every screen that needs it
// (calculators, live rates) reads through goldRateProvider, not this
// directly, so there is exactly one fetch path.
class GoldRateRepository {
  final ApiClient _api;
  GoldRateRepository(this._api);

  /// Null if the tenant hasn't set today's rate yet.
  Future<GoldRateModel?> getRate() async {
    final data = await _api.get('/customer/gold-rate');
    final rate = data['rate'];
    if (rate is! Map<String, dynamic>) return null;
    return GoldRateModel.fromJson(rate);
  }
}
