import 'package:flutter/material.dart';

import 'dfx_colors.dart';

// ============================================================================
// DESIGN SYSTEM TOKENS & COLOR PALETTE
// ============================================================================
// Re-points every existing token name at the canonical DFX Solution palette
// (see dfx_colors.dart) — every screen already reads JROSColors.*, so
// changing the values here re-skins the whole app without per-screen edits.
class JROSColors {
  static const Color ink = DFXColors.navy;
  static const Color ink2 = DFXColors.navySoft;
  static const Color inkSoft = DFXColors.slate;
  static const Color gold = DFXColors.blue;
  static const Color goldLight = DFXColors.blueLight;
  static const Color goldDim = DFXColors.blueTint;
  static const Color cream = DFXColors.surface;
  static const Color paper = DFXColors.white;
  static const Color line = DFXColors.border;
  static const Color success = DFXColors.success;
  static const Color successBg = DFXColors.successBg;
  static const Color warning = DFXColors.warning;
  static const Color danger = DFXColors.danger;
}
