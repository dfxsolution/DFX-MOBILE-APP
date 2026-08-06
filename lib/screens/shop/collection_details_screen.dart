import 'package:flutter/material.dart';

import '../../models/product_models.dart';
import '../../theme/jros_colors.dart';
import '../../widgets/filter_bottom_sheet.dart';
import 'product_details_screen.dart';

// ============================================================================
// PREMIUM COLLECTION DETAILS SCREEN (NEW ADDITION)
// ============================================================================

// ============================================================================
// PREMIUM COLLECTION DETAILS SCREEN (CRASH-PROOF VERSION)
// ============================================================================
class CollectionDetailsScreen extends StatefulWidget {
  final String collectionTitle;
  final String collectionDesc;

  const CollectionDetailsScreen({
    super.key,
    required this.collectionTitle,
    required this.collectionDesc,
  });

  @override
  State<CollectionDetailsScreen> createState() =>
      _CollectionDetailsScreenState();
}

class _CollectionDetailsScreenState extends State<CollectionDetailsScreen> {
  final ScrollController _scrollController = ScrollController();

  // State Variables
  List<ProductModel> _products = [];
  bool _isLoadingInitial = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _currentPage = 1;
  bool _isGridView = true;

  @override
  void initState() {
    super.initState();
    _loadInitialData();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !_isLoadingMore &&
          _hasMore) {
        _loadMoreData();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoadingInitial = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    setState(() {
      _products = _generateMockProducts(1, 10);
      _currentPage = 1;
      _isLoadingInitial = false;
      _hasMore = true;
    });
  }

  Future<void> _loadMoreData() async {
    setState(() => _isLoadingMore = true);
    await Future.delayed(const Duration(milliseconds: 1500));
    setState(() {
      _currentPage++;
      final newProducts = _generateMockProducts(_currentPage, 8);
      _products.addAll(newProducts);
      _isLoadingMore = false;
      if (_currentPage >= 4) {
        _hasMore = false;
      }
    });
  }

  List<ProductModel> _generateMockProducts(int page, int count) {
    return List.generate(count, (index) {
      int itemIndex = ((page - 1) * count) + index;
      double priceVal = 45000.0 + (itemIndex * 8500);
      return ProductModel(
        id: 'COL_${widget.collectionTitle}_$itemIndex',
        name: 'Premium Design ${itemIndex + 1}',
        metal: 'Gold',
        purity: '22K',
        weight: '${(10.5 + (itemIndex * 1.2)).toStringAsFixed(2)} g',
        price:
            '₹${priceVal.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}',
        rating: 4.0 + ((itemIndex % 10) / 10),
        imageUrl: '',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JROSColors.cream,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // 1. Premium Hero Banner
          SliverAppBar(
            expandedHeight: 280.0,
            pinned: true,
            backgroundColor: JROSColors.ink,
            iconTheme: const IconThemeData(color: JROSColors.goldLight),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [JROSColors.ink, JROSColors.ink2],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  Positioned(
                    right: -50,
                    top: -50,
                    child: Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: JROSColors.gold.withValues(alpha: 0.05),
                        border: Border.all(
                            color: JROSColors.gold.withValues(alpha: 0.1),
                            width: 2),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 40,
                    left: 24,
                    right: 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: JROSColors.goldDim,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                                color: JROSColors.gold.withValues(alpha: 0.5)),
                          ),
                          child: const Text('EXCLUSIVE',
                              style: TextStyle(
                                  color: JROSColors.goldLight,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5)),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.collectionTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.collectionDesc,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            height: 1.4,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                  icon: const Icon(Icons.search_rounded), onPressed: () {}),
              IconButton(
                  icon: const Icon(Icons.favorite_border_rounded),
                  onPressed: () {}),
            ],
          ),

          // 2. Safe Toolbar (Crash-Proof Replacement)
          SliverToBoxAdapter(
            child: Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              decoration: const BoxDecoration(
                color: JROSColors.paper,
                border: Border(bottom: BorderSide(color: JROSColors.line)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      TextButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.swap_vert_rounded,
                            size: 18, color: JROSColors.ink),
                        label: const Text('Sort',
                            style: TextStyle(
                                color: JROSColors.ink,
                                fontWeight: FontWeight.bold,
                                fontSize: 13)),
                      ),
                      Container(
                          width: 1,
                          height: 20,
                          color: JROSColors.line,
                          margin: const EdgeInsets.symmetric(horizontal: 8)),
                      TextButton.icon(
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            useSafeArea: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) => const FilterBottomSheet(),
                          );
                        },
                        icon: const Icon(Icons.filter_list_rounded,
                            size: 18, color: JROSColors.ink),
                        label: const Text('Filter',
                            style: TextStyle(
                                color: JROSColors.ink,
                                fontWeight: FontWeight.bold,
                                fontSize: 13)),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => setState(() => _isGridView = !_isGridView),
                    icon: Icon(
                        _isGridView
                            ? Icons.view_agenda_rounded
                            : Icons.grid_view_rounded,
                        color: JROSColors.inkSoft,
                        size: 22),
                  ),
                ],
              ),
            ),
          ),

          // 3. SAFE MAIN CONTENT (No SliverFillRemaining!)
          if (_isLoadingInitial)
            const SliverToBoxAdapter(
              child: SizedBox(
                height: 400,
                child: Center(
                    child: CircularProgressIndicator(color: JROSColors.gold)),
              ),
            )
          else if (_products.isEmpty)
            const SliverToBoxAdapter(
              child: SizedBox(
                height: 400,
                child: Center(
                    child: Text('No products found in this collection.',
                        style: TextStyle(color: JROSColors.inkSoft))),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.all(16.0),
              sliver: _isGridView ? _buildGridSliver() : _buildListSliver(),
            ),

          // 4. Infinite Loading Indicator
          if (_isLoadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 32.0),
                child: Center(
                    child: CircularProgressIndicator(color: JROSColors.gold)),
              ),
            ),

          // 5. Safe Bottom Padding
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }

  Widget _buildGridSliver() {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.50, // <-- THIS FIXES THE PIXEL OVERFLOW!
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          return _buildGridCard(_products[index]);
        },
        childCount: _products.length,
      ),
    );
  }

  Widget _buildListSliver() {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: _buildListCard(_products[index]),
          );
        },
        childCount: _products.length,
      ),
    );
  }

  Widget _buildGridCard(ProductModel product) {
    return Container(
      decoration: BoxDecoration(
        color: JROSColors.paper,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: JROSColors.line),
        boxShadow: [
          BoxShadow(
              color: JROSColors.ink.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                          color: JROSColors.paper, shape: BoxShape.circle),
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
                          Text(product.rating.toStringAsFixed(1),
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
                      Text(product.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: JROSColors.ink),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 6),
                      Text('${product.purity} ${product.metal}',
                          style: const TextStyle(
                              fontSize: 11, color: JROSColors.inkSoft)),
                      const SizedBox(height: 2),
                      Text('Wt: ${product.weight}',
                          style: const TextStyle(
                              fontSize: 11, color: JROSColors.inkSoft)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.price,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: JROSColors.ink)),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 32,
                        child: ElevatedButton(
                          // <--- Change OutlinedButton to ElevatedButton
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                JROSColors.ink, // <--- Black background
                            foregroundColor: Colors.white, // <--- White text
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
                              makingCharges: '14%',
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

  Widget _buildListCard(ProductModel product) {
    return Container(
      height: 140,
      decoration: BoxDecoration(
        color: JROSColors.paper,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: JROSColors.line),
        boxShadow: [
          BoxShadow(
              color: JROSColors.ink.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 120,
            decoration: const BoxDecoration(
              color: JROSColors.cream,
              borderRadius: BorderRadius.horizontal(left: Radius.circular(20)),
            ),
            child: Stack(
              children: [
                Center(
                    child: Icon(Icons.diamond_outlined,
                        size: 40,
                        color: JROSColors.gold.withValues(alpha: 0.2))),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                        color: JROSColors.paper.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(10)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star,
                            color: JROSColors.gold, size: 10),
                        const SizedBox(width: 2),
                        Text(product.rating.toStringAsFixed(1),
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
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(product.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: JROSColors.ink),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                      ),
                      const Icon(Icons.favorite_border,
                          size: 18, color: JROSColors.inkSoft),
                    ],
                  ),
                  Row(
                    children: [
                      Text('${product.purity} ${product.metal}',
                          style: const TextStyle(
                              fontSize: 11, color: JROSColors.inkSoft)),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6.0),
                        child:
                            Text('•', style: TextStyle(color: JROSColors.line)),
                      ),
                      Text('Wt: ${product.weight}',
                          style: const TextStyle(
                              fontSize: 11, color: JROSColors.inkSoft)),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(product.price,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: JROSColors.ink)),
                      SizedBox(
                        height: 32,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: JROSColors.gold,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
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
