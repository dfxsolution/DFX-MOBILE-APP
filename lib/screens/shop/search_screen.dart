import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../providers/catalogue_provider.dart';
import '../../theme/jros_colors.dart';
import '../../widgets/catalogue_product_card.dart';
import 'product_details_screen.dart';

// ============================================================================
// JEWELLERY SEARCH SCREEN — backend-backed
// ============================================================================
// Wired to GET /customer/catalogue/search?q=, debounced so it doesn't fire a
// request per keystroke. "Recent Searches" is kept, but now genuinely
// local — it starts empty and accumulates only real queries the customer
// actually ran this session, instead of a hardcoded preset list. "Trending
// Now" and "Popular Keywords" are dropped entirely: neither has a backend
// endpoint (no search-analytics/trending-terms API exists), so there is no
// honest way to populate them with real data.
class JewellerySearchScreen extends ConsumerStatefulWidget {
  const JewellerySearchScreen({super.key});

  @override
  ConsumerState<JewellerySearchScreen> createState() =>
      _JewellerySearchScreenState();
}

class _JewellerySearchScreenState
    extends ConsumerState<JewellerySearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _searchQuery = '';
  String _debouncedQuery = '';
  Timer? _debounce;

  final List<String> _recentSearches = [];

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) _searchFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() => _searchQuery = query);
    _debounce?.cancel();
    if (query.trim().isEmpty) {
      setState(() => _debouncedQuery = '');
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      setState(() => _debouncedQuery = query.trim());
      _recordRecentSearch(query.trim());
    });
  }

  void _recordRecentSearch(String term) {
    setState(() {
      _recentSearches.remove(term);
      _recentSearches.insert(0, term);
      if (_recentSearches.length > 8) {
        _recentSearches.removeLast();
      }
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _debouncedQuery = '';
    });
    _searchFocusNode.requestFocus();
  }

  void _fillSearch(String text) {
    _searchController.text = text;
    _searchController.selection =
        TextSelection.fromPosition(TextPosition(offset: text.length));
    _debounce?.cancel();
    setState(() {
      _searchQuery = text;
      _debouncedQuery = text;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JROSColors.cream,
      body: SafeArea(
        child: Column(
          children: [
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
                    tooltip: 'Back',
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
                                    hintText: 'Search jewellery...',
                                    hintStyle: TextStyle(
                                        color: Colors.grey,
                                        fontWeight: FontWeight.normal),
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                              if (_searchQuery.isNotEmpty)
                                IconButton(
                                  tooltip: 'Close',
                                  icon: const Icon(Icons.close_rounded,
                                      color: JROSColors.inkSoft, size: 20),
                                  onPressed: _clearSearch,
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
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _debouncedQuery.isEmpty
                    ? _buildEmptyState()
                    : _buildResultsState(_debouncedQuery),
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
          ] else
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48.0),
              child: Center(
                child: Text(
                  'Start typing to search the catalogue.',
                  style: TextStyle(color: JROSColors.inkSoft, fontSize: 14),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildResultsState(String query) {
    return Consumer(
      key: const ValueKey('results_state'),
      builder: (context, ref, _) {
        final resultsAsync = ref.watch(searchResultsProvider(query));

        return resultsAsync.when(
          loading: () =>
              const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text(
                err is ApiException ? err.message : 'Search failed.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: JROSColors.danger, fontSize: 13),
              ),
            ),
          ),
          data: (results) {
            if (results.isEmpty) return _buildNoResultsState(query);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Text('${results.length} Results Found',
                      style: const TextStyle(
                          color: JROSColors.inkSoft,
                          fontSize: 13,
                          fontWeight: FontWeight.bold)),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 8.0),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.50,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final product = results[index];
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
                              transitionsBuilder:
                                  (_, animation, __, child) {
                                return FadeTransition(
                                    opacity: animation, child: child);
                              },
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildNoResultsState(String query) {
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
              'No results found for "$query"',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: JROSColors.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Try checking your spelling or search using more general keywords.',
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
}
