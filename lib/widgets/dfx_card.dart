import 'package:flutter/material.dart';

import '../theme/dfx_colors.dart';
import '../theme/dfx_spacing.dart';

// ============================================================================
// DFX SOLUTION — REUSABLE CARD SURFACE
// ============================================================================
// Standard white card on the soft-gray scaffold, with consistent radius,
// border, and padding. Not retrofitted onto existing screens in this pass.
class DFXCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const DFXCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(DFXSpacing.md),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      decoration: BoxDecoration(
        color: DFXColors.white,
        borderRadius: BorderRadius.circular(DFXRadius.lg),
        border: Border.all(color: DFXColors.border),
      ),
      child: Padding(padding: padding, child: child),
    );

    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(DFXRadius.lg),
        onTap: onTap,
        child: content,
      ),
    );
  }
}
