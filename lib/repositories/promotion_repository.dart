import '../core/api/api_client.dart';
import '../models/promotion_banner_model.dart';

// Single source for the customer Home-screen promotion banner.
class PromotionRepository {
  final ApiClient _api;
  PromotionRepository(this._api);

  /// Null when the tenant has no active banner — never fabricated.
  Future<PromotionBannerModel?> getHomeBanner() async {
    final data = await _api.get('/customer/home-banner');
    final banner = data['banner'];
    if (banner is! Map<String, dynamic>) return null;
    return PromotionBannerModel.fromJson(banner);
  }
}
