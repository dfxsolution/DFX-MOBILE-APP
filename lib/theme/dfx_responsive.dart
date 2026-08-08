import 'package:flutter/material.dart';

import 'dfx_spacing.dart';

// ============================================================================
// DFX SOLUTION — RESPONSIVE HELPERS
// ============================================================================
// Breakpoints are by shortest-side width, which is what varies across
// Android phones/tablets regardless of orientation.
//   < 360   small phone   (e.g. Galaxy A-series compact, older budget phones)
//   360-399 medium phone  (most common Android width)
//   400-599 large phone   (phablets, modern flagships)
//   >= 600  tablet        (basic support — wider margins, capped content width)
enum DFXScreenSize { small, medium, large, tablet }

class DFXResponsive {
  static double _shortestSide(BuildContext context) =>
      MediaQuery.of(context).size.shortestSide;

  static DFXScreenSize screenSizeOf(BuildContext context) {
    final width = _shortestSide(context);
    if (width >= 600) return DFXScreenSize.tablet;
    if (width >= 400) return DFXScreenSize.large;
    if (width >= 360) return DFXScreenSize.medium;
    return DFXScreenSize.small;
  }

  static bool isTablet(BuildContext context) =>
      screenSizeOf(context) == DFXScreenSize.tablet;

  /// Horizontal page padding that scales down slightly on small phones (to
  /// avoid cramped content) and up on tablets (to avoid excessive empty
  /// space at full width being mistaken for margin).
  static double horizontalPadding(BuildContext context) {
    switch (screenSizeOf(context)) {
      case DFXScreenSize.small:
        return DFXSpacing.md;
      case DFXScreenSize.medium:
        return DFXSpacing.pageMargin;
      case DFXScreenSize.large:
        return DFXSpacing.pageMargin;
      case DFXScreenSize.tablet:
        return DFXSpacing.xl;
    }
  }

  /// Caps content width on tablets so single-column layouts don't stretch
  /// into unreadably wide lines; returns null (no cap) on phones.
  static double? maxContentWidth(BuildContext context) {
    return isTablet(context) ? 640 : null;
  }

  /// Font-size scale multiplier — nudges text down slightly on small phones
  /// to reduce overflow risk, matching the platform's own accessibility
  /// scaling philosophy rather than fighting it.
  static double fontScale(BuildContext context) {
    return screenSizeOf(context) == DFXScreenSize.small ? 0.94 : 1.0;
  }

  /// Wraps [child] with responsive horizontal page padding and, on tablets,
  /// centers a max-width column instead of letting content span edge to
  /// edge.
  static Widget page(BuildContext context, {required Widget child}) {
    final padding = EdgeInsets.symmetric(horizontal: horizontalPadding(context));
    final maxWidth = maxContentWidth(context);
    if (maxWidth == null) {
      return Padding(padding: padding, child: child);
    }
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
