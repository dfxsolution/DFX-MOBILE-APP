import 'package:flutter/material.dart';

// ============================================================================
// DFX SOLUTION — REUSABLE BUTTON
// ============================================================================
// Thin wrapper over the themed ElevatedButton/OutlinedButton so new screens
// get consistent sizing/loading state without repeating boilerplate. Not
// retrofitted onto existing screens in this pass (see module report).
class DFXButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool outlined;
  final IconData? icon;

  const DFXButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.outlined = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
              Text(label),
            ],
          );

    final pressHandler = isLoading ? null : onPressed;
    return SizedBox(
      width: double.infinity,
      child: outlined
          ? OutlinedButton(onPressed: pressHandler, child: child)
          : ElevatedButton(onPressed: pressHandler, child: child),
    );
  }
}
