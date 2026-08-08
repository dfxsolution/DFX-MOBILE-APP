// ============================================================================
// WISHLIST MODEL (backend-backed)
// ============================================================================
// Mirrors GET /customer/wishlist's WishlistItemResponse — lean, joined
// product info only (no purity/weight/category, unlike CustomerProductModel).
class WishlistItemModel {
  final String id;
  final String productId;
  final String productName;
  final double? productPrice;
  final String? productImagePath;

  const WishlistItemModel({
    required this.id,
    required this.productId,
    required this.productName,
    this.productPrice,
    this.productImagePath,
  });

  factory WishlistItemModel.fromJson(Map<String, dynamic> json) =>
      WishlistItemModel(
        id: (json['id'] ?? '') as String,
        productId: (json['product_id'] ?? '') as String,
        productName: (json['product_name'] ?? '') as String,
        productPrice: (json['product_price'] as num?)?.toDouble(),
        productImagePath: json['product_image_path'] as String?,
      );
}
