import 'package:flutter/material.dart';

import '../../models/product_models.dart';
import '../../theme/jros_colors.dart';

// ----------------------------------------------------------------------------
// 3. PREMIUM PRODUCT DETAILS SCREEN (HERO & GALLERY)
// ----------------------------------------------------------------------------
class ProductDetailsHeroScreen extends StatefulWidget {
  final PremiumProductModel product;

  const ProductDetailsHeroScreen({super.key, required this.product});

  @override
  State<ProductDetailsHeroScreen> createState() =>
      _ProductDetailsHeroScreenState();
}

class _ProductDetailsHeroScreenState extends State<ProductDetailsHeroScreen> {
  final PageController _imageController = PageController();
  int _currentImageIndex = 0;
  bool _isWishlisted = false;

  @override
  void dispose() {
    _imageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JROSColors.cream,
      body: CustomScrollView(
        slivers: [
          // --- 1. PREMIUM HERO GALLERY (Swipe & Zoom) ---
          SliverAppBar(
            expandedHeight: 450.0,
            pinned: true,
            backgroundColor: JROSColors.paper,
            iconTheme: const IconThemeData(color: JROSColors.ink),
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.share_outlined),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Opening share options...')),
                  );
                },
              ),
              IconButton(
                icon: Icon(
                  _isWishlisted
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: _isWishlisted ? JROSColors.danger : JROSColors.ink,
                ),
                onPressed: () {
                  setState(() => _isWishlisted = !_isWishlisted);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(_isWishlisted
                          ? 'Added to Wishlist'
                          : 'Removed from Wishlist'),
                      backgroundColor: JROSColors.ink,
                    ),
                  );
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Swipeable Image Gallery
                  PageView.builder(
                    controller: _imageController,
                    onPageChanged: (index) {
                      setState(() {
                        _currentImageIndex = index;
                      });
                    },
                    itemCount: 3, // Mocking 3 images
                    itemBuilder: (context, index) {
                      return InteractiveViewer(
                        minScale: 1.0,
                        maxScale: 3.0,
                        child: Hero(
                          // Only animate the first image to prevent hero conflicts
                          tag: index == 0
                              ? 'product_hero_${widget.product.id}'
                              : 'gallery_image_$index',
                          child: Container(
                            decoration: const BoxDecoration(
                              color: JROSColors.cream,
                              border: Border(
                                  bottom: BorderSide(color: JROSColors.line)),
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.diamond_outlined,
                                      size: 140,
                                      color: JROSColors.gold
                                          .withValues(alpha: 0.15)),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Pinch to Zoom • Image ${index + 1}',
                                    style: TextStyle(
                                        color: JROSColors.inkSoft
                                            .withValues(alpha: 0.5),
                                        fontSize: 12),
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  // Gallery Page Indicators
                  Positioned(
                    bottom: 24,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        3,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _currentImageIndex == index ? 24 : 8,
                          height: 6,
                          decoration: BoxDecoration(
                            color: _currentImageIndex == index
                                ? JROSColors.gold
                                : JROSColors.line,
                            borderRadius: BorderRadius.circular(4),
                            boxShadow: _currentImageIndex == index
                                ? [
                                    BoxShadow(
                                        color: JROSColors.gold
                                            .withValues(alpha: 0.4),
                                        blurRadius: 4)
                                  ]
                                : [],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // --- 2. PRODUCT DETAILS BODY ---
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: JROSColors.paper,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & Basic Info
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                  color: JROSColors.goldDim,
                                  borderRadius: BorderRadius.circular(8)),
                              child: Text(
                                  '${widget.product.purity} ${widget.product.metal}',
                                  style: const TextStyle(
                                      color: JROSColors.gold,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold)),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: widget.product.isAvailable
                                    ? JROSColors.successBg
                                    : const Color(0xFFFDECEE),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                      widget.product.isAvailable
                                          ? Icons.check_circle
                                          : Icons.schedule,
                                      color: widget.product.isAvailable
                                          ? JROSColors.success
                                          : JROSColors.danger,
                                      size: 12),
                                  const SizedBox(width: 4),
                                  Text(
                                    widget.product.isAvailable
                                        ? 'In Stock'
                                        : 'Made to Order',
                                    style: TextStyle(
                                        color: widget.product.isAvailable
                                            ? JROSColors.success
                                            : JROSColors.danger,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(widget.product.name,
                            style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: JROSColors.ink,
                                height: 1.2)),
                        const SizedBox(height: 8),
                        Text('SKU: JROS-A${widget.product.id}982X',
                            style: const TextStyle(
                                fontSize: 13, color: Colors.grey)),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            const Icon(Icons.star_rounded,
                                color: JROSColors.gold, size: 20),
                            const SizedBox(width: 4),
                            Text(widget.product.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14)),
                            const SizedBox(width: 4),
                            const Text('(128 Reviews)',
                                style: TextStyle(
                                    color: JROSColors.inkSoft,
                                    fontSize: 12,
                                    decoration: TextDecoration.underline)),
                          ],
                        )
                      ],
                    ),
                  ),

                  // Quick Highlight Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Row(
                      children: [
                        _buildHighlightChip(Icons.scale_rounded, 'Weight',
                            widget.product.weight),
                        const SizedBox(width: 12),
                        _buildHighlightChip(
                            Icons.verified_outlined, 'Hallmark', 'BIS 916'),
                        const SizedBox(width: 12),
                        _buildHighlightChip(
                            Icons.diamond_outlined, 'Stones', 'VVS-EF'),
                        const SizedBox(width: 12),
                        _buildHighlightChip(Icons.handyman_outlined, 'MC',
                            widget.product.makingCharges),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Pricing Breakdown Card
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: JROSColors.ink,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                              color: JROSColors.gold.withValues(alpha: 0.15),
                              blurRadius: 20,
                              offset: const Offset(0, 8))
                        ],
                      ),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              children: [
                                _buildPriceRow('Metal Value', '₹2,90,000'),
                                const SizedBox(height: 12),
                                _buildPriceRow(
                                    'Making Charges (${widget.product.makingCharges})',
                                    '₹40,600'),
                                const SizedBox(height: 12),
                                _buildPriceRow('GST (3%)', '₹14,400'),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: const BoxDecoration(
                              color: JROSColors.ink2,
                              borderRadius: BorderRadius.only(
                                  bottomLeft: Radius.circular(24),
                                  bottomRight: Radius.circular(24)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Final Price',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold)),
                                Text(widget.product.price,
                                    style: const TextStyle(
                                        color: JROSColors.goldLight,
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Luxury Accordions (Details, Care, Certification)
                  _buildExpandableSection(
                    'Description',
                    'An exquisite piece of artistry, this ${widget.product.name.toLowerCase()} is crafted in ${widget.product.purity} ${widget.product.metal}. It embodies the perfect blend of traditional Indian craftsmanship and modern luxury, making it ideal for grand occasions.',
                    isInitiallyExpanded: true,
                  ),
                  _buildExpandableSection(
                    'Specifications',
                    '• Dimensions: 45cm Length, 2.5cm Drop\n• Stone Details: VVS-EF Quality Diamonds (0.50 ct)\n• Finish: Antique Matte\n• Clasp: Adjustable Hook',
                  ),
                  _buildExpandableSection(
                    'Care Instructions',
                    '• Store in a cool, dry place in the provided velvet box.\n• Keep away from perfumes, hairspray, and harsh chemicals.\n• Clean gently with a soft, lint-free cloth.',
                  ),
                  _buildExpandableSection(
                    'Certification',
                    'This product comes with a 100% authenticity guarantee. It features a BIS Hallmark engraving and an independent diamond grading certificate (if applicable).',
                  ),
                  const SizedBox(height: 32),

                  // Related Products
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text('You May Also Like',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: JROSColors.ink)),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 220,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      scrollDirection: Axis.horizontal,
                      itemCount: 4,
                      itemBuilder: (context, index) {
                        return _buildRelatedProductCard(index);
                      },
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          )
        ],
      ),

      // --- 3. BOTTOM ACTION BAR ---
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(
            20, 16, 20, 32), // Extra padding for bottom safe area
        decoration: BoxDecoration(
          color: JROSColors.paper,
          border: const Border(top: BorderSide(color: JROSColors.line)),
          boxShadow: [
            BoxShadow(
                color: JROSColors.ink.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -5))
          ],
        ),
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
                      content: Text('Redirecting to Store Appointment...')));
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

  Widget _buildHighlightChip(IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: JROSColors.cream,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: JROSColors.line),
      ),
      child: Row(
        children: [
          Icon(icon, size: 24, color: JROSColors.gold),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style:
                      const TextStyle(fontSize: 11, color: JROSColors.inkSoft)),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: JROSColors.ink)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 13)),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildExpandableSection(String title, String content,
      {bool isInitiallyExpanded = false}) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        initiallyExpanded: isInitiallyExpanded,
        tilePadding: const EdgeInsets.symmetric(horizontal: 24),
        title: Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: JROSColors.ink)),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(content,
                  style: const TextStyle(
                      color: JROSColors.inkSoft, fontSize: 13, height: 1.5)),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Divider(color: JROSColors.line, height: 1),
          )
        ],
      ),
    );
  }

  Widget _buildRelatedProductCard(int index) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: JROSColors.paper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: JROSColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Container(
              decoration: const BoxDecoration(
                color: JROSColors.cream,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Center(
                  child: Icon(Icons.diamond_outlined,
                      color: JROSColors.gold.withValues(alpha: 0.3), size: 32)),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Similar Design ${index + 1}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  const Text('₹1,45,000',
                      style: TextStyle(
                          color: JROSColors.gold,
                          fontWeight: FontWeight.bold,
                          fontSize: 13)),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
