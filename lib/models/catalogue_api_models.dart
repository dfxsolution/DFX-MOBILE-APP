// ============================================================================
// CUSTOMER CATALOGUE MODELS (backend-backed)
// ============================================================================
// Mirrors GET /customer/catalogue/{products,search}'s CustomerProductListItem
// and GET /customer/catalogue/products/{id}'s CustomerProductDetailResponse.
// Distinct from lib/models/product_models.dart (the pre-existing mock models
// with invented fields like `rating` and pre-formatted price/weight strings
// that have no backend source).
class CustomerProductModel {
  final String id;
  final String name;
  final String? description;
  final String? category;
  final String? purity;
  final double? price;
  final double? weightGrams;
  final String? primaryImagePath;

  const CustomerProductModel({
    required this.id,
    required this.name,
    this.description,
    this.category,
    this.purity,
    this.price,
    this.weightGrams,
    this.primaryImagePath,
  });

  factory CustomerProductModel.fromJson(Map<String, dynamic> json) =>
      CustomerProductModel(
        id: (json['id'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        description: json['description'] as String?,
        category: json['category'] as String?,
        purity: json['purity'] as String?,
        price: (json['price'] as num?)?.toDouble(),
        weightGrams: (json['weight_grams'] as num?)?.toDouble(),
        primaryImagePath: json['primary_image_path'] as String?,
      );
}

class ProductListPage {
  final List<CustomerProductModel> products;
  final int page;
  final int totalPages;

  const ProductListPage({
    required this.products,
    required this.page,
    required this.totalPages,
  });

  bool get hasMore => page < totalPages;
}

class CustomerProductImageModel {
  final String id;
  final String storagePath;
  final String variantType;
  final bool isPrimary;

  const CustomerProductImageModel({
    required this.id,
    required this.storagePath,
    required this.variantType,
    required this.isPrimary,
  });

  factory CustomerProductImageModel.fromJson(Map<String, dynamic> json) =>
      CustomerProductImageModel(
        id: (json['id'] ?? '') as String,
        storagePath: (json['storage_path'] ?? '') as String,
        variantType: (json['variant_type'] ?? '') as String,
        isPrimary: (json['is_primary'] ?? false) as bool,
      );
}

class CustomerProductDetailModel {
  final String id;
  final String name;
  final String? description;
  final String? category;
  final String? sku;
  final String? purity;
  final double? price;
  final double? weightGrams;
  final List<String> tags;
  final List<CustomerProductImageModel> images;

  const CustomerProductDetailModel({
    required this.id,
    required this.name,
    this.description,
    this.category,
    this.sku,
    this.purity,
    this.price,
    this.weightGrams,
    required this.tags,
    required this.images,
  });

  factory CustomerProductDetailModel.fromJson(Map<String, dynamic> json) {
    final rawImages = (json['images'] as List?) ?? const [];
    final rawTags = (json['tags'] as List?) ?? const [];
    return CustomerProductDetailModel(
      id: (json['id'] ?? '') as String,
      name: (json['name'] ?? '') as String,
      description: json['description'] as String?,
      category: json['category'] as String?,
      sku: json['sku'] as String?,
      purity: json['purity'] as String?,
      price: (json['price'] as num?)?.toDouble(),
      weightGrams: (json['weight_grams'] as num?)?.toDouble(),
      tags: rawTags.whereType<String>().toList(),
      images: rawImages
          .whereType<Map<String, dynamic>>()
          .map(CustomerProductImageModel.fromJson)
          .toList(),
    );
  }
}
