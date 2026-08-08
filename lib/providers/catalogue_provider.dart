import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api/api_exception.dart';
import '../models/catalogue_api_models.dart';
import '../repositories/catalogue_repository.dart';
import 'auth_provider.dart';

// ============================================================================
// CATALOGUE PROVIDERS
// ============================================================================
final catalogueRepositoryProvider = Provider<CatalogueRepository>(
  (ref) => CatalogueRepository(ref.watch(apiClientProvider)),
);

final categoriesProvider = FutureProvider.autoDispose<List<String>>((ref) {
  return ref.watch(catalogueRepositoryProvider).getCategories();
});

/// A single, un-paginated page of products — used for the Catalogue home
/// screen's "Popular Products" preview, which doesn't need infinite scroll.
final productPreviewProvider =
    FutureProvider.autoDispose<List<CustomerProductModel>>((ref) async {
  final page =
      await ref.watch(catalogueRepositoryProvider).getProducts(page: 1, limit: 6);
  return page.products;
});

// -- Infinite-scroll product list (category browsing) -----------------------

class ProductListState {
  final List<CustomerProductModel> products;
  final int page;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isLoadingInitial;
  final String? errorMessage;

  const ProductListState({
    this.products = const [],
    this.page = 0,
    this.hasMore = true,
    this.isLoadingMore = false,
    this.isLoadingInitial = true,
    this.errorMessage,
  });

  ProductListState copyWith({
    List<CustomerProductModel>? products,
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isLoadingInitial,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProductListState(
      products: products ?? this.products,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isLoadingInitial: isLoadingInitial ?? this.isLoadingInitial,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class ProductListNotifier extends StateNotifier<ProductListState> {
  final CatalogueRepository _repo;
  final String? category;

  ProductListNotifier(this._repo, {this.category})
      : super(const ProductListState()) {
    loadInitial();
  }

  Future<void> loadInitial() async {
    state = const ProductListState(isLoadingInitial: true);
    try {
      final result =
          await _repo.getProducts(page: 1, category: category, sort: 'newest');
      state = ProductListState(
        products: result.products,
        page: result.page,
        hasMore: result.hasMore,
        isLoadingInitial: false,
      );
    } on ApiException catch (e) {
      state = ProductListState(isLoadingInitial: false, errorMessage: e.message);
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore || state.isLoadingInitial) return;
    state = state.copyWith(isLoadingMore: true, clearError: true);
    try {
      final result = await _repo.getProducts(
        page: state.page + 1,
        category: category,
        sort: 'newest',
      );
      state = state.copyWith(
        products: [...state.products, ...result.products],
        page: result.page,
        hasMore: result.hasMore,
        isLoadingMore: false,
      );
    } on ApiException catch (e) {
      state = state.copyWith(isLoadingMore: false, errorMessage: e.message);
    }
  }
}

/// Keyed by category (null = all products) — a fresh notifier per category
/// browsed, so switching categories doesn't need manual state resets.
final productListProvider = StateNotifierProvider.autoDispose
    .family<ProductListNotifier, ProductListState, String?>((ref, category) {
  return ProductListNotifier(
    ref.watch(catalogueRepositoryProvider),
    category: category,
  );
});

// -- Search -------------------------------------------------------------

final searchResultsProvider = FutureProvider.autoDispose
    .family<List<CustomerProductModel>, String>((ref, query) {
  if (query.trim().isEmpty) return Future.value(const []);
  return ref.watch(catalogueRepositoryProvider).search(query.trim());
});

// -- Product detail -------------------------------------------------------

final productDetailProvider = FutureProvider.autoDispose
    .family<CustomerProductDetailModel, String>((ref, productId) {
  return ref.watch(catalogueRepositoryProvider).getProductDetail(productId);
});
