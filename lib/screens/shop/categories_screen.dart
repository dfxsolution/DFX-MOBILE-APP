import 'package:flutter/material.dart';

import '../../theme/jros_colors.dart';
import 'search_screen.dart';

// ============================================================================
// PREMIUM CATEGORIES SCREEN (NEW ADDITION)
// ============================================================================
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // List of categories with mock product counts and tailored icons
    final List<Map<String, dynamic>> categories = [
      {'name': 'Gold Jewellery', 'count': '1,240', 'icon': Icons.stars_rounded},
      {
        'name': 'Silver Jewellery',
        'count': '850',
        'icon': Icons.motion_photos_on_outlined
      },
      {
        'name': 'Diamond Jewellery',
        'count': '420',
        'icon': Icons.diamond_outlined
      },
      {'name': 'Coins', 'count': '120', 'icon': Icons.monetization_on_outlined},
      {'name': 'Bars', 'count': '45', 'icon': Icons.view_column_outlined},
      {
        'name': 'Bridal',
        'count': '340',
        'icon': Icons.workspace_premium_outlined
      },
      {
        'name': 'Rings',
        'count': '560',
        'icon': Icons.radio_button_unchecked_rounded
      },
      {'name': 'Chains', 'count': '410', 'icon': Icons.link_rounded},
      {
        'name': 'Necklaces',
        'count': '290',
        'icon': Icons.all_inclusive_rounded
      },
      {'name': 'Mangalsutra', 'count': '150', 'icon': Icons.join_inner_rounded},
      {'name': 'Bracelets', 'count': '210', 'icon': Icons.watch_outlined},
      {'name': 'Anklets', 'count': '180', 'icon': Icons.adjust_rounded},
      {'name': 'Bangles', 'count': '320', 'icon': Icons.toll_rounded},
      {'name': 'Earrings', 'count': '680', 'icon': Icons.auto_awesome_outlined},
      {'name': 'Pendants', 'count': '430', 'icon': Icons.wb_twilight_rounded},
      {
        'name': 'Kids Jewellery',
        'count': '190',
        'icon': Icons.child_care_rounded
      },
      {'name': 'Men Jewellery', 'count': '110', 'icon': Icons.man_rounded},
    ];

    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('All Categories',
            style: TextStyle(
                color: JROSColors.ink,
                fontSize: 18,
                fontWeight: FontWeight.bold)),
        backgroundColor: JROSColors.cream,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: JROSColors.ink),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () {
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) =>
                      const JewellerySearchScreen(),
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                ),
              );
            },
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Container(
              decoration: BoxDecoration(
                color: JROSColors.paper,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: JROSColors.line),
                boxShadow: [
                  BoxShadow(
                    color: JROSColors.ink.withValues(alpha: 0.03),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  splashColor: JROSColors.goldDim,
                  highlightColor: JROSColors.goldDim.withValues(alpha: 0.1),
                  onTap: () {
                    // Navigate to product listing page for this category
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Opening ${category['name']}...'),
                        backgroundColor: JROSColors.ink,
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        // Premium Image Placeholder
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: LinearGradient(
                              colors: [
                                JROSColors.cream,
                                JROSColors.goldDim.withValues(alpha: 0.3)
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            border: Border.all(color: JROSColors.line),
                          ),
                          child: Center(
                            child: Icon(
                              category['icon'],
                              size: 32,
                              color: JROSColors.gold.withValues(alpha: 0.6),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                category['name'],
                                style: const TextStyle(
                                  color: JROSColors.ink,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: JROSColors.cream,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: JROSColors.line),
                                ),
                                child: Text(
                                  '${category['count']} Items',
                                  style: const TextStyle(
                                    color: JROSColors.inkSoft,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Arrow Icon
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: JROSColors.cream,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.chevron_right_rounded,
                            color: JROSColors.gold,
                            size: 24,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
