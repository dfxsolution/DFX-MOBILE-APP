// Mirrors GET /customer/home-banner's CustomerBannerResponse.
class PromotionBannerModel {
  final String id;
  final String title;
  final String? subtitle;
  final String? description;
  final String? imageUrl;
  final String? buttonText;
  final String? buttonLink;
  final String? backgroundColor;
  final String? textColor;
  final String? storeName;
  final String? storeLogoUrl;

  const PromotionBannerModel({
    required this.id,
    required this.title,
    this.subtitle,
    this.description,
    this.imageUrl,
    this.buttonText,
    this.buttonLink,
    this.backgroundColor,
    this.textColor,
    this.storeName,
    this.storeLogoUrl,
  });

  factory PromotionBannerModel.fromJson(Map<String, dynamic> json) => PromotionBannerModel(
        id: json['id'] as String,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String?,
        description: json['description'] as String?,
        imageUrl: json['image_url'] as String?,
        buttonText: json['button_text'] as String?,
        buttonLink: json['button_link'] as String?,
        backgroundColor: json['background_color'] as String?,
        textColor: json['text_color'] as String?,
        storeName: json['store_name'] as String?,
        storeLogoUrl: json['store_logo_url'] as String?,
      );
}
