import 'package:flutter/material.dart';

import '../../data/notification_store.dart';
import '../../data/scheme_store.dart';
import '../../models/user_model.dart';
import '../../theme/jros_colors.dart';
import '../payments/payments_screen.dart';
import '../profile/profile_screen.dart';
import '../schemes/digital_passbook_screen.dart';
import '../schemes/scheme_details_screen.dart';
import '../schemes/schemes_list_screen.dart';
import 'branch_locator_screen.dart';
import 'live_rates_screen.dart';
import 'refer_earn_screen.dart';

// ============================================================================
// 7.1 CUSTOMER HOME DASHBOARD
// ============================================================================
class CustomerHomeScreen extends StatefulWidget {
  final UserModel user;
  const CustomerHomeScreen({super.key, required this.user});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        backgroundColor: JROSColors.cream,
        elevation: 0.5,
        title: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: JROSColors.ink,
              ),
              child: const Center(
                child: Text(
                  'JR',
                  style: TextStyle(
                    color: JROSColors.goldLight,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.user.jewelleryProvider,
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
          IconButton(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  NotificationStore.unreadCount > 0
                      ? Icons.notifications_active
                      : Icons.notifications_none,
                  color: JROSColors.ink,
                ),
                if (NotificationStore.unreadCount > 0)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: JROSColors.danger,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 14,
                        minHeight: 14,
                      ),
                      child: Text(
                        '${NotificationStore.unreadCount}',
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
              setState(() {
                NotificationStore.unreadCount = 0;
              });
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
                    child: NotificationStore.notifications.isEmpty
                        ? const Center(
                            child: Text('No new notifications',
                                style: TextStyle(color: JROSColors.inkSoft)))
                        : ListView.builder(
                            itemCount: NotificationStore.notifications.length,
                            itemBuilder: (context, index) => ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.info_outline,
                                  color: JROSColors.gold),
                              title: Text(
                                  NotificationStore.notifications[index],
                                  style: const TextStyle(
                                      fontSize: 13, color: JROSColors.ink)),
                            ),
                          ),
                  ),
                  actions: [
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
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => ProfileScreen(user: widget.user)),
              );
            },
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: JROSColors.goldDim,
                child: Text(
                  widget.user.initials,
                  style: const TextStyle(
                      color: Color(0xFF8A6A1C),
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, ${widget.user.firstName} 👋',
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: JROSColors.ink),
              ),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const LiveRatesScreen(initialIndex: 0)),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: JROSColors.paper,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: JROSColors.line),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Gold Rate (24K)',
                                style: TextStyle(
                                    color: Colors.grey, fontSize: 11)),
                            SizedBox(height: 4),
                            Text('₹9,820 /g',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                            SizedBox(height: 2),
                            Text('▲ +1.25%',
                                style: TextStyle(
                                    color: JROSColors.success,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const LiveRatesScreen(initialIndex: 1)),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: JROSColors.paper,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: JROSColors.line),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Silver Rate (999)',
                                style: TextStyle(
                                    color: Colors.grey, fontSize: 11)),
                            SizedBox(height: 4),
                            Text('₹118 /g',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                            SizedBox(height: 2),
                            Text('▲ +0.80%',
                                style: TextStyle(
                                    color: JROSColors.success,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: const LinearGradient(
                    colors: [JROSColors.ink2, JROSColors.ink],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('CURRENT GOLD SAVINGS',
                        style: TextStyle(
                            color: Color(0xFFB7ACC9),
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('₹78,500',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold)),
                        Text(
                            'Total Weight: ${SchemeStore.activeSchemes.isNotEmpty ? SchemeStore.activeSchemes[0].goldSaved : "0.0 g"}',
                            style: const TextStyle(
                                color: JROSColors.goldLight, fontSize: 11.5)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text('Next Installment: 25 Jul 2026 · ₹10,000',
                        style:
                            TextStyle(color: Color(0xFFC9C0DB), fontSize: 11)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3A1F52), Color(0xFF231436)],
                  ),
                ),
                child: const Row(
                  children: [
                    Text('🎁', style: TextStyle(fontSize: 22)),
                    SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Festival Offer',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12)),
                        Text('Flat 5% Bonus on New Schemes',
                            style: TextStyle(
                                color: JROSColors.goldLight, fontSize: 10.5)),
                      ],
                    ),
                  ],
                ),
              ),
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
                    childAspectRatio: 1.35,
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
                          () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      const SchemeDetailsScreen(
                                          schemeName:
                                              'Monthly Gold Plan (11+1)')))),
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
