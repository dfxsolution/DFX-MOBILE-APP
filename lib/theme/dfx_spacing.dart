// ============================================================================
// DFX SOLUTION — CENTRALIZED SPACING SYSTEM
// ============================================================================
// Use these instead of hardcoded EdgeInsets/SizedBox values in new and
// updated screens. Existing screens are not migrated in this pass (see
// module report) — replace opportunistically when a screen is next touched.
class DFXSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// Standard horizontal page padding (non-responsive default).
  static const double pageMargin = 20;

  /// Vertical gap between stacked elements within a section.
  static const double vertical = 12;

  /// Gap between cards in a list/grid.
  static const double cardSpacing = 12;

  /// Gap between distinct page sections.
  static const double sectionSpacing = 24;
}

class DFXRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double pill = 999;
}
