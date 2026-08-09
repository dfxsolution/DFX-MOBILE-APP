import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../theme/dfx_responsive.dart';
import '../../theme/dfx_spacing.dart';
import '../../theme/jros_colors.dart';
import '../auth/welcome_screen.dart';
import '../schemes/digital_passbook_screen.dart';
import '../schemes/receipts_screen.dart';
import '../payments/payments_screen.dart';
import 'profile_details_screen.dart';
import 'kyc_screen.dart';
import 'support_screen.dart';
import 'settings_screen.dart';

class _ProfileMenuIcon extends StatelessWidget {
  final IconData icon;
  const _ProfileMenuIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: JROSColors.goldDim,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 17, color: JROSColors.gold),
    );
  }
}

class ProfileScreen extends ConsumerStatefulWidget {
  final UserModel user;
  const ProfileScreen({super.key, required this.user});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    // Backfills tenant name / kyc_status / member_since, which /users/me
    // (used at login) doesn't return but /customer/profile does.
    Future.microtask(() => ref.read(authProvider.notifier).refreshProfile());
  }

  @override
  Widget build(BuildContext context) {
    // Falls back to the widget-supplied user for the first frame, before the
    // refresh above resolves — avoids a blank/placeholder flash.
    final user = ref.watch(currentUserProvider) ?? widget.user;

    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Profile',
            style: TextStyle(color: JROSColors.ink, fontSize: 16)),
        backgroundColor: JROSColors.cream,
        iconTheme: const IconThemeData(color: JROSColors.ink),
        elevation: 0.5,
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(
            horizontal: DFXResponsive.horizontalPadding(context),
            vertical: DFXSpacing.md),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: JROSColors.goldDim,
                  child: Text(
                    user.initials,
                    style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF8A6A1C)),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  user.name.isEmpty ? 'Registered Customer' : user.name,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: JROSColors.ink),
                ),
                const SizedBox(height: 6),
                Builder(builder: (context) {
                  // Reflects the real KYC state from GET /customer/profile —
                  // "Verified" is server-approved, anything else (Pending,
                  // Rejected) shows honestly rather than always claiming
                  // verified.
                  final isVerified = user.kycStatus == 'Verified';
                  final badgeColor =
                      isVerified ? JROSColors.success : JROSColors.warning;
                  final badgeBg = isVerified
                      ? JROSColors.successBg
                      : JROSColors.warning.withValues(alpha: 0.12);
                  return Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                            isVerified
                                ? Icons.verified
                                : Icons.hourglass_top_rounded,
                            color: badgeColor,
                            size: 14),
                        const SizedBox(width: 4),
                        Text(
                          isVerified
                              ? 'Verified Customer'
                              : '${user.kycStatus} KYC',
                          style: TextStyle(
                              color: badgeColor,
                              fontSize: 11,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: JROSColors.paper,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: JROSColors.line),
                  ),
                  // Both values are variable-length (customer IDs run ~20
                  // chars); on a 320dp-wide phone an intrinsically sized Row
                  // overflows, so each half takes an equal share and elides.
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            const Text('Customer ID',
                                style: TextStyle(
                                    color: Colors.grey, fontSize: 11)),
                            const SizedBox(height: 2),
                            Text(
                                user.id.isEmpty ? '—' : user.id.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: JROSColors.ink,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      Container(
                          height: 30,
                          width: 1,
                          color: JROSColors.line,
                          margin: const EdgeInsets.symmetric(horizontal: 16)),
                      Expanded(
                        child: Column(
                          children: [
                            const Text('Mobile',
                                style: TextStyle(
                                    color: Colors.grey, fontSize: 11)),
                            const SizedBox(height: 2),
                            Text('+91 ${user.mobileNumber}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: JROSColors.ink,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                    user.jewelleryProvider.isEmpty
                        ? 'Loading store…'
                        : user.jewelleryProvider,
                    style: const TextStyle(
                        color: JROSColors.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                    user.memberSince.isEmpty
                        ? ''
                        : 'Member since ${user.memberSince}',
                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            decoration: BoxDecoration(
              color: JROSColors.paper,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: JROSColors.line),
              boxShadow: [
                BoxShadow(
                    color: JROSColors.ink.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 3)),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            // The card paints its own background, so the tiles need a
            // transparent Material of their own for tap ink to be visible
            // (and to satisfy ListTile's debug assertion).
            child: Material(
              type: MaterialType.transparency,
              child: Column(
              children: [
                ListTile(
                  title: const Text('Profile Details',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  leading: const _ProfileMenuIcon(icon: Icons.person_outline_rounded),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ProfileDetailsSubScreen(user: user),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, color: JROSColors.line),
                ListTile(
                  title: const Text('KYC Verification',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  leading: const _ProfileMenuIcon(icon: Icons.badge_outlined),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => KycScreen(user: user),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, color: JROSColors.line),
                ListTile(
                  title: const Text('Digital Passbook',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  leading: const _ProfileMenuIcon(icon: Icons.menu_book_outlined),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DigitalPassbookScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, color: JROSColors.line),
                ListTile(
                  title: const Text('Payments',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  leading: const _ProfileMenuIcon(icon: Icons.credit_card_outlined),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PaymentsScreenTabBar(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, color: JROSColors.line),
                ListTile(
                  title: const Text('Receipts',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  leading: const _ProfileMenuIcon(icon: Icons.receipt_long_outlined),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ReceiptsScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, color: JROSColors.line),
                ListTile(
                  title: const Text('Support',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  leading: const _ProfileMenuIcon(icon: Icons.headset_mic_outlined),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SupportScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, color: JROSColors.line),
                ListTile(
                  title: const Text('Settings',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  leading: const _ProfileMenuIcon(icon: Icons.settings_outlined),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SettingsScreen(user: user),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, color: JROSColors.line),
                ListTile(
                  title:
                      const Text('Active Role', style: TextStyle(fontSize: 14)),
                  trailing: Text(user.selectedRole,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, color: JROSColors.gold)),
                ),
              ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
                foregroundColor: JROSColors.danger,
                side: const BorderSide(color: JROSColors.danger)),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  backgroundColor: JROSColors.paper,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  title: const Text('Logout',
                      style: TextStyle(
                          color: JROSColors.ink, fontWeight: FontWeight.bold)),
                  content: const Text('Are you sure you want to logout?',
                      style: TextStyle(color: JROSColors.inkSoft)),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel',
                          style: TextStyle(
                              color: JROSColors.ink,
                              fontWeight: FontWeight.bold)),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: JROSColors.danger,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () async {
                        final navigator = Navigator.of(context);
                        // Revokes the refresh token server-side and clears
                        // local secure storage; never throws (failures are
                        // swallowed in the repository so logout always
                        // succeeds locally even if offline).
                        await ref.read(authProvider.notifier).logout();
                        navigator.pushAndRemoveUntil(
                            MaterialPageRoute(
                                builder: (context) => const WelcomeScreen()),
                            (route) => false);
                      },
                      child: const Text('Logout',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            },
            child: const Text('Log Out',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
