// ============================================================================
// DASHBOARD MODEL
// ============================================================================
// Mirrors the backend's DashboardResponse (GET /customer/dashboard). Only the
// fields the home screen actually renders are kept as typed properties;
// everything else in the response is simply unused, not dropped by the API.
class DashboardData {
  final double? goldRate24k;
  // Populated only once Module 31 (live market rate sync) resolves a rate
  // for this tenant — null on the pre-Module-31 manual-entry path.
  final double? silverRate999;
  final int activeEnrollmentCount;
  final double totalInvested;
  final double totalGoldGrams;
  final int pendingPaymentCount;

  final int? unreadNotificationCount;

  const DashboardData({
    this.goldRate24k,
    this.silverRate999,
    required this.activeEnrollmentCount,
    required this.totalInvested,
    required this.totalGoldGrams,
    required this.pendingPaymentCount,
    this.unreadNotificationCount,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    final goldRate = json['gold_rate'];
    final schemes = json['schemes'] as Map<String, dynamic>? ?? const {};
    final payments = json['payments'] as Map<String, dynamic>? ?? const {};
    final notifications =
        json['notifications'] as Map<String, dynamic>? ?? const {};

    return DashboardData(
      goldRate24k: goldRate is Map<String, dynamic>
          ? (goldRate['rate_24k'] as num?)?.toDouble()
          : null,
      silverRate999: goldRate is Map<String, dynamic>
          ? (goldRate['silver_999'] as num?)?.toDouble()
          : null,
      activeEnrollmentCount:
          (schemes['active_enrollment_count'] as num?)?.toInt() ?? 0,
      totalInvested: (schemes['total_invested'] as num?)?.toDouble() ?? 0.0,
      totalGoldGrams:
          (schemes['total_gold_accumulated_grams'] as num?)?.toDouble() ??
              0.0,
      pendingPaymentCount: (payments['pending_count'] as num?)?.toInt() ?? 0,
      unreadNotificationCount:
          (notifications['unread_count'] as num?)?.toInt(),
    );
  }
}
