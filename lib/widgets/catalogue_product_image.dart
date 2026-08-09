import 'package:flutter/material.dart';

import '../config/env.dart';
import '../theme/jros_colors.dart';

/// Renders a product image from its backend-relative `storage_path`, or the
/// same diamond-icon placeholder every mock product card already used when
/// there's no path (kept identical so screens don't visually jump depending
/// on whether a given product has a real photo uploaded yet).
///
/// No caching layer (e.g. `cached_network_image`) is added here — plain
/// `Image.network` re-fetches on scroll. Flagged as a follow-up, not fixed
/// in this pass, to keep this change to "wire real data" rather than adding
/// a new dependency.
class CatalogueProductImage extends StatelessWidget {
  final String? storagePath;
  final double iconSize;
  final BorderRadius? borderRadius;

  const CatalogueProductImage({
    super.key,
    required this.storagePath,
    this.iconSize = 40,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final path = storagePath;
    final placeholder = Center(
      child: Icon(Icons.diamond_outlined,
          size: iconSize, color: JROSColors.gold.withValues(alpha: 0.2)),
    );

    if (path == null || path.isEmpty) {
      return borderRadius != null
          ? ClipRRect(borderRadius: borderRadius!, child: placeholder)
          : placeholder;
    }

    final url = '${Env.mediaBaseUrl}/media/${Uri.encodeFull(path)}';
    // BoxFit.contain, not .cover — this renders the actual product photo
    // (grid card, wishlist card, product detail hero), so it must never
    // crop the piece regardless of whether the source photo is portrait,
    // landscape, or square. The surrounding container's own background
    // fills any letterboxed space.
    final image = Container(
      color: JROSColors.paper,
      alignment: Alignment.center,
      child: Image.network(
        url,
        fit: BoxFit.contain,
        width: double.infinity,
        height: double.infinity,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => placeholder,
      ),
    );

    return borderRadius != null
        ? ClipRRect(borderRadius: borderRadius!, child: image)
        : image;
  }
}
