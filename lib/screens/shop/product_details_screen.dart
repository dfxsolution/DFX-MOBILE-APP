import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/api/api_exception.dart';
import '../../models/catalogue_api_models.dart';
import '../../providers/catalogue_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../theme/jros_colors.dart';
import '../../widgets/catalogue_product_card.dart';
import '../../widgets/catalogue_product_image.dart';

// ----------------------------------------------------------------------------
// PRODUCT DETAILS SCREEN — backend-backed
// ----------------------------------------------------------------------------
// Fetches GET /customer/catalogue/products/{id} by ID rather than taking a
// pre-built model, so this screen is the single source of truth for a
// product's real fields. Dropped from the old mock version, since none of it
// has a backend source: the "Metal Value / Making Charges / GST" price
// breakdown (fabricated numbers that didn't even sum to the real price),
// star rating / review count, and the static Specifications/Care/
// Certification text blocks. "You May Also Like" is rebuilt as a real
// same-category product fetch instead of a fixed page of fake cards. The
// wishlist heart is wired to POST/DELETE /customer/wishlist/{product_id}.
class ProductDetailsHeroScreen extends ConsumerStatefulWidget {
  final String productId;

  const ProductDetailsHeroScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailsHeroScreen> createState() =>
      _ProductDetailsHeroScreenState();
}

class _ProductDetailsHeroScreenState
    extends ConsumerState<ProductDetailsHeroScreen> {
  final PageController _imageController = PageController();
  int _currentImageIndex = 0;

  @override
  void dispose() {
    _imageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(productDetailProvider(widget.productId));

    return Scaffold(
      backgroundColor: JROSColors.cream,
      body: detailAsync.when(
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
                  err is ApiException
                      ? err.message
                      : 'Could not load this product.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: JROSColors.inkSoft, fontSize: 13),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () =>
                      ref.invalidate(productDetailProvider(widget.productId)),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (product) => _buildBody(context, product),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        decoration: BoxDecoration(
          color: JROSColors.paper,
          border: const Border(top: BorderSide(color: JROSColors.line)),
          boxShadow: [
            BoxShadow(
                color: JROSColors.ink.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -5))
          ],
        ),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: JROSColors.ink,
                  side: const BorderSide(color: JROSColors.line, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Opening WhatsApp Enquiry...')));
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.chat_bubble_outline_rounded, size: 18),
                    SizedBox(width: 8),
                    Text('Enquire',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: JROSColors.gold,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  shadowColor: JROSColors.gold.withValues(alpha: 0.5),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Redirecting to Store Appointment...')));
                },
                child: const Text('Book Store Visit',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, CustomerProductDetailModel product) {
    final images = product.images;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 400.0,
          pinned: true,
          backgroundColor: JROSColors.paper,
          iconTheme: const IconThemeData(color: JROSColors.ink),
          elevation: 0,
          actions: [
            IconButton(
              tooltip: 'Share',
              icon: const Icon(Icons.share_outlined),
              onPressed: () {
                Share.share(
                  '${product.name} — ${formatCataloguePrice(product.price)}',
                );
              },
            ),
            Consumer(
              builder: (context, ref, _) {
                final isWishlisted =
                    ref.watch(isWishlistedProvider(widget.productId));
                final isToggling = ref.watch(wishlistToggleProvider);
                return IconButton(
                  tooltip: 'Wishlist',
                  icon: Icon(
                    isWishlisted
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: isWishlisted ? JROSColors.danger : JROSColors.ink,
                  ),
                  onPressed: isToggling
                      ? null
                      : () async {
                          try {
                            await ref
                                .read(wishlistToggleProvider.notifier)
                                .toggle(widget.productId, isWishlisted);
                          } on ApiException catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(e.message),
                                    backgroundColor: JROSColors.danger),
                              );
                            }
                          }
                        },
                );
              },
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                images.isEmpty
                    ? Container(
                        color: JROSColors.cream,
                        child: const Center(
                          child: Icon(Icons.diamond_outlined,
                              size: 100, color: JROSColors.gold),
                        ),
                      )
                    : PageView.builder(
                        controller: _imageController,
                        onPageChanged: (index) =>
                            setState(() => _currentImageIndex = index),
                        itemCount: images.length,
                        itemBuilder: (context, index) {
                          return InteractiveViewer(
                            minScale: 1.0,
                            maxScale: 3.0,
                            child: Container(
                              color: JROSColors.cream,
                              child: CatalogueProductImage(
                                storagePath: images[index].storagePath,
                                iconSize: 100,
                              ),
                            ),
                          );
                        },
                      ),
                if (images.length > 1)
                  Positioned(
                    bottom: 24,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        images.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _currentImageIndex == index ? 24 : 8,
                          height: 6,
                          decoration: BoxDecoration(
                            color: _currentImageIndex == index
                                ? JROSColors.gold
                                : JROSColors.line,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Container(
            decoration: const BoxDecoration(
              color: JROSColors.paper,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if ((product.purity ?? '').isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                  color: JROSColors.goldDim,
                                  borderRadius: BorderRadius.circular(8)),
                              child: Text(
                                  '${product.purity} ${product.category ?? ''}'
                                      .trim(),
                                  style: const TextStyle(
                                      color: JROSColors.gold,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(product.name,
                          style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: JROSColors.ink,
                              height: 1.2)),
                      if ((product.sku ?? '').isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text('SKU: ${product.sku}',
                            style: const TextStyle(
                                fontSize: 13, color: Colors.grey)),
                      ],
                    ],
                  ),
                ),
                if (product.weightGrams != null || (product.tags.isNotEmpty))
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Row(
                      children: [
                        if (product.weightGrams != null)
                          _buildHighlightChip(Icons.scale_rounded, 'Weight',
                              '${product.weightGrams!.toStringAsFixed(2)} g'),
                        for (final tag in product.tags) ...[
                          const SizedBox(width: 12),
                          _buildHighlightChip(
                              Icons.label_outline_rounded, 'Tag', tag),
                        ],
                      ],
                    ),
                  ),
                const SizedBox(height: 32),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: JROSColors.ink,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                            color: JROSColors.gold.withValues(alpha: 0.15),
                            blurRadius: 20,
                            offset: const Offset(0, 8))
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Price',
                            style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                fontWeight: FontWeight.bold)),
                        Text(formatCataloguePrice(product.price),
                            style: const TextStyle(
                                color: JROSColors.goldLight,
                                fontSize: 24,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                if ((product.description ?? '').isNotEmpty)
                  _buildExpandableSection(
                    'Description',
                    product.description!,
                    isInitiallyExpanded: true,
                  ),
                const SizedBox(height: 16),
                if ((product.category ?? '').isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text('You May Also Like',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: JROSColors.ink)),
                  ),
                  const SizedBox(height: 16),
                  _RelatedProducts(
                    category: product.category!,
                    excludeId: product.id,
                  ),
                ],
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHighlightChip(IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: JROSColors.cream,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: JROSColors.line),
      ),
      child: Row(
        children: [
          Icon(icon, size: 24, color: JROSColors.gold),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style:
                      const TextStyle(fontSize: 11, color: JROSColors.inkSoft)),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: JROSColors.ink)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildExpandableSection(String title, String content,
      {bool isInitiallyExpanded = false}) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        initiallyExpanded: isInitiallyExpanded,
        tilePadding: const EdgeInsets.symmetric(horizontal: 24),
        title: Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: JROSColors.ink)),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(content,
                  style: const TextStyle(
                      color: JROSColors.inkSoft, fontSize: 13, height: 1.5)),
            ),
          ),
        ],
      ),
    );
  }
}

class _RelatedProducts extends ConsumerWidget {
  final String category;
  final String excludeId;
  const _RelatedProducts({required this.category, required this.excludeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listState = ref.watch(productListProvider(category));

    final related =
        listState.products.where((p) => p.id != excludeId).take(6).toList();

    if (listState.isLoadingInitial) {
      return const SizedBox(
        height: 220,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (related.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.0),
        child: Text('No other products in this category yet.',
            style: TextStyle(color: JROSColors.inkSoft, fontSize: 13)),
      );
    }

    return SizedBox(
      height: 220,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        scrollDirection: Axis.horizontal,
        itemCount: related.length,
        itemBuilder: (context, index) {
          final product = related[index];
          return Container(
            width: 160,
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: JROSColors.paper,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: JROSColors.line),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    transitionDuration: const Duration(milliseconds: 400),
                    pageBuilder: (_, __, ___) =>
                        ProductDetailsHeroScreen(productId: product.id),
                    transitionsBuilder: (_, animation, __, child) {
                      return FadeTransition(opacity: animation, child: child);
                    },
                  ),
                );
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: CatalogueProductImage(
                      storagePath: product.primaryImagePath,
                      iconSize: 32,
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16)),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(product.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 12),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 4),
                          Text(formatCataloguePrice(product.price),
                              style: const TextStyle(
                                  color: JROSColors.gold,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13)),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
