import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/wishlist_api_models.dart';
import '../repositories/wishlist_repository.dart';
import 'auth_provider.dart';

// ============================================================================
// WISHLIST PROVIDERS
// ============================================================================
final wishlistRepositoryProvider = Provider<WishlistRepository>(
  (ref) => WishlistRepository(ref.watch(apiClientProvider)),
);

final wishlistProvider =
    FutureProvider.autoDispose<List<WishlistItemModel>>((ref) {
  return ref.watch(wishlistRepositoryProvider).getWishlist();
});

/// Whether [productId] is currently in the wishlist — derived from the same
/// list fetch so Product Details doesn't need a separate per-item request.
final isWishlistedProvider =
    Provider.autoDispose.family<bool, String>((ref, productId) {
  return ref.watch(wishlistProvider).maybeWhen(
        data: (items) => items.any((i) => i.productId == productId),
        orElse: () => false,
      );
});

class WishlistToggleNotifier extends StateNotifier<bool> {
  final WishlistRepository _repo;
  final Ref _ref;

  WishlistToggleNotifier(this._repo, this._ref) : super(false);

  Future<void> toggle(String productId, bool currentlyWishlisted) async {
    state = true;
    try {
      if (currentlyWishlisted) {
        await _repo.removeFromWishlist(productId);
      } else {
        await _repo.addToWishlist(productId);
      }
      _ref.invalidate(wishlistProvider);
    } finally {
      state = false;
    }
  }
}

final wishlistToggleProvider =
    StateNotifierProvider.autoDispose<WishlistToggleNotifier, bool>((ref) {
  return WishlistToggleNotifier(ref.watch(wishlistRepositoryProvider), ref);
});
