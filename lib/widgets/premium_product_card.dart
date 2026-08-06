import 'package:flutter/material.dart';

import '../models/product_models.dart';
import '../theme/jros_colors.dart';

// ----------------------------------------------------------------------------
// 1. THE LUXURY PRODUCT CARD COMPONENT
// ----------------------------------------------------------------------------
class PremiumProductCard extends StatelessWidget {
  final PremiumProductModel product;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onViewDetails;

  const PremiumProductCard({
    super.key,
    required this.product,
    required this.onFavoriteToggle,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: JROSColors.paper,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: JROSColors.line),
        boxShadow: [
          BoxShadow(
            color: JROSColors.ink.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- HERO IMAGE SECTION ---
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: Stack(
              children: [
                // Hero Widget for smooth transition
                Hero(
                  tag: 'product_hero_${product.id}',
                  child: Container(
                    height: 260,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: JROSColors.cream, // Placeholder background
                    ),
                    child: Center(
                      child: Icon(
                        Icons.diamond_outlined,
                        size: 80,
                        color: JROSColors.gold.withValues(alpha: 0.2),
                      ),
                    ),
                  ),
                ),

                // Availability Badge
                Positioned(
                  top: 16,
                  left: 16,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                        color: product.isAvailable
                            ? JROSColors.successBg
                            : const Color(0xFFFDECEE),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: product.isAvailable
                                ? JROSColors.success.withValues(alpha: 0.3)
                                : JROSColors.danger.withValues(alpha: 0.3))),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          product.isAvailable
                              ? Icons.check_circle
                              : Icons.schedule,
                          color: product.isAvailable
                              ? JROSColors.success
                              : JROSColors.danger,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          product.isAvailable ? 'In Stock' : 'Made to Order',
                          style: TextStyle(
                            color: product.isAvailable
                                ? JROSColors.success
                                : JROSColors.danger,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Wishlist Button
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    decoration: BoxDecoration(
                      color: JROSColors.paper.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.favorite_border_rounded,
                          color: JROSColors.inkSoft),
                      onPressed: onFavoriteToggle,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // --- DETAILS SECTION ---
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: JROSColors.ink,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            color: JROSColors.gold, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          product.rating.toStringAsFixed(1),
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 13),
                        )
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 16),

                // Specs Chips
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildSpecChip(Icons.auto_awesome,
                        '${product.purity} ${product.metal}'),
                    _buildSpecChip(Icons.scale_rounded, product.weight),
                    _buildSpecChip(
                        Icons.handyman_rounded, 'MC: ${product.makingCharges}'),
                  ],
                ),
                const SizedBox(height: 24),
                const Divider(color: JROSColors.line, height: 1),
                const SizedBox(height: 20),

                // Bottom Price & Action Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Current Value',
                            style: TextStyle(
                                color: JROSColors.inkSoft, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(
                          product.price,
                          style: const TextStyle(
                            color: JROSColors.ink,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: JROSColors.gold,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: onViewDetails,
                      child: const Text('View Details',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14)),
                    )
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSpecChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: JROSColors.cream,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: JROSColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: JROSColors.gold),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: JROSColors.inkSoft,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
