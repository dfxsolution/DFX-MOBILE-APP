import '../core/api/api_client.dart';
import '../models/wishlist_api_models.dart';

// ============================================================================
// WISHLIST REPOSITORY
// ============================================================================
class WishlistRepository {
  final ApiClient _api;

  WishlistRepository(this._api);

  Future<List<WishlistItemModel>> getWishlist() async {
    final data = await _api.get('/customer/wishlist');
    final raw = (data['items'] as List?) ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(WishlistItemModel.fromJson)
        .toList();
  }

  Future<void> addToWishlist(String productId) {
    return _api.post('/customer/wishlist/$productId');
  }

  Future<void> removeFromWishlist(String productId) {
    return _api.delete('/customer/wishlist/$productId');
  }
}
