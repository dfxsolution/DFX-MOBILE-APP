import 'package:flutter/material.dart';

// ============================================================================
// DFX SOLUTION — CANONICAL COLOR PALETTE
// ============================================================================
// Modern SaaS: white background, deep navy primary, blue accent, soft gray
// surfaces. This is the single source of truth for color — JROSColors below
// re-points its existing token names at these values, so every screen that
// already references JROSColors.* re-skins automatically with no per-screen
// changes.
class DFXColors {
  static const Color navy = Color(0xFF0F1E3D);
  static const Color navySoft = Color(0xFF1B2C4F);
  static const Color slate = Color(0xFF5B6472);
  static const Color blue = Color(0xFF2F6FED);
  static const Color blueLight = Color(0xFF6C9BFF);
  static const Color blueTint = Color(0x1F2F6FED);
  static const Color white = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF5F7FA);
  static const Color border = Color(0xFFE2E8F0);
  static const Color success = Color(0xFF16A34A);
  static const Color successBg = Color(0xFFE8F7EE);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFDC2626);
}
