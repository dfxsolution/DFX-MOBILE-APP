import 'package:flutter/material.dart';

import '../../models/product_models.dart';
import '../../theme/jros_colors.dart';
import '../../widgets/premium_product_card.dart';
import 'product_details_screen.dart';

// ----------------------------------------------------------------------------
// 2. PRODUCT SHOWCASE LIST (To display the cards)
// ----------------------------------------------------------------------------
class ProductShowcaseScreen extends StatelessWidget {
  const ProductShowcaseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<PremiumProductModel> products = [
      PremiumProductModel(
          id: '1',
          name: 'Royal Antique Lakshmi Haar',
          metal: 'Gold',
          purity: '22K',
          weight: '45.50 g',
          makingCharges: '14%',
          price: '₹3,45,000',
          isAvailable: true,
          rating: 4.8),
      PremiumProductModel(
          id: '2',
          name: 'Diamond Solitaire Ring',
          metal: 'Gold',
          purity: '18K',
          weight: '4.20 g',
          makingCharges: '10%',
          price: '₹48,500',
          isAvailable: false,
          rating: 4.9),
      PremiumProductModel(
          id: '3',
          name: 'Classic Rope Chain',
          metal: 'Gold',
          purity: '24K',
          weight: '12.00 g',
          makingCharges: '8%',
          price: '₹1,25,000',
          isAvailable: true,
          rating: 4.5),
    ];

    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Premium Collection',
            style: TextStyle(
                color: JROSColors.ink,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
        backgroundColor: JROSColors.cream,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: JROSColors.ink),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20.0),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return PremiumProductCard(
            product: product,
            onFavoriteToggle: () {
              ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${product.name} added to Wishlist')));
            },
            onViewDetails: () {
              // Trigger Hero Animation by pushing the details screen
              Navigator.push(
                context,
                PageRouteBuilder(
                  transitionDuration: const Duration(milliseconds: 600),
                  pageBuilder: (_, __, ___) =>
                      ProductDetailsHeroScreen(product: product),
                  transitionsBuilder: (_, animation, __, child) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
