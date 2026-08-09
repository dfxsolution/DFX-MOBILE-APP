import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../providers/catalogue_provider.dart';
import '../../theme/dfx_responsive.dart';
import '../../theme/jros_colors.dart';
import '../../widgets/catalogue_product_card.dart';
import 'collection_details_screen.dart';
import 'product_details_screen.dart';
import 'search_screen.dart';
import 'wishlist_screen.dart';

// ============================================================================
// CATALOGUE SCREEN — backend-backed
// ============================================================================
// The banner carousel stays as pure marketing decoration (no data claim
// attached to it — no backend concept of "banners" to be honest or dishonest
// about). Category chips now come from GET /customer/catalogue/categories.
// "Popular Products" is a real preview of GET /customer/catalogue/products
// (server default order). Dropped entirely: "Featured Collections" (invented
// marketing badges — Trending/New Arrival/Best Seller — with no backend
// field behind them) and "Recently Viewed" (no view-history endpoint
// exists). Tapping a category or "See All" opens the real category browser
// (CollectionDetailsScreen, now backend-backed — see that file).
class CatalogueScreen extends ConsumerStatefulWidget {
  const CatalogueScreen({super.key});

  @override
  ConsumerState<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends ConsumerState<CatalogueScreen> {
  int _currentBannerIndex = 0;
  final PageController _bannerController = PageController();
  Timer? _bannerTimer;
  String _selectedCategory = 'All';

  final List<Map<String, String>> _banners = [
    {
      'title': 'Wedding Collection',
      'subtitle': 'Timeless elegance for your special day'
    },
    {'title': 'Festive Collection', 'subtitle': 'Celebrate with pure gold'},
    {
      'title': 'Diamond Collection',
      'subtitle': 'Brilliance that lasts forever'
    },
  ];

  @override
  void initState() {
    super.initState();
    _startBannerAutoScroll();
  }

  void _startBannerAutoScroll() {
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_bannerController.hasClients) {
        int nextIndex = _currentBannerIndex + 1;
        if (nextIndex >= _banners.length) {
          nextIndex = 0;
          _bannerController.animateToPage(
            nextIndex,
            duration: const Duration(milliseconds: 600),
            curve: Curves.fastOutSlowIn,
          );
        } else {
          _bannerController.nextPage(
            duration: const Duration(milliseconds: 600),
            curve: Curves.fastOutSlowIn,
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    super.dispose();
  }

  void _openCategory(String? category, String title) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            CollectionDetailsScreen(category: category, title: title),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final previewAsync = ref.watch(productPreviewProvider);

    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Catalogue',
            style: TextStyle(
                color: JROSColors.ink,
                fontSize: 18,
                fontWeight: FontWeight.bold)),
        backgroundColor: JROSColors.cream,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: JROSColors.ink),
        actions: [
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) =>
                      const JewellerySearchScreen(),
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Wishlist',
            icon: const Icon(Icons.favorite_border),
            onPressed: () {
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) =>
                      const WishlistScreen(),
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(categoriesProvider);
          ref.invalidate(productPreviewProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              // 1. Carousel Banner (marketing decoration only)
              SizedBox(
                height: 180,
                child: PageView.builder(
                  controller: _bannerController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentBannerIndex = index;
                    });
                  },
                  itemCount: _banners.length,
                  itemBuilder: (context, index) {
                    final banner = _banners[index];
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: DFXResponsive.horizontalPadding(context)),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: const LinearGradient(
                            colors: [JROSColors.ink, JROSColors.ink2],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: JROSColors.ink.withValues(alpha: 0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              right: -20,
                              top: -20,
                              child: Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color:
                                      JROSColors.gold.withValues(alpha: 0.1),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    banner['title']!,
                                    style: const TextStyle(
                                      color: JROSColors.goldLight,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    banner['subtitle']!,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  GestureDetector(
                                    onTap: () => _openCategory(
                                        null, banner['title']!),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: JROSColors.paper
                                            .withValues(alpha: 0.1),
                                        borderRadius:
                                            BorderRadius.circular(20),
                                        border: Border.all(
                                            color: JROSColors.goldLight
                                                .withValues(alpha: 0.5)),
                                      ),
                                      child: const Text(
                                        'Explore',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _banners.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentBannerIndex == index ? 24 : 8,
                    height: 6,
                    decoration: BoxDecoration(
                      color: _currentBannerIndex == index
                          ? JROSColors.gold
                          : JROSColors.line,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // 2. Category Chips — real categories from the backend
              categoriesAsync.when(
                loading: () => Padding(
                  padding: EdgeInsets.symmetric(horizontal: DFXResponsive.horizontalPadding(context)),
                  child: const SizedBox(
                      height: 40,
                      child: Center(
                          child: SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2)))),
                ),
                error: (err, _) => Padding(
                  padding: EdgeInsets.symmetric(horizontal: DFXResponsive.horizontalPadding(context)),
                  child: Text(
                    err is ApiException
                        ? err.message
                        : 'Could not load categories.',
                    style: const TextStyle(
                        color: JROSColors.danger, fontSize: 12),
                  ),
                ),
                data: (categories) {
                  final chips = ['All', ...categories];
                  return SizedBox(
                    height: 40,
                    child: ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: DFXResponsive.horizontalPadding(context)),
                      scrollDirection: Axis.horizontal,
                      itemCount: chips.length,
                      itemBuilder: (context, index) {
                        final category = chips[index];
                        final isSelected = _selectedCategory == category;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(category),
                            selected: isSelected,
                            selectedColor: JROSColors.goldDim,
                            backgroundColor: JROSColors.paper,
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? JROSColors.gold
                                  : JROSColors.inkSoft,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 13,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(
                                  color: isSelected
                                      ? JROSColors.gold
                                      : JROSColors.line),
                            ),
                            onSelected: (bool selected) {
                              setState(() => _selectedCategory = category);
                              if (category != 'All') {
                                _openCategory(category, category);
                              }
                            },
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: 32),

              // 3. Popular Products — real preview
              _buildSectionHeader('Popular Products'),
              previewAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48.0),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (err, _) => Padding(
                  padding: EdgeInsets.symmetric(horizontal: DFXResponsive.horizontalPadding(context)),
                  child: Text(
                    err is ApiException
                        ? err.message
                        : 'Could not load products.',
                    style: const TextStyle(
                        color: JROSColors.danger, fontSize: 13),
                  ),
                ),
                data: (products) {
                  if (products.isEmpty) {
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: DFXResponsive.horizontalPadding(context)),
                      child: const Text('No products available yet.',
                          style: TextStyle(
                              color: JROSColors.inkSoft, fontSize: 13)),
                    );
                  }
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: DFXResponsive.horizontalPadding(context)),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.50,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final product = products[index];
                        return CatalogueProductGridCard(
                          product: product,
                          onTap: () {
                            Navigator.push(
                              context,
                              PageRouteBuilder(
                                transitionDuration:
                                    const Duration(milliseconds: 600),
                                pageBuilder: (_, __, ___) =>
                                    ProductDetailsHeroScreen(
                                        productId: product.id),
                                transitionsBuilder: (_, animation, __, child) {
                                  return FadeTransition(
                                      opacity: animation, child: child);
                                },
                              ),
                            );
                          },
                        );
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: JROSColors.ink,
              letterSpacing: 0.5,
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _openCategory(null, 'All Products'),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                child: Text(
                  'See All',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: JROSColors.gold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
