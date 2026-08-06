import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../theme/jros_colors.dart';
import '../auth/welcome_screen.dart';
import '../schemes/digital_passbook_screen.dart';
import '../schemes/receipts_screen.dart';
import '../payments/payments_screen.dart';
import 'profile_details_screen.dart';
import 'kyc_screen.dart';
import 'support_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  final UserModel user;
  const ProfileScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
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
        padding: const EdgeInsets.all(16.0),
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
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: JROSColors.successBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified, color: JROSColors.success, size: 14),
                      SizedBox(width: 4),
                      Text('Verified Customer',
                          style: TextStyle(
                              color: JROSColors.success,
                              fontSize: 11,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: JROSColors.paper,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: JROSColors.line),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Column(
                        children: [
                          Text('Customer ID',
                              style:
                                  TextStyle(color: Colors.grey, fontSize: 11)),
                          SizedBox(height: 2),
                          Text('CUS-000245',
                              style: TextStyle(
                                  color: JROSColors.ink,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Container(
                          height: 30,
                          width: 1,
                          color: JROSColors.line,
                          margin: const EdgeInsets.symmetric(horizontal: 16)),
                      Column(
                        children: [
                          const Text('Mobile',
                              style:
                                  TextStyle(color: Colors.grey, fontSize: 11)),
                          const SizedBox(height: 2),
                          Text('+91 ${user.mobileNumber}',
                              style: const TextStyle(
                                  color: JROSColors.ink,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(user.jewelleryProvider,
                    style: const TextStyle(
                        color: JROSColors.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text('Member since Aug 2024',
                    style: TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Card(
            color: JROSColors.paper,
            elevation: 0,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: JROSColors.line)),
            child: Column(
              children: [
                ListTile(
                  title: const Text('Profile Details',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  leading: const Text('👤', style: TextStyle(fontSize: 18)),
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
                  leading: const Text('🆔', style: TextStyle(fontSize: 18)),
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
                  leading: const Text('📒', style: TextStyle(fontSize: 18)),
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
                  leading: const Text('💳', style: TextStyle(fontSize: 18)),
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
                  leading: const Text('📄', style: TextStyle(fontSize: 18)),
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
                  leading: const Text('🎧', style: TextStyle(fontSize: 18)),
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
                  leading: const Text('⚙️', style: TextStyle(fontSize: 18)),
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
                      onPressed: () => Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const WelcomeScreen()),
                          (route) => false),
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
