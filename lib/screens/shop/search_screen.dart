import 'package:flutter/material.dart';

import '../../models/product_models.dart';
import '../../theme/jros_colors.dart';
import 'product_details_screen.dart';

// ============================================================================
// PREMIUM JEWELLERY SEARCH SCREEN
// ============================================================================
class JewellerySearchScreen extends StatefulWidget {
  const JewellerySearchScreen({super.key});

  @override
  State<JewellerySearchScreen> createState() => _JewellerySearchScreenState();
}

class _JewellerySearchScreenState extends State<JewellerySearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _searchQuery = '';
  bool _isSearching = false;

  // Mock Database for Search
  final List<SearchProductModel> _allProducts = [
    SearchProductModel(
        id: '1',
        name: 'Lakshmi Antique Haar',
        collection: 'Wedding',
        metal: 'Gold',
        category: 'Necklace',
        purity: '22K',
        price: 345000,
        rating: 4.8),
    SearchProductModel(
        id: '2',
        name: 'Diamond Floral Ring',
        collection: 'Diamond',
        metal: 'Gold',
        category: 'Ring',
        purity: '18K',
        price: 48500,
        rating: 4.5),
    SearchProductModel(
        id: '3',
        name: 'Silver Payal Set',
        collection: 'Silver',
        metal: 'Silver',
        category: 'Anklet',
        purity: '925',
        price: 9800,
        rating: 4.2),
    SearchProductModel(
        id: '4',
        name: 'Classic Gold Chain',
        collection: 'Daily Wear',
        metal: 'Gold',
        category: 'Chain',
        purity: '24K',
        price: 95000,
        rating: 4.9),
    SearchProductModel(
        id: '5',
        name: 'Ruby Choker',
        collection: 'Bridal',
        metal: 'Gold',
        category: 'Necklace',
        purity: '22K',
        price: 215000,
        rating: 4.7),
    SearchProductModel(
        id: '6',
        name: 'Platinum Band',
        collection: 'Men',
        metal: 'Platinum',
        category: 'Ring',
        purity: '950',
        price: 55000,
        rating: 4.6),
    SearchProductModel(
        id: '7',
        name: 'Kids Gold Bangle',
        collection: 'Kids',
        metal: 'Gold',
        category: 'Bangle',
        purity: '22K',
        price: 32000,
        rating: 4.4),
    SearchProductModel(
        id: '8',
        name: 'Ganesh Gold Coin (10g)',
        collection: 'Coins',
        metal: 'Gold',
        category: 'Coin',
        purity: '24K',
        price: 98200,
        rating: 5.0),
  ];

  // Recent & Trending Data
  final List<String> _recentSearches = [
    'Diamond Ring',
    '22K Gold Chain',
    'Silver Payal'
  ];
  final List<String> _trendingSearches = [
    'Wedding Sets',
    'Gold Coins',
    'Men\'s Platinum',
    'Kids Bangles',
    'Antique Haar'
  ];
  final List<String> _popularKeywords = [
    '24K',
    'Bridal',
    'Lightweight',
    'Diamond',
    '18K'
  ];

  List<SearchProductModel> _searchResults = [];

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) _searchFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      if (query.trim().isEmpty) {
        _searchResults.clear();
        _isSearching = false;
      } else {
        _isSearching = true;
        final lowerQuery = query.toLowerCase();
        _searchResults = _allProducts.where((product) {
          return product.name.toLowerCase().contains(lowerQuery) ||
              product.collection.toLowerCase().contains(lowerQuery) ||
              product.metal.toLowerCase().contains(lowerQuery) ||
              product.category.toLowerCase().contains(lowerQuery) ||
              product.purity.toLowerCase().contains(lowerQuery) ||
              product.price.toString().contains(lowerQuery);
        }).toList();
      }
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _onSearchChanged('');
    _searchFocusNode.requestFocus();
  }

  void _fillSearch(String text) {
    _searchController.text = text;
    _searchController.selection =
        TextSelection.fromPosition(TextPosition(offset: text.length));
    _onSearchChanged(text);
  }

  String _formatCurrency(double amount) {
    return '₹${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JROSColors.cream,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Premium Large Search Header
            Container(
              padding: const EdgeInsets.fromLTRB(8, 16, 20, 16),
              decoration: BoxDecoration(
                color: JROSColors.paper,
                boxShadow: [
                  BoxShadow(
                    color: JROSColors.ink.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: JROSColors.ink),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Hero(
                      tag: 'search_bar_hero',
                      child: Material(
                        color: Colors.transparent,
                        child: Container(
                          height: 54,
                          decoration: BoxDecoration(
                            color: JROSColors.cream,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: JROSColors.goldDim),
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 16),
                              const Icon(Icons.search_rounded,
                                  color: JROSColors.gold, size: 24),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  focusNode: _searchFocusNode,
                                  onChanged: _onSearchChanged,
                                  style: const TextStyle(
                                      color: JROSColors.ink,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500),
                                  decoration: const InputDecoration(
                                    hintText:
                                        'Search jewellery, collections...',
                                    hintStyle: TextStyle(
                                        color: Colors.grey,
                                        fontWeight: FontWeight.normal),
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                              if (_searchQuery.isNotEmpty)
                                IconButton(
                                  icon: const Icon(Icons.close_rounded,
                                      color: JROSColors.inkSoft, size: 20),
                                  onPressed: _clearSearch,
                                ),
                              if (_searchQuery.isEmpty)
                                IconButton(
                                  icon: const Icon(Icons.mic_none_rounded,
                                      color: JROSColors.inkSoft, size: 22),
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                            content: Text('Listening...')));
                                  },
                                ),
                              const SizedBox(width: 4),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Animated Body Content
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _searchQuery.isEmpty
                    ? _buildEmptyState()
                    : _searchResults.isEmpty
                        ? _buildNoResultsState()
                        : _buildResultsState(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      key: const ValueKey('empty_state'),
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_recentSearches.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Recent Searches',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: JROSColors.ink)),
                TextButton(
                  onPressed: () => setState(() => _recentSearches.clear()),
                  child: const Text('Clear All',
                      style: TextStyle(
                          color: JROSColors.gold,
                          fontSize: 12,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _recentSearches.map((term) {
                return InkWell(
                  onTap: () => _fillSearch(term),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: JROSColors.paper,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: JROSColors.line),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.history_rounded,
                            size: 14, color: JROSColors.inkSoft),
                        const SizedBox(width: 8),
                        Text(term,
                            style: const TextStyle(
                                color: JROSColors.ink,
                                fontSize: 13,
                                fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
          ],
          const Text('Trending Now',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: JROSColors.ink)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _trendingSearches.map((term) {
              return InkWell(
                onTap: () => _fillSearch(term),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: JROSColors.goldDim.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: JROSColors.goldDim),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.trending_up_rounded,
                          size: 16, color: JROSColors.gold),
                      const SizedBox(width: 8),
                      Text(term,
                          style: const TextStyle(
                              color: JROSColors.ink,
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),
          const Text('Popular Keywords',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: JROSColors.ink)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _popularKeywords.map((term) {
              return ActionChip(
                label: Text(term),
                backgroundColor: JROSColors.paper,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: JROSColors.line)),
                labelStyle:
                    const TextStyle(color: JROSColors.inkSoft, fontSize: 13),
                onPressed: () => _fillSearch(term),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsState() {
    return Column(
      key: const ValueKey('results_state'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${_searchResults.length} Results Found',
                  style: const TextStyle(
                      color: JROSColors.inkSoft,
                      fontSize: 13,
                      fontWeight: FontWeight.bold)),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: JROSColors.paper,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: JROSColors.line)),
                child: const Row(
                  children: [
                    Icon(Icons.filter_list_rounded,
                        size: 14, color: JROSColors.ink),
                    SizedBox(width: 6),
                    Text('Filter',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: JROSColors.ink)),
                  ],
                ),
              )
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.50, // Updated height!
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: _searchResults.length,
            itemBuilder: (context, index) {
              return _buildProductCard(_searchResults[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNoResultsState() {
    return Center(
      key: const ValueKey('no_results_state'),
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
                  border: Border.all(color: JROSColors.line)),
              child: const Icon(Icons.search_off_rounded,
                  size: 64, color: JROSColors.inkSoft),
            ),
            const SizedBox(height: 24),
            Text(
              'No results found for "$_searchQuery"',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: JROSColors.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Try checking your spelling or search using more general keywords like "Gold", "Necklace", or "22K".',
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
              onPressed: _clearSearch,
              child: const Text('Clear Search',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(SearchProductModel product) {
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
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatCurrency(product.price),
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
                              weight: '15.00 g', // Mock weight
                              makingCharges: '12%',
                              price: _formatCurrency(product.price),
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
