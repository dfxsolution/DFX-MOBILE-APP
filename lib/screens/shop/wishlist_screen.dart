import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../models/wishlist_api_models.dart';
import '../../providers/wishlist_provider.dart';
import '../../theme/jros_colors.dart';
import '../../theme/dfx_responsive.dart';
import '../../widgets/catalogue_product_card.dart';
import '../../widgets/catalogue_product_image.dart';
import 'product_details_screen.dart';

// ============================================================================
// WISHLIST SCREEN — backend-backed
// ============================================================================
// Wired to GET/DELETE /customer/wishlist. The old mock's "Made to Order"
// availability badge, star rating, and "Book Visit" per-card button are
// dropped — WishlistItemResponse has no availability/rating field, and the
// enquire/book-visit flow already exists as a real action on Product
// Details. Share button removed too (no share target exists yet).
class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  void _openProduct(BuildContext context, String productId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailsHeroScreen(productId: productId),
      ),
    );
  }

  Future<void> _removeItem(
      BuildContext context, WidgetRef ref, WishlistItemModel item) async {
    try {
      await ref
          .read(wishlistToggleProvider.notifier)
          .toggle(item.productId, true);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${item.productName} removed from Wishlist'),
            backgroundColor: JROSColors.ink,
          ),
        );
      }
    } on ApiException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: JROSColors.danger),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlistAsync = ref.watch(wishlistProvider);

    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('My Wishlist',
                style: TextStyle(
                    color: JROSColors.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            Text(
              wishlistAsync.maybeWhen(
                data: (items) => '${items.length} Items Saved',
                orElse: () => '',
              ),
              style: const TextStyle(
                  color: JROSColors.inkSoft,
                  fontSize: 12,
                  fontWeight: FontWeight.normal),
            ),
          ],
        ),
        backgroundColor: JROSColors.cream,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: JROSColors.ink),
      ),
      body: wishlistAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline,
                    color: JROSColors.danger, size: 36),
                const SizedBox(height: 12),
                Text(
                  err is ApiException ? err.message : 'Could not load your wishlist.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: JROSColors.inkSoft, fontSize: 13),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => ref.invalidate(wishlistProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (items) =>
            items.isEmpty ? _buildEmptyState(context) : _buildGrid(context, ref, items),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: JROSColors.paper,
                shape: BoxShape.circle,
                border: Border.all(color: JROSColors.line),
              ),
              child: const Icon(Icons.favorite_border_rounded,
                  size: 64, color: JROSColors.inkSoft),
            ),
            const SizedBox(height: 24),
            const Text(
              'Your Wishlist is Empty',
              style: TextStyle(
                  color: JROSColors.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Save your favorite jewellery pieces here to review them later or book a store visit to try them on.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: JROSColors.inkSoft, fontSize: 14, height: 1.4),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: JROSColors.gold,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text('Explore Catalogue',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid(
      BuildContext context, WidgetRef ref, List<WishlistItemModel> items) {
    return GridView.builder(
      padding: EdgeInsets.symmetric(
          horizontal: DFXResponsive.horizontalPadding(context), vertical: 20.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.62,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) =>
          _buildCard(context, ref, items[index]),
    );
  }

  Widget _buildCard(BuildContext context, WidgetRef ref, WishlistItemModel item) {
    return Container(
      decoration: BoxDecoration(
        color: JROSColors.paper,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: JROSColors.line),
        boxShadow: [
          BoxShadow(
            color: JROSColors.ink.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CatalogueProductImage(
                    storagePath: item.productImagePath,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Material(
                    color: JROSColors.paper.withValues(alpha: 0.9),
                    shape: const CircleBorder(
                        side: BorderSide(color: JROSColors.line)),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => _removeItem(context, ref, item),
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(Icons.close_rounded,
                            size: 16, color: JROSColors.inkSoft),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    item.productName,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: JROSColors.ink),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formatCataloguePrice(item.productPrice),
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: JROSColors.ink),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 32,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: JROSColors.ink,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                            padding: EdgeInsets.zero,
                          ),
                          onPressed: () => _openProduct(context, item.productId),
                          child: const Text('View Details',
                              style: TextStyle(
                                  fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
