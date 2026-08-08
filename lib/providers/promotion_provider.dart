import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/promotion_banner_model.dart';
import '../repositories/promotion_repository.dart';
import 'auth_provider.dart';

final promotionRepositoryProvider = Provider<PromotionRepository>(
  (ref) => PromotionRepository(ref.watch(apiClientProvider)),
);

/// The customer Home screen's promotion banner — null hides the card
/// entirely (see CustomerHomeScreen), never a fabricated fallback.
final homeBannerProvider = FutureProvider.autoDispose<PromotionBannerModel?>((ref) {
  return ref.watch(promotionRepositoryProvider).getHomeBanner();
});
