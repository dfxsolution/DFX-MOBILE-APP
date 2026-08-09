import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/dashboard_model.dart';
import '../../models/notification_api_model.dart';
import '../../models/user_model.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/promotion_provider.dart';
import '../../theme/dfx_responsive.dart';
import '../../theme/dfx_spacing.dart';
import '../../theme/jros_colors.dart';
import '../payments/payments_screen.dart';
import '../profile/profile_screen.dart';
import '../schemes/digital_passbook_screen.dart';
import '../schemes/schemes_list_screen.dart';
import 'branch_locator_screen.dart';
import 'live_rates_screen.dart';
import 'refer_earn_screen.dart';

/// Indian-style thousands separator (e.g. 78500 -> "78,500"), matching the
/// formatting the previous hardcoded mock values already used. No `intl`
/// dependency added for one call site.
String _formatAmount(double amount) {
  final rounded = amount.round();
  final digits = rounded.abs().toString();
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    final posFromEnd = digits.length - i;
    if (i > 0 && posFromEnd == 3) {
      buffer.write(',');
    } else if (i > 0 && posFromEnd > 3 && (posFromEnd - 3) % 2 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return (rounded < 0 ? '-' : '') + buffer.toString();
}

// ============================================================================
// 7.1 CUSTOMER HOME DASHBOARD
// ============================================================================
class CustomerHomeScreen extends ConsumerWidget {
  final UserModel user;
  const CustomerHomeScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(dashboardProvider);
    final DashboardData? dashboard = dashboardAsync.valueOrNull;
    final bool isDashboardLoading = dashboardAsync.isLoading;

    // Gold and silver both carry real backend values once Module 31 (live
    // market rate sync) is active for the tenant; both fall back to "—/g"
    // (not a fabricated number) when neither the manual daily-entry path
    // nor Module 31 has a rate yet. The "▲ +1.25%"/"▲ +0.80%" change figures
    // below still have no backend equivalent — daily % change needs a
    // second historical data point the dashboard endpoint doesn't provide —
    // and are left as a disclosed gap, not fabricated.
    final String goldRateText = dashboard?.goldRate24k != null
        ? '₹${_formatAmount(dashboard!.goldRate24k!)} /g'
        : (isDashboardLoading ? 'Loading…' : '— /g');
    final String silverRateText = dashboard?.silverRate999 != null
        ? '₹${_formatAmount(dashboard!.silverRate999!)} /g'
        : (isDashboardLoading ? 'Loading…' : '— /g');

    final String investedText =
        dashboard != null ? '₹${_formatAmount(dashboard.totalInvested)}' : '—';
    final String weightText = dashboard != null
        ? 'Total Weight: ${dashboard.totalGoldGrams.toStringAsFixed(3)} g'
        : (isDashboardLoading ? 'Loading…' : 'Total Weight: — g');
    final String paymentsLineText = dashboard != null
        ? (dashboard.pendingPaymentCount > 0
            ? '${dashboard.pendingPaymentCount} payment${dashboard.pendingPaymentCount == 1 ? '' : 's'} pending'
            : 'No pending payments')
        : (isDashboardLoading ? 'Loading payment status…' : '');

    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        backgroundColor: JROSColors.cream,
        elevation: 0.5,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: JROSColors.ink,
              ),
              child: const Center(
                child: Text(
                  'JR',
                  style: TextStyle(
                    color: JROSColors.goldLight,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                user.jewelleryProvider.isEmpty
                    ? 'DFX Solution'
                    : user.jewelleryProvider,
                style: const TextStyle(
                  color: JROSColors.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          Consumer(builder: (context, ref, _) {
            final unreadAsync = ref.watch(unreadNotificationCountProvider);
            final unread = unreadAsync.valueOrNull ?? 0;
            return IconButton(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    unread > 0
                        ? Icons.notifications_active
                        : Icons.notifications_none,
                    color: JROSColors.ink,
                  ),
                  if (unread > 0)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 3, vertical: 3),
                        decoration: const BoxDecoration(
                          color: JROSColors.danger,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 14,
                          minHeight: 14,
                        ),
                        child: Text(
                          unread > 9 ? '9+' : '$unread',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: JROSColors.cream,
                    title: const Text('Notifications',
                        style: TextStyle(
                            color: JROSColors.ink,
                            fontWeight: FontWeight.bold,
                            fontSize: 18)),
                    content: SizedBox(
                      width: double.maxFinite,
                      height: 300,
                      child: Consumer(builder: (context, ref, _) {
                        final notificationsAsync =
                            ref.watch(notificationsProvider);
                        return notificationsAsync.when(
                          loading: () =>
                              const Center(child: CircularProgressIndicator()),
                          error: (err, _) => const Center(
                              child: Text('Could not load notifications',
                                  style: TextStyle(color: JROSColors.inkSoft))),
                          data: (items) => items.isEmpty
                              ? const Center(
                                  child: Text('No new notifications',
                                      style:
                                          TextStyle(color: JROSColors.inkSoft)))
                              : ListView.builder(
                                  itemCount: items.length,
                                  itemBuilder: (context, index) {
                                    final NotificationModel n = items[index];
                                    return ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      leading: Icon(Icons.info_outline,
                                          color: n.isRead
                                              ? JROSColors.inkSoft
                                              : JROSColors.gold),
                                      title: Text(n.title,
                                          style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: n.isRead
                                                  ? FontWeight.normal
                                                  : FontWeight.bold,
                                              color: JROSColors.ink)),
                                      subtitle: Text(n.message,
                                          style: const TextStyle(
                                              fontSize: 12,
                                              color: JROSColors.inkSoft)),
                                      onTap: n.isRead
                                          ? null
                                          : () => ref
                                              .read(notificationActionsProvider
                                                  .notifier)
                                              .markAsRead(n.id),
                                    );
                                  },
                                ),
                        );
                      }),
                    ),
                    actions: [
                      Consumer(builder: (context, ref, _) {
                        return TextButton(
                          onPressed: () => ref
                              .read(notificationActionsProvider.notifier)
                              .markAllAsRead(),
                          child: const Text('Mark all read',
                              style: TextStyle(color: JROSColors.gold)),
                        );
                      }),
                      TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Close',
                              style: TextStyle(
                                  color: JROSColors.ink,
                                  fontWeight: FontWeight.bold)))
                    ],
                  ),
                );
              },
            );
          }),
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => ProfileScreen(user: user)),
                  );
                },
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: JROSColors.goldDim,
                  child: Text(
                    user.initials,
                    style: const TextStyle(
                        color: Color(0xFF8A6A1C),
                        fontSize: 12,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
              horizontal: DFXResponsive.horizontalPadding(context),
              vertical: DFXSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, ${user.firstName} 👋',
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: JROSColors.ink),
              ),
              const SizedBox(height: DFXSpacing.md),
              if (dashboardAsync.hasError)
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: Material(
                    color: JROSColors.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => ref.invalidate(dashboardProvider),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        child: const Row(
                          children: [
                            Icon(Icons.refresh,
                                size: 16, color: JROSColors.danger),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "Couldn't load your latest savings — tap to retry.",
                                style: TextStyle(
                                    color: JROSColors.danger, fontSize: 11.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: JROSColors.paper,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: JROSColors.line),
                        boxShadow: [
                          BoxShadow(
                            color: JROSColors.ink.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      const LiveRatesScreen(initialIndex: 0)),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.stacked_line_chart_rounded,
                                        color: JROSColors.gold, size: 13),
                                    SizedBox(width: 5),
                                    Text('Gold Rate (24K)',
                                        style: TextStyle(
                                            color: Colors.grey, fontSize: 11)),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(goldRateText,
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold)),
                                // Day-over-day change removed — no backend field
                                // exists for it (see the note above goldRateText),
                                // so the previous "▲ +1.25%" was fabricated on
                                // every render, not just when the rate itself was
                                // missing.
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: JROSColors.paper,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: JROSColors.line),
                        boxShadow: [
                          BoxShadow(
                            color: JROSColors.ink.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      const LiveRatesScreen(initialIndex: 1)),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.circle_rounded,
                                        color: JROSColors.inkSoft, size: 10),
                                    SizedBox(width: 6),
                                    Text('Silver Rate (999)',
                                        style: TextStyle(
                                            color: Colors.grey, fontSize: 11)),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(silverRateText,
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: DFXSpacing.md),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: const LinearGradient(
                    colors: [JROSColors.ink2, JROSColors.ink],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: JROSColors.ink.withValues(alpha: 0.2),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('CURRENT GOLD SAVINGS',
                            style: TextStyle(
                                color: Color(0xFFB7ACC9),
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.6)),
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.savings_rounded,
                              color: JROSColors.goldLight, size: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(investedText,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                height: 1.1)),
                        Text(weightText,
                            style: const TextStyle(
                                color: JROSColors.goldLight,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 7),
                    // The dashboard endpoint has no "next due date" field
                    // (that lives in the per-scheme enrollment data, not this
                    // aggregate) — pending-payment count is the real signal
                    // this endpoint actually provides.
                    if (paymentsLineText.isNotEmpty)
                      Text(paymentsLineText,
                          style: const TextStyle(
                              color: Color(0xFFC9C0DB), fontSize: 11)),
                    const SizedBox(height: 15),
                    Container(
                        height: 1, color: Colors.white.withValues(alpha: 0.08)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.workspace_premium_rounded,
                            color: JROSColors.goldLight, size: 15),
                        const SizedBox(width: 6),
                        Text(
                          dashboard != null
                              ? '${dashboard.activeEnrollmentCount} Active Scheme${dashboard.activeEnrollmentCount == 1 ? '' : 's'}'
                              : (isDashboardLoading
                                  ? 'Loading…'
                                  : '— Active Schemes'),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: DFXSpacing.md),
              const _PromotionBannerCard(),
              const SizedBox(height: DFXSpacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('QUICK ACTIONS',
                      style: TextStyle(
                          color: JROSColors.inkSoft,
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 1.5,
                    children: [
                      _buildQuickActionButton(
                          context,
                          '💎',
                          'Join Scheme',
                          () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      const SchemesListScreen()))),
                      _buildQuickActionButton(
                          context,
                          '💳',
                          'Pay Installment',
                          // Payment gateway integration is on hold (see
                          // Module 4 report) — there is no real scheme to
                          // deep-link into a payment flow for, so this opens
                          // the real scheme list instead of a hardcoded mock
                          // scheme name.
                          () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      const SchemesListScreen()))),
                      _buildQuickActionButton(
                          context,
                          '📒',
                          'My Passbook',
                          () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      const DigitalPassbookScreen()))),
                      _buildQuickActionButton(
                          context,
                          '💸',
                          'Payments',
                          () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      const PaymentsScreenTabBar()))),
                      _buildQuickActionButton(
                          context,
                          '📍',
                          'Find Branch',
                          () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      const BranchLocatorScreen()))),
                      _buildQuickActionButton(
                          context,
                          '🎁',
                          'Refer & Earn',
                          () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      const ReferEarnScreen()))),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: DFXSpacing.md),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(
      BuildContext context, String icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: JROSColors.paper,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: JROSColors.line),
          boxShadow: [
            BoxShadow(
              color: JROSColors.ink.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: JROSColors.ink)),
          ],
        ),
      ),
    );
  }
}

/// Parses a "#RRGGBB"/"#AARRGGBB" hex string from the backend into a Color,
/// falling back to [fallback] for null/malformed input — the promotion's
/// styling is admin-entered free text, never trusted to always be valid.
Color _parseHexColor(String? hex, Color fallback) {
  if (hex == null || hex.isEmpty) return fallback;
  var value = hex.replaceFirst('#', '');
  if (value.length == 6) value = 'FF$value';
  final parsed = int.tryParse(value, radix: 16);
  return parsed != null ? Color(parsed) : fallback;
}

/// Backend-driven promotion banner (GET /customer/home-banner) — replaces
/// the previously hardcoded "Festival Offer". Hides entirely (renders
/// nothing) whenever the tenant has no active banner, on error, or while
/// the very first frame is still loading — never a fabricated placeholder.
class _PromotionBannerCard extends ConsumerWidget {
  const _PromotionBannerCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bannerAsync = ref.watch(homeBannerProvider);
    final banner = bannerAsync.valueOrNull;
    if (banner == null) return const SizedBox.shrink();

    final bg = _parseHexColor(banner.backgroundColor, const Color(0xFF3A1F52));
    final bg2 = _parseHexColor(banner.backgroundColor, const Color(0xFF231436))
        .withValues(alpha: 0.92);
    final fg = _parseHexColor(banner.textColor, Colors.white);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          colors: [bg, bg2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: bg.withValues(alpha: 0.28),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (banner.storeName != null && banner.storeName!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  ClipOval(
                    child: Container(
                      width: 16,
                      height: 16,
                      color: Colors.white.withValues(alpha: 0.12),
                      child: banner.storeLogoUrl != null &&
                              banner.storeLogoUrl!.isNotEmpty
                          ? Image.network(
                              banner.storeLogoUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Icon(Icons.storefront_rounded,
                                      size: 10, color: fg),
                            )
                          : Icon(Icons.storefront_rounded, size: 10, color: fg),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(banner.storeName!,
                      style: TextStyle(
                          color: fg.withValues(alpha: 0.8),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          Text(banner.title,
              style: TextStyle(
                  color: fg,
                  fontWeight: FontWeight.w800,
                  fontSize: 15.5,
                  height: 1.1)),
          if (banner.subtitle != null && banner.subtitle!.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(banner.subtitle!,
                style: TextStyle(
                    color: JROSColors.goldLight,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600)),
          ],
          if (banner.buttonText != null && banner.buttonText!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: JROSColors.goldLight,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(banner.buttonText!,
                  style: const TextStyle(
                      color: JROSColors.ink,
                      fontSize: 11,
                      fontWeight: FontWeight.bold)),
            ),
          ],
        ],
      ),
    );
  }
}
