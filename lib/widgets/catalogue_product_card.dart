import 'package:flutter/material.dart';

import '../models/catalogue_api_models.dart';
import '../theme/jros_colors.dart';
import 'catalogue_product_image.dart';

// ============================================================================
// SHARED PRODUCT CARDS — backend-backed
// ============================================================================
// Used by CatalogueScreen, CollectionDetailsScreen (now the real category
// browser), and JewellerySearchScreen, so the three don't each hand-roll a
// near-identical card bound to different mock model shapes. No star-rating
// badge or wishlist heart here — neither field exists on
// CustomerProductListItem; a wishlist toggle belongs on Product Details once
// Module 7 wires the real wishlist endpoints, not duplicated across every
// card as inert decoration.
String formatCataloguePrice(double? amount) {
  if (amount == null) return 'Price on request';
  final rounded = amount.round();
  final digits = rounded.abs().toString();
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    final posFromEnd = digits.length - i;
    if (i > 0 && posFromEnd == 3) {
      buffer.write(',');
    } else if (i > 0 && posFromEnd > 3 && (posFromEnd - 3) % 2 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return '₹${rounded < 0 ? '-' : ''}$buffer';
}

class CatalogueProductGridCard extends StatelessWidget {
  final CustomerProductModel product;
  final VoidCallback onTap;

  const CatalogueProductGridCard(
      {super.key, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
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
              child: CatalogueProductImage(
                storagePath: product.primaryImagePath,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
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
                      if ((product.purity ?? '').isNotEmpty)
                        Text(
                          '${product.purity} ${product.category ?? ''}'.trim(),
                          style: const TextStyle(
                              fontSize: 11, color: JROSColors.inkSoft),
                        ),
                      if (product.weightGrams != null)
                        Text(
                          'Wt: ${product.weightGrams!.toStringAsFixed(2)} g',
                          style: const TextStyle(
                              fontSize: 11, color: JROSColors.inkSoft),
                        ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formatCataloguePrice(product.price),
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
                            backgroundColor: JROSColors.gold,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                            padding: EdgeInsets.zero,
                          ),
                          onPressed: onTap,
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

class CatalogueProductListCard extends StatelessWidget {
  final CustomerProductModel product;
  final VoidCallback onTap;

  const CatalogueProductListCard(
      {super.key, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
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
          SizedBox(
            width: 120,
            height: double.infinity,
            child: CatalogueProductImage(
              storagePath: product.primaryImagePath,
              borderRadius:
                  const BorderRadius.horizontal(left: Radius.circular(20)),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(product.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: JROSColors.ink),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  Row(
                    children: [
                      if ((product.purity ?? '').isNotEmpty)
                        Text(
                            '${product.purity} ${product.category ?? ''}'
                                .trim(),
                            style: const TextStyle(
                                fontSize: 11, color: JROSColors.inkSoft)),
                      if (product.weightGrams != null) ...[
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 6.0),
                          child: Text('•',
                              style: TextStyle(color: JROSColors.line)),
                        ),
                        Text('Wt: ${product.weightGrams!.toStringAsFixed(2)} g',
                            style: const TextStyle(
                                fontSize: 11, color: JROSColors.inkSoft)),
                      ],
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(formatCataloguePrice(product.price),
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
                          onPressed: onTap,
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
