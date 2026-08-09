import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../providers/catalogue_provider.dart';
import '../../theme/jros_colors.dart';
import 'collection_details_screen.dart';
import 'search_screen.dart';

// ============================================================================
// CATEGORIES SCREEN — backend-backed
// ============================================================================
// GET /customer/catalogue/categories returns the distinct category names
// only — no per-category item counts (there's no such field/endpoint), so
// the old mock's "1,240 Items" badges are dropped rather than invented.
// Icons are picked client-side by matching on the category name text (a
// cosmetic mapping, not data), falling back to a generic icon for anything
// unrecognized — real store-entered categories won't all match the old
// hardcoded 17-name list.
class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  static const Map<String, IconData> _iconByKeyword = {
    'gold': Icons.stars_rounded,
    'silver': Icons.motion_photos_on_outlined,
    'diamond': Icons.diamond_outlined,
    'coin': Icons.monetization_on_outlined,
    'bar': Icons.view_column_outlined,
    'bridal': Icons.workspace_premium_outlined,
    'ring': Icons.radio_button_unchecked_rounded,
    'chain': Icons.link_rounded,
    'necklace': Icons.all_inclusive_rounded,
    'mangalsutra': Icons.join_inner_rounded,
    'bracelet': Icons.watch_outlined,
    'anklet': Icons.adjust_rounded,
    'bangle': Icons.toll_rounded,
    'earring': Icons.auto_awesome_outlined,
    'pendant': Icons.wb_twilight_rounded,
    'kid': Icons.child_care_rounded,
    'men': Icons.man_rounded,
  };

  IconData _iconFor(String category) {
    final lower = category.toLowerCase();
    for (final entry in _iconByKeyword.entries) {
      if (lower.contains(entry.key)) return entry.value;
    }
    return Icons.category_outlined;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);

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
            tooltip: 'Search',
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
      body: categoriesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline,
                    color: JROSColors.danger, size: 36),
                const SizedBox(height: 12),
                Text(
                  err is ApiException
                      ? err.message
                      : 'Could not load categories.',
                  style:
                      const TextStyle(color: JROSColors.inkSoft, fontSize: 13),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => ref.invalidate(categoriesProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (categories) {
          if (categories.isEmpty) {
            return const Center(
              child: Text('No categories available yet.',
                  style: TextStyle(color: JROSColors.inkSoft, fontSize: 14)),
            );
          }
          return ListView.builder(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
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
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder:
                                (context, animation, secondaryAnimation) =>
                                    CollectionDetailsScreen(
                              category: category,
                              title: category,
                            ),
                            transitionsBuilder:
                                (context, animation, secondaryAnimation, child) {
                              return FadeTransition(
                                  opacity: animation, child: child);
                            },
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          children: [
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
                                  _iconFor(category),
                                  size: 32,
                                  color: JROSColors.gold.withValues(alpha: 0.6),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                category,
                                style: const TextStyle(
                                  color: JROSColors.ink,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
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
          );
        },
      ),
    );
  }
}
