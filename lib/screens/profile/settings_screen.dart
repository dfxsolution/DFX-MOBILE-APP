import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../theme/dfx_responsive.dart';
import '../../theme/dfx_spacing.dart';
import '../../theme/jros_colors.dart';
import 'change_language_screen.dart';
import 'change_password_screen.dart';

class SettingsScreen extends StatelessWidget {
  final UserModel user;
  const SettingsScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JROSColors.cream,
      appBar: AppBar(
        title: const Text('Settings',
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
          Card(
            color: JROSColors.paper,
            elevation: 0,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: JROSColors.line)),
            child: Column(
              children: [
                ListTile(
                  title: const Text('Change Language',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  leading: const Icon(Icons.language_rounded,
                      color: JROSColors.gold, size: 22),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChangeLanguageScreen(user: user),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, color: JROSColors.line),
                ListTile(
                  title: const Text('Change Password',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  leading: const Icon(Icons.lock_outline_rounded,
                      color: JROSColors.gold, size: 22),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ChangePasswordScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, color: JROSColors.line),
                ListTile(
                  title: const Text('Privacy Policy',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  leading: const Icon(Icons.privacy_tip_outlined,
                      color: JROSColors.gold, size: 22),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Opening Privacy Policy...')));
                  },
                ),
                const Divider(height: 1, color: JROSColors.line),
                ListTile(
                  title: const Text('Terms & Conditions',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  leading: const Icon(Icons.description_outlined,
                      color: JROSColors.gold, size: 22),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Opening Terms & Conditions...')));
                  },
                ),
                const Divider(height: 1, color: JROSColors.line),
                ListTile(
                  title: const Text('About App',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  leading: const Icon(Icons.info_outline_rounded,
                      color: JROSColors.gold, size: 22),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Opening About App...')));
                  },
                ),
                const Divider(height: 1, color: JROSColors.line),
                const ListTile(
                  title: Text('App Version',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  leading: Icon(Icons.smartphone_rounded,
                      color: JROSColors.gold, size: 22),
                  trailing: Text('v1.0.0',
                      style: TextStyle(
                          color: JROSColors.inkSoft,
                          fontSize: 13,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
