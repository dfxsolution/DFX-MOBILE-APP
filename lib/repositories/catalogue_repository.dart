import '../core/api/api_client.dart';
import '../models/catalogue_api_models.dart';

// ============================================================================
// CATALOGUE REPOSITORY
// ============================================================================
class CatalogueRepository {
  final ApiClient _api;

  CatalogueRepository(this._api);

  Future<ProductListPage> getProducts({
    int page = 1,
    int limit = 20,
    String? category,
    String? sort,
  }) async {
    final (data, meta) = await _api.getPage('/customer/catalogue/products', query: {
      'page': page,
      'limit': limit,
      if (category != null && category.isNotEmpty) 'category': category,
      if (sort != null && sort.isNotEmpty) 'sort': sort,
    });
    final raw = (data['products'] as List?) ?? const [];
    final pagination = meta['pagination'] is Map<String, dynamic>
        ? meta['pagination'] as Map<String, dynamic>
        : null;

    return ProductListPage(
      products: raw
          .whereType<Map<String, dynamic>>()
          .map(CustomerProductModel.fromJson)
          .toList(),
      page: (pagination?['page'] as num?)?.toInt() ?? page,
      totalPages: (pagination?['total_pages'] as num?)?.toInt() ?? page,
    );
  }

  Future<List<String>> getCategories() async {
    final data = await _api.get('/customer/catalogue/categories');
    final raw = (data['categories'] as List?) ?? const [];
    return raw.whereType<String>().toList();
  }

  Future<List<CustomerProductModel>> search(String query) async {
    final data =
        await _api.get('/customer/catalogue/search', query: {'q': query});
    final raw = (data['products'] as List?) ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(CustomerProductModel.fromJson)
        .toList();
  }

  Future<CustomerProductDetailModel> getProductDetail(String productId) async {
    final data = await _api.get('/customer/catalogue/products/$productId');
    final product = data['product'];
    return CustomerProductDetailModel.fromJson(
      product is Map<String, dynamic> ? product : const {},
    );
  }
}
