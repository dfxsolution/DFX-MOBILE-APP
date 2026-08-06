import 'package:flutter/material.dart';

import '../../models/product_models.dart';
import '../../theme/jros_colors.dart';

// ============================================================================
// PREMIUM WISHLIST SCREEN (NEW ADDITION)
// ============================================================================

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  // Using the PremiumProductModel from the previous step
  List<PremiumProductModel> _wishlistItems = [];

  @override
  void initState() {
    super.initState();
    _loadMockWishlist();
  }

  void _loadMockWishlist() {
    // Populate with some initial mock data
    _wishlistItems = [
      PremiumProductModel(
        id: 'W1',
        name: 'Royal Antique Lakshmi Haar',
        metal: 'Gold',
        purity: '22K',
        weight: '45.50 g',
        makingCharges: '14%',
        price: '₹3,45,000',
        isAvailable: true,
        rating: 4.8,
      ),
      PremiumProductModel(
        id: 'W2',
        name: 'Diamond Solitaire Ring',
        metal: 'Gold',
        purity: '18K',
        weight: '4.20 g',
        makingCharges: '10%',
        price: '₹48,500',
        isAvailable: false,
        rating: 4.9,
      ),
      PremiumProductModel(
        id: 'W3',
        name: 'Silver Payal Set',
        metal: 'Silver',
        purity: '925',
        weight: '85.00 g',
        makingCharges: '15%',
        price: '₹9,800',
        isAvailable: true,
        rating: 4.2,
      ),
    ];
  }

  void _removeItem(int index) {
    final removedItem = _wishlistItems[index];
    setState(() {
      _wishlistItems.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${removedItem.name} removed from Wishlist'),
        backgroundColor: JROSColors.ink,
        action: SnackBarAction(
          label: 'Undo',
          textColor: JROSColors.gold,
          onPressed: () {
            setState(() {
              _wishlistItems.insert(index, removedItem);
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('My Wishlist',
                style: TextStyle(
                    color: JROSColors.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            Text('${_wishlistItems.length} Items Saved',
                style: const TextStyle(
                    color: JROSColors.inkSoft,
                    fontSize: 12,
                    fontWeight: FontWeight.normal)),
          ],
        ),
        backgroundColor: JROSColors.cream,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: JROSColors.ink),
        actions: [
          if (_wishlistItems.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.share_outlined, color: JROSColors.ink),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Preparing Wishlist to share...')),
                );
              },
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: _wishlistItems.isEmpty ? _buildEmptyState() : _buildWishlistGrid(),
      bottomNavigationBar:
          _wishlistItems.isEmpty ? null : _buildBottomActionBar(),
    );
  }

  // ==========================================================================
  // EMPTY STATE
  // ==========================================================================
  Widget _buildEmptyState() {
    return Center(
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
                border: Border.all(color: JROSColors.line),
              ),
              child: const Icon(Icons.favorite_border_rounded,
                  size: 64, color: JROSColors.inkSoft),
            ),
            const SizedBox(height: 24),
            const Text(
              'Your Wishlist is Empty',
              style: TextStyle(
                  color: JROSColors.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Save your favorite jewellery pieces here to review them later or book a store visit to try them on.',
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
              onPressed: () => Navigator.pop(context),
              child: const Text('Explore Catalogue',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // WISHLIST GRID
  // ==========================================================================
  Widget _buildWishlistGrid() {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.50, // Taller cards to fit details and buttons
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: _wishlistItems.length,
      itemBuilder: (context, index) {
        final item = _wishlistItems[index];
        return _buildWishlistCard(item, index);
      },
    );
  }

  Widget _buildWishlistCard(PremiumProductModel product, int index) {
    return Container(
      decoration: BoxDecoration(
        color: JROSColors.paper,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: JROSColors.line),
        boxShadow: [
          BoxShadow(
            color: JROSColors.ink.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Area
          Expanded(
            flex: 5,
            child: Container(
              decoration: const BoxDecoration(
                color: JROSColors.cream,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Icon(Icons.diamond_outlined,
                        size: 40,
                        color: JROSColors.gold.withValues(alpha: 0.2)),
                  ),
                  // Remove Button
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => _removeItem(index),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: JROSColors.paper.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                          border: Border.all(color: JROSColors.line),
                        ),
                        child: const Icon(Icons.close_rounded,
                            size: 16, color: JROSColors.inkSoft),
                      ),
                    ),
                  ),
                  // Availability Badge
                  if (!product.isAvailable)
                    Positioned(
                      bottom: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDECEE),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                              color: JROSColors.danger.withValues(alpha: 0.3)),
                        ),
                        child: const Text('Made to Order',
                            style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: JROSColors.danger)),
                      ),
                    )
                ],
              ),
            ),
          ),
          // Details Area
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
                      Text(
                        '${product.purity} ${product.metal}',
                        style: const TextStyle(
                            fontSize: 11, color: JROSColors.inkSoft),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Wt: ${product.weight}',
                        style: const TextStyle(
                            fontSize: 11, color: JROSColors.inkSoft),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.price,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: JROSColors.ink),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 36,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                JROSColors.ink, // Turns the button Black
                            foregroundColor:
                                Colors.white, // Turns the text White
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(
                                      'Booking visit for ${product.name}...')),
                            );
                          },
                          child: const Text('Book Visit',
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.bold)),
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

  // ==========================================================================
  // BOTTOM ACTION BAR
  // ==========================================================================
  Widget _buildBottomActionBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: BoxDecoration(
        color: JROSColors.paper,
        border: const Border(top: BorderSide(color: JROSColors.line)),
        boxShadow: [
          BoxShadow(
            color: JROSColors.ink.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          )
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: JROSColors.ink,
                  side: const BorderSide(color: JROSColors.line, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Opening WhatsApp Enquiry...')));
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.chat_bubble_outline_rounded, size: 18),
                    SizedBox(width: 8),
                    Text('Enquire',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: JROSColors.gold,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  shadowColor: JROSColors.gold.withValues(alpha: 0.5),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content:
                          Text('Booking Visit for all Wishlist items...')));
                },
                child: const Text('Book Store Visit',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
