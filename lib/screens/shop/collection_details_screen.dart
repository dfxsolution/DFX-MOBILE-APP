import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/catalogue_provider.dart';
import '../../theme/jros_colors.dart';
import '../../theme/dfx_responsive.dart';
import '../../widgets/catalogue_product_card.dart';
import 'product_details_screen.dart';

// ============================================================================
// PRODUCT LISTING SCREEN — backend-backed (formerly "Collection Details")
// ============================================================================
// The old screen invented a "Collection" concept (marketing badges like
// EXCLUSIVE, category counts, `_generateMockProducts`'s fabricated infinite
// list) with no backend entity behind it — there is no /collections
// endpoint. Repurposed as the real category product browser: [category] maps
// directly onto GET /customer/catalogue/products?category=..., and the
// infinite-scroll/grid-list-toggle UI (which was already well-built) now
// paginates real data via ProductListNotifier instead of a fake page
// generator. The old Sort/Filter buttons (both no-ops before this pass) are
// dropped rather than left as decoration — the backend does support price/
// weight filters and a sort param, but wiring a real filter UI is a
// separate follow-up, not something to fake here. Results are always
// sorted "newest" server-side.
class CollectionDetailsScreen extends ConsumerStatefulWidget {
  /// Null browses all products; non-null scopes to one category.
  final String? category;
  final String title;

  const CollectionDetailsScreen({
    super.key,
    required this.category,
    required this.title,
  });

  @override
  ConsumerState<CollectionDetailsScreen> createState() =>
      _CollectionDetailsScreenState();
}

class _CollectionDetailsScreenState
    extends ConsumerState<CollectionDetailsScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isGridView = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        ref.read(productListProvider(widget.category).notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(productListProvider(widget.category));

    return Scaffold(
      backgroundColor: JROSColors.cream,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverAppBar(
            expandedHeight: 220.0,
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
                    bottom: 32,
                    left: 24,
                    right: 24,
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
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
                  Text(
                    state.isLoadingInitial
                        ? 'Loading…'
                        : '${state.products.length} product${state.products.length == 1 ? '' : 's'}',
                    style: const TextStyle(
                        color: JROSColors.inkSoft,
                        fontWeight: FontWeight.bold,
                        fontSize: 13),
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
          if (state.isLoadingInitial)
            const SliverToBoxAdapter(
              child: SizedBox(
                height: 400,
                child: Center(
                    child: CircularProgressIndicator(color: JROSColors.gold)),
              ),
            )
          else if (state.errorMessage != null && state.products.isEmpty)
            SliverToBoxAdapter(
              child: SizedBox(
                height: 400,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline,
                            color: JROSColors.danger, size: 36),
                        const SizedBox(height: 12),
                        Text(state.errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: JROSColors.inkSoft, fontSize: 13)),
                        const SizedBox(height: 16),
                        OutlinedButton(
                          onPressed: () => ref
                              .read(productListProvider(widget.category)
                                  .notifier)
                              .loadInitial(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          else if (state.products.isEmpty)
            const SliverToBoxAdapter(
              child: SizedBox(
                height: 400,
                child: Center(
                    child: Text('No products found in this category.',
                        style: TextStyle(color: JROSColors.inkSoft))),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.symmetric(
                  horizontal: DFXResponsive.horizontalPadding(context),
                  vertical: 16.0),
              sliver:
                  _isGridView ? _buildGridSliver(state) : _buildListSliver(state),
            ),
          if (state.isLoadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 32.0),
                child: Center(
                    child: CircularProgressIndicator(color: JROSColors.gold)),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }

  void _openProduct(BuildContext context, String productId) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, __, ___) =>
            ProductDetailsHeroScreen(productId: productId),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  Widget _buildGridSliver(ProductListState state) {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.50,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) => CatalogueProductGridCard(
          product: state.products[index],
          onTap: () => _openProduct(context, state.products[index].id),
        ),
        childCount: state.products.length,
      ),
    );
  }

  Widget _buildListSliver(ProductListState state) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) => Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: CatalogueProductListCard(
            product: state.products[index],
            onTap: () => _openProduct(context, state.products[index].id),
          ),
        ),
        childCount: state.products.length,
      ),
    );
  }
}
