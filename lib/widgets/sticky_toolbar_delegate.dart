import 'package:flutter/material.dart';

import '../theme/jros_colors.dart';

// ============================================================================
// CUSTOM STICKY TOOLBAR DELEGATE
// ============================================================================
class _StickyToolbarDelegate extends SliverPersistentHeaderDelegate {
  final bool isGridView;
  final VoidCallback onToggleLayout;
  final VoidCallback onSort;
  final VoidCallback onFilter;

  _StickyToolbarDelegate({
    required this.isGridView,
    required this.onToggleLayout,
    required this.onSort,
    required this.onFilter,
  });

  @override
  double get minExtent => 60.0;
  @override
  double get maxExtent => 60.0;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    // Add shadow when scrolled
    final double elevation = shrinkOffset > 0 ? 4.0 : 0.0;

    return Material(
      color: JROSColors.paper,
      elevation: elevation,
      shadowColor: JROSColors.ink.withValues(alpha: 0.1),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: JROSColors.line)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Sort & Filter
            Row(
              children: [
                TextButton.icon(
                  onPressed: onSort,
                  icon: const Icon(Icons.swap_vert_rounded,
                      size: 18, color: JROSColors.ink),
                  label: const Text('Sort',
                      style: TextStyle(
                          color: JROSColors.ink,
                          fontWeight: FontWeight.bold,
                          fontSize: 13)),
                ),
                Container(
                    width: 1,
                    height: 20,
                    color: JROSColors.line,
                    margin: const EdgeInsets.symmetric(horizontal: 8)),
                TextButton.icon(
                  onPressed: onFilter,
                  icon: const Icon(Icons.filter_list_rounded,
                      size: 18, color: JROSColors.ink),
                  label: const Text('Filter',
                      style: TextStyle(
                          color: JROSColors.ink,
                          fontWeight: FontWeight.bold,
                          fontSize: 13)),
                ),
              ],
            ),
            // Layout Toggle
            IconButton(
              onPressed: onToggleLayout,
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Icon(
                  isGridView
                      ? Icons.view_agenda_rounded
                      : Icons.grid_view_rounded,
                  key: ValueKey<bool>(isGridView),
                  color: JROSColors.inkSoft,
                  size: 22,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _StickyToolbarDelegate oldDelegate) {
    return isGridView != oldDelegate.isGridView;
  }
}
