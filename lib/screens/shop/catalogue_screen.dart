import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/product_models.dart';
import '../../theme/jros_colors.dart';
import 'search_screen.dart';
import 'wishlist_screen.dart';
import 'collection_details_screen.dart';
import 'product_details_screen.dart';

// ============================================================================
// CATALOGUE SCREEN
// ============================================================================
// ============================================================================
// CATALOGUE SCREEN (CRASH-PROOF & FULLY CLICKABLE)
// ============================================================================
class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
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
    {
      'title': 'Silver Collection',
      'subtitle': 'Contemporary designs in 999 silver'
    },
  ];

  final List<String> _categories = [
    'All',
    'Gold',
    'Silver',
    'Diamond',
    'Bridal',
    'Coins',
    'Bars',
    'Daily Wear',
    'Kids',
    'Men',
    'Women'
  ];

  final List<CollectionModel> _featuredCollections = [
    CollectionModel(
        title: 'The Royal Heritage',
        description: 'Antique finish traditional temple jewellery.',
        badge: 'Trending',
        badgeColor: JROSColors.success),
    CollectionModel(
        title: 'Modern Minimalist',
        description: 'Lightweight everyday wear 18K designs.',
        badge: 'New Arrival',
        badgeColor: JROSColors.gold),
    CollectionModel(
        title: 'Bridal Opulence',
        description: 'Heavy sets crafted for the grand Indian wedding.',
        badge: 'Best Seller',
        badgeColor: JROSColors.warning),
  ];

  final List<ProductModel> _popularProducts = [
    ProductModel(
      id: 'P001',
      name: 'Lakshmi Antique Haar',
      metal: 'Gold',
      purity: '22K',
      weight: '45.50 g',
      price: '₹3,45,000',
      rating: 4.8,
      imageUrl: '',
    ),
    ProductModel(
      id: 'P002',
      name: 'Diamond Floral Ring',
      metal: 'Gold',
      purity: '18K',
      weight: '4.20 g',
      price: '₹48,500',
      rating: 4.5,
      imageUrl: '',
    ),
    ProductModel(
      id: 'P003',
      name: 'Silver Payal Set',
      metal: 'Silver',
      purity: '925',
      weight: '85.00 g',
      price: '₹9,800',
      rating: 4.2,
      imageUrl: '',
    ),
    ProductModel(
      id: 'P004',
      name: 'Classic Gold Chain',
      metal: 'Gold',
      purity: '24K',
      weight: '12.00 g',
      price: '₹95,000',
      rating: 4.9,
      imageUrl: '',
    ),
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

  @override
  Widget build(BuildContext context) {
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
          IconButton(
            icon: const Icon(Icons.tune),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),

            // 1. Carousel Banner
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
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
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
                                color: JROSColors.gold.withValues(alpha: 0.1),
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
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      PageRouteBuilder(
                                        pageBuilder: (context, animation,
                                                secondaryAnimation) =>
                                            CollectionDetailsScreen(
                                          collectionTitle: banner['title']!,
                                          collectionDesc: banner['subtitle']!,
                                        ),
                                        transitionsBuilder: (context, animation,
                                            secondaryAnimation, child) {
                                          return FadeTransition(
                                              opacity: animation, child: child);
                                        },
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: JROSColors.paper
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(20),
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

            // Banner Indicators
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

            // 2. Category Chips
            SizedBox(
              height: 40,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  final isSelected = _selectedCategory == category;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: isSelected,
                      selectedColor: JROSColors.goldDim,
                      backgroundColor: JROSColors.paper,
                      labelStyle: TextStyle(
                        color:
                            isSelected ? JROSColors.gold : JROSColors.inkSoft,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                            color:
                                isSelected ? JROSColors.gold : JROSColors.line),
                      ),
                      onSelected: (bool selected) {
                        setState(() => _selectedCategory = category);
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),

            // 3. Featured Collections
            _buildSectionHeader('Featured Collections'),
            SizedBox(
              height: 280,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                scrollDirection: Axis.horizontal,
                itemCount: _featuredCollections.length,
                itemBuilder: (context, index) {
                  final collection = _featuredCollections[index];
                  return Container(
                    width: 260,
                    margin: const EdgeInsets.only(right: 16.0),
                    decoration: BoxDecoration(
                      color: JROSColors.paper,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: JROSColors.line),
                      boxShadow: [
                        BoxShadow(
                          color: JROSColors.ink.withValues(alpha: 0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          Navigator.push(
                            context,
                            PageRouteBuilder(
                              pageBuilder:
                                  (context, animation, secondaryAnimation) =>
                                      CollectionDetailsScreen(
                                collectionTitle: collection.title,
                                collectionDesc: collection.description,
                              ),
                              transitionsBuilder: (context, animation,
                                  secondaryAnimation, child) {
                                return FadeTransition(
                                    opacity: animation, child: child);
                              },
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 140,
                              decoration: const BoxDecoration(
                                color: JROSColors.cream,
                                borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(20)),
                              ),
                              child: Stack(
                                children: [
                                  Center(
                                    child: Icon(Icons.diamond_outlined,
                                        size: 48,
                                        color: JROSColors.gold
                                            .withValues(alpha: 0.3)),
                                  ),
                                  Positioned(
                                    top: 12,
                                    left: 12,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: collection.badgeColor
                                            .withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                            color: collection.badgeColor
                                                .withValues(alpha: 0.5)),
                                      ),
                                      child: Text(
                                        collection.badge,
                                        style: TextStyle(
                                            color: collection.badgeColor,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    collection.title,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: JROSColors.ink),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    collection.description,
                                    style: const TextStyle(
                                        color: JROSColors.inkSoft,
                                        fontSize: 12,
                                        height: 1.3),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 12),
                                  const Row(
                                    children: [
                                      Text('View Collection',
                                          style: TextStyle(
                                              color: JROSColors.gold,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold)),
                                      SizedBox(width: 4),
                                      Icon(Icons.arrow_forward_rounded,
                                          color: JROSColors.gold, size: 14),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),

            // 4. Popular Products
            _buildSectionHeader('Popular Products'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.50, // FIX: Tall enough to stop overflow
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: _popularProducts.length,
                itemBuilder: (context, index) {
                  final product = _popularProducts[index];
                  return _buildProductCard(product);
                },
              ),
            ),
            const SizedBox(height: 32),

            // 5. Recently Viewed (Horizontal)
            _buildSectionHeader('Recently Viewed'),
            SizedBox(
              height: 160,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                scrollDirection: Axis.horizontal,
                itemCount: _popularProducts.reversed.toList().length,
                itemBuilder: (context, index) {
                  final product = _popularProducts.reversed.toList()[index];
                  return Container(
                    width: 280,
                    margin: const EdgeInsets.only(right: 16.0),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: JROSColors.paper,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: JROSColors.line),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: JROSColors.cream,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.image_outlined,
                              color: JROSColors.gold.withValues(alpha: 0.3),
                              size: 32),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(product.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: JROSColors.ink),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 4),
                              Text(
                                  '${product.purity} ${product.metal} • ${product.weight}',
                                  style: const TextStyle(
                                      fontSize: 10, color: JROSColors.inkSoft)),
                              const SizedBox(height: 8),
                              Text(product.price,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: JROSColors.gold)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 40),
          ],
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
          GestureDetector(
            onTap: () {
              // Now points to the actual Product Grid instead of Categories!
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) =>
                      CollectionDetailsScreen(
                    collectionTitle:
                        title, // Automatically uses "Popular Products" etc.
                    collectionDesc: 'Explore our complete range of $title.',
                  ),
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                ),
              );
            },
            child: const Padding(
              padding: EdgeInsets.only(left: 8.0, top: 8.0, bottom: 8.0),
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
        ],
      ),
    );
  }

  Widget _buildProductCard(ProductModel product) {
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
          // Image Area
          Expanded(
            flex: 5,
            child: Container(
              decoration: const BoxDecoration(
                color: JROSColors.cream,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Icon(Icons.diamond_outlined,
                        size: 40,
                        color: JROSColors.gold.withValues(alpha: 0.2)),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: JROSColors.paper,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.favorite_border,
                          size: 16, color: JROSColors.inkSoft),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: JROSColors.paper.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star,
                              color: JROSColors.gold, size: 10),
                          const SizedBox(width: 2),
                          Text(product.rating.toString(),
                              style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: JROSColors.ink)),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
          // Details Area
          Expanded(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: JROSColors.ink),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${product.purity} ${product.metal}',
                        style: const TextStyle(
                            fontSize: 11, color: JROSColors.inkSoft),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Wt: ${product.weight}',
                        style: const TextStyle(
                            fontSize: 11, color: JROSColors.inkSoft),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.price,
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
                            backgroundColor: JROSColors.ink, // Black Button
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                            padding: EdgeInsets.zero,
                          ),
                          onPressed: () {
                            final premiumProduct = PremiumProductModel(
                              id: product.id,
                              name: product.name,
                              metal: product.metal,
                              purity: product.purity,
                              weight: product.weight,
                              makingCharges: '12%',
                              price: product.price,
                              isAvailable: true,
                              rating: product.rating,
                            );

                            Navigator.push(
                              context,
                              PageRouteBuilder(
                                transitionDuration:
                                    const Duration(milliseconds: 600),
                                pageBuilder: (_, __, ___) =>
                                    ProductDetailsHeroScreen(
                                        product: premiumProduct),
                                transitionsBuilder: (_, animation, __, child) {
                                  return FadeTransition(
                                      opacity: animation, child: child);
                                },
                              ),
                            );
                          },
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
